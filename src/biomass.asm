; Biomass — Atari 8-bit early version
; MADS assembler, ANTIC mode 4 + GTIA + two PMG players
        opt h+
SCREEN  = $9000
CHARSET = $A000
; The enemy screen buffers share the title/landing decompression area at $3000.
; Keep the persistent hires font above the remaining screen buffers; $9C00 is
; only a temporary ANTIC copy for title/story.
MONO_FONT_DATA = $9E00
HIRES_FONT_PAGE = $9C
KBCODE = $02FC
KEY_PLUS = $06
KEY_MINUS = $0E
KEY_PLUS_ASCII = $2B
KEY_MINUS_ASCII = $2D
; Shared text glyph IDs. Glyph 0 is blank and terminates HUD strings.
FONT_A=1
FONT_B=2
FONT_C=3
FONT_D=4
FONT_E=5
FONT_F=6
FONT_G=7
FONT_H=8
FONT_I=9
FONT_J=10
FONT_K=11
FONT_L=12
FONT_M=13
FONT_N=14
FONT_O=15
FONT_P=16
FONT_Q=17
FONT_R=18
FONT_S=19
FONT_T=20
FONT_U=21
FONT_V=22
FONT_W=23
FONT_X=24
FONT_Y=25
FONT_Z=26
FONT_0=27
FONT_1=28
FONT_2=29
FONT_3=30
FONT_4=31
FONT_5=32
FONT_6=33
FONT_7=34
FONT_8=35
FONT_9=36
FONT_EXCLAMATION=37
FONT_PERIOD=38
FONT_COMMA=39
FONT_QUESTION=40
FONT_HEART=41
FONT_BIOMASS_FULL=42
FONT_BIOMASS_TICK=43
FONT_SPACE=44
SHIP_WALL_HORIZONTAL=1
SHIP_WALL_VERTICAL=2
SHIP_CORNER_TOP_LEFT=3
SHIP_CORNER_TOP_RIGHT=4
SHIP_CORNER_BOTTOM_LEFT=5
SHIP_CORNER_BOTTOM_RIGHT=6
SHIP_AIRLOCK_OPEN_HORIZONTAL=7
SHIP_AIRLOCK_OPEN_VERTICAL=9
SHIP_VENT=11
VENT_COLUMN=18
VENT_HUB_LEFT_COL=17
VENT_HUB_RIGHT_COL=22
VENTILATION_ROOM_ID=11
; Nine glyphs per object, two objects are active in every room.
OBJECT_FIRST_GLYPH=13
OBJECT_GLYPH_COUNT=18
; Closed airlocks and the alternate vent frame have no screen codes in use.
EGG_TOP_LEFT_GLYPH=8
EGG_TOP_RIGHT_GLYPH=10
EGG_BOTTOM_LEFT_GLYPH=12
EGG_BOTTOM_RIGHT_GLYPH=OBJECT_FIRST_GLYPH+OBJECT_GLYPH_COUNT
TEKTON_FORM=1
BRIDGE_ROOM_ID=2
ENGINEERING_ROOM_ID=4
ARMORY_ROOM_ID=5
CRYO_ROOM_ID=14
COMMS_ROOM_ID=15
BRIDGE_WHEEL_COL=19
BRIDGE_CONSOLE_OFFSET=10
BRIDGE_OBJECT_ROW=8
LAB_ROOM_ID=8
INFIRMARY_ROOM_ID=9
LAB_LAYOUT_SLOT=6
ENGINE_ROOM_ID=6
ENGINE_LAYOUT_SLOT=11
ENGINE_TOP_ROW=12
ENGINE_EXHAUST_OFFSET=6*8
ENGINE_EXHAUST_BYTES=3*8
ROOM_COUNT=14
ROOM_OBJECT_COUNT=6
ROOM_LEFT_X=48
ROOM_TOP_Y=8
PLAYER_MIN_X=ROOM_LEFT_X+4
PLAYER_MAX_X=ROOM_LEFT_X+39*4-8
PLAYER_MIN_Y=ROOM_TOP_Y+8
PLAYER_BOTTOM_Y=ROOM_TOP_Y+17*8
ENGINE_TOP_Y=ROOM_TOP_Y+ENGINE_TOP_ROW*8
SIDE_DOOR_MIN_Y=ROOM_TOP_Y+8*8
SIDE_DOOR_MAX_Y=SIDE_DOOR_MIN_Y+2*8
HORIZONTAL_DOOR_MIN_X=ROOM_LEFT_X+19*4-4
HORIZONTAL_DOOR_MAX_X=HORIZONTAL_DOOR_MIN_X+2*4
; Centre the 8px PMG over a 4px wall cell.
VENT_PLAYER_X=ROOM_LEFT_X+VENT_COLUMN*4-2
VENT_HUB_LEFT_X=ROOM_LEFT_X+VENT_HUB_LEFT_COL*4-2
VENT_HUB_RIGHT_X=ROOM_LEFT_X+VENT_HUB_RIGHT_COL*4-2
STATUS_LABEL_X=8
STATUS_VALUE_X=16
STATUS_AVATAR_X=1
STATUS_AVATAR_HEIGHT=24
STATUS_AVATAR_PMG_X=ROOM_LEFT_X+STATUS_AVATAR_X*4
STATUS_AVATAR_PMG_Y=ROOM_TOP_Y+(DisplayRoomModesEnd-DisplayList-2)*8+1
STATUS_BIOMASS_Y=16
STATUS_BIOMASS_PMG_X=ROOM_LEFT_X+STATUS_VALUE_X*4
STATUS_BIOMASS_PMG_Y=STATUS_AVATAR_PMG_Y+STATUS_BIOMASS_Y
STATUS_PMG_START_VCOUNT=(STATUS_AVATAR_PMG_Y-3)/2
STATUS_PMG_END_VCOUNT=(STATUS_AVATAR_PMG_Y+35)/2
STATUS_BIOMASS_HUE=$C0
ROUND_MIN_X=72
ROUND_MAX_X=168
PMBASE  = $4000
PLAYER0 = PMBASE+$0400
PLAYER1 = PMBASE+$0500
PLAYER2 = PMBASE+$0600
PLAYER3 = PMBASE+$0700
MISSILES = PMBASE+$0300
SDLSTL  = $0230
SDMCTL  = $022F
DLISTL_HW = $D402
DLISTH_HW = $D403
VSCROL = $D405
COLOR0  = $02C4
COLOR1  = $02C5
COLOR2  = $02C6
COLOR3  = $02C7
COLBAK  = $02C8
GPRIOR  = $026F
COLOR0_HW = $D016
COLOR1_HW = $D017
COLOR2_HW = $D018
COLOR3_HW = $D019
COLBAK_HW = $D01A
COLPM0_HW = $D012
COLPM1_HW = $D013
COLPM2_HW = $D014
COLPM3_HW = $D015
RANDOM  = $D20A
RTCLOK  = $0014
STICK0  = $0278
STICK0_HW = $D300
TRIG0   = $D010
HPOSP0  = $D000
HPOSP1  = $D001
HPOSP2  = $D002
HPOSP3  = $D003
HPOSM0  = $D004
SIZEP0  = $D008
SIZEP1  = $D009
SIZEP2  = $D00A
SIZEP3  = $D00B
SIZEM   = $D00C
VDELAY  = $D01C
GRACTL  = $D01D
PRIOR   = $D01B
PMBASER = $D407
DMACTL  = $D400
NMIEN   = $D40E
PORTB   = $D301
WSYNC = $D40A
VCOUNT = $D40B
; Between the room and HUD DLIs (scanlines 159 and 192).
STATUS_DLI_SPLIT = 168/2
FADE_MAX = 7
TITLE_BITMAP_BASE = $2000
TITLE_IMAGE_BASE = $3000
TITLE_DISPLAY_LIST_BASE = $4C00
COLPM0  = $02C0
COLPM1  = $02C1
COLPM2  = $02C2
COLPM3  = $02C3
CHBASE  = $02F4
CHBASE_HW = $D409
VDSLST  = $0200
VVBLKD  = $0224
        org $8000
        ; Keep the first two bytes executable too.  This makes the entry
        ; tolerant of Atari800 launch paths that enter one byte early.
        nop
        nop
Start
        sei                     ; no IRQ/VBI while the hardware is being installed
        cld                     ; DOS may leave the 6502 in decimal mode
        lda #0
        sta NMIEN               ; also mask NMI/VBI during startup
        ldx #$FF
        txs
        jsr InstallIngameVbi
        lda #$40
        sta NMIEN               ; The title uses VBI and needs no DLI.
        cli
        jsr ShowTitle
        jsr BeginGameFromTitle
