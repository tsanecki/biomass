GameOver
        jsr FadeOutScreen
        jsr ShowGameOver
        jsr WaitForFirePress
        lda #0
        beq ShowGameEpilogue

GameWon
        jsr FadeOutScreen
        lda #1
ShowGameEpilogue
        jsr ShowEpilogue
        jsr ShowTitle
        jmp BeginGameFromTitle

ShowGameOver
        lda #0
        ldx #79
ClearGameOverText
        sta SCREEN,x
        dex
        bpl ClearGameOverText

        ldx #GameOverLine1End-GameOverLine1-1
CopyGameOverLine1
        lda GameOverLine1,x
        jsr GetScreenTextGlyph
        sta SCREEN+(40-(GameOverLine1End-GameOverLine1))/2,x
        dex
        bpl CopyGameOverLine1
        ldx #GameOverLine2End-GameOverLine2-1
CopyGameOverLine2
        lda GameOverLine2,x
        jsr GetScreenTextGlyph
        sta SCREEN+40+(40-(GameOverLine2End-GameOverLine2))/2,x
        dex
        bpl CopyGameOverLine2

        lda #$0E
        sta COLOR1
        sta COLOR1_HW
        lda #<GameOverDisplayList
        ldx #>GameOverDisplayList
        jmp UseHiresDisplay

GameOverLine1
        dta c'The ship was cleared of'
GameOverLine1End
GameOverLine2
        dta c'the alien infestation!'
GameOverLine2End

GameOverDisplayList
        .rept 11
        .byte $70
        .endr
        .byte $42
        .word SCREEN
        .byte $02
        .rept 11
        .byte $70
        .endr
        .byte $41
        .word GameOverDisplayList
GameOverDisplayListEnd
        .if GameOverDisplayList/$400 <> (GameOverDisplayListEnd-1)/$400
        .error 'Game-over display list crosses a 1 KB boundary'
        .endif
