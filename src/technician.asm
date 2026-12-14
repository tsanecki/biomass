CREW_AISLE_Y = 48
BRIDGE_MAP_CELL = 2
BRIDGE_PASSAGE_X = ENEMY_DOOR_X-12
TECHNICIAN_REPAIR_FRAMES = 300
CREW_KEEP_X = $FA
CREW_SERVICE_X = $FB
CREW_SERVICE_Y = $FC
CREW_PLAN = $FD
CREW_START_REPAIR = $FE
CREW_REPAIR = $FF

CancelTechnicianRepair
        lda #0
        sta TechnicianRepairing
        lda #$FF
        sta TechnicianTarget
        rts

; X is the scientist's or technician's crew index throughout the movement update.
UpdateCivilianCrew
        ldy CrewPath,x
        lda CrewPaths,y
        cmp #CREW_PLAN
        bne CheckCrewRouteAction
        jmp PlanCrewRoute
CheckCrewRouteAction
        cmp #CREW_START_REPAIR
        bne CheckCrewRouteRepair
        jmp StartTechnicianRepair
CheckCrewRouteRepair
        cmp #CREW_REPAIR
        bne CheckCrewWaypoint
        jmp UpdateTechnicianRepair
CheckCrewWaypoint
        cmp #CREW_KEEP_X
        beq CrewWaypointY
        cmp #CREW_SERVICE_X
        bne CompareCrewX
        lda TechnicianServiceX
CompareCrewX
        cmp EnemyX,x
        beq CrewWaypointY
        lda #0                    ; right
        bcs WalkCrew
        lda #1                    ; left
        bne WalkCrew
CrewWaypointY
        lda CrewPaths+1,y
        cmp #CREW_SERVICE_Y
        bne CompareCrewY
        lda TechnicianServiceY
CompareCrewY
        cmp EnemyY,x
        beq AdvanceCrewWaypoint
        lda #2                    ; down with carry set, up with carry clear
        bcs WalkCrew
        lda #3
WalkCrew
        sta EnemyDirection,x
        lda EnemyRoom,x
        sta CrewPreviousRoom
        jsr EnemyDirectionReady
        lda EnemyRoom,x
        cmp CrewPreviousRoom
        beq CrewMovementDone
        jsr CheckMedicalRoomCrossing
        lda EnemyRoom,x
        cmp #BRIDGE_MAP_CELL
        beq CrewArriveBridge
        lda #CrewEnterRoom-CrewPaths
        jmp StoreCrewPath
AdvanceCrewWaypoint
        inc CrewPath,x
        inc CrewPath,x
CrewMovementDone
        rts

CrewArriveBridge
        lda #CrewEnterBridge-CrewPaths
        jmp StoreCrewPath

PlanCrewRoute
        lda EnemyMedicalState,x
        beq CheckCrewRole
        jmp PlanMedicalRoute
CheckCrewRole
        cpx #TECHNICIAN_INDEX
        bne ChooseCrewPatrolRoom
        ldy EnemyRoom,x
        lda RoomMap,y
        sec
        sbc #1
        asl
        asl
        asl
        tay
FindDamageInTechnicianRoom
        lda EquipmentDamaged,y
        beq NextTechnicianRoomObject
        jmp ApproachRepairTarget
NextTechnicianRoomObject
        iny
        tya
        and #7
        bne FindDamageInTechnicianRoom

        ldy #ROOM_COUNT*8-1
FindDamageInOtherRooms
        lda EquipmentDamaged,y
        bne FindDamagedRoom
        dey
        bpl FindDamageInOtherRooms
ChooseCrewPatrolRoom
        lda RANDOM
        and #$1F
        cmp #20
        bcs ChooseCrewPatrolRoom
        cmp EnemyRoom,x
        beq ChooseCrewPatrolRoom
        tay
        lda RoomMap,y
        beq ChooseCrewPatrolRoom
        bne RouteToCrewDestination
FindDamagedRoom
        tya
        lsr
        lsr
        lsr
        clc
        adc #1
FindCrewDestination
        ldy #19
FindDamagedRoomCell
        cmp RoomMap,y
        beq RouteToCrewDestination
        dey
        bpl FindDamagedRoomCell
        rts

; All deck rows connect through the central column. Use the horizontal doors
; when both rooms are on the same row.
RouteToCrewDestination
        sty CrewDestination
        tya
        sec
        sbc EnemyMapColumns,y
        sta CrewDestinationRow
        ldy EnemyRoom,x
        tya
        sec
        sbc EnemyMapColumns,y
        cmp CrewDestinationRow
        bcc CrewRouteDown
        bne CrewRouteUp
        tya
        cmp CrewDestination
        bcc CrewRouteRight
CrewRouteLeft
        lda #CrewGoLeft-CrewPaths
        bne StoreCrewPath
CrewRouteRight
        lda #CrewGoRight-CrewPaths
        bne StoreCrewPath
CrewRouteDown
        cpy #BRIDGE_MAP_CELL
        bne CrewCheckDownColumn
        lda #CrewLeaveBridge-CrewPaths
        bne StoreCrewPath
CrewCheckDownColumn
        lda #CrewGoDown-CrewPaths
        bne CrewCheckColumn
