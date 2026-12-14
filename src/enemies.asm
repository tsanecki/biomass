; Four persistent crew members. Coordinates are relative to the ANTIC field.
ENEMY_COUNT = 4
CAPTAIN_INDEX = 0
SCIENTIST_INDEX = 2
TECHNICIAN_INDEX = 3
ENEMY_FIRST_GLYPH = EGG_BOTTOM_RIGHT_GLYPH+1
ENEMY_GLYPHS_PER_BUFFER = ENEMY_COUNT*9
; The title and landing image use $3000 as a shared decompression buffer.
; Enemy background buffers therefore move into that area while the game runs.
ENEMY_SCREEN0 = $3000
ENEMY_SCREEN1 = $3300
ENEMY_MIN_X = 4
ENEMY_MAX_X = 39*4-8
ENEMY_MIN_Y = 8
ENEMY_HEIGHT = 12
ENEMY_MAX_Y = 17*8-ENEMY_HEIGHT
ENEMY_ENGINE_MAX_Y = ENGINE_TOP_ROW*8-ENEMY_HEIGHT
ENEMY_DOOR_X = 19*4
ENEMY_DOOR_Y = 8*8+2
BRIDGE_OBJECT_COUNT = 3

EnemyBackRow = $90
EnemyBaseRow = $92
EnemyPixels = $94
EnemyMask = $96
EnemyBackground = $98
EnemyGlyph = $9A
EnemyRowPixels = $9C
EnemyRowMask = $9E

ResetCrew
        ldx #EnemySpawnStateEnd-EnemySpawnState-1
CopyCrewSpawnState
        lda EnemySpawnState,x
        sta EnemyRoom,x
        dex
        bpl CopyCrewSpawnState
        ldx #ENEMY_COUNT-1
ResetCrewEnergy
        lda EnemyMaxEnergy,x
        sta EnemyEnergy,x
        lda #0
        sta EnemyHitFlash,x
        sta EnemyMedicalState,x
        sta EnemyDeathFrames,x
        sta EnemyCryoWaitLo,x
        sta EnemyCryoWaitHi,x
        dex
        bpl ResetCrewEnergy
        jsr SetVideoFrameRate
        lda #0
        sta EnemyTick
        sta EnemyRenderPhase
        lda #1
        sta EnemyFrontBuffer
        lda #$FF
        sta EnemyPendingBuffer
        rts

UpdateEnemies
        lda EnemyPendingBuffer
        bpl EnemyUpdateDone
        lda EnemyRoomRedrawn
        bne UpdateCrewPositions
        lda EnemyRenderPhase
        beq UpdateCrewPositions
        jmp FinishEnemyView
EnemyUpdateDone
        rts
UpdateCrewPositions
        inc EnemyTick
        ldx #ENEMY_COUNT-1
UpdateCrewLoop
        lda EnemyEnergy,x
        beq NextCrewPosition
        lda EnemyHitFlash,x
        beq MoveLiveCrew
        dec EnemyHitFlash,x
MoveLiveCrew
        jsr MoveEnemy
NextCrewPosition
        dex
        bpl UpdateCrewLoop
        jmp RenderEnemies

MoveEnemy
        cpx #SCIENTIST_INDEX
        bcc PatrolEnemy
        jmp UpdateCivilianCrew
; The other crew members keep a direction until their step count or a wall.
PatrolEnemy
        dec EnemySteps,x
        bne EnemyDirectionReady
        lda RANDOM
        and #$3F
        clc
        adc #24
        sta EnemySteps,x
        lda RANDOM
        and #3
        sta EnemyDirection,x
EnemyDirectionReady
        lda EnemyDirection,x
        beq MoveEnemyRight
        cmp #1
        beq MoveEnemyLeft
        cmp #2
        bne MoveEnemyUp
        jmp MoveEnemyDown
MoveEnemyRight
        lda EnemyX,x
        cmp #ENEMY_MAX_X
        bcs EnemyRightDoor
        inc EnemyX,x
        jmp CheckEnemyStep
