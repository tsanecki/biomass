; One aimed PMG missile each for the Captain (M0) and Marine (M1).
SHOT_WIDTH = 2
SHOT_HEIGHT = 3
VORAK_MAX_ENERGY = 3
PLAYER_HIT_GRACE = 24

UpdateProjectiles
        lda PlayerHitGrace
        beq ShotGraceReady
        dec PlayerHitGrace
ShotGraceReady
        lda #0
        sta PlayerHitPending
        lda CurrentRow
        asl
        asl
        clc
        adc CurrentRow
        adc CurrentCol
        sta ShotRoom
        lda PlayerX
        clc
        adc #3
        sta ShotTargetX
        lda PlayerHeight
        lsr
        clc
        adc PlayerY
        sec
        sbc #1
        sta ShotTargetY
        ldx ArmoryDamageCount
        lda ShotCooldownPhase
        jsr AdvanceSabotageTimer
        sta ShotCooldownPhase
        lda #0
        rol
        sta ShotCooldownStep
        ldx #1
UpdateShotLoop
        stx ShotOwner
        jsr UpdateOneShot
        ldx ShotOwner
        dex
        bpl UpdateShotLoop
        lda PlayerHitPending
        beq ProjectilesDone
        lda PlayerHitGrace
        bne ProjectilesDone
        lda #PLAYER_HIT_GRACE
        sta PlayerHitGrace
        dec PlayerEnergy
        beq RespawnPlayer
        jmp DrawEnergyHearts
ProjectilesDone
        rts

RespawnPlayer
        jsr UseRespawnEgg
        bcs RespawnFromEgg
        jmp GameOver
RespawnFromEgg
        ldx #0
        jsr UpdateFormHeight
        lda #VORAK_MAX_ENERGY
        sta PlayerEnergy
        jmp TransitionRoom

UpdateOneShot
        lda ShotCooldown,x
        beq ShotCooldownReady
        ; Slow reloading immediately without changing the speed of active shots.
        lda ShotCooldownStep
        beq ShotCooldownReady
        dec ShotCooldown,x
ShotCooldownReady
        lda ShotActive,x
        bne AdvanceShot
        lda EnemyEnergy,x
        beq OneShotDone
        lda EnemyRoom,x
        cmp ShotRoom
        bne ResetShotCooldown
        lda ShotCooldown,x
        bne OneShotDone
        jmp FireShot
ResetShotCooldown
        lda ShotGrace,x
        sta ShotCooldown,x
OneShotDone
        rts

AdvanceShot
        jsr EraseShot
        lda ShotSpeed,x
        sta ShotSteps
ShotStep
        ; Advance along the line selected at the instant of firing.
        lda ShotErrorX,x
        clc
        adc ShotDeltaX,x
        bcs ReduceShotErrorX
        cmp ShotMajor,x
        bcc StoreShotErrorX
ReduceShotErrorX
        sbc ShotMajor,x
        tay
        lda ShotX,x
        clc
        adc ShotStepX,x
        sta ShotX,x
        tya
StoreShotErrorX
        sta ShotErrorX,x
        lda ShotErrorY,x
        clc
        adc ShotDeltaY,x
        bcs ReduceShotErrorY
        cmp ShotMajor,x
        bcc StoreShotErrorY
ReduceShotErrorY
        sbc ShotMajor,x
        tay
        lda ShotY,x
        clc
        adc ShotStepY,x
        sta ShotY,x
        tya
StoreShotErrorY
        sta ShotErrorY,x
        dec ShotSteps
        bne ShotStep

        lda ShotX,x
        cmp #PLAYER_MIN_X
        bcc RemoveShot
        cmp #ROOM_LEFT_X+39*4-SHOT_WIDTH+1
        bcs RemoveShot
        sta ObjectActorLeft
        lda ShotY,x
        cmp #PLAYER_MIN_Y
        bcc RemoveShot
        sta ObjectActorTop
        ldy RoomId
        cpy #ENGINE_ROOM_ID
        beq CheckEngineShot
        cmp #PLAYER_BOTTOM_Y-SHOT_HEIGHT+1
        bcs RemoveShot
        bcc CheckShotEquipment
CheckEngineShot
        cmp #ENGINE_TOP_Y-SHOT_HEIGHT+1
        bcs RemoveShot
CheckShotEquipment
        lda #SHOT_WIDTH
        sta ObjectActorWidth
        lda #SHOT_HEIGHT
        sta ObjectActorHeight
        lda CurrentSlot
        jsr CheckRoomObjectCollision
        ldx ShotOwner
        bcs RemoveShot

        ; A one-pixel inset keeps the transparent edge of the player forgiving.
        lda ShotX,x
        sec
        sbc PlayerX
        cmp #7
        bcc CheckShotPlayerY
        jmp DrawShot
CheckShotPlayerY
        lda ShotY,x
        sec
        sbc PlayerY
        cmp #$FF
        beq ShotHitsPlayer
        clc
        adc #1
        cmp PlayerHeight
        bcc ShotHitsPlayer
        jmp DrawShot