MainLoop
        jsr WaitFrame
        jsr ReadControls
        jsr UpdateEquipmentFlames
        jsr ReadPlayerFire
        jsr AnimatePlayer
        jsr UpdateProjectiles
        jsr UpdateCryoCrew
        jsr CheckVictory
        bcc ContinueGameFrame
        jsr GameWon
ContinueGameFrame
        jsr UpdateEnemies
        jmp MainLoop

StartNewGame
        jsr ResetCrew
        jsr ResetRoomProjectiles
        lda #0
        sta CurrentForm
        sta FormChanged
        sta MoveTick
        sta PlayerHitGrace
        sta PlayerHitPending
        sta VentAnimTick
        sta FlameDrawBank
        sta RoomChanged
        sta PlayerBiomass
        sta EggHoldPending
        sta CryoCapsulesUsed
        lda #1
        sta PlayerFireHeld
        lda #$FF
        sta KBCODE
        lda #VORAK_MAX_ENERGY
        sta PlayerEnergy
        jsr InstallPMG
        jsr BuildLayout
        lda #2
        sta CurrentCol
        sta CurrentRow
        jmp DrawCurrentRoom
; ----------------------------------------------------------------------
; Hardware setup
InstallDisplay
        lda #>SCREEN
        sta DisplayRoomAddress+1
        lda #<DisplayList
        ldx #>DisplayList
        jsr SetDisplayList
        lda #<DliPalette
        sta VDSLST
        lda #>DliPalette
        sta VDSLST+1
        rts
SetDisplayList
        sta SDLSTL
        stx SDLSTL+1
        sta DLISTL_HW
        stx DLISTH_HW
        rts
DliPalette
        pha
        ; Startup can enable DLIs anywhere in a frame. Use the raster position
        ; to tell the two interrupts apart and keep the OS shadows in room colors.
        lda VCOUNT
        cmp #STATUS_DLI_SPLIT
        bcs RestoreRoomColors
        sta WSYNC
        lda #0
        sta COLOR2_HW
        lda HudFadeColor
        sta COLOR1_HW
        beq SetBiomassHue
        lda #STATUS_BIOMASS_HUE
SetBiomassHue
        sta COLPM0_HW
        sta COLPM1_HW
        lda #3                    ; Quadruple-width PMG covers four color clocks per bit.
        sta SIZEP0
        sta SIZEP1
        lda #STATUS_BIOMASS_PMG_X
        sta HPOSP0
        lda #STATUS_BIOMASS_PMG_X+32
        sta HPOSP1
        pla
        rti
RestoreRoomColors
        sta WSYNC
        lda COLOR2
        sta COLOR2_HW
        lda COLOR1
        sta COLOR1_HW
        lda COLPM0
        sta COLPM0_HW
        lda COLPM1
        sta COLPM1_HW
        lda #0
        sta SIZEP0
        sta SIZEP1
        lda PlayerX
        sta HPOSP0
        sta HPOSP1
        pla
        rti

SetRoomPalette
        lda #>CHARSET
        sta CHBASE
        sta CHBASE_HW
        lda #0
        sta COLBAK
        sta COLBAK_HW
        jmp ApplyFadePalette

InstallCharset
        lda #<CharsetData
        sta SrcPtr
        lda #>CharsetData
        sta SrcPtr+1
        lda #<CHARSET
        sta Ptr
        lda #>CHARSET
        sta Ptr+1
        ldy #0
        ldx #CharsetDataEnd-CharsetData
CopyCharsetBytes
        lda (SrcPtr),y
        sta (Ptr),y
        iny
        dex
        bne CopyCharsetBytes
        jmp InstallEggGlyphs

; Redefine the 18 glyphs reserved for the two objects in the current room.
InstallRoomObjects
        lda #0
        sta EngineNozzlesActive
        sta RoomFlameActive
        lda VentAnimTick
        sta FlameMoveTick
        lda RoomId
        cmp #CRYO_ROOM_ID
        bne InstallStandardEquipment
        jmp InstallCryoGlyphs
InstallStandardEquipment
        sec
        sbc #2
        ; Two objects per room type, with two bytes per pointer.
        asl
        asl
        sta ObjectIndex
        ldx ObjectIndex
        lda #0
        sta ObjectSlot
        jsr CopyRoomObject
        lda ObjectIndex
        clc
        adc #2
        tax
        lda #1
        sta ObjectSlot
        jsr CopyRoomObject
        lda RoomId
        cmp #ENGINE_ROOM_ID
        bne RoomObjectsInstalled
        inc EngineNozzlesActive
RoomObjectsInstalled
        rts
CopyRoomObject
        lda ObjectPointers,x
        sta SrcPtr
        lda ObjectPointers+1,x
        sta SrcPtr+1
        lda #<(CHARSET+(OBJECT_FIRST_GLYPH*8))
        sta Ptr
        lda #>(CHARSET+(OBJECT_FIRST_GLYPH*8))
        sta Ptr+1
        lda ObjectSlot
        beq CopyRoomObjectReady
        clc
        lda Ptr
        adc #72
        sta Ptr
        bcc CopyRoomObjectReady
        inc Ptr+1
CopyRoomObjectReady
        ldy #0
        ldx #72
CopyRoomObjectBytes
        lda (SrcPtr),y
        sta (Ptr),y
        iny
        dex
        bne CopyRoomObjectBytes
        rts

InstallPMG
        lda #>PMBASE
        sta PMBASER
        lda #$3E
        sta SDMCTL              ; keep the OS shadow register in sync
        sta DMACTL              ; enable playfield and player/missile DMA
        lda #$03
        sta GRACTL              ; Enable player and missile DMA at the GTIA.
        lda #$21
        sta GPRIOR              ; survive the OS VBI shadow-register restore
        sta PRIOR               ; P0/P1 above every playfield; bit 5 blends colors
        lda #0
        sta VDELAY
        lda #0
        sta SIZEP0
        sta SIZEP1
        sta SIZEP2
        sta SIZEP3
        sta SIZEM
        lda #STATUS_AVATAR_PMG_X
        sta HPOSP2
        lda #STATUS_AVATAR_PMG_X+8
        sta HPOSP3
        lda #152
        sta PlayerX
        lda #112
        sta PlayerY
        lda #0
        sta AnimFrame
        sta AnimTick
        sta Facing
        sta Moving
        ldx #0
        lda #0
ClearInitialPMG
        sta PLAYER0,x
        sta PLAYER1,x
        sta PLAYER2,x
        sta PLAYER3,x
        sta MISSILES,x
        inx
        bne ClearInitialPMG
        lda PlayerY
        sta LastPlayerY
        jsr DrawPlayer
        rts
DrawPlayer
        ; Update PMG RAM without masking DLI/VBI: masking NMI here caused
        ; missed palette splits whenever the sprite animated.
        ; Leave a scanline of margin around the HUD's player multiplexing.
        lda VCOUNT
        cmp #STATUS_PMG_START_VCOUNT
        bcc PositionRoomPlayer
        cmp #STATUS_PMG_END_VCOUNT
        bcc DrawPlayerBitmap
PositionRoomPlayer
        lda PlayerX
        sta HPOSP0
        sta HPOSP1
DrawPlayerBitmap
        jsr ClearOldPlayer
        jsr SelectFormSprite
        lda #<PLAYER0
        sta Ptr
        lda #>PLAYER0
        sta Ptr+1
        clc
        lda Ptr
        adc PlayerY
        sta Ptr
        bcc FormP0AddressReady
        inc Ptr+1
FormP0AddressReady
        ldy #0
FormP0Copy
        lda (SrcPtr),y
        sta (Ptr),y
        iny
        cpy PlayerHeight
        bne FormP0Copy
        lda #<PLAYER1
        sta Ptr
        lda #>PLAYER1
        sta Ptr+1
        clc
        lda Ptr
        adc PlayerY
        sta Ptr
        bcc FormP1AddressReady
        inc Ptr+1
FormP1AddressReady
        lda HighlightPtr
        sta SrcPtr
        lda HighlightPtr+1
        sta SrcPtr+1
        ldy #0
FormP1Copy
        lda (SrcPtr),y
        sta (Ptr),y
        iny
        cpy PlayerHeight
        bne FormP1Copy
        lda PlayerY
        sta LastPlayerY
        lda PlayerHeight
        sta LastPlayerHeight
        rts

SelectFormSprite
        lda CurrentForm
        tax
        lda FormHeights,x
        sta PlayerHeight
        lda CurrentForm
        asl
        asl
        sta FrameOffset
        lda Facing
        clc
        adc FrameOffset
        ; Pointer tables contain one word per form/direction: (form*4+facing)*2.
        asl
        tax
        lda FormBodyPointers,x
        sta SrcPtr
        lda FormBodyPointers+1,x
        sta SrcPtr+1
        lda FormHighlightPointers,x
        sta HighlightPtr
        lda FormHighlightPointers+1,x
        sta HighlightPtr+1
        lda AnimFrame
        ldx Moving
        bne FormSpriteFrameReady
        and #1
        clc
        adc #4