EnemyRightDoor
        ldy EnemyRoom,x
        lda EnemyMapColumns,y
        cmp #4
        beq BounceEnemy
        iny
        lda #ENEMY_MIN_X
        bne EnemyHorizontalDoor
MoveEnemyLeft
        lda EnemyX,x
        cmp #ENEMY_MIN_X
        beq EnemyLeftDoor
        dec EnemyX,x
        jmp CheckEnemyStep
EnemyLeftDoor
        ldy EnemyRoom,x
        lda EnemyMapColumns,y
        beq BounceEnemy
        dey
        lda #ENEMY_MAX_X
EnemyHorizontalDoor
        sta EnemyArrival
        lda RoomMap,y
        beq BounceEnemy
        lda EnemyY,x
        cmp #ENEMY_DOOR_Y-4
        bcc BounceEnemy
        cmp #ENEMY_DOOR_Y+5
        bcs BounceEnemy
        tya
        sta EnemyRoom,x
        lda EnemyArrival
        sta EnemyX,x
        lda #ENEMY_DOOR_Y
        sta EnemyY,x
        rts
BounceEnemy
        lda EnemyDirection,x
        eor #1
        sta EnemyDirection,x
        rts
MoveEnemyUp
        lda EnemyY,x
        cmp #ENEMY_MIN_Y
        beq EnemyTopDoor
        dec EnemyY,x
        jmp CheckEnemyStep
EnemyTopDoor
        lda EnemyRoom,x
        sec
        sbc #5
        bcc BounceEnemy
        tay
        lda #ENEMY_MAX_Y
        bne EnemyVerticalDoor
MoveEnemyDown
        ldy EnemyRoom,x
        lda EnemyY,x
        cmp #ENEMY_ENGINE_MAX_Y
        bcc EnemyStepDown
        lda RoomMap,y
        cmp #ENGINE_LAYOUT_SLOT+1
        beq BounceEnemy
        lda EnemyY,x
        cmp #ENEMY_MAX_Y
        bcs EnemyBottomDoor
EnemyStepDown
        inc EnemyY,x
        jmp CheckEnemyStep
EnemyBottomDoor
        tya
        clc
        adc #5
        cmp #20
        bcs BounceEnemy
        tay
        lda #ENEMY_MIN_Y
EnemyVerticalDoor
        sta EnemyArrival
        lda RoomMap,y
        beq BounceEnemy
        lda EnemyX,x
        cmp #ENEMY_DOOR_X-3
        bcc BounceEnemy
        cmp #ENEMY_DOOR_X+4
        bcs BounceEnemy
        tya
        sta EnemyRoom,x
        lda EnemyArrival
        sta EnemyY,x
        lda #ENEMY_DOOR_X
        sta EnemyX,x
        rts

CheckEnemyStep
        jsr CheckEnemyObjectCollision
        bcc EnemyStepDone
        ldy EnemyDirection,x
        lda EnemyX,x
        clc
        adc EnemyUndoX,y
        sta EnemyX,x
        lda EnemyY,x
        clc
        adc EnemyUndoY,y
        sta EnemyY,x
        jmp BounceEnemy
EnemyStepDone
        rts

CheckEnemyObjectCollision
        stx EnemyMovingIndex
        lda EnemyX,x
        clc
        adc #ROOM_LEFT_X
        sta ObjectActorLeft
        lda EnemyY,x
        clc
        adc #ROOM_TOP_Y
        sta ObjectActorTop
        lda #ENEMY_HEIGHT
        sta ObjectActorHeight
        lda #8
        sta ObjectActorWidth
        ldy EnemyRoom,x
        lda RoomMap,y
        sec
        sbc #1
        jsr CheckRoomObjectCollision
        ldx EnemyMovingIndex
        rts

; START can place new equipment under actors in any room.
ResolveEnemyLayoutCollisions
        ldx #ENEMY_COUNT-1