ShotHitsPlayer
        lda #1
        sta PlayerHitPending
RemoveShot
        lda #0
        sta ShotActive,x
        rts

FireShot
        lda EnemyX,x
        clc
        adc #ROOM_LEFT_X+3
        sta ShotX,x
        lda EnemyY,x
        clc
        adc #ROOM_TOP_Y+5
        sta ShotY,x
        lda #1
        sta ShotStepX,x
        sta ShotStepY,x
        lda ShotTargetX
        sec
        sbc ShotX,x
        bcs ShotDeltaXReady
        lda #$FF
        sta ShotStepX,x
        lda ShotX,x
        sec
        sbc ShotTargetX
ShotDeltaXReady
        sta ShotDeltaX,x
        lda ShotTargetY
        sec
        sbc ShotY,x
        bcs ShotDeltaYReady
        lda #$FF
        sta ShotStepY,x
        lda ShotY,x
        sec
        sbc ShotTargetY
ShotDeltaYReady
        sta ShotDeltaY,x
        cmp ShotDeltaX,x
        bcs ShotMajorReady
        lda ShotDeltaX,x
ShotMajorReady
        bne BeginShot
        jmp ResetShotCooldown
BeginShot
        sta ShotMajor,x
        lsr
        sta ShotErrorX,x
        sta ShotErrorY,x
        lda ShotInterval,x
        sta ShotCooldown,x
        lda #1
        sta ShotActive,x
DrawShot
        lda ShotX,x
        sta HPOSM0,x
        ldy ShotY,x
        lda ShotMask,x
        ora MISSILES,y
        sta MISSILES,y
        iny
        lda ShotMask,x
        ora MISSILES,y
        sta MISSILES,y
        iny
        lda ShotMask,x
        ora MISSILES,y
        sta MISSILES,y
        rts

EraseShot
        ldy ShotY,x
        lda ShotKeepMask,x
        and MISSILES,y
        sta MISSILES,y
        iny
        lda ShotKeepMask,x
        and MISSILES,y
        sta MISSILES,y
        iny
        lda ShotKeepMask,x
        and MISSILES,y
        sta MISSILES,y
        rts

ResetRoomProjectiles
        ldx #1
ResetRoomShot
        lda ShotActive,x
        beq ShotAlreadyClear
        jsr EraseShot
        lda #0
        sta ShotActive,x
ShotAlreadyClear
        lda ShotGrace,x
        sta ShotCooldown,x
        dex
        bpl ResetRoomShot
        rts

DrawEnergyHearts
        lda PlayerEnergy
        asl
        asl
        asl
        clc
        adc #<EnergyHearts
        sta TextPtr
        lda #>EnergyHearts
        adc #0
        sta TextPtr+1
        lda #STATUS_VALUE_X
        sta TextX
        lda #8
        sta TextY
        jmp DrawMonoString

EnergyHearts
        ; Each row redraws all six slots, including hearts lost since the last frame.
        .byte FONT_SPACE,FONT_SPACE,FONT_SPACE,FONT_SPACE,FONT_SPACE,FONT_SPACE,0,0
        .byte FONT_HEART,FONT_SPACE,FONT_SPACE,FONT_SPACE,FONT_SPACE,FONT_SPACE,0,0
        .byte FONT_HEART,FONT_HEART,FONT_SPACE,FONT_SPACE,FONT_SPACE,FONT_SPACE,0,0
        .byte FONT_HEART,FONT_HEART,FONT_HEART,FONT_SPACE,FONT_SPACE,FONT_SPACE,0,0
        .byte FONT_HEART,FONT_HEART,FONT_HEART,FONT_HEART,FONT_SPACE,FONT_SPACE,0,0
        .byte FONT_HEART,FONT_HEART,FONT_HEART,FONT_HEART,FONT_HEART,FONT_SPACE,0,0
        .byte FONT_HEART,FONT_HEART,FONT_HEART,FONT_HEART,FONT_HEART,FONT_HEART,0,0
FormMaxEnergy
        .byte VORAK_MAX_ENERGY,VORAK_MAX_ENERGY+1,VORAK_MAX_ENERGY+2,VORAK_MAX_ENERGY+3
ShotMask .byte $03,$0C
ShotKeepMask .byte $FC,$F3
ShotSpeed .byte 2,3
ShotInterval .byte 52,40
ShotGrace .byte 20,30
ShotCooldown .byte 20,30
ShotCooldownPhase .byte 0
ShotCooldownStep .byte 1
ShotActive .byte 0,0
ShotX .byte 0,0
ShotY .byte 0,0
ShotStepX .byte 0,0
ShotStepY .byte 0,0
ShotDeltaX .byte 0,0
ShotDeltaY .byte 0,0
ShotMajor .byte 0,0
ShotErrorX .byte 0,0
ShotErrorY .byte 0,0
ShotSteps .byte 0
ShotOwner .byte 0
ShotRoom .byte 0
ShotTargetX .byte 0
ShotTargetY .byte 0
PlayerEnergy .byte VORAK_MAX_ENERGY
PlayerHitGrace .byte 0
PlayerHitPending .byte 0