FormSpriteFrameReady
        sta Tmp
        lda #0
        sta BodyOffset
        sta BodyOffsetHigh
        ldx Tmp
FormSpriteOffsetLoop
        cpx #0
        beq FormSpriteOffsetReady
        clc
        lda BodyOffset
        adc PlayerHeight
        sta BodyOffset
        bcc FormSpriteOffsetNoCarry
        inc BodyOffsetHigh
FormSpriteOffsetNoCarry
        dex
        bne FormSpriteOffsetLoop
FormSpriteOffsetReady
        clc
        lda SrcPtr
        adc BodyOffset
        sta SrcPtr
        lda SrcPtr+1
        adc BodyOffsetHigh
        sta SrcPtr+1
        clc
        lda HighlightPtr
        adc BodyOffset
        sta HighlightPtr
        lda HighlightPtr+1
        adc BodyOffsetHigh
        sta HighlightPtr+1
        rts

ClearOldPlayer
        lda #<PLAYER0
        sta Ptr
        lda #>PLAYER0
        sta Ptr+1
        clc
        lda Ptr
        adc LastPlayerY
        sta Ptr
        bcc ClearOldP0Ready
        inc Ptr+1
ClearOldP0Ready
        ldy #0
        lda #0
ClearOldP0
        sta (Ptr),y
        iny
        cpy LastPlayerHeight
        bne ClearOldP0
        lda #<PLAYER1
        sta Ptr
        lda #>PLAYER1
        sta Ptr+1
        clc
        lda Ptr
        adc LastPlayerY
        sta Ptr
        bcc ClearOldP1Ready
        inc Ptr+1
ClearOldP1Ready
        ldy #0
        lda #0
ClearOldP1
        sta (Ptr),y
        iny
        cpy LastPlayerHeight
        bne ClearOldP1
        rts
AnimatePlayer
        inc AnimTick
        lda AnimTick
        ldx Moving
        bne FastAnimation
        cmp #16
        bcc AnimationDone
        jmp AdvanceAnimation
FastAnimation
        cmp #6
        bcc AnimationDone
AdvanceAnimation
        lda #0
        sta AnimTick
        inc AnimFrame
        lda AnimFrame
        and #3
        sta AnimFrame
AnimationDone
        jsr DrawPlayer
        rts
; ----------------------------------------------------------------------
; Reserve the three fixed rooms before rotating the ordinary module pool.
BuildLayout
        lda #BRIDGE_ROOM_ID
        sta Layout
        lda #LAB_ROOM_ID
        sta Layout+LAB_LAYOUT_SLOT
        lda #ENGINE_ROOM_ID
        sta Layout+ENGINE_LAYOUT_SLOT
        lda RTCLOK+2
        and #$0F
        cmp #ModulePoolEnd-ModulePool
        bcc SeedReady
        sbc #ModulePoolEnd-ModulePool
SeedReady
        tay
        ldx #1
LayoutLoop
        cpx #LAB_LAYOUT_SLOT
        beq NextLayoutSlot
        cpx #ENGINE_LAYOUT_SLOT
        beq NextLayoutSlot
        lda ModulePool,y
        sta Layout,x
        cmp #VENTILATION_ROOM_ID
        bne CheckCryoSlot
        stx VentHubSlot
CheckCryoSlot
        cmp #CRYO_ROOM_ID
        bne CheckInfirmarySlot
        stx CryoSlot
        jmp NextPoolEntry
CheckInfirmarySlot
        cmp #INFIRMARY_ROOM_ID
        bne NextPoolEntry
        txa
        clc
        adc #1
        sta InfirmaryRoomNumber
NextPoolEntry
        iny
        cpy #ModulePoolEnd-ModulePool
        bcc NextLayoutSlot
        ldy #0
NextLayoutSlot
        inx
        cpx #ROOM_COUNT
        bne LayoutLoop

        jsr BuildRoomObjectPositions
        jsr ResetEquipmentDamage
        lda #0
        sta EggCount
        jsr ResolveEnemyLayoutCollisions
        ; Locate VENTILATION, then select one different room per row below BRIDGE.
        ldy #0
FindVentHub
        lda RoomMap,y
        sec
        sbc #1
        cmp VentHubSlot
        beq VentHubFound
        iny
        bne FindVentHub
VentHubFound
        tya
        ldx #3
FindVentHubRow
        cmp RoomRowOffsets,x
        bcs VentHubRowReady
        dex
        bpl FindVentHubRow
VentHubRowReady
        sbc RoomRowOffsets,x
        sta VentHubCol
        stx VentHubRow
        ldx #1
PickVentTarget
        lda RANDOM
        and #7
        cmp #5
        bcs PickVentTarget
        sta VentTargets-1,x
        adc RoomRowOffsets,x
        tay
        lda RoomMap,y
        beq PickVentTarget
        cpx VentHubRow
        bne VentTargetReady
        lda VentTargets-1,x
        cmp VentHubCol
        beq PickVentTarget
VentTargetReady
        inx
        cpx #4
        bcc PickVentTarget
        rts
; The current module owns the entire 40×24 playfield. Doors at the four
; edges are used to move to an adjacent module in RoomMap.
SelectCurrentRoom
        lda CurrentRow
        asl
        sta Tmp
        asl
        clc
        adc CurrentRow
        sta Tmp
        clc
        adc CurrentCol
        tay
        lda RoomMap,y
        beq NoCurrentRoom
        sec
        sbc #1
        sta CurrentSlot
        tax
        lda Layout,x
        sta RoomId
        clc
        rts
NoCurrentRoom
        sec
        rts
DrawCurrentRoom
        jmp DrawSimpleRoom
DrawSimpleRoom
        jsr SelectCurrentRoom
        jsr InstallRoomObjects
        lda #0
        sta DoorTop
        sta DoorBottom
        sta DoorLeft
        sta DoorRight
        lda CurrentRow
        beq CheckBottomDoor
        sec
        lda Tmp
        sbc #5
        clc
        adc CurrentCol
        tay
        lda RoomMap,y
        beq CheckBottomDoor
        lda #1
        sta DoorTop
CheckBottomDoor
        lda CurrentRow
        cmp #3
        beq CheckLeftDoor
        clc
        lda Tmp
        adc #5
        clc
        adc CurrentCol
        tay
        lda RoomMap,y
        beq CheckLeftDoor
        lda #1
        sta DoorBottom
CheckLeftDoor
        lda CurrentCol
        beq CheckRightDoor
        clc
        lda Tmp
        adc CurrentCol
        sec
        sbc #1
        tay
        lda RoomMap,y
        beq CheckRightDoor
        lda #1
        sta DoorLeft
CheckRightDoor
        lda CurrentCol
        cmp #4
        beq DoorsReady
        clc
        lda Tmp
        adc CurrentCol
        clc
        adc #1
        tay
        lda RoomMap,y
        beq DoorsReady
        lda #1
        sta DoorRight
DoorsReady
        ; Rectangular module: one-cell perimeter, flat corners, four centered
        ; two-cell door openings. Door graphics and crossing tests share the
        ; same midpoint coordinates.
        lda #<SCREEN
        sta Ptr
        lda #>SCREEN
        sta Ptr+1
        lda #0
        sta Row
SimpleRow
        lda #0
        sta Col
SimpleCol
        lda Row
        beq SimpleTopEdge
        cmp #17
        beq SimpleBottomEdge
        lda Col
        beq SimpleLeftEdge
        cmp #39
        beq SimpleRightEdge
        jmp SimpleFloor
SimpleTopEdge
        lda Col
        bne SimpleTopEdgeNotLeft
        jmp SimpleTopLeftCorner
SimpleTopEdgeNotLeft
        cmp #39
        bne SimpleTopEdgeNotRight
        jmp SimpleTopRightCorner
SimpleTopEdgeNotRight
        lda Col
        cmp #19
        beq SimpleTopDoor
        cmp #20
        beq SimpleTopDoor
        jmp SimpleWall
SimpleBottomEdge
        lda Col
        bne SimpleBottomEdgeNotLeft
        jmp SimpleBottomLeftCorner
SimpleBottomEdgeNotLeft
        cmp #39
        bne SimpleBottomEdgeNotRight
        jmp SimpleBottomRightCorner
SimpleBottomEdgeNotRight
        lda Col
        cmp #19
        beq SimpleBottomDoor
        cmp #20
        beq SimpleBottomDoor
        jmp SimpleWall