CrewRouteUp
        lda #CrewGoUp-CrewPaths
CrewCheckColumn
        pha
        lda EnemyMapColumns,y
        cmp #2
        beq CrewVerticalPath
        pla
        bcc CrewRouteRight
        bcs CrewRouteLeft
CrewVerticalPath
        pla
StoreCrewPath
        sta CrewPath,x
        rts

ApproachRepairTarget
        sty TechnicianTarget
        lda RoomObjectLeft,y
        sec
        sbc #ROOM_LEFT_X-2        ; Centre the technician against the equipment.
        sta TechnicianServiceX
        lda RoomObjectTop,y
        sec
        sbc #ROOM_TOP_Y
        cmp #CREW_AISLE_Y
        bcc RepairFromBelow
        sbc #ENEMY_HEIGHT
        bcs StoreTechnicianServiceY
RepairFromBelow
        adc #24                   ; The comparison left carry clear.
StoreTechnicianServiceY
        sta TechnicianServiceY
        lda #TechnicianApproach-CrewPaths
        sta CrewPath,x
        rts

StartTechnicianRepair
        lda VentAnimTick
        sta TechnicianRepairStart
        lda #<TECHNICIAN_REPAIR_FRAMES
        sta TechnicianRepairFramesLeft
        lda #>TECHNICIAN_REPAIR_FRAMES
        sta TechnicianRepairFramesLeft+1
        lda #0
        sta TechnicianRepairPhase
        lda #1
        sta TechnicianRepairing
        inc CrewPath,x
        jmp RefreshTechnicianEquipment
UpdateTechnicianRepair
        ; Check the high byte first. Once it is zero, the low byte cannot wrap.
        lda TechnicianRepairFramesLeft+1
        bne TechnicianRepairDone
        lda TechnicianRepairFramesLeft
        bne TechnicianRepairDone
        ldy TechnicianTarget
        lda #0
        sta EquipmentDamaged,y
        jsr CancelTechnicianRepair
        jsr RefreshEquipmentSabotage
        lda #CrewReturnToAisle-CrewPaths
        sta CrewPath,x
RefreshTechnicianEquipment
        ldy EnemyRoom,x
        lda RoomMap,y
        sec
        sbc #1
        cmp CurrentSlot
        bne TechnicianRepairDone
        jsr SwitchEquipmentGlyphBankAndRedraw
        ldx #TECHNICIAN_INDEX
TechnicianRepairDone
        rts

TickTechnicianRepair
        lda TechnicianRepairing
        beq TechnicianRepairDone
        ldx EngineeringDamageCount
        lda TechnicianRepairPhase
        jsr AdvanceSabotageTimer
        sta TechnicianRepairPhase
        bcc TechnicianRepairDone
        lda TechnicianRepairFramesLeft
        bne DecrementTechnicianRepair
        lda TechnicianRepairFramesLeft+1
        beq TechnicianRepairDone
        dec TechnicianRepairFramesLeft+1
DecrementTechnicianRepair
        dec TechnicianRepairFramesLeft
        rts

; Each waypoint moves along X first, then Y. A waypoint just beyond a wall
; uses the normal door crossing and is replaced by the entry route.
CrewPaths
CrewAtJunction
        .byte CREW_PLAN
CrewEnterRoom
        .byte ENEMY_DOOR_X,CREW_AISLE_Y,CREW_PLAN
CrewGoLeft
        .byte ENEMY_DOOR_X,ENEMY_DOOR_Y,ENEMY_MIN_X-1,ENEMY_DOOR_Y
CrewGoRight
        .byte ENEMY_DOOR_X,ENEMY_DOOR_Y,ENEMY_MAX_X+1,ENEMY_DOOR_Y
CrewGoUp
        .byte ENEMY_DOOR_X,ENEMY_MIN_Y-1
CrewGoDown
        .byte ENEMY_DOOR_X,ENEMY_MAX_Y+1
; The bridge wheel blocks the central column between the aisle and lower door.
CrewLeaveBridge
        .byte BRIDGE_PASSAGE_X,CREW_AISLE_Y,BRIDGE_PASSAGE_X,ENEMY_MAX_Y
        .byte ENEMY_DOOR_X,ENEMY_MAX_Y+1
CrewEnterBridge
        .byte BRIDGE_PASSAGE_X,ENEMY_MAX_Y,BRIDGE_PASSAGE_X,CREW_AISLE_Y
        .byte ENEMY_DOOR_X,CREW_AISLE_Y,CREW_PLAN
TechnicianApproach
        .byte CREW_SERVICE_X,CREW_SERVICE_Y,CREW_START_REPAIR,CREW_REPAIR
CrewReturnToAisle
        .byte CREW_KEEP_X,CREW_AISLE_Y,ENEMY_DOOR_X,CREW_AISLE_Y,CREW_PLAN

CrewPath .ds ENEMY_COUNT
TechnicianTarget .byte $FF
TechnicianRepairing .byte 0
TechnicianRepairStart .byte 0
TechnicianRepairFramesLeft .word 0
TechnicianRepairPhase .byte 0
CrewPreviousRoom .byte 0
CrewDestination .byte 0
CrewDestinationRow .byte 0
TechnicianServiceX .byte 0
TechnicianServiceY .byte 0