ResolveNextEnemy
        lda EnemyEnergy,x
        beq EnemyLayoutPositionReady
        jsr CheckEnemyObjectCollision
        bcc EnemyLayoutPositionReady
        lda #ENEMY_DOOR_X
        sta EnemyX,x
        lda #48                   ; Clear of both rows of equipment, including on BRIDGE.
        sta EnemyY,x
EnemyLayoutPositionReady
        dex
        bpl ResolveNextEnemy
        rts

; Cache each room's furniture in PMG coordinates for drawing and both actors' collisions.
BuildRoomObjectPositions
        ldx #0
        stx ObjectCacheRoom
BuildNextObjectRoom
        ldy ObjectCacheRoom
        lda Layout,y
        sta ObjectCacheRoomId
        ldy #0
        cmp #ENGINE_ROOM_ID
        beq FinishObjectRoom
        cmp #CRYO_ROOM_ID
        beq FinishObjectRoom
        cmp #BRIDGE_ROOM_ID
        beq CacheBridgeObject
CacheGenericObject
        sty ObjectInstance
        lda ObjectCacheRoomId
        cmp #VENTILATION_ROOM_ID
        beq CacheVentHubColumn
        lda RoomObjectColumns,y
        bne CacheObjectColumn
CacheVentHubColumn
        lda VentHubObjectColumns,y
CacheObjectColumn
        sta ObjectX
        lda RANDOM
        pha
        and #1
        clc
        adc ObjectX
        jsr CacheObjectLeft
        pla
        lsr
        and #7
        tay
        lda RoomObjectRows,y
        jsr CacheObjectTop
        inx
        ldy ObjectInstance
        iny
        cpy #ROOM_OBJECT_COUNT
        bcc CacheGenericObject
        bcs FinishObjectRoom
CacheBridgeObject
        lda BridgeObjectColumns,y
        jsr CacheObjectLeft
        lda #BRIDGE_OBJECT_ROW
        jsr CacheObjectTop
        inx
        iny
        cpy #BRIDGE_OBJECT_COUNT
        bcc CacheBridgeObject
FinishObjectRoom
        txa
        ora #7
        tax
        inx
        inc ObjectCacheRoom
        lda ObjectCacheRoom
        cmp #ROOM_COUNT
        bcc BuildNextObjectRoom
        rts
CacheObjectLeft
        asl
        asl
        clc
        adc #ROOM_LEFT_X
        sta RoomObjectLeft,x
        rts
CacheObjectTop
        asl
        asl
        asl
        clc
        adc #ROOM_TOP_Y
        sta RoomObjectTop,x
        rts

; A is the room slot. Return carry set if the actor intersects an item of furniture.
CheckRoomObjectCollision
        tax
        lda Layout,x
        cmp #CRYO_ROOM_ID
        bne CheckStandardRoomObjects
        jmp CheckCryoCapsuleCollision
CheckStandardRoomObjects
        cmp #ENGINE_ROOM_ID
        beq RoomObjectClear
        ldy #ROOM_OBJECT_COUNT
        cmp #BRIDGE_ROOM_ID
        bne RoomObjectCountReady
        ldy #BRIDGE_OBJECT_COUNT
RoomObjectCountReady
        txa
        asl
        asl
        asl
        tax
        sty ObjectCollisionEnd
        clc
        adc ObjectCollisionEnd
        sta ObjectCollisionEnd
        lda ObjectActorLeft
        clc
        adc ObjectActorWidth
        sta ObjectActorRight
        lda ObjectActorTop
        clc
        adc ObjectActorHeight
        sta ObjectActorBottom
CheckNextRoomObject
        lda RoomObjectLeft,x
        cmp ObjectActorRight
        bcs SkipRoomObject
        clc
        adc #12
        cmp ObjectActorLeft
        bcc SkipRoomObject
        beq SkipRoomObject
        lda RoomObjectTop,x
        cmp ObjectActorBottom
        bcs SkipRoomObject
        clc
        adc #24
        cmp ObjectActorTop
        bcc SkipRoomObject
        beq SkipRoomObject
        sec
        rts
