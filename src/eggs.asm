MAX_EGGS = 3
EGG_WIDTH = 8
EGG_HEIGHT = 16

InstallEggGlyphs
        ldx #7
CopyEggGlyphs
        lda ObjectEGG,x
        sta CHARSET+EGG_TOP_LEFT_GLYPH*8,x
        lda ObjectEGG+8,x
        sta CHARSET+EGG_TOP_RIGHT_GLYPH*8,x
        lda ObjectEGG+16,x
        sta CHARSET+EGG_BOTTOM_LEFT_GLYPH*8,x
        lda ObjectEGG+24,x
        sta CHARSET+EGG_BOTTOM_RIGHT_GLYPH*8,x
        dex
        bpl CopyEggGlyphs
        rts

TryLayEgg
        lda EggCount
        cmp #MAX_EGGS
        bcc FindEggSpot
LayEggDone
        clc
        rts
FindEggSpot
        ; Align the egg with the character cells beneath Tekton.
        lda PlayerX
        and #$FC
        sta ObjectActorLeft
        sec
        sbc #ROOM_LEFT_X
        lsr
        lsr
        sta EggCandidateCol
        lda PlayerY
        and #$F8
        sta ObjectActorTop
        sec
        sbc #ROOM_TOP_Y
        lsr
        lsr
        lsr
        sta EggCandidateRow
        lda #EGG_WIDTH
        sta ObjectActorWidth
        lda #EGG_HEIGHT
        sta ObjectActorHeight
        lda CurrentSlot
        jsr CheckRoomObjectCollision
        bcs LayEggDone
        jsr GetRoomMapCell
        sta EggCurrentRoom
        ldx #0
CheckEggSpacing
        cpx EggCount
        beq StoreEgg
        lda EggRoom,x
        cmp EggCurrentRoom
        bne NextEggSpacing
        ; Two 2x2 footprints overlap when both origins are within one cell.
        lda EggCol,x
        sec
        sbc EggCandidateCol
        clc
        adc #1
        cmp #3
        bcs NextEggSpacing
        lda EggRow,x
        sec
        sbc EggCandidateRow
        clc
        adc #1
        cmp #3
        bcc LayEggDone
NextEggSpacing
        inx
        bne CheckEggSpacing
StoreEgg
        lda EggCurrentRoom
        sta EggRoom,x
        lda EggCandidateCol
        sta EggCol,x
        lda EggCandidateRow
        sta EggRow,x
        inc EggCount
        jsr DrawRoomEggs
        jsr InvalidateEnemyBackground
        sec
        rts

DrawRoomEggs
        lda EggCount
        beq DrawEggsDone
        jsr GetRoomMapCell
        sta EggCurrentRoom
        ldx #0
DrawNextEgg
        lda EggRoom,x
        cmp EggCurrentRoom
        bne SkipEggDraw
        ldy EggRow,x
        lda EnemyScreenRowLow,y
        clc
        adc EggCol,x
        sta Ptr
        lda EnemyScreenRowHigh,y
        adc #>SCREEN
        sta Ptr+1
        ldy #0
        lda #EGG_TOP_LEFT_GLYPH
        sta (Ptr),y
        iny
        lda #EGG_TOP_RIGHT_GLYPH
        sta (Ptr),y
        ldy #40
        lda #EGG_BOTTOM_LEFT_GLYPH
        sta (Ptr),y
        iny
        lda #EGG_BOTTOM_RIGHT_GLYPH
        sta (Ptr),y
SkipEggDraw
        inx
        cpx EggCount
        bcc DrawNextEgg
DrawEggsDone
        rts

; Consume the newest egg and return carry set if it supplies the spawn point.
UseRespawnEgg
        lda EggCount
        beq NoRespawnEgg
        dec EggCount
        ldy EggCount
        lda EggRoom,y
        ldx #3
FindEggRoomRow
        cmp RoomRowOffsets,x
        bcs EggRoomRowReady
        dex
        bpl FindEggRoomRow
EggRoomRowReady
        stx CurrentRow
        sbc RoomRowOffsets,x
        sta CurrentCol
        lda EggCol,y
        asl
        asl
        clc
        adc #ROOM_LEFT_X
        sta PlayerX
        lda EggRow,y
        asl
        asl
        asl
        clc
        adc #ROOM_TOP_Y
        sta PlayerY
        sec
        rts
NoRespawnEgg
        clc
        rts

GetRoomMapCell
        ldx CurrentRow
        lda RoomRowOffsets,x
        clc
        adc CurrentCol
        rts

EggCount .byte 0
EggRoom .ds MAX_EGGS
EggCol .ds MAX_EGGS
EggRow .ds MAX_EGGS
EggCandidateCol .byte 0
EggCandidateRow .byte 0
EggCurrentRoom .byte 0
