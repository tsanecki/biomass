ShowTitle
        jsr UnpackTitleBitmap
        lda #0
        sta LandingAlienApplied
        lda #0
        sta TitleSelection
TitleMenuDisplay
        lda #0
        sta FadeLevel
        sta COLOR1
        sta COLOR1_HW
        sta COLOR2
        sta COLOR2_HW
        sta COLBAK
        sta COLBAK_HW
        inc TitleVisible
        jsr DrawTitleMenu
        lda #<TitleDisplayList
        ldx #>TitleDisplayList
        jsr UseHiresDisplay
        jsr InstallTitlePMG
        jsr FadeInScreen
        jsr WaitForFireRelease
TitleMenuInput
        jsr WaitFrame
        lda STICK0_HW
        and #3
        cmp #2
        beq SelectTitleStart
        cmp #1
        bne CheckTitleFire
        lda #1
        bne UpdateTitleSelection
SelectTitleStart
        lda #0
UpdateTitleSelection
        cmp TitleSelection
        beq CheckTitleFire
        sta TitleSelection
        jsr DrawTitleCursor
CheckTitleFire
        lda TRIG0
        and #1
        bne TitleMenuInput
        jsr FadeOutScreen
        dec TitleVisible
        lda TitleSelection
        beq StartSelectionConfirmed
        jsr ShowStory
        jmp TitleMenuDisplay
StartSelectionConfirmed
        rts

DrawTitleMenu
        lda #0
        ldx #79
ClearTitleMenu
        sta SCREEN,x
        dex
        bpl ClearTitleMenu
        ldx #4
CopyTitleMenu
        lda TitleStartText,x
        sta SCREEN+18,x
        lda TitleStoryText,x
        sta SCREEN+40+18,x
        dex
        bpl CopyTitleMenu
DrawTitleCursor
        lda #0
        sta SCREEN+16
        sta SCREEN+40+16
        ldx TitleSelection
        lda TitleCursorColumns,x
        tax
        lda #FONT_MENU_CURSOR
        sta SCREEN,x
        rts

; Map the story and game-over text's ASCII letters and punctuation to glyph IDs.
GetScreenTextGlyph
        cmp #'A'
        bcc ScreenTextPunctuation
        and #$1F
        rts
ScreenTextPunctuation
        cmp #'.'
        beq ScreenTextPeriod
        cmp #','
        beq ScreenTextComma
        cmp #'!'
        beq ScreenTextExclamation
        lda #FONT_SPACE
        rts
ScreenTextPeriod
        lda #FONT_PERIOD
        rts
ScreenTextComma
        lda #FONT_COMMA
        rts
ScreenTextExclamation
        lda #FONT_EXCLAMATION
        rts

UseHiresDisplay
        jsr SetDisplayList
        ; ANTIC mode 2 uses the $9C00 character bank. Refresh it from the
        ; persistent copy because enemy buffer 1 overlaps that bank later.
        ldx #0
CopyHiresFont
        lda MONO_FONT_DATA,x
        sta $9C00,x
        lda MONO_FONT_DATA+$100,x
        sta $9D00,x
        inx
        bne CopyHiresFont
        lda #HIRES_FONT_PAGE
        sta CHBASE
        sta CHBASE_HW
        lda #$22
        sta SDMCTL
        sta DMACTL
        lda #0
        sta GRACTL
        ldx #7
HideScreenSprites
        sta HPOSP0,x
        dex
        bpl HideScreenSprites
        rts

InstallTitlePMG
        ; Overlay the alien with four high-resolution player masks.
        ; Keep the title's existing playfield width and enable only
        ; player/missile DMA.
        lda #>PMBASE
        sta PMBASER
        lda #$3E                 ; single-line PMG DMA + existing playfield width
        sta SDMCTL
        sta DMACTL
        lda #$03
        sta GRACTL
        lda #$21
        sta GPRIOR
        sta PRIOR
        lda #$34                 ; warm flesh / meat tone
        sta COLPM0
        sta COLPM1
        sta COLPM2
        sta COLPM3
        sta COLPM0_HW
        sta COLPM1_HW
        sta COLPM2_HW
        sta COLPM3_HW
        lda #0                 ; normal width: one PMG bit covers two hires pixels
        sta SIZEP0
        sta SIZEP1
        sta SIZEP2
        sta SIZEP3
        lda #112
        sta HPOSP0
        lda #120
        sta HPOSP1
        lda #128
        sta HPOSP2
        lda #136
        sta HPOSP3
        rts

WaitForFirePress
        jsr WaitForFireRelease
WaitForNewFire
        jsr WaitFrame
        lda TRIG0
        and #1
        bne WaitForNewFire
        rts
WaitForFireRelease
        jsr WaitFrame
        lda TRIG0
        and #1
        beq WaitForFireRelease
        rts

BeginGameFromTitle
        lda #0
        sta NMIEN
        lda #$FF
        sta AppliedFadeLevel
        jsr SetRoomPalette
        jsr InstallDisplay
        jsr InstallCharset
        jsr StartNewGame
        lda #$C0
        sta NMIEN
        jsr RenderEnemies
        jsr FinishEnemyView
        jmp FadeInScreen

TitleVisible .byte 0
TitleSelection .byte 0
TitleCursorColumns .byte 16,40+16
TitleStartText .byte FONT_S,FONT_T,FONT_A,FONT_R,FONT_T
TitleStoryText .byte FONT_S,FONT_T,FONT_O,FONT_R,FONT_Y

UnpackTitleBitmap
        lda #<TitleCompressed
        sta SrcPtr
        lda #>TitleCompressed
        sta SrcPtr+1
        lda #<TITLE_IMAGE_BASE
        sta Ptr
        lda #>TITLE_IMAGE_BASE
        sta Ptr+1
TitleRleRecord
        ldy #0
        lda (SrcPtr),y
        sta TitleRleSkip
        jsr AdvanceTitleSource
        lda (SrcPtr),y
        sta TitleRleCount
        jsr AdvanceTitleSource
        lda TitleRleSkip
        beq TitleRleLiterals
        tax
        lda #0
TitleRleClearByte
        ldy #0
        sta (Ptr),y
        jsr AdvanceTitleDestination
        dex
        bne TitleRleClearByte
TitleRleLiterals
        lda TitleRleCount
        bne TitleRleLiteralBytes
        lda TitleRleSkip
        bne TitleRleRecord
        rts
TitleRleLiteralBytes
        tax
TitleRleLiteralByte
        ldy #0
        lda (SrcPtr),y
        sta (Ptr),y
        jsr AdvanceTitleSource
        jsr AdvanceTitleDestination
        dex
        bne TitleRleLiteralByte
        jmp TitleRleRecord
AdvanceTitleSource
        inc SrcPtr
        bne TitleSourceReady
        inc SrcPtr+1
TitleSourceReady
        rts
AdvanceTitleDestination
        inc Ptr
        bne TitleDestinationReady
        inc Ptr+1
TitleDestinationReady
        rts
TitleRleSkip .byte 0
TitleRleCount .byte 0