SkipRoomObject
        inx
        cpx ObjectCollisionEnd
        bcc CheckNextRoomObject
RoomObjectClear
        clc
        rts

; The visible screen and its dynamic glyphs stay intact while the next view is built.
; SCREEN holds the room background. Restore only cells touched last time in this buffer.
RenderEnemies
        lda #0
        sta EnemyRoomRedrawn
        lda EnemyFrontBuffer
        eor #1
        sta EnemyBackBuffer
        tax
        lda EnemyScreenHigh,x
        sta EnemyBackHigh
        lda EnemyScreenDelta,x
        sta EnemyBackDelta
        lda EnemyBufferGlyphs,x
        sta EnemyNextGlyph
        lda EnemyDirtyStart,x
        sta EnemyDirtyIndex
        lda EnemyBufferValid,x
        beq EnemyCopyRoom
        jsr RestoreEnemyCells
        jmp EnemyBackgroundReady
EnemyCopyRoom
        lda #1
        sta EnemyBufferValid,x
        jsr CopyEnemyBackground
EnemyBackgroundReady
        lda CurrentRow
        asl
        asl
        clc
        adc CurrentRow
        adc CurrentCol
        sta EnemyVisibleRoom
        lda #0
        sta EnemyIndex
        jsr RenderCrewPair
        lda #1
        sta EnemyRenderPhase
        rts

; Finish on the next game frame so input and PMG still update every VBI in NTSC.
FinishEnemyView
        jsr RenderCrewPair
        ldx EnemyBackBuffer
        lda EnemyDirtyIndex
        sta EnemyDirtyEnd,x
        lda #0
        sta EnemyRenderPhase
        stx EnemyPendingBuffer
        rts

RenderCrewPair
RenderCrewLoop
        ldx EnemyIndex
        lda EnemyRoom,x
        cmp EnemyVisibleRoom
        bne RenderCrewNext
        lda EnemyDeathFrames,x
        sta EnemyDeathRenderFrames
        bne RenderVisibleEnemy
        lda EnemyEnergy,x
        beq RenderCrewNext
        lda EnemyHitFlash,x
        and #2
        bne RenderCrewNext
RenderVisibleEnemy
        jsr RenderEnemy
RenderCrewNext
        inc EnemyIndex
        lda EnemyIndex
        and #1
        bne RenderCrewLoop
        rts

RestoreEnemyCells
        lda EnemyDirtyEnd,x
        sta EnemyRestoreEnd
        ldx EnemyDirtyIndex
        ldy #0
RestoreEnemyCell
        cpx EnemyRestoreEnd
        beq EnemyRestoreDone
        lda EnemyDirtyLow,x
        sta EnemyBaseRow
        sta EnemyBackRow
        lda EnemyDirtyHigh,x
        sta EnemyBackRow+1
        sec
        sbc EnemyBackDelta
        sta EnemyBaseRow+1
        lda (EnemyBaseRow),y
        sta (EnemyBackRow),y
        inx
        bne RestoreEnemyCell
EnemyRestoreDone
        rts

CopyEnemyBackground
        lda EnemyBackHigh
        sta CopyEnemyPage0+2
        clc
        adc #1
        sta CopyEnemyPage1+2
        adc #1
        sta CopyEnemyPage2+2
        ldy #0
CopyEnemyPages
        lda SCREEN,y
CopyEnemyPage0
        sta ENEMY_SCREEN0,y
        lda SCREEN+$100,y
CopyEnemyPage1
        sta ENEMY_SCREEN0+$100,y
        iny
        bne CopyEnemyPages
CopyEnemyTail
        lda SCREEN+$200,y
