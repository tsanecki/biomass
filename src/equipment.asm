; The collision-cache index also identifies damage: 0 is intact, 1–6 locate the flame.
GORATH_FORM = 3
BITE_SIDE_REACH = 4
BITE_VERTICAL_REACH = 8
FLAME_FIRST_GLYPH = ENEMY_FIRST_GLYPH+2*ENEMY_GLYPHS_PER_BUFFER
FLAME_FRAME_BYTES = 16
FLAME_BANK_BYTES = ROOM_OBJECT_COUNT*FLAME_FRAME_BYTES
FLAME_SCREEN_TILE = $80+FLAME_FIRST_GLYPH
FLAME_POSITION_COUNT = 6
FLAME_MOVE_INTERVAL = 128

        .if FLAME_FIRST_GLYPH+2*FLAME_BANK_BYTES/8 > 128
        .error 'Equipment flame banks exceed the ANTIC charset'
        .endif

; A is the form selected when FIRE was pressed.
TryDamageEquipment
        cmp #TEKTON_FORM
        bcc EquipmentFireDone
        cmp #GORATH_FORM+1
        bcs EquipmentFireDone
        lda RoomId
        cmp #ENGINE_ROOM_ID
        beq EquipmentFireDone
        cmp #CRYO_ROOM_ID
        beq EquipmentFireDone
        jsr PrepareBiteBounds
        lda CurrentSlot
        jsr CheckRoomObjectCollision
        bcc EquipmentFireDone
        ldy CurrentForm
        cpy #TEKTON_FORM
        beq CheckInfestationTarget
        lda EquipmentDamaged,x
        bne EquipmentFireDone
        beq RollEquipmentDamage
CheckInfestationTarget
        lda RoomId
        cmp #BRIDGE_ROOM_ID
        bne EquipmentFireDone
        lda EquipmentInfested,x
        bne EquipmentFireDone

        ; Keep 250 values for Ravager and 255 for Tekton and Gorath for exact odds.
RollEquipmentDamage
        lda RANDOM
        cmp BiteRollLimit,y
        bcs RollEquipmentDamage
        cmp BiteSuccessLimit,y
        bcs EquipmentFireDone
        cpy #TEKTON_FORM
        bne DamageEquipment
        jmp InfestEquipment
DamageEquipment
        lda RoomFlameActive
        bne SetInitialFlamePosition
        lda VentAnimTick
        sta FlameMoveTick
SetInitialFlamePosition
        txa
        and #7
        clc
        adc #1
        sta EquipmentDamaged,x
        txa
        tay
        jsr RefreshEquipmentSabotage
        jmp RedrawEquipmentFlames
EquipmentFireDone
        rts

BiteRollLimit .byte 0,255
        .byte 250,255
BiteSuccessLimit .byte 0,85
        .byte 25,85

ResetEquipmentDamage
        lda #0
        sta ArmoryDamageCount
        sta EngineeringDamageCount
        sta ShotCooldownPhase
        ldx #ROOM_COUNT*8-1
ClearEquipmentDamage
        sta EquipmentDamaged,x
        sta EquipmentInfested,x
        dex
        bpl ClearEquipmentDamage
        jmp ResetCivilianRoutes

; Y is the changed equipment index. Only the six occupied entries count.
RefreshEquipmentSabotage
        txa
        pha
        tya
        lsr
        lsr
        lsr
        tay
        lda Layout,y
        cmp #ARMORY_ROOM_ID
        beq CheckModuleEquipment
        cmp #ENGINEERING_ROOM_ID
        bne EquipmentSabotageDone
CheckModuleEquipment
        pha
        tya
        asl
        asl
        asl
        tay
        ldx #0
CountModuleDamage
        lda EquipmentDamaged,y
        beq NextModuleEquipment
        inx
NextModuleEquipment
        iny
        tya
        and #7
        cmp #ROOM_OBJECT_COUNT
        bcc CountModuleDamage
        pla
        cmp #ARMORY_ROOM_ID
        bne StoreEngineeringSabotage
        stx ArmoryDamageCount
        jmp EquipmentSabotageDone