SimpleLeftEdge
        lda Row
        cmp #8
        beq SimpleLeftDoor
        cmp #9
        beq SimpleLeftDoor
        jmp SimpleWall
SimpleRightEdge
        lda Row
        cmp #8
        beq SimpleRightDoor
        cmp #9
        beq SimpleRightDoor
        jmp SimpleWall
SimpleTopDoor
        lda DoorTop
        beq SimpleWall
        lda #SHIP_AIRLOCK_OPEN_HORIZONTAL
        jmp SimpleStoreTile
SimpleBottomDoor
        lda DoorBottom
        beq SimpleWall
        lda #SHIP_AIRLOCK_OPEN_HORIZONTAL
        jmp SimpleStoreTile
SimpleLeftDoor
        lda DoorLeft
        beq SimpleWall
        lda #SHIP_AIRLOCK_OPEN_VERTICAL
        jmp SimpleStoreTile
SimpleRightDoor
        lda DoorRight
        beq SimpleWall
        lda #SHIP_AIRLOCK_OPEN_VERTICAL
        jmp SimpleStoreTile
SimpleTopLeftCorner
        lda #SHIP_CORNER_TOP_LEFT
        jmp SimpleStoreTile
SimpleTopRightCorner
        lda #SHIP_CORNER_TOP_RIGHT
        jmp SimpleStoreTile
SimpleBottomLeftCorner
        lda #SHIP_CORNER_BOTTOM_LEFT
        jmp SimpleStoreTile
SimpleBottomRightCorner
        lda #SHIP_CORNER_BOTTOM_RIGHT
        jmp SimpleStoreTile
SimpleFloor
        lda #0
        sta Tile
        jmp SimpleStore
SimpleWall
        lda #SHIP_WALL_HORIZONTAL
        ldy Row
        beq SimpleWallTileReady
        cpy #17
        beq SimpleWallTileReady
        lda #SHIP_WALL_VERTICAL
SimpleWallTileReady
        sta Tile
        jmp SimpleStore
SimpleStoreTile
        sta Tile
        jmp SimpleStore
SimpleStore
        lda Tile
        ldy Col
        sta (Ptr),y
        inc Col
        lda Col
        cmp #40
        beq SimpleRowDone
        jmp SimpleCol
SimpleRowDone
        clc
        lda Ptr
        adc #40
        sta Ptr
        bcc SimpleNextRow
        inc Ptr+1
SimpleNextRow
        inc Row
        lda Row
        cmp #18
        beq FullRoomDone
        jmp SimpleRow
FullRoomDone
        jsr DrawRoomObjects
        jsr DrawRoomVents
        jsr DrawRoomEggs
        jsr DrawStatusBar
InvalidateEnemyBackground
        lda #0
        sta EnemyBufferValid
        sta EnemyBufferValid+1
        lda #1
        sta EnemyRoomRedrawn
        rts
DrawRoomVents
        ldx CurrentRow
        beq DrawRoomVentsDone     ; BRIDGE occupies row zero.
        lda RoomId
        cmp #VENTILATION_ROOM_ID
        beq DrawVentHub
        lda CurrentCol
        cmp VentTargets-1,x
        bne DrawRoomVentsDone
        lda #SHIP_VENT
        cpx #2
        bcc DrawBottomVent
        sta SCREEN+VENT_COLUMN
        rts
DrawBottomVent
        sta SCREEN+17*40+VENT_COLUMN
DrawRoomVentsDone
        rts
DrawVentHub
        lda #SHIP_VENT
        sta SCREEN+VENT_HUB_RIGHT_COL
        sta SCREEN+17*40+VENT_HUB_LEFT_COL
        sta SCREEN+17*40+VENT_HUB_RIGHT_COL
        rts
DrawRoomObjects
        lda RoomId
        cmp #CRYO_ROOM_ID
        bne CheckBridgeObjects
        jmp DrawCryoCapsules
CheckBridgeObjects
        cmp #BRIDGE_ROOM_ID
        beq DrawBridgeObjects
        cmp #ENGINE_ROOM_ID
        bne DrawRoomGeneric
        jmp DrawEngineRows
DrawRoomGeneric
        ldx #ROOM_OBJECT_COUNT
        bne DrawCachedRoomObjects
DrawBridgeObjects
        ldx #BRIDGE_OBJECT_COUNT
DrawCachedRoomObjects
        stx RoomObjectsLeft
        lda #0
        sta RoomFlameActive
        lda #$FF
        sta RepairGlyphOffset
        lda FlameDrawBank
        sta FlameDrawEnd
        lda CurrentSlot
        asl
        asl
        asl
        sta ObjectInstance
DrawCachedRoomObject
        ldx ObjectInstance
        lda RoomObjectLeft,x
        sec
        sbc #ROOM_LEFT_X
        lsr
        lsr
        sta ObjectX
        lda RoomObjectTop,x
        sec
        sbc #ROOM_TOP_Y
        lsr
        lsr
        lsr
        sta ObjectY

        txa
        and #7
        ldy RoomId
        cpy #BRIDGE_ROOM_ID
        beq SelectObjectGlyph
        and #1
SelectObjectGlyph
        cmp #0                  ; The room check may have overwritten the zero flag.
        beq UseFirstObjectGlyph
        lda #OBJECT_FIRST_GLYPH+9
        bne ObjectGlyphReady
UseFirstObjectGlyph
        lda #OBJECT_FIRST_GLYPH
ObjectGlyphReady
        sta ObjectGlyphBase
        jsr DrawObjectAt
        inc ObjectInstance
        dec RoomObjectsLeft
        bne DrawCachedRoomObject
        jmp FinishEquipmentFlames
DrawEngineRows
        lda #<(SCREEN+ENGINE_TOP_ROW*40)
        sta Ptr
        lda #>(SCREEN+ENGINE_TOP_ROW*40)
        sta Ptr+1
        lda #OBJECT_FIRST_GLYPH+9
        ldx #3
        jsr DrawEngineBand
        lda #OBJECT_FIRST_GLYPH
        ldx #2
        jsr DrawEngineBand
        ; ANTIC mode 4 selects COLPF3 for color 3 when bit 7 is set.
        lda #$80+OBJECT_FIRST_GLYPH+ENGINE_EXHAUST_OFFSET/8
        ldx #1
DrawEngineBand
        sta Tile
EngineBandRow
        ldy #0
EngineBandTile
        lda Tile
        sta (Ptr),y
        iny
        cpy #40
        beq EngineBandRowDone
        clc
        adc #1
        sta (Ptr),y
        iny
        adc #1
        sta (Ptr),y
        iny
        jmp EngineBandTile
EngineBandRowDone
        clc
        lda Ptr
        adc #40
        sta Ptr
        bcc EngineBandNextRow
        inc Ptr+1
EngineBandNextRow
        inc Tile
        inc Tile
        inc Tile
        dex
        bne EngineBandRow
        rts
DrawObjectAt
        lda #<SCREEN
        sta Ptr
        lda #>SCREEN
        sta Ptr+1
        ldx ObjectY
        beq ObjectRowAddressReady
ObjectRowAddressLoop
        clc
        lda Ptr
        adc #40
        sta Ptr
        bcc ObjectRowAddressNoCarry
        inc Ptr+1
ObjectRowAddressNoCarry
        dex
        bne ObjectRowAddressLoop
ObjectRowAddressReady
        clc
        lda Ptr
        adc ObjectX
        sta Ptr
        bcc ObjectDrawReady
        inc Ptr+1
ObjectDrawReady
        lda ObjectGlyphBase
        sta Tile
        lda #3
        sta ObjectRows
ObjectDrawRow
        jsr DrawObjectTileRow
        jsr DrawEquipmentEffects
        clc
        lda Ptr
        adc #40
        sta Ptr
        bcc ObjectNextRow
        inc Ptr+1
ObjectNextRow
        dec ObjectRows
        bne ObjectDrawRow
        rts
DrawObjectTileRow
        ldy #0
        lda Tile
        sta (Ptr),y
        inc Tile
        iny
        lda Tile
        sta (Ptr),y
        inc Tile
        iny
        lda Tile
        sta (Ptr),y
        inc Tile
        rts

CheckPlayerObjectCollision
        lda PlayerY
        sta ObjectActorTop
        lda PlayerHeight
        sta ObjectActorHeight
CheckPlayerObjectBounds
        lda PlayerX
        sta ObjectActorLeft
        lda #8
        sta ObjectActorWidth
        lda CurrentSlot
        jmp CheckRoomObjectCollision

