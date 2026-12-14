GTIA_VIDEO_STANDARD = $D014
PAL_FRAMES_PER_SECOND = 50
NTSC_FRAMES_PER_SECOND = 60
CRYO_WAIT_SECONDS = 10

SetVideoFrameRate
        ldy #PAL_FRAMES_PER_SECOND
        lda GTIA_VIDEO_STANDARD
        and #$0E
        beq StoreVideoFrameRate
        ldy #NTSC_FRAMES_PER_SECOND
StoreVideoFrameRate
        sty VideoFramesPerSecond
        ; A three-second hold is three times the frame rate.
        tya
        asl
        clc
        adc VideoFramesPerSecond
        sta TektonEggHoldFrames
        rts

StartEnemyDeath
        lda VideoFramesPerSecond
        asl
        sta EnemyDeathFrames,x
        cmp #NTSC_FRAMES_PER_SECOND*2
        beq StartNtscCryoWait
        lda #<(PAL_FRAMES_PER_SECOND*CRYO_WAIT_SECONDS)
        ldy #>(PAL_FRAMES_PER_SECOND*CRYO_WAIT_SECONDS)
        bne StoreCryoWait
StartNtscCryoWait
        lda #<(NTSC_FRAMES_PER_SECOND*CRYO_WAIT_SECONDS)
        ldy #>(NTSC_FRAMES_PER_SECOND*CRYO_WAIT_SECONDS)
StoreCryoWait
        sta EnemyCryoWaitLo,x
        tya
        sta EnemyCryoWaitHi,x
        rts

TickEnemyDeaths
        ldx #ENEMY_COUNT-1
TickEnemyDeath
        lda EnemyDeathFrames,x
        beq TickCryoWait
        dec EnemyDeathFrames,x
        jmp NextEnemyDeath
TickCryoWait
        lda EnemyCryoWaitLo,x
        bne DecrementCryoWait
        lda EnemyCryoWaitHi,x
        beq NextEnemyDeath
        dec EnemyCryoWaitHi,x
DecrementCryoWait
        dec EnemyCryoWaitLo,x
NextEnemyDeath
        dex
        bpl TickEnemyDeath
        rts

BlankEnemyScanline .macro
        lda #0
        .rept 3
        sta EnemySpritePixels+ENEMY_SPRITE_PADDING+#*ENEMY_COLUMN_STRIDE,y
        .endr
        lda #$FF
        .rept 3
        sta EnemySpriteMask+ENEMY_SPRITE_PADDING+#*ENEMY_COLUMN_STRIDE,y
        .endr
        .endm

; The packed head is shared by all crew. Preserve it until this corpse is drawn.
HideDeadEnemyParts
        ldy EnemyShift
        lda EnemyPhaseOffsets,y
        tay
        ldx #0
HideDeadEnemyHeadLine
        .rept 3
        lda EnemySpritePixels+ENEMY_SPRITE_PADDING+#*ENEMY_COLUMN_STRIDE,y
        sta EnemyHeadBackup+#*ENEMY_HEAD_HEIGHT*2,x
        lda EnemySpriteMask+ENEMY_SPRITE_PADDING+#*ENEMY_COLUMN_STRIDE,y
        sta EnemyHeadBackup+#*ENEMY_HEAD_HEIGHT*2+ENEMY_HEAD_HEIGHT,x
        .endr
        BlankEnemyScanline
        iny
        inx
        cpx #ENEMY_HEAD_HEIGHT
        bcc HideDeadEnemyHeadLine
        lda VideoFramesPerSecond
        cmp EnemyDeathRenderFrames
        bcc DeadEnemyGraphicReady
        ; The uniform is rebuilt for each actor, so there is no need to save it.
        ldx #ENEMY_UNIFORM_HEIGHT
HideDeadEnemyUniformLine
        BlankEnemyScanline
        iny
        dex
        bne HideDeadEnemyUniformLine
DeadEnemyGraphicReady
        rts

RestoreDeadEnemyHead
        ldy EnemyShift
        lda EnemyPhaseOffsets,y
        tay
        ldx #0
RestoreDeadEnemyHeadLine
        .rept 3
        lda EnemyHeadBackup+#*ENEMY_HEAD_HEIGHT*2,x
        sta EnemySpritePixels+ENEMY_SPRITE_PADDING+#*ENEMY_COLUMN_STRIDE,y
        lda EnemyHeadBackup+#*ENEMY_HEAD_HEIGHT*2+ENEMY_HEAD_HEIGHT,x
        sta EnemySpriteMask+ENEMY_SPRITE_PADDING+#*ENEMY_COLUMN_STRIDE,y
        .endr
        iny
        inx
        cpx #ENEMY_HEAD_HEIGHT
        bcc RestoreDeadEnemyHeadLine
        rts

VideoFramesPerSecond .byte PAL_FRAMES_PER_SECOND
EnemyDeathFrames .ds ENEMY_COUNT
EnemyCryoWaitLo .ds ENEMY_COUNT
EnemyCryoWaitHi .ds ENEMY_COUNT
EnemyDeathRenderFrames .byte 0
EnemyHeadBackup .ds 3*ENEMY_HEAD_HEIGHT*2