StoreEngineeringSabotage
        stx EngineeringDamageCount
EquipmentSabotageDone
        pla
        tax
        rts

; A is the accumulated fraction of a timer tick, X is the damaged item count.
; Each frame adds six units. A timer tick costs six units plus three per damaged item.
; Return the remaining fraction in A and carry set when a tick is due.
AdvanceSabotageTimer
        cmp SabotageTimerCost,x
        bcc AddSabotageProgress
        lda #0                     ; The cost dropped below the old fraction.
AddSabotageProgress
        clc
        adc #ROOM_OBJECT_COUNT
        cmp SabotageTimerCost,x
        bcc SabotageTimerDone
        sbc SabotageTimerCost,x
SabotageTimerDone
        rts

SabotageTimerCost
        .rept ROOM_OBJECT_COUNT+1
        .byte ROOM_OBJECT_COUNT+3*#
        .endr

UpdateEquipmentFlames
        lda RoomFlameActive
        beq EquipmentFlameDone
        lda VentAnimTick
        sec
        sbc FlameMoveTick
        cmp #FLAME_MOVE_INTERVAL
        bcc EquipmentFlameDone
        lda VentAnimTick
        sta FlameMoveTick
        lda CurrentSlot
        asl
        asl
        asl
        tax
        ldy #8
MoveEquipmentFlame
        lda EquipmentDamaged,x
        beq NextEquipmentFlame
        clc
        adc #1
        cmp #FLAME_POSITION_COUNT+1
        bcc StoreFlamePosition
        lda #1
StoreFlamePosition
        sta EquipmentDamaged,x
NextEquipmentFlame
        inx
        dey
        bne MoveEquipmentFlame
SwitchEquipmentGlyphBankAndRedraw
        ; Keep the old glyphs intact until the new background is displayed.
        lda #0
        sta RoomFlameActive
        lda FlameDrawBank
        eor #FLAME_BANK_BYTES
        sta FlameDrawBank
RedrawEquipmentFlames
        jsr DrawRoomObjects
        jmp InvalidateEnemyBackground
EquipmentFlameDone
        rts

; Ptr points to the equipment row that was just drawn.
DrawEquipmentEffects
        ldx ObjectInstance
        ldy EquipmentDamaged,x
        beq CheckInfestedEquipment
        cpx TechnicianTarget
        bne CheckInfestedEquipment
        lda TechnicianRepairing
        bne DrawRepairWrench
CheckInfestedEquipment
        lda EquipmentInfested,x
        beq CheckEquipmentFlame
        jmp DrawInfestationIcon
CheckEquipmentFlame
        cpy #0
        beq EquipmentFlameDone
        lda FlameRows-1,y
        cmp ObjectRows
        bne EquipmentFlameDone
        lda FlameColumns-1,y
        sta FlameColumn
        jsr PrepareEquipmentOverlay
        ldy #0
PrepareFlameBytes
        ; Color 3 in these tiles is orange. Restore underlying metal as color 2.
        lda (SrcPtr),y
        sta FlameBaseRow
        lsr
        and FlameBaseRow
        and #$55
        eor #$FF
        and FlameBaseRow
        sta FlameBaseRow
        and FlameMask,y
        ora FlamePixels,y
        sta FlameFirstFrame,x
        lda FlameBaseRow
        and FlameMask+FLAME_FRAME_BYTES,y
        ora FlamePixels+FLAME_FRAME_BYTES,y
        sta FlameSecondFrame,x
        inx
        iny
        cpy #FLAME_FRAME_BYTES
        bcc PrepareFlameBytes
        stx FlameDrawEnd
        rts

DrawRepairWrench
        lda ObjectRows
        cmp #2
        bne EquipmentFlameDone
        lda #0
        sta FlameColumn
        jsr PrepareEquipmentOverlay
        stx RepairGlyphOffset
        ldy #0
