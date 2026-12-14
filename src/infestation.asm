InfestEquipment
        lda #1
        sta EquipmentInfested,x
        jmp SwitchEquipmentGlyphBankAndRedraw

DrawInfestationIcon
        lda ObjectRows
        cmp #2
        bne InfestationIconDone
        lda #0
        sta FlameColumn
        jsr PrepareEquipmentOverlay
        ldy #0
CopyInfestationIcon
        lda InfestationPixels,y
        sta FlameFirstFrame,x
        sta FlameSecondFrame,x
        inx
        iny
        cpy #FLAME_FRAME_BYTES
        bcc CopyInfestationIcon
        stx FlameDrawEnd
InfestationIconDone
        rts

; A spore with radiating tendrils, displayed over the middle of the equipment.
InfestationPixels
        .byte $04,$12,$4B,$2E,$2E,$4B,$12,$04
        .byte $10,$84,$E1,$B8,$B8,$E1,$84,$10
EquipmentInfested .ds ROOM_COUNT*8