DrawStatusBar
        ; Separator occupies row 18 ($92D0); the 32-line status bitmap begins at $92F8.
        lda #<$92D0
        sta Ptr
        lda #>$92D0
        sta Ptr+1
        ldy #0
        lda #$FF
StatusSeparatorFill
        sta (Ptr),y
        iny
        cpy #40
        bne StatusSeparatorFill
        clc
        lda Ptr
        adc #40
        sta Ptr
        bcc StatusBitmapClearStart
        inc Ptr+1
StatusBitmapClearStart
        ldx #32
StatusBitmapClearLine
        lda #0
        ldy #0
StatusBitmapClearByte
        sta (Ptr),y
        iny
        cpy #40
        bne StatusBitmapClearByte
        clc
        lda Ptr
        adc #40
        sta Ptr
        bcc StatusBitmapClearNext
        inc Ptr+1
StatusBitmapClearNext
        dex
        bne StatusBitmapClearLine

        jsr DrawAvatarBitmap
        lda #<StatusModulePrefix
        sta TextPtr
        lda #>StatusModulePrefix
        sta TextPtr+1
        lda #STATUS_LABEL_X
        sta TextX
        lda #0
        sta TextY
        jsr DrawMonoString
        lda RoomId
        sec
        sbc #2
        asl
        tax
        lda RoomNamePointers,x
        sta TextPtr
        lda RoomNamePointers+1,x
        sta TextPtr+1
        lda #STATUS_VALUE_X
        sta TextX
        lda #0
        sta TextY
        jsr DrawMonoString

        lda #<StatusEnergy
        sta TextPtr
        lda #>StatusEnergy
        sta TextPtr+1
        lda #STATUS_LABEL_X
        sta TextX
        lda #8
        sta TextY
        jsr DrawMonoString
        jsr DrawEnergyHearts

        lda #<StatusBiomass
        sta TextPtr
        lda #>StatusBiomass
        sta TextPtr+1
        lda #STATUS_LABEL_X
        sta TextX
        lda #STATUS_BIOMASS_Y
        sta TextY
        jsr DrawMonoString
        jsr DrawBiomassBar

        lda CurrentForm
        asl
        tax
        lda FormNamePointers,x
        sta TextPtr
        lda FormNamePointers+1,x
        sta TextPtr+1
        lda #1
        sta TextX
        lda #24
        sta TextY
        jsr DrawMonoString
        rts

DrawBiomassTint
        ldx #0
        lda PlayerBiomass
        cmp #EVOLUTION_BIOMASS_COST
        bcc WriteBiomassTint
        ldx #$FF
WriteBiomassTint
        ldy #7
WriteBiomassTintLine
        txa
        sta PLAYER0+STATUS_BIOMASS_PMG_Y,y
        and #$C0                  ; The second player covers the last two glyphs.
        sta PLAYER1+STATUS_BIOMASS_PMG_Y,y
        dey
        bpl WriteBiomassTintLine
        rts

DrawAvatarBitmap
        lda CurrentForm
        asl
        tax
        lda AvatarBitmapPointers,x
        sta SrcPtr
        lda AvatarBitmapPointers+1,x
        sta SrcPtr+1
        lda #<($92F8+STATUS_AVATAR_X)
        sta BitmapPtr
        lda #>($92F8+STATUS_AVATAR_X)
        sta BitmapPtr+1
        lda #STATUS_AVATAR_HEIGHT
        sta AvatarLinesRemaining
DrawAvatarBitmapLine
        ldy #0
        lda (SrcPtr),y
        sta (BitmapPtr),y
        iny
        lda (SrcPtr),y
        sta (BitmapPtr),y
        iny
        lda (SrcPtr),y
        sta (BitmapPtr),y
        clc
        lda SrcPtr
        adc #3
        sta SrcPtr
        bcc AvatarSourceReady
        inc SrcPtr+1
AvatarSourceReady
        clc
        lda BitmapPtr
        adc #40
        sta BitmapPtr
        bcc AvatarBitmapNext
        inc BitmapPtr+1
AvatarBitmapNext
        dec AvatarLinesRemaining
        bne DrawAvatarBitmapLine
        lda CurrentForm
        asl
        tax
        lda AvatarTintPointers,x
        sta SrcPtr
        lda AvatarTintPointers+1,x
        sta SrcPtr+1
        ldy #0
        ldx #0
DrawAvatarTintLine
        lda (SrcPtr),y
        sta PLAYER2+STATUS_AVATAR_PMG_Y,x
        iny
        lda (SrcPtr),y
        sta PLAYER3+STATUS_AVATAR_PMG_Y,x
        iny
        inx
        cpx #STATUS_AVATAR_HEIGHT
        bcc DrawAvatarTintLine
        rts

; Draw a zero-terminated string of character glyph IDs at byte X / scanline Y.
DrawMonoString
        lda #0
        sta TextColumn
MonoNextCharacter
        ldy #0
        lda (TextPtr),y
        bne MonoStringHasChar
        rts
MonoStringHasChar
        sta GlyphChar
        inc TextPtr
        bne MonoTextSourceReady
        inc TextPtr+1
MonoTextSourceReady
        lda GlyphChar
        asl
        asl
        asl
        sta FontPtr
        lda #0
        rol
        sta FontPtr+1
        clc
        lda #<MONO_FONT_DATA
        ; Add the full 16-bit glyph offset, including glyphs 32 and above.
        adc FontPtr
        sta FontPtr
        lda #>MONO_FONT_DATA
        adc FontPtr+1
        sta FontPtr+1
        lda #<$92F8
        sta BitmapPtr
        lda #>$92F8
        sta BitmapPtr+1
        ldx TextY
MonoTextYLoop
        cpx #0
        beq MonoTextYReady
        clc
        lda BitmapPtr
        adc #40
        sta BitmapPtr
        bcc MonoTextYNoCarry
        inc BitmapPtr+1
MonoTextYNoCarry
        dex
        bne MonoTextYLoop
MonoTextYReady
        clc
        lda BitmapPtr
        adc TextX
        sta BitmapPtr
        bcc MonoTextXReady
        inc BitmapPtr+1
MonoTextXReady
        clc
        lda BitmapPtr
        adc TextColumn
        sta BitmapPtr
        bcc MonoTextColumnReady
        inc BitmapPtr+1
MonoTextColumnReady
        lda #0
        sta FontRow
MonoGlyphRowLoop
        ldy FontRow
        lda (FontPtr),y
        sta GlyphByte
        ldy #0
        lda GlyphByte
        sta (BitmapPtr),y
        clc
        lda BitmapPtr
        adc #40
        sta BitmapPtr
        bcc MonoGlyphRowNoCarry
        inc BitmapPtr+1
MonoGlyphRowNoCarry
        inc FontRow
        lda FontRow
        cmp #8
        bne MonoGlyphRowLoop
        sec
        lda BitmapPtr
        sbc #$40
        sta BitmapPtr
        lda BitmapPtr+1
        sbc #$01
        sta BitmapPtr+1
        inc TextColumn
        jmp MonoNextCharacter

StatusModulePrefix
        .byte FONT_M,FONT_O,FONT_D,FONT_U,FONT_L,FONT_E,0
StatusEnergy
        .byte FONT_E,FONT_N,FONT_E,FONT_R,FONT_G,FONT_Y,0
StatusBiomass
        .byte FONT_B,FONT_I,FONT_O,FONT_M,FONT_A,FONT_S,FONT_S,0
RoomNamePointers
        .word RoomNameBridge,RoomNameCafeteria,RoomNameEngineering
        .word RoomNameArmory,RoomNameEngine,RoomNameQuarters
        .word RoomNameLab,RoomNameInfirmary,RoomNameStorage
        .word RoomNameVentilation,RoomNameReactor,RoomNameCargo
        .word RoomNameCryo,RoomNameComms