CopyRepairBackground
        lda (SrcPtr),y
        sta FlameFirstFrame,x
        sta FlameSecondFrame,x
        inx
        iny
        cpy #FLAME_FRAME_BYTES
        bcc CopyRepairBackground
        stx FlameDrawEnd
        rts

PrepareEquipmentOverlay
        lda FlameColumn
        clc
        adc Tile
        sec
        sbc #3
        tax
        lda EnemyGlyphLow,x
        sta SrcPtr
        lda EnemyGlyphHigh,x
        sta SrcPtr+1

        lda ObjectInstance
        and #7
        asl
        asl
        asl
        asl
        clc
        adc FlameDrawBank
        tax
        lsr
        lsr
        lsr
        clc
        adc #FLAME_SCREEN_TILE
        ldy FlameColumn
        sta (Ptr),y
        iny
        clc
        adc #1
        sta (Ptr),y
        rts

FinishEquipmentFlames
        lda FlameDrawBank
        cmp FlameDrawEnd
        beq EquipmentFlamesReady
        jsr AnimateEquipmentFlames
        inc RoomFlameActive
EquipmentFlamesReady
        rts

AnimateEquipmentFlames
        ldx FlameDrawBank
        lda VentAnimTick
        and #8
        bne CopySecondFlameFrame
CopyFirstFlameFrame
        lda FlameFirstFrame,x
        sta CHARSET+FLAME_FIRST_GLYPH*8,x
        inx
        cpx FlameDrawEnd
        bcc CopyFirstFlameFrame
        bcs AnimateRepairWrench
CopySecondFlameFrame
        lda FlameSecondFrame,x
        sta CHARSET+FLAME_FIRST_GLYPH*8,x
        inx
        cpx FlameDrawEnd
        bcc CopySecondFlameFrame
AnimateRepairWrench
        ldx RepairGlyphOffset
        cpx #$FF
        beq RepairWrenchDone
        lda VentAnimTick
        sec
        sbc TechnicianRepairStart
        and #16
        bne RepairWrenchDone
        ldy #0
CopyVisibleWrench
        lda RepairWrenchPixels,y
        sta CHARSET+FLAME_FIRST_GLYPH*8,x
        inx
        iny
        cpy #FLAME_FRAME_BYTES
        bcc CopyVisibleWrench
RepairWrenchDone
        rts

; Cycle through both sides of each row. DrawObjectAt counts rows from 3 to 1.
FlameRows .byte 3,2,1,3,2,1
FlameColumns .byte 0,1,0,1,0,1

; A stationary, open-ended wrench spanning two ANTIC mode 4 tiles.
RepairWrenchPixels
        .byte $00,$03,$03,$03,$0F,$3F,$FC,$F0
        .byte $C3,$CF,$CF,$FC,$C0,$00,$00,$00

; Two 8x8 frames in ANTIC mode 4, stored one glyph at a time.
FlamePixels
        .byte $03,$03,$0F,$0F,$3F,$3E,$0E,$03,$00,$30,$30,$F0,$FC,$FC,$B0,$C0
        .byte $00,$0C,$0C,$0F,$3F,$3F,$0E,$03,$C0,$C0,$F0,$F0,$FC,$BC,$B0,$C0
FlameMask
        .byte $FC,$FC,$F0,$F0,$C0,$C0,$F0,$FC,$FF,$CF,$CF,$0F,$03,$03,$0F,$3F
        .byte $FF,$F3,$F3,$F0,$C0,$C0,$F0,$FC,$3F,$3F,$0F,$0F,$03,$03,$0F,$3F
RoomFlameActive .byte 0
FlameMoveTick .byte 0
FlameDrawBank .byte 0
FlameDrawEnd .byte 0
FlameColumn .byte 0
FlameBaseRow .byte 0
RepairGlyphOffset .byte $FF
FlameFirstFrame .ds 2*FLAME_BANK_BYTES
FlameSecondFrame .ds 2*FLAME_BANK_BYTES
EquipmentDamaged .ds ROOM_COUNT*8
ArmoryDamageCount .byte 0
EngineeringDamageCount .byte 0
