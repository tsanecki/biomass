CRYO_CAPSULE_COUNT = 16
CRYO_CAPSULE_WIDTH = 8
CRYO_CAPSULE_HEIGHT = 16

InstallCryoGlyphs
        ldx #31
CopyCryoGlyph
        lda CryoCapsuleGlyphs,x
        sta CHARSET+OBJECT_FIRST_GLYPH*8,x
        dex
        bpl CopyCryoGlyph
        rts

DrawCryoCapsules
        ldx CryoCapsulesUsed
DrawNextCryoCapsule
        cpx #CRYO_CAPSULE_COUNT
        bcs CryoDrawDone
        ldy CryoCapsuleRows,x
        lda EnemyScreenRowLow,y
        clc
        adc CryoCapsuleColumns,x
        sta Ptr
        lda EnemyScreenRowHigh,y
        adc #>SCREEN
        sta Ptr+1
        ldy #0
        lda #OBJECT_FIRST_GLYPH
        sta (Ptr),y
        iny
        lda #OBJECT_FIRST_GLYPH+1
        sta (Ptr),y
        ldy #40
        lda #OBJECT_FIRST_GLYPH+2
        sta (Ptr),y
        iny
        lda #OBJECT_FIRST_GLYPH+3
        sta (Ptr),y
        inx
        bne DrawNextCryoCapsule
CryoDrawDone
        rts

CheckCryoCapsuleCollision
        lda ObjectActorLeft
        clc
        adc ObjectActorWidth
        sta ObjectActorRight
        lda ObjectActorTop
        clc
        adc ObjectActorHeight
        sta ObjectActorBottom
        ldx CryoCapsulesUsed
CheckNextCryoCapsule
        cpx #CRYO_CAPSULE_COUNT
        bcs CryoCollisionClear
        lda CryoCapsuleRows,x
        asl
        asl
        asl
        adc #ROOM_TOP_Y
        cmp ObjectActorBottom
        bcs SkipCryoCapsule
        adc #CRYO_CAPSULE_HEIGHT
        cmp ObjectActorTop
        bcc SkipCryoCapsule
        beq SkipCryoCapsule
        lda CryoCapsuleColumns,x
        asl
        asl
        adc #ROOM_LEFT_X
        cmp ObjectActorRight
        bcs SkipCryoCapsule
        adc #CRYO_CAPSULE_WIDTH
        cmp ObjectActorLeft
        bcc SkipCryoCapsule
        beq SkipCryoCapsule
        sec
        rts
SkipCryoCapsule
        inx
        bne CheckNextCryoCapsule
CryoCollisionClear
        clc
        rts

UpdateCryoCrew
        lda RoomId
        cmp #CRYO_ROOM_ID
        beq CryoCrewDone
        ldx #0
CheckCryoCrewMember
        lda EnemyEnergy,x
        bne NextCryoCrewMember
        lda EnemyDeathFrames,x
        bne NextCryoCrewMember
        lda EnemyCryoWaitHi,x
        ora EnemyCryoWaitLo,x
        bne NextCryoCrewMember
        ldy CryoCapsulesUsed
        cpy #CRYO_CAPSULE_COUNT
        bcs CryoCrewDone
        ; Spawn the same crew role inside the footprint of the consumed capsule.
        lda CryoCapsuleColumns,y
        asl
        asl
        sta EnemyX,x
        lda CryoCapsuleRows,y
        asl
        asl
        asl
        sta EnemyY,x
        lda CryoSlot
        clc
        adc #1
        ldy #19
FindCryoMapCell
        cmp RoomMap,y
        beq WakeCryoCrewMember
        dey
        bpl FindCryoMapCell
        rts
WakeCryoCrewMember
        tya
        sta EnemyRoom,x
        inc CryoCapsulesUsed
        lda EnemyMaxEnergy,x
        sta EnemyEnergy,x
        lda #0
        sta EnemyHitFlash,x
        sta EnemyMedicalState,x
        lda #1
        sta EnemySteps,x
        cpx #SCIENTIST_INDEX
        bcc NextCryoCrewMember
        ; Use the normal return route to step from the capsule to the aisle.
        lda #CrewReturnToAisle-CrewPaths
        sta CrewPath,x
NextCryoCrewMember
        inx
        cpx #ENEMY_COUNT
        bcc CheckCryoCrewMember
CryoCrewDone
        rts

CryoCapsuleColumns
        .byte 3,7,11,15,23,27,31,35
        .byte 3,7,11,15,23,27,31,35
CryoCapsuleRows
        .byte 1,1,1,1,1,1,1,1
        .byte 12,12,12,12,12,12,12,12
CryoCapsuleGlyphs
        .byte $05,$1A,$6F,$6D,$6D,$6F,$6D,$65
        .byte $50,$A4,$F9,$79,$79,$F9,$79,$59
        .byte $65,$6D,$6D,$6F,$6A,$66,$1A,$05
        .byte $59,$79,$79,$F9,$A9,$99,$A4,$50
CryoSlot .byte 0
CryoCapsulesUsed .byte 0
