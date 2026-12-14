SEEKING_INFIRMARY = 1
VISITED_INFIRMARY = 2

; A new layout invalidates both routes and any visit already in progress.
ResetCivilianRoutes
        ldx #TECHNICIAN_INDEX
ResetCivilianRoute
        lda EnemyEnergy,x
        beq ResetCivilianState
        lda #ENEMY_DOOR_X
        sta EnemyX,x
        lda #CREW_AISLE_Y
        sta EnemyY,x
ResetCivilianState
        lda #CrewAtJunction-CrewPaths
        sta CrewPath,x
        ldy #0
        lda EnemyEnergy,x
        beq StoreResetMedicalState
        cmp EnemyMaxEnergy,x
        beq StoreResetMedicalState
        ldy #SEEKING_INFIRMARY
StoreResetMedicalState
        tya
        sta EnemyMedicalState,x
        dex
        cpx #SCIENTIST_INDEX
        bcs ResetCivilianRoute
        jmp CancelTechnicianRepair

OnCrewWounded
        cpx #SCIENTIST_INDEX
        bcc MedicalUpdateDone
        lda EnemyMedicalState,x
        bne MedicalUpdateDone
        lda #SEEKING_INFIRMARY
        sta EnemyMedicalState,x
        lda CrewPath,x
        cmp #CrewGoLeft-CrewPaths
        bcc MedicalUpdateDone
        cmp #CrewLeaveBridge-CrewPaths
        bcs CheckWoundedAtEquipment
        ; The standard door routes can turn back along the clear central aisle.
        lda #CrewEnterRoom-CrewPaths
        sta CrewPath,x
        rts
CheckWoundedAtEquipment
        cmp #TechnicianApproach-CrewPaths
        bcc MedicalUpdateDone
        cmp #CrewReturnToAisle-CrewPaths
        bcs MedicalUpdateDone
        lda #CrewReturnToAisle-CrewPaths
        sta CrewPath,x
        lda TechnicianRepairing
        beq CancelWoundedRepair
        jsr CancelTechnicianRepair
        jmp RefreshTechnicianEquipment
CancelWoundedRepair
        jmp CancelTechnicianRepair

PlanMedicalRoute
        ldy EnemyRoom,x
        lda InfirmaryRoomNumber
        cmp RoomMap,y
        beq LeaveInfirmary
        jmp FindCrewDestination
LeaveInfirmary
        jmp ChooseCrewPatrolRoom

; Only a wounded crew member who crossed into the infirmary can heal on exit.
CheckMedicalRoomCrossing
        lda EnemyMedicalState,x
        beq MedicalUpdateDone
        ldy EnemyRoom,x
        lda RoomMap,y
        cmp InfirmaryRoomNumber
        bne CheckInfirmaryExit
        lda #VISITED_INFIRMARY
        sta EnemyMedicalState,x
        rts
CheckInfirmaryExit
        lda EnemyMedicalState,x
        cmp #VISITED_INFIRMARY
        bne MedicalUpdateDone
        lda EnemyMaxEnergy,x
        sta EnemyEnergy,x
        lda #0
        sta EnemyMedicalState,x
MedicalUpdateDone
        rts

InfirmaryRoomNumber .byte 0
EnemyMedicalState .ds ENEMY_COUNT
