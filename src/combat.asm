MAX_BIOMASS = 10
EVOLUTION_BIOMASS_COST = 3
EGG_HOLD_TIMING = 1
EGG_HOLD_READY = 2
CREW_HIT_FLASH_TICKS = 7

ReadPlayerFire
        lda TRIG0
        and #1
        bne PlayerFireReleased
        lda PlayerFireHeld
        bne CheckEggHold
        inc PlayerFireHeld
        lda CurrentForm
        cmp #TEKTON_FORM
        beq BeginEggHold
        lda RoomChanged
        beq TryPlayerAttack
        rts
BeginEggHold
        lda VentAnimTick
        sta EggHoldStart
        lda #EGG_HOLD_TIMING
        sta EggHoldPending
        rts
CheckEggHold
        lda EggHoldPending
        beq PlayerFireDone
        cmp #EGG_HOLD_READY
        beq LayHeldEgg
        jsr CheckEggHoldTime
        bcc PlayerFireDone
        lda #EGG_HOLD_READY
        sta EggHoldPending
LayHeldEgg
        jsr TryLayEgg
        bcc PlayerFireDone
        lda #0
        sta EggHoldPending
        rts
PlayerFireReleased
        lda #0
        sta PlayerFireHeld
        lda EggHoldPending
        beq PlayerFireDone
        cmp #EGG_HOLD_READY
        beq CancelEggHold
        jsr CheckEggHoldTime
        bcc ShortTektonPress
        jsr TryLayEgg
CancelEggHold
        lda #0
        sta EggHoldPending
        rts
ShortTektonPress
        lda #0
        sta EggHoldPending
        lda RoomChanged
        bne PlayerFireDone
        jmp TryPlayerAttack
PlayerFireDone
        rts

CheckEggHoldTime
        lda VentAnimTick
        sec
        sbc EggHoldStart
        cmp TektonEggHoldFrames
        rts

TryPlayerAttack
        jsr TryAttackCrew
        bcs PlayerFireDone
        lda CurrentForm
        jmp TryDamageEquipment

; Probe the area directly in front of the current form.
PrepareBiteBounds
        ldy Facing
        lda PlayerX
        clc
        adc BiteOffsetX,y
        sta ObjectActorLeft
        lda BiteWidth,y
        sta ObjectActorWidth
        clc
        adc ObjectActorLeft
        sta ObjectActorRight
        lda #BITE_VERTICAL_REACH
        sta ObjectActorHeight
        lda PlayerHeight
        cpy #2
        bcc CenterSideBite
        bne SetBiteTop
        lda #0
        beq SetBiteTop
CenterSideBite
        lsr
SetBiteTop
        clc
        adc PlayerY
        clc
        adc BiteOffsetY,y
        sta ObjectActorTop
        clc
        adc #BITE_VERTICAL_REACH
        sta ObjectActorBottom
        rts

TryAttackCrew
        jsr PrepareBiteBounds
        jsr GetRoomMapCell
        sta BiteRoom
        ldx #0
CheckCrewBite
        lda EnemyEnergy,x
        beq NextCrewBite
        lda EnemyRoom,x
        cmp BiteRoom
        bne NextCrewBite
        lda EnemyX,x
        clc
        adc #ROOM_LEFT_X
        cmp ObjectActorRight
        bcs NextCrewBite
        adc #8
        cmp ObjectActorLeft
        bcc NextCrewBite
        beq NextCrewBite
        lda EnemyY,x
        clc
        adc #ROOM_TOP_Y
        cmp ObjectActorBottom
        bcs NextCrewBite
        adc #ENEMY_HEIGHT
        cmp ObjectActorTop
        bcc NextCrewBite
        beq NextCrewBite
        ldy CurrentForm
        lda EnemyEnergy,x
        sec
        sbc FormBiteDamage,y
        bcc KillCrewMember
        beq KillCrewMember
        sta EnemyEnergy,x
        lda #CREW_HIT_FLASH_TICKS
        sta EnemyHitFlash,x
        jsr OnCrewWounded
        sec
        rts
NextCrewBite
        inx
        cpx #ENEMY_COUNT
        bcc CheckCrewBite
        clc
        rts

KillCrewMember
        lda #0
        sta EnemyEnergy,x
        jsr StartEnemyDeath
        cpx #TECHNICIAN_INDEX
        bne AwardCrewBiomass
        lda TechnicianRepairing
        pha
        jsr CancelTechnicianRepair
        pla
        beq AwardCrewBiomass
        jsr SwitchEquipmentGlyphBankAndRedraw
AwardCrewBiomass
        lda PlayerBiomass
        cmp #MAX_BIOMASS
        bcs CrewBiteDone
        inc PlayerBiomass
        jsr DrawBiomassBar
CrewBiteDone
        sec
        rts

DrawBiomassBar
        jsr DrawBiomassTint
        ldx #0
FillBiomassBar
        cpx PlayerBiomass
        lda #FONT_BIOMASS_TICK
        bcs StoreBiomassSegment
        lda #FONT_BIOMASS_FULL
StoreBiomassSegment
        sta StatusBiomassBar,x
        inx
        cpx #MAX_BIOMASS
        bcc FillBiomassBar
        lda #<StatusBiomassBar
        sta TextPtr
        lda #>StatusBiomassBar
        sta TextPtr+1
        lda #STATUS_VALUE_X
        sta TextX
        lda #STATUS_BIOMASS_Y
        sta TextY
        jmp DrawMonoString

BiteOffsetX .byte 8,-BITE_SIDE_REACH,0,0
BiteOffsetY .byte -BITE_VERTICAL_REACH/2,-BITE_VERTICAL_REACH/2,-BITE_VERTICAL_REACH,0
BiteWidth .byte BITE_SIDE_REACH,BITE_SIDE_REACH,8,8
FormBiteDamage .byte 2,1,3,4
StatusBiomassBar .ds MAX_BIOMASS
        .byte 0
PlayerBiomass .byte 0
BiteRoom .byte 0
EggHoldStart .byte 0
EggHoldPending .byte 0
TektonEggHoldFrames .byte 3*PAL_FRAMES_PER_SECOND