RoomNameBridge .byte FONT_B,FONT_R,FONT_I,FONT_D,FONT_G,FONT_E,0
RoomNameCafeteria .byte FONT_C,FONT_A,FONT_F,FONT_E,FONT_T,FONT_E,FONT_R,FONT_I,FONT_A,0
RoomNameEngineering .byte FONT_E,FONT_N,FONT_G,FONT_I,FONT_N,FONT_E,FONT_E,FONT_R,FONT_I,FONT_N,FONT_G,0
RoomNameArmory .byte FONT_A,FONT_R,FONT_M,FONT_O,FONT_R,FONT_Y,0
RoomNameEngine .byte FONT_E,FONT_N,FONT_G,FONT_I,FONT_N,FONT_E,0
RoomNameQuarters .byte FONT_Q,FONT_U,FONT_A,FONT_R,FONT_T,FONT_E,FONT_R,FONT_S,0
RoomNameLab .byte FONT_L,FONT_A,FONT_B,0
RoomNameInfirmary .byte FONT_I,FONT_N,FONT_F,FONT_I,FONT_R,FONT_M,FONT_A,FONT_R,FONT_Y,0
RoomNameStorage .byte FONT_S,FONT_T,FONT_O,FONT_R,FONT_A,FONT_G,FONT_E,0
RoomNameVentilation .byte FONT_V,FONT_E,FONT_N,FONT_T,FONT_I,FONT_L,FONT_A,FONT_T,FONT_I,FONT_O,FONT_N,0
RoomNameReactor .byte FONT_R,FONT_E,FONT_A,FONT_C,FONT_T,FONT_O,FONT_R,0
RoomNameCargo .byte FONT_C,FONT_A,FONT_R,FONT_G,FONT_O,0
RoomNameCryo .byte FONT_C,FONT_R,FONT_Y,FONT_O,0
RoomNameComms .byte FONT_C,FONT_O,FONT_M,FONT_M,FONT_S,0
FormNamePointers
        .word FormNameVorak,FormNameTekton,FormNameRavager,FormNameGorath
FormNameVorak .byte FONT_V,FONT_O,FONT_R,FONT_A,FONT_K,0
FormNameTekton .byte FONT_T,FONT_E,FONT_K,FONT_T,FONT_O,FONT_N,0
FormNameRavager .byte FONT_R,FONT_A,FONT_V,FONT_A,FONT_G,FONT_E,FONT_R,0
FormNameGorath .byte FONT_G,FONT_O,FONT_R,FONT_A,FONT_T,FONT_H,0
; Word table because SelectFormSprite indexes all form tables by two.
AvatarBitmapPointers
        .word AvatarBitmapVorak,AvatarBitmapTekton,AvatarBitmapRavager,AvatarBitmapGorath
AvatarTintPointers
        .word AvatarTintVorak,AvatarTintTekton,AvatarTintRavager,AvatarTintGorath
FormHeights .byte 12,16,20,24
FormBodyPointers
        .word PlayerBodyVorakRightFrame0,PlayerBodyVorakLeftFrame0,PlayerBodyVorakUpFrame0,PlayerBodyVorakDownFrame0
        .word PlayerBodyTektonRightFrame0,PlayerBodyTektonLeftFrame0,PlayerBodyTektonUpFrame0,PlayerBodyTektonDownFrame0
        .word PlayerBodyRavagerRightFrame0,PlayerBodyRavagerLeftFrame0,PlayerBodyRavagerUpFrame0,PlayerBodyRavagerDownFrame0
        .word PlayerBodyGorathRightFrame0,PlayerBodyGorathLeftFrame0,PlayerBodyGorathUpFrame0,PlayerBodyGorathDownFrame0
FormHighlightPointers
        .word PlayerHighlightVorakRightFrame0,PlayerHighlightVorakLeftFrame0,PlayerHighlightVorakUpFrame0,PlayerHighlightVorakDownFrame0
        .word PlayerHighlightTektonRightFrame0,PlayerHighlightTektonLeftFrame0,PlayerHighlightTektonUpFrame0,PlayerHighlightTektonDownFrame0
        .word PlayerHighlightRavagerRightFrame0,PlayerHighlightRavagerLeftFrame0,PlayerHighlightRavagerUpFrame0,PlayerHighlightRavagerDownFrame0
        .word PlayerHighlightGorathRightFrame0,PlayerHighlightGorathLeftFrame0,PlayerHighlightGorathUpFrame0,PlayerHighlightGorathDownFrame0

; ----------------------------------------------------------------------
; Controls and frame pacing
ReadFormKeys
        lda KBCODE
        cmp #$FF
        bne CheckFormKey
        rts
CheckFormKey
        and #$3F
        cmp #KEY_PLUS
        beq EvolveForm
        cmp #KEY_PLUS_ASCII
        beq EvolveForm
        cmp #$0B
        beq EvolveForm
        cmp #KEY_MINUS
        beq DevolveForm
        cmp #KEY_MINUS_ASCII
        beq DevolveForm
        rts
EvolveForm
        lda #$FF
        sta KBCODE
        ldx CurrentForm
        cpx #3
        bcs FormKeysDone
        lda PlayerBiomass
        cmp #EVOLUTION_BIOMASS_COST
        bcc FormKeysDone
        lda FormHeights+1,x
        sta ObjectActorHeight
        jsr FindEvolutionPosition
        bcs FormKeysDone
        lda ObjectActorTop
        sta PlayerY
        lda PlayerBiomass
        sec
        sbc #EVOLUTION_BIOMASS_COST
        sta PlayerBiomass
        ldx CurrentForm
        ; Increasing the cap by one adds Energy / OldMax before rounding.
        ; Round that increase up when energy is at least half the old cap.
        lda PlayerEnergy
        asl
        cmp FormMaxEnergy,x
        bcc EvolveNextForm
        inc PlayerEnergy
EvolveNextForm
        inx
        jmp UpdateFormHeight
DevolveForm
        lda #$FF
        sta KBCODE
        ldx CurrentForm
        beq FormKeysDone
        dex
        lda PlayerEnergy
        cmp FormMaxEnergy,x
        bcc UpdateFormHeight
        lda FormMaxEnergy,x
        sta PlayerEnergy
UpdateFormHeight
        stx CurrentForm
        lda FormHeights,x
        sta PlayerHeight
        lda #0
        sta MoveTick
        sta EggHoldPending
        lda #1
        sta FormChanged
FormKeysDone
        rts

; Return the candidate top in ObjectActorTop, with carry set if it cannot fit.
FindEvolutionPosition
        jsr GetPlayerBottomLimit
        sec
        sbc ObjectActorHeight
        cmp PlayerY
        bcc CheckEvolutionPosition
        lda PlayerY
CheckEvolutionPosition
        sta ObjectActorTop
        jsr CheckPlayerObjectBounds
        bcc EvolutionPositionDone
        ; The height increase is the most we need to lift past furniture below.
        lda PlayerY
        clc
        adc PlayerHeight
        cmp ObjectActorBottom
        bcs EvolutionPositionDone
        lda ObjectActorTop
        cmp #PLAYER_MIN_Y
        beq EvolutionPositionDone
        sbc #1
        jmp CheckEvolutionPosition
EvolutionPositionDone
        rts

ReadControls
        jsr ReadFormKeys
        lda PlayerX
        sta PreviousPlayerX
        lda PlayerY
        sta PreviousPlayerY
        lda #0
        sta RoomChanged
        lda #0
        sta Moving
        lda STICK0_HW
        sta InputState
        and #1
        bne NoUp
        lda #2
        sta Facing
        lda PlayerY
        cmp #PLAYER_MIN_Y
        bne MoveUpPixel
        jsr TryMoveUp
        jmp NoUp
MoveUpPixel
        lda #1
        sta Moving
        jsr GetMoveStep
        sta StepAmount
        lda PlayerY
        sec
        sbc StepAmount
        sta PlayerY
NoUp
        lda InputState
        and #2
        bne NoDown
        lda #3
        sta Facing
        lda PlayerY
        clc
        adc PlayerHeight
        cmp #PLAYER_BOTTOM_Y
        bcc MoveDownPixel
        jsr TryMoveDown
        jmp NoDown
MoveDownPixel
        lda #1
        sta Moving
        jsr GetMoveStep
        sta StepAmount
        lda PlayerY
        clc
        adc StepAmount
        sta PlayerY
NoDown
        lda InputState
        and #4
        bne NoLeft
        lda #1
        sta Facing
        lda PlayerX
        cmp #PLAYER_MIN_X
        bne MoveLeftPixel
        jsr TryMoveLeft
        jmp NoLeft
MoveLeftPixel
        lda #1
        sta Moving
        jsr GetMoveStep
        sta StepAmount
        lda PlayerX
        sec
        sbc StepAmount
        sta PlayerX
NoLeft
        lda InputState
        and #8
        bne NoRight
        lda #0
        sta Facing
        lda PlayerX
        cmp #PLAYER_MAX_X
        bcc MoveRightPixel
        jsr TryMoveRight
        jmp NoRight
MoveRightPixel
        lda #1
        sta Moving
        jsr GetMoveStep
        sta StepAmount
        lda PlayerX
        clc
        adc StepAmount
        sta PlayerX
NoRight
        lda RoomChanged
        bne TransitionRoom
        lda $D01F
        and #$01
        bne ControlsDone
        jsr BuildLayout
        jsr DrawCurrentRoom
        lda RoomId
        cmp #BRIDGE_ROOM_ID
        beq ControlsDone
        jsr CheckPlayerObjectCollision
        bcc ControlsDone
        lda #128
        sta PlayerX
