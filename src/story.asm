STORY_LEAD_ROWS = 24
STORY_SCROLL_DELAY = 4
EPILOGUE_LEAD_ROWS = 10
EPILOGUE_SCROLL_DELAY = 8
STORY_NEXT_LINE = $FF
STORY_TEXT_END = $FE
STORY_CIVILIZATION = $FD

ShowStory
        lda #0
        sta StoryImageEnabled
        lda #<StoryText
        ldx #>StoryText
ShowStoryFrom
        ldy #0
        sty NMIEN
        sta SrcPtr
        stx SrcPtr+1
        jsr PrepareStoryText
        lda #<SCREEN
        sta StoryViewAddress
        sta EpilogueTextAddress
        lda #>SCREEN
        sta StoryViewAddress+1
        sta EpilogueTextAddress+1
        lda #0
        sta StoryFineScroll
        sta StoryFireReady
        sta VSCROL
        lda #$0E
        sta COLOR1
        lda #0
        sta COLOR1_HW
        lda StoryImageEnabled
        beq PrepareNormalStoryDisplay
        lda #EPILOGUE_SCROLL_DELAY
        sta StoryDelay
        lda #<EpilogueDisplayList
        ldx #>EpilogueDisplayList
        bne StoryDisplayReady
PrepareNormalStoryDisplay
        lda #STORY_SCROLL_DELAY
        sta StoryDelay
        lda #<StoryDisplayList
        ldx #>StoryDisplayList
StoryDisplayReady
        jsr UseHiresDisplay
        lda #$40
        sta NMIEN

StoryFrame
        jsr WaitFrame
        lda TRIG0
        and #1
        beq CheckStoryExit
        sta StoryFireReady
        bne UpdateStoryScroll
CheckStoryExit
        lda StoryFireReady
        bne EndStory
UpdateStoryScroll
        dec StoryDelay
        bne StoryFrame
        lda #STORY_SCROLL_DELAY
        sta StoryDelay
        inc StoryFineScroll
        lda StoryFineScroll
        cmp #8
        bcc ApplyStoryScroll
        lda StoryViewAddress
        clc
        adc #40
        sta StoryViewAddress
        sta EpilogueTextAddress
        bcc StoryViewAdvanced
        inc StoryViewAddress+1
        inc EpilogueTextAddress+1
StoryViewAdvanced
        dec StoryRowsRemaining
        beq EndStory
        lda #0
        sta StoryFineScroll
ApplyStoryScroll
        sta VSCROL
        jmp StoryFrame

EndStory
        lda #$40
        sta NMIEN
        lda #0
        sta VSCROL
        sta COLOR1_HW
        rts

PrepareStoryText
        ; The scroll uses a blank viewport before and after the story.
        ldx #0
        txa
ClearStoryScreen
        ; Leave $9C00-$9FFF intact: MonoFontData lives there.
        .rept 12
        sta SCREEN+#*$100,x
        .endr
        inx
        bne ClearStoryScreen
        lda StoryImageEnabled
        beq PrepareNormalStoryText
        ; The epilogue has a ten-row blank lead. The first line therefore
        ; enters through the bottom of the text window instead of appearing
        ; immediately at its top edge.
        lda #EPILOGUE_LEAD_ROWS
        sta StoryRowsRemaining
        lda #<(SCREEN+EPILOGUE_LEAD_ROWS*40+2)
        sta Ptr
        lda #>(SCREEN+EPILOGUE_LEAD_ROWS*40+2)
        sta Ptr+1
        jmp StoryTextDestinationReady
PrepareNormalStoryText
        lda #STORY_LEAD_ROWS
        sta StoryRowsRemaining
        lda #<(SCREEN+STORY_LEAD_ROWS*40+2)
        sta Ptr
        lda #>(SCREEN+STORY_LEAD_ROWS*40+2)
        sta Ptr+1
StoryTextDestinationReady
        stx StoryColumn
CopyStoryChar
        ldy #0
        lda (SrcPtr),y
        cmp #STORY_TEXT_END
        beq StoryTextReady
        inc SrcPtr
        bne CheckStoryNewline
        inc SrcPtr+1
CheckStoryNewline
        cmp #STORY_NEXT_LINE
        beq StartStoryLine
        cmp #STORY_CIVILIZATION
        beq AppendStoryCivilization
        jsr GetScreenTextGlyph
        ldy StoryColumn
        sta (Ptr),y
        inc StoryColumn
        jmp CopyStoryChar
StartStoryLine
        lda Ptr
        clc
        adc #40
        sta Ptr
        bcc StoryLineReady
        inc Ptr+1
StoryLineReady
        inc StoryRowsRemaining
        lda #0
        sta StoryColumn
        jmp CopyStoryChar
AppendStoryCivilization
        jsr SetCivilizationText
        jmp CopyStoryChar
StoryTextReady
        rts

        .align $40
StoryDisplayList
        .byte $20                 ; Three blank scanlines.
        .byte $62                 ; ANTIC 2 + LMS + VSCROL.
StoryViewAddress
        .word SCREEN
        .rept 6
        .byte $22
        .endr
        .rept 9
        .byte $22
        .endr
        .rept 7
        .byte $22
        .endr
        .byte $02                 ; End the scroll region with the partial row.
        .byte $30
        .byte $41
        .word StoryDisplayList

StoryText
        dta c'The colony ship Meridian Ark',STORY_NEXT_LINE
        dta c'crossed the stars in search of',STORY_NEXT_LINE
        dta c'a new Earth.',STORY_NEXT_LINE
        .byte STORY_NEXT_LINE
        dta c'Beyond the last charted system,',STORY_NEXT_LINE
        dta c'its sensors picked up an unknown',STORY_NEXT_LINE
        dta c'craft drifting in deep space.',STORY_NEXT_LINE
        .byte STORY_NEXT_LINE
        dta c'The crew brought it aboard and',STORY_NEXT_LINE
        dta c'took it to the laboratory. It was',STORY_NEXT_LINE
        dta c'an escape pod. An alien lay inside',STORY_NEXT_LINE
        dta c'in hibernation.',STORY_NEXT_LINE
        .byte STORY_NEXT_LINE
        dta c'The crew bypassed the safety locks',STORY_NEXT_LINE
        dta c'without checking what they did.',STORY_NEXT_LINE
        dta c'The hibernation system shut down.',STORY_NEXT_LINE
        .byte STORY_NEXT_LINE
        dta c'The alien woke up!',STORY_NEXT_LINE
        .byte STORY_TEXT_END

StoryFineScroll .byte 0
StoryDelay .byte 0
StoryFireReady .byte 0
StoryRowsRemaining .byte 0
StoryColumn .byte 0
StoryImageEnabled .byte 0