CopyEnemyPage2
        sta ENEMY_SCREEN0+$200,y
        iny
        cpy #720-512
        bcc CopyEnemyTail
        ; The display list has one blank room row before the status separator.
        ; Clear it because the shared $3000 buffer may contain old title pixels.
        lda EnemyBackHigh
        sta CopyEnemyGap+2
        lda #0
        ldy #0
CopyEnemyGap
        sta ENEMY_SCREEN0+$2D0,y
        iny
        cpy #40
        bcc CopyEnemyGap
        rts

; Source, destination, part height, source variants, first sprite scanline.
; Copy one plane of a sprite part across all three ANTIC columns.
CopyEnemyPart .macro
        .rept 3*:3
        lda :1+#*:4,x
        sta :2+ENEMY_SPRITE_PADDING+:5+(#/:3)*(ENEMY_COLUMN_STRIDE-:3)+#,y
        .endr
        .endm

PrepareEnemyGraphic
        lda EnemyX,x
        and #3
        sta EnemyShift
        tay
        lda EnemyPhaseOffsets,y
        tay
        ; X combines the crew index or walk frame with the horizontal phase.
        txa
        asl
        asl
        ora EnemyShift
        tax
        CopyEnemyPart EnemyUniformPixels,EnemySpritePixels,ENEMY_UNIFORM_HEIGHT,ENEMY_UNIFORM_VARIANTS,ENEMY_HEAD_HEIGHT
        CopyEnemyPart EnemyUniformMask,EnemySpriteMask,ENEMY_UNIFORM_HEIGHT,ENEMY_UNIFORM_VARIANTS,ENEMY_HEAD_HEIGHT
        lda EnemyDeathRenderFrames
        beq WalkingLegFrame
        and #2                    ; Two VBIs per pose, instead of four crew steps.
        asl
        jmp EnemyLegFrameReady
WalkingLegFrame
        lda EnemyTick
        and #4
        cpx #TECHNICIAN_INDEX*4
        bcc EnemyLegFrameReady
        ldx TechnicianRepairing
        beq EnemyLegFrameReady
        lda #0
EnemyLegFrameReady
        ora EnemyShift
        tax
        CopyEnemyPart EnemyLegPixels,EnemySpritePixels,ENEMY_LEG_HEIGHT,ENEMY_LEG_VARIANTS,ENEMY_HEAD_HEIGHT+ENEMY_UNIFORM_HEIGHT
        CopyEnemyPart EnemyLegMask,EnemySpriteMask,ENEMY_LEG_HEIGHT,ENEMY_LEG_VARIANTS,ENEMY_HEAD_HEIGHT+ENEMY_UNIFORM_HEIGHT
        lda EnemyDeathRenderFrames
        bne PrepareDeadEnemyGraphic
        rts
PrepareDeadEnemyGraphic
        jmp HideDeadEnemyParts

RenderEnemy
        jsr PrepareEnemyGraphic
        ; Position the source so leading transparency accounts for the vertical shift.
        ldx EnemyShift
        ldy EnemyIndex
        lda EnemyY,y
        and #7
        sta EnemyShiftY
        eor #ENEMY_SPRITE_PADDING
        clc
        adc EnemyPhaseOffsets,x
        tax
        clc
        adc #<EnemySpritePixels
        sta EnemyRowPixels
        lda #>EnemySpritePixels
        adc #0
        sta EnemyRowPixels+1
        txa
        clc
        adc #<EnemySpriteMask
        sta EnemyRowMask
        lda #>EnemySpriteMask
        adc #0
        sta EnemyRowMask+1

        lda EnemyX,y
        lsr
        lsr
        sta EnemyColumn
        lda EnemyY,y
        lsr
        lsr
        lsr
        tax
        lda EnemyScreenRowLow,x
        clc
        adc EnemyColumn
        sta EnemyBackRow
        lda EnemyScreenRowHigh,x
        adc EnemyBackHigh
        sta EnemyBackRow+1

        lda #2
        ldx EnemyShiftY
        cpx #5
        bcc EnemyRowCountReady
        lda #3
EnemyRowCountReady
        sta EnemyRowsLeft
        lda #2
        ldx EnemyShift
        beq EnemyColumnCountReady
        lda #3
EnemyColumnCountReady
        sta EnemyColumnCount
RenderEnemyRow
        lda EnemyRowPixels
        sta EnemyPixels
        lda EnemyRowPixels+1
        sta EnemyPixels+1
        lda EnemyRowMask
        sta EnemyMask
        lda EnemyRowMask+1
        sta EnemyMask+1
        lda #0
        sta EnemyTileColumn
RenderEnemyCell
        jsr CompositeEnemyCell
        inc EnemyTileColumn
        lda EnemyTileColumn
        cmp EnemyColumnCount
        bcs EnemyNextTileRow
        clc
        lda EnemyPixels
        adc #ENEMY_COLUMN_STRIDE
        sta EnemyPixels
        bcc EnemyPixelsNextColumn
        inc EnemyPixels+1
EnemyPixelsNextColumn
        clc
        lda EnemyMask
        adc #ENEMY_COLUMN_STRIDE
        sta EnemyMask
        bcc RenderEnemyCell
        inc EnemyMask+1
        jmp RenderEnemyCell

EnemyNextTileRow
        dec EnemyRowsLeft
        beq EnemySpriteDone
        clc
        lda EnemyBackRow
        adc #40
        sta EnemyBackRow
        bcc EnemyNextScreenRow
        inc EnemyBackRow+1
EnemyNextScreenRow
        clc
        lda EnemyRowPixels
        adc #8
        sta EnemyRowPixels
        bcc EnemyNextPixelRow
        inc EnemyRowPixels+1
EnemyNextPixelRow
        clc
        lda EnemyRowMask
        adc #8
        sta EnemyRowMask
        bcc RenderEnemyRow
        inc EnemyRowMask+1
        jmp RenderEnemyRow
EnemySpriteDone
        lda EnemyDeathRenderFrames
        bne FinishDeadEnemyGraphic
        rts
FinishDeadEnemyGraphic
        jmp RestoreDeadEnemyHead

CompositeEnemyCell
        ldy EnemyTileColumn
        lda (EnemyBackRow),y
        ; Alternate-palette tiles are in solid equipment or below the engines.
        bmi EnemySolidColorTile
        tax
        cmp #ENEMY_FIRST_GLYPH
        bcs EnemyGlyphAllocated
        ; A new cell receives one glyph even if several crew members overlap it.
        sty EnemyCellOffset
        ldy EnemyDirtyIndex
        lda EnemyCellOffset
        clc
        adc EnemyBackRow
        sta EnemyDirtyLow,y
        lda EnemyBackRow+1
        adc #0
        sta EnemyDirtyHigh,y
        inc EnemyDirtyIndex
        ldy EnemyCellOffset
        lda EnemyNextGlyph
        sta (EnemyBackRow),y
        inc EnemyNextGlyph
EnemyGlyphAllocated
        tay
        lda EnemyGlyphLow,y
        sta EnemyGlyph
        lda EnemyGlyphHigh,y
        sta EnemyGlyph+1
        cpx #0
        beq EnemyBlitOnFloor
        lda EnemyGlyphLow,x
        sta EnemyBackground
        lda EnemyGlyphHigh,x
        sta EnemyBackground+1
        ldy #7
EnemyBlendRow
        lda (EnemyBackground),y
        and (EnemyMask),y
        ora (EnemyPixels),y
        sta (EnemyGlyph),y
        dey
        bpl EnemyBlendRow
        rts
EnemyBlitOnFloor
        ldy #7
EnemyCopyRow
        lda (EnemyPixels),y
        sta (EnemyGlyph),y
        dey
        bpl EnemyCopyRow
EnemySolidColorTile
        rts

PublishEnemyView
        ldx EnemyPendingBuffer
        bmi EnemyViewDone
        lda EnemyScreenHigh,x
        sta DisplayRoomAddress+1
        stx EnemyFrontBuffer
        lda #$FF
        sta EnemyPendingBuffer
EnemyViewDone
        rts

EnemyScreenHigh .byte >ENEMY_SCREEN0,>ENEMY_SCREEN1
EnemyScreenDelta .byte >(ENEMY_SCREEN0-SCREEN),>(ENEMY_SCREEN1-SCREEN)
EnemyBufferGlyphs .byte ENEMY_FIRST_GLYPH,ENEMY_FIRST_GLYPH+ENEMY_GLYPHS_PER_BUFFER
EnemyDirtyStart .byte 0,ENEMY_GLYPHS_PER_BUFFER
EnemyScreenRowLow
        .rept 18
        .byte <(#*40)
        .endr
EnemyScreenRowHigh
        .rept 18
        .byte >(#*40)
        .endr
EnemyGlyphLow
        .rept 128
        .byte <(CHARSET+#*8)
        .endr
EnemyGlyphHigh
        .rept 128
        .byte >(CHARSET+#*8)
        .endr
EnemyMapColumns
        .byte 0,1,2,3,4,0,1,2,3,4,0,1,2,3,4,0,1,2,3,4
EnemyUndoX .byte $FF,1,0,0
EnemyUndoY .byte 0,0,$FF,1
BridgeObjectColumns
        .byte BRIDGE_WHEEL_COL,BRIDGE_WHEEL_COL-BRIDGE_CONSOLE_OFFSET,BRIDGE_WHEEL_COL+BRIDGE_CONSOLE_OFFSET

; Captain, Marine, Scientist, Technician.
EnemySpawnState
        .byte 2,13,12,17
        .byte 76,100,76,76
        .byte 106,66,46,46
        .byte 3,1,2,0
        .byte 52,61,44,55
EnemySpawnStateEnd
EnemyRoom .ds ENEMY_COUNT
EnemyX .ds ENEMY_COUNT
EnemyY .ds ENEMY_COUNT
EnemyDirection .ds ENEMY_COUNT
EnemySteps .ds ENEMY_COUNT
EnemyMaxEnergy .byte 8,10,4,6
EnemyEnergy .ds ENEMY_COUNT
EnemyHitFlash .ds ENEMY_COUNT
EnemyTick .byte 0
EnemyArrival .byte 0
EnemyMovingIndex .byte 0
EnemyVisibleRoom .byte 0
EnemyRoomRedrawn .byte 1
EnemyRenderPhase .byte 0
EnemyFrontBuffer .byte 1
EnemyPendingBuffer .byte $FF
EnemyBackBuffer .byte 0
EnemyBackHigh .byte 0
EnemyBackDelta .byte 0
EnemyBufferValid .byte 0,0
EnemyDirtyEnd .byte 0,0
EnemyDirtyIndex .byte 0
EnemyRestoreEnd .byte 0
EnemyNextGlyph .byte 0
EnemyIndex .byte 0
EnemyShift .byte 0
EnemyShiftY .byte 0
EnemyColumn .byte 0
EnemyRowsLeft .byte 0
EnemyColumnCount .byte 0
EnemyTileColumn .byte 0
EnemyCellOffset .byte 0
EnemyDirtyLow .ds ENEMY_GLYPHS_PER_BUFFER*2
EnemyDirtyHigh .ds ENEMY_GLYPHS_PER_BUFFER*2
ObjectCacheRoom .byte 0
ObjectCacheRoomId .byte 0
ObjectActorLeft .byte 0
ObjectActorTop .byte 0
ObjectActorHeight .byte 0
ObjectActorWidth .byte 0
ObjectActorRight .byte 0
ObjectActorBottom .byte 0
ObjectCollisionEnd .byte 0
RoomObjectLeft .ds ROOM_COUNT*8
RoomObjectTop .ds ROOM_COUNT*8

        icl 'enemy_graphics.asm'