ControlsDone
        jsr ClampPlayer
        jsr CheckPlayerObjectCollision
        bcc SkipObjectCollision
        lda PreviousPlayerX
        sta PlayerX
        lda PreviousPlayerY
        sta PlayerY
        lda #0
        sta Moving
        jsr ClampPlayer
SkipObjectCollision
        lda FormChanged
        beq ControlsReturn
        lda #0
        sta FormChanged
        jsr DrawStatusBar
        jsr DrawPlayer
ControlsReturn
        rts

TransitionRoom
        jsr FadeOutScreen
        jsr ResetRoomProjectiles
        jsr DrawCurrentRoom
        jsr ClampPlayer
        lda #0
        sta FormChanged
        jsr DrawPlayer
        jsr RenderEnemies
        jsr FinishEnemyView
        jmp FadeInScreen

; Per-frame displacement: Vorak/Ravager 2 px, Tekton 1 px, Gorath
; 2 px on four of every five movement frames (20% lower average speed).
GetMoveStep
        lda CurrentForm
        cmp #TEKTON_FORM
        beq TektonMoveStep
        cmp #3
        beq GorathMoveStep
        lda #2
        rts
TektonMoveStep
        lda #1
        rts
GorathMoveStep
        inc MoveTick
        lda MoveTick
        cmp #5
        bcc StandardMoveStep
        lda #0
        sta MoveTick
        rts
StandardMoveStep
        lda #2
        rts
; Keep the complete PMG sprite inside the rectangular room.
ClampPlayer
        lda PlayerY
        cmp #PLAYER_MIN_Y
        bcs ClampBottomCheck
        lda #PLAYER_MIN_Y
        sta PlayerY
ClampBottomCheck
        jsr GetPlayerBottomLimit
        sec
        sbc PlayerHeight
        cmp PlayerY
        bcs ClampXRange
        sta PlayerY
ClampXRange
        lda PlayerX
        cmp #PLAYER_MIN_X
        bcs ClampCheckMax
        lda #PLAYER_MIN_X
        sta PlayerX
ClampCheckMax
        cmp #PLAYER_MAX_X
        bcc ClampDone
        lda #PLAYER_MAX_X
        sta PlayerX
ClampDone
        rts
GetPlayerBottomLimit
        lda RoomId
        cmp #ENGINE_ROOM_ID
        beq EngineBottomLimit
        lda #PLAYER_BOTTOM_Y
        rts
EngineBottomLimit
        lda #ENGINE_TOP_Y
        rts
TryMoveLeft
        ; Check the creature's centre against the two door rows in PMG coordinates.
        lda PlayerHeight
        lsr
        clc
        adc PlayerY
        cmp #SIDE_DOOR_MIN_Y
        bcc MoveBlocked
        cmp #SIDE_DOOR_MAX_Y
        bcs MoveBlocked
        lda CurrentCol
        beq MoveBlocked
        dec CurrentCol
        jsr SelectCurrentRoom
        bcs RestoreLeft
        lda #1
        sta RoomChanged
        lda #1
        sta Moving
        lda #PLAYER_MAX_X
        sta PlayerX
MoveBlocked
        rts
RestoreLeft
        inc CurrentCol
        rts
TryMoveRight
        lda PlayerHeight
        lsr
        clc
        adc PlayerY
        cmp #SIDE_DOOR_MIN_Y
        bcc MoveBlocked
        cmp #SIDE_DOOR_MAX_Y
        bcs MoveBlocked
        lda CurrentCol
        cmp #4
        beq MoveBlocked
        inc CurrentCol
        jsr SelectCurrentRoom
        bcs RestoreRight
        lda #1
        sta RoomChanged
        lda #1
        sta Moving
        lda #PLAYER_MIN_X
        sta PlayerX
        rts
RestoreRight
        dec CurrentCol
        rts
TryMoveDown
        ; The limits account for the difference between the sprite's left edge and centre.
        lda PlayerX
        cmp #HORIZONTAL_DOOR_MIN_X
        bcc TryVentDown
        cmp #HORIZONTAL_DOOR_MAX_X
        bcs TryVentDown
        lda CurrentRow
        cmp #3
        beq MoveBlocked
        inc CurrentRow
        jsr SelectCurrentRoom
        bcs RestoreDown
EnterRoomFromTop
        lda #1
        sta RoomChanged
        lda #1
        sta Moving
        lda #PLAYER_MIN_Y
        sta PlayerY
        rts
RestoreDown
        dec CurrentRow
        rts
TryVentDown
        ldy #1
        jsr TryMoveVent
        bcc EnterRoomFromTop
        rts
TryMoveUp
        lda PlayerX
        cmp #HORIZONTAL_DOOR_MIN_X
        bcc TryVentUp
        cmp #HORIZONTAL_DOOR_MAX_X
        bcs TryVentUp
        lda CurrentRow
        beq MoveUpBlocked
        dec CurrentRow
        jsr SelectCurrentRoom
        bcs RestoreUp
EnterRoomFromBottom
        lda #1
        sta RoomChanged
        lda #1
        sta Moving
        lda #PLAYER_BOTTOM_Y
        sec
        sbc PlayerHeight
        sta PlayerY
        rts
RestoreUp
        inc CurrentRow
        rts
TryVentUp
        ldy #0
        jsr TryMoveVent
        bcc EnterRoomFromBottom
MoveUpBlocked
        rts

; Y selects the top (0) or bottom (1) wall. Carry clear on successful travel.
TryMoveVent
        lda CurrentForm
        bne VentBlocked
        ldx CurrentRow
        beq VentBlocked
        lda RoomId
        cmp #VENTILATION_ROOM_ID
        beq TryVentFromHub

        lda PlayerX
        cmp #VENT_PLAYER_X-2
        bcc VentBlocked
        cmp #VENT_PLAYER_X+2
        bcs VentBlocked
        lda CurrentCol
        cmp VentTargets-1,x
        bne VentBlocked
        cpx #2
        bcc TryReturnFromBottomVent
        cpy #0
        bne VentBlocked
        beq ReturnToVentHub
TryReturnFromBottomVent
        cpy #1
        bne VentBlocked
ReturnToVentHub
        txa
        and #1
        tax
        lda VentHubPlayerX,x
        sta PlayerX
        lda VentHubCol
        sta CurrentCol
        lda VentHubRow
        sta CurrentRow
        clc
        rts

TryVentFromHub
        ldx #0
        lda PlayerX
        cmp #VENT_HUB_LEFT_X-2
        bcc VentBlocked
        cmp #VENT_HUB_LEFT_X+2
        bcc VentHubSideReady
        cmp #VENT_HUB_RIGHT_X-2
        bcc VentBlocked
        cmp #VENT_HUB_RIGHT_X+2
        bcs VentBlocked
        inx
VentHubSideReady
        cpy #0
        beq VentHubTargetReady
        inx
        inx
VentHubTargetReady
        cpx #0                   ; The upper-left hub wall has no vent.
        beq VentBlocked
        lda VentTargets-1,x
        sta CurrentCol
        stx CurrentRow
        lda #VENT_PLAYER_X
        sta PlayerX
        clc
        rts
VentBlocked
        sec
        rts
WaitFrame
        lda RTCLOK
WaitForNextFrame
        cmp RTCLOK
        beq WaitForNextFrame
        rts
; ----------------------------------------------------------------------
; Display list and tables
        .align $100
DisplayList
        .byte $44
DisplayRoomAddress
        .word SCREEN
        .byte $04,$04,$04,$04,$04,$04,$04,$04
        .byte $04,$04,$04,$04,$04,$04,$04,$04
        .byte $04,$F0             ; blank row with DLI before the HUD palette split
DisplayRoomModesEnd
        .byte $4F                 ; mode 15 + LMS (bit 6), no scrolling
        .word $92D0
        .byte $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F
        .byte $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F
        .byte $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F
        .byte $0F,$0F,$0F,$0F,$0F,$0F,$0F,$8F ; 32 status scanlines
        .byte $70,$60             ; 15 blank scanlines to finish 192-line field
        .byte $41
        .word DisplayList
DisplayListEnd
        .if (DisplayList/$400) <> ((DisplayListEnd-1)/$400)
        .error 'ANTIC display list crosses a 1 KB boundary'
        .endif

RoomMap
        .byte 0,0,1,0,0
        .byte 0,2,3,4,0
        .byte 5,6,7,8,9
        .byte 10,11,12,13,14
RoomRowOffsets
        .byte 0,5,10,15
VentHubPlayerX
        .byte VENT_HUB_LEFT_X,VENT_HUB_RIGHT_X
ModulePool
        .byte 3,4,5,7,9,10,11,12,13,CRYO_ROOM_ID,COMMS_ROOM_ID
