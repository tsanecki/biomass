CheckVictory
        lda EggCount
        cmp #MAX_EGGS
        bne VictoryNotReady
        lda CryoCapsulesUsed
        cmp #CRYO_CAPSULE_COUNT
        bne VictoryNotReady
        lda EnemyEnergy+CAPTAIN_INDEX
        ora EnemyDeathFrames+CAPTAIN_INDEX
        bne VictoryNotReady
        ; The bridge always occupies room slot zero.
        ldx #BRIDGE_OBJECT_COUNT-1
CheckBridgeInfestation
        lda EquipmentInfested,x
        beq VictoryNotReady
        dex
        bpl CheckBridgeInfestation
        sec
        rts
VictoryNotReady
        clc
        rts

ShowEpilogue
        sta EpilogueOutcome
        lda EpilogueOutcome
        beq SelectHumanLanding
        lda LandingAlienApplied
        bne AlienLandingReady
        jsr UnpackLandingHuman
        jsr ApplyLandingDelta
        lda #1
        sta LandingAlienApplied
AlienLandingReady
        bne BuildAlienLandingDisplay
BuildAlienLandingDisplay
        jsr PrepareEpilogueDisplay
        lda #<LandingHumanImage
        sta EpilogueImageAddress
        lda #>LandingHumanImage
        sta EpilogueImageAddress+1
        lda #1
        sta StoryImageEnabled
        lda #<EpilogueText
        ldx #>EpilogueText
        jmp ShowStoryFrom
SelectHumanLanding
        jsr UnpackLandingHuman
        lda #0
        sta LandingAlienApplied
HumanLandingDisplay
        jsr PrepareEpilogueDisplay
HumanLandingReady
        lda #<LandingHumanImage
        sta EpilogueImageAddress
        lda #>LandingHumanImage
        sta EpilogueImageAddress+1
        lda #1
        sta StoryImageEnabled
        lda #<EpilogueText
        ldx #>EpilogueText
        jmp ShowStoryFrom

SetCivilizationText
        lda EpilogueOutcome
        and #1
        asl
        tax
        lda CivilizationTextPointers,x
        sta SrcPtr
        lda CivilizationTextPointers+1,x
        sta SrcPtr+1
        rts

EpilogueOutcome .byte 0
CivilizationTextPointers
        .word HumanCivilizationText,ThalvyrCivilizationText
EpilogueText
        dta c'The Meridian Ark drifted through',STORY_NEXT_LINE
        dta c'space for forty years.',STORY_NEXT_LINE
        .byte STORY_NEXT_LINE
        dta c'At last it reached a planet',STORY_NEXT_LINE
        dta c'teeming with forests and wild',STORY_NEXT_LINE
        dta c'greenery.',STORY_NEXT_LINE
        .byte STORY_NEXT_LINE
        dta c'The autopilot began the landing',STORY_NEXT_LINE
        dta c'sequence.',STORY_NEXT_LINE
        .byte STORY_NEXT_LINE
        dta c'On that world, the civilization',STORY_NEXT_LINE
        dta c'of ',STORY_CIVILIZATION
HumanCivilizationText
        dta c'humankind was born anew.',STORY_NEXT_LINE,STORY_TEXT_END
ThalvyrCivilizationText
        dta c'the Thalvyr was born anew.',STORY_NEXT_LINE,STORY_TEXT_END

        .if 0
; The alien ending is the base image XORed with the compact delta.
ApplyLandingDelta
        lda PORTB
        sta LandingSavedPortB
        ora #1
        sta PORTB
        lda #<LandingDelta
        sta SrcPtr
        lda #>LandingDelta
        sta SrcPtr+1
        lda #<LandingHumanImage
        sta Ptr
        lda #>LandingHumanImage
        sta Ptr+1
LandingDeltaRecord
        ldy #0
        lda (SrcPtr),y
        sta LandingDeltaSkip
        jsr AdvanceLandingSource
        lda (SrcPtr),y
        sta LandingDeltaCount
        jsr AdvanceLandingSource
        lda LandingDeltaSkip
        beq LandingDeltaRun
        clc
        adc Ptr
        sta Ptr
        bcc LandingDeltaRun
        inc Ptr+1
LandingDeltaRun
        lda LandingDeltaCount
        beq LandingDeltaDone
        ldy #0
LandingDeltaByte
        lda (SrcPtr),y
        eor (Ptr),y
        sta (Ptr),y
        jsr AdvanceLandingSource
        inc Ptr
        bne LandingDestinationReady
        inc Ptr+1
LandingDestinationReady
        dec LandingDeltaCount
        bne LandingDeltaByte
        jmp LandingDeltaRecord
LandingDeltaDone
        lda LandingSavedPortB
        sta PORTB
        rts

AdvanceLandingSource
        inc SrcPtr
        bne LandingSourceReady
        inc SrcPtr+1
LandingSourceReady
        rts

LandingSavedPortB .byte 0
LandingDeltaSkip .byte 0
LandingDeltaCount .byte 0
LandingAlienApplied .byte 0
        .endif