ModulePoolEnd
RoomObjectColumns
        .byte 3,8,13,22,29,34
VentHubObjectColumns
        .byte 2,7,12,24,29,34
RoomObjectRows
        .byte 1,2,1,2,11,12,13,14
Layout
        .ds ROOM_COUNT
VentTargets .ds 3                 ; Target columns for rows 1 through 3.
VentHubSlot .byte 0
VentHubRow .byte 0
VentHubCol .byte 0
CurrentSlot .byte 0
CurrentCol .byte 0
CurrentRow .byte 0
RoomId  .byte 0
Row     .byte 0
Col     .byte 0
Tile    .byte 0
Tmp     .byte 0
BodyOffset .byte 0
BodyOffsetHigh .byte 0
AnimFrame .byte 0
FrameOffset .byte 0
AnimTick .byte 0
MoveTick .byte 0
StepAmount .byte 0
Facing .byte 0
Moving .byte 0
InputState .byte 0
PlayerFireHeld .byte 0
LastPlayerY .byte 0
LastPlayerHeight .byte 12
PlayerHeight .byte 12
CurrentForm .byte 0
FormChanged .byte 0
HighlightPtr .word 0
AvatarLinesRemaining .byte 0
GlyphChar .byte 0
GlyphByte .byte 0
FontRow .byte 0
TextColumn .byte 0
DoorTop .byte 0
DoorBottom .byte 0
DoorLeft .byte 0
DoorRight .byte 0
ObjectIndex .byte 0
ObjectSlot .byte 0
ObjectGlyphBase .byte 0
ObjectX .byte 0
ObjectY .byte 0
ObjectRows .byte 0
ObjectInstance .byte 0
RoomObjectsLeft .byte 0
PreviousPlayerX .byte 0
PreviousPlayerY .byte 0
RoomChanged .byte 0
Ptr     = $80
PlayerX = $83
PlayerY = $84
SrcPtr  = $85
BitmapPtr = $87
FontPtr = $89
TextPtr = $8B
TextX = $8D
TextY = $8E
ClearScreen
        lda #<SCREEN
        sta Ptr
        lda #>SCREEN
        sta Ptr+1
        ldx #24
ClearScreenRow
        lda #0
        ldy #0
ClearScreenCol
        sta (Ptr),y
        iny
        cpy #40
        bne ClearScreenCol
        clc
        lda Ptr
        adc #40
        sta Ptr
        bcc ClearScreenNextRow
        inc Ptr+1
ClearScreenNextRow
        dex
        bne ClearScreenRow
        rts

        .if * > SCREEN
        .error 'Game code and data overlap the screen buffer'
        .endif

        org $4800
FadeOutScreen
        dec FadeLevel
        jsr WaitFadeStep
        lda FadeLevel
        bne FadeOutScreen
        rts

FadeInScreen
        ; Give the new display a frame to publish while it is still black.
        jsr WaitFrame
FadeInStep
        inc FadeLevel
        jsr WaitFadeStep
        lda FadeLevel
        cmp #FADE_MAX
        bcc FadeInStep
        rts

WaitFadeStep
        jsr WaitFrame
        jmp WaitFrame

ApplyFadePalette
        ldx FadeLevel
        cpx AppliedFadeLevel
        beq FadePaletteReady
        stx AppliedFadeLevel
        lda TitleVisible
        beq ApplyRoomFade
        lda FadeHud,x
        sta COLOR1
        sta COLOR1_HW
        rts
ApplyRoomFade
        lda FadeWall,x
        sta COLOR0
        sta COLOR0_HW
        lda FadeAccent,x
        sta COLOR1
        sta COLOR1_HW
        lda FadeFlame,x
        sta COLOR3
        sta COLOR3_HW
        lda FadeMetal,x
        sta COLOR2
        sta COLOR2_HW
        lda FadeBody,x
        sta COLPM0
        sta COLPM0_HW
        lda FadeDetail,x
        sta COLPM1
        sta COLPM1_HW
        lda FadePortrait,x
        sta COLPM2
        sta COLPM2_HW
        sta COLPM3
        sta COLPM3_HW
        lda FadeHud,x
        sta HudFadeColor
FadePaletteReady
        rts

FadeLevel .byte 0
AppliedFadeLevel .byte $FF
HudFadeColor .byte 0
FadeWall   .byte $00,$92,$92,$94,$94,$94,$96,$96
FadeAccent .byte $00,$92,$92,$94,$94,$96,$96,$98
FadeMetal  .byte $00,$92,$94,$94,$96,$98,$98,$9A
FadeFlame  .byte $00,$22,$24,$26,$28,$2A,$2C,$2E
FadeBody   .byte $00,$22,$22,$24,$24,$24,$26,$26
FadeDetail .byte $00,$42,$42,$44,$44,$46,$46,$48
FadePortrait .byte $00,$30,$30,$30,$30,$30,$30,$30
FadeHud    .byte $00,$02,$04,$06,$08,$0A,$0C,$0E

        icl 'game_over.asm'
        icl 'title_screen.asm'
        .if * > TITLE_DISPLAY_LIST_BASE
        .error 'Screen transition code overlaps the title display list'
        .endif

        org $5000
InstallIngameVbi
        ; NMI is still disabled. Save the OS deferred VBI before replacing it.
        lda VVBLKD
        sta SavedDeferredVbi
        lda VVBLKD+1
        sta SavedDeferredVbi+1
        lda #<IngameVbi
        sta VVBLKD
        lda #>IngameVbi
        sta VVBLKD+1
        rts
IngameVbi
        jsr ApplyFadePalette
        jsr AnimateRoomGlyphs
        jsr TickTechnicianRepair
        jsr TickEnemyDeaths
        jsr PublishEnemyView
        jmp (SavedDeferredVbi)
AnimateRoomGlyphs
        inc VentAnimTick
        lda VentAnimTick
        and #7
        bne RoomGlyphsReady
        lda VentAnimTick
        and #8
        tax
        ldy #0
CopyVentGlyph
        lda CharsetData+SHIP_VENT*8,x
        sta CHARSET+SHIP_VENT*8,y
        inx
        iny
        cpy #8
        bcc CopyVentGlyph
        lda EngineNozzlesActive
        bne AnimateNozzles
        lda RoomFlameActive
        beq RoomGlyphsReady
        jmp AnimateEquipmentFlames
AnimateNozzles
        ldx #ENGINE_EXHAUST_BYTES-1
        lda VentAnimTick
        and #8
        bne CopyNozzleThrust
CopyNozzleIdle
        lda ObjectENGINE_NOZZLES+ENGINE_EXHAUST_OFFSET,x
        sta CHARSET+OBJECT_FIRST_GLYPH*8+ENGINE_EXHAUST_OFFSET,x
        dex
        bpl CopyNozzleIdle
        rts
CopyNozzleThrust
        lda ObjectENGINE_NOZZLES_THRUST+ENGINE_EXHAUST_OFFSET,x
        sta CHARSET+OBJECT_FIRST_GLYPH*8+ENGINE_EXHAUST_OFFSET,x
        dex
        bpl CopyNozzleThrust
RoomGlyphsReady
        rts
VentAnimTick .byte 0
EngineNozzlesActive .byte 0
SavedDeferredVbi .word 0
        org $6000
        .if 0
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

ApplyLandingDelta
        jmp LandingDeltaCode
UnpackLandingHuman
        jmp LandingHumanCode
LandingAlienApplied .byte 0

        icl 'enemies.asm'
        icl 'projectiles.asm'
        icl 'equipment.asm'
        icl 'eggs.asm'
        icl 'technician.asm'
        icl 'story.asm'
        ; ANTIC 2 needs a 1 KB-aligned charset. Keep it outside the $8000
        ; Keep the persistent hires font above both enemy screen buffers.
        org MONO_FONT_DATA
        icl 'font.asm'
FONT_MENU_CURSOR = (*-MonoFontData)/8
        .byte $00,$40,$20,$10,$08,$10,$20,$40
        .if * > $A000
        .error 'Font data overlaps the game code'
        .endif

        org $A400
        icl 'assets.asm'
        icl 'forms.asm'
        icl 'avatars.asm'
        icl 'objects.asm'
        icl 'cryo.asm'
        icl 'infestation.asm'
        icl 'epilogue.asm'
        .if * > $C000
        .error 'Room graphics and CRYO code overlap OS ROM'
        .endif
        icl '../build/title.asm'
        icl 'combat.asm'
        icl 'medical.asm'
        icl 'enemy_death.asm'
        .if * > $5000
        .error 'Combat code overlaps the music player'
        .endif
        icl '../build/landing_graphics.asm'

        org $7448
        run Start
