; ---------------------------------------------------------------------------
; Object 2F - large grass-covered platforms (MZ)
; ---------------------------------------------------------------------------

; dynamic object variables

	dsset animations_addr								; pretend we're in the RAM

largegrassplatform.origX		ds.w 1						; original x-axis position (2 bytes)
largegrassplatform.origY		ds.w 1						; original y-axis position (2 bytes)
largegrassplatform.slope_ptr		ds.l 1						; solid object slope pointer (4 bytes)
largegrassplatform.yoffset		ds.w 1						; (2 bytes)
largegrassplatform.angle		ds.b 1						; (1 byte)
largegrassplatform.flag			ds.b 1						; (1 byte)

	dsreset										; stop pretending and reset the program counter

; =============== S U B R O U T I N E =======================================

LargeGrassPlatform_Data: offsetTable

		; collision angle data, frame number, platform width
		largegrassobjdata LargeGrassPlatform_Data1, 0, 128
		largegrassobjdata LargeGrassPlatform_Data3, 1, 128
		largegrassobjdata LargeGrassPlatform_Data2, 2, 64
; ---------------------------------------------------------------------------

Obj_LargeGrassPlatform:

		; init
		movem.l	ObjDat_LargeGrassPlatform(pc),d0-d3				; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.w	x_pos(a0),largegrassplatform.origX(a0)
		move.w	y_pos(a0),largegrassplatform.origY(a0)

		; set
		move.b	subtype.byte(a0),d0
		lsr.w	#2,d0
		andi.w	#$1C,d0
		lea	LargeGrassPlatform_Data(pc,d0.w),a1
		move.w	(a1)+,d0
		lea	LargeGrassPlatform_Data(pc,d0.w),a2
		move.l	a2,largegrassplatform.slope_ptr(a0)				; save ROM address
		move.b	(a1)+,mapping_frame(a0)
		move.b	(a1),width_pixels(a0)
		andi.b	#$F,subtype.byte(a0)

.action
		moveq	#7,d0
		and.b	subtype.byte(a0),d0
		beq.s	.solid								; if zero, branch
		add.w	d0,d0
		jsr	.index-2(pc,d0.w)

.solid
		moveq	#$B,d1
		add.b	width_pixels(a0),d1
		moveq	#64/2,d2							; height
		cmpi.b	#2,mapping_frame(a0)
		bne.s	.skip
		moveq	#96/2,d2							; height

.skip
		movea.l	largegrassplatform.slope_ptr(a0),a2
		move.w	x_pos(a0),d4
		jsr	(SolidObjectFullSloped).w

.draw
		moveq	#-$80,d0							; round down to nearest $80
		and.w	largegrassplatform.origX(a0),d0					; get object position
		jmp	(Sprite_CheckDelete.skipxpos).w

; =============== S U B R O U T I N E =======================================

.index
		bra.s	.type01								; 1
		bra.s	.type02								; 2
		bra.s	.type03								; 3
		bra.s	.type04								; 4
; ---------------------------------------------------------------------------

		; type05								; 5

		; check standing on the object
		moveq	#standing_mask,d0
		and.b	status(a0),d0							; is Sonic or Tails standing on the object?
		bne.s	.loc_24FA6							; if yes, branch
		tst.b	largegrassplatform.angle(a0)
		beq.s	.loc_24FB2
		subq.b	#4,largegrassplatform.angle(a0)
		bra.s	.loc_24FB2
; ---------------------------------------------------------------------------

.type01
		move.b	(Oscillating_Data).w,d0
		moveq	#$20,d1
		bra.s	.move
; ---------------------------------------------------------------------------

.type02
		move.b	(Oscillating_Data+4).w,d0
		moveq	#$30,d1
		bra.s	.move
; ---------------------------------------------------------------------------

.type03
		move.b	(Oscillating_Data+8).w,d0
		moveq	#$40,d1
		bra.s	.move
; ---------------------------------------------------------------------------

.type04
		move.b	(Oscillating_Data+$C).w,d0
		moveq	#$60,d1

.move
		btst	#3,subtype.byte(a0)
		beq.s	.loc_AFF2
		neg.w	d0
		add.w	d1,d0

.loc_AFF2
		move.w	largegrassplatform.origY(a0),d1
		sub.w	d0,d1
		move.w	d1,y_pos(a0)							; update position on y-axis
		rts									; type 00 platform doesn't move
; ---------------------------------------------------------------------------

.loc_24FA6
		cmpi.b	#$40,largegrassplatform.angle(a0)
		beq.s	.loc_24FB2
		addq.b	#4,largegrassplatform.angle(a0)

.loc_24FB2
		move.b	largegrassplatform.angle(a0),d0
		jsr	(GetSineCosine).w
		asr.w	#4,d0
		move.w	d0,largegrassplatform.yoffset(a0)
		add.w	largegrassplatform.origY(a0),d0
		move.w	d0,y_pos(a0)
		cmpi.b	#32,largegrassplatform.angle(a0)
		bne.s	.return

		; create once
		tst.b	largegrassplatform.flag(a0)
		bne.s	.return
		st	largegrassplatform.flag(a0)

		; create fire
		jsr	(Create_New_Object_3).w
		bne.s	.return
		move.l	#Obj_GrassFire,code_addr(a1)
		moveq	#-64,d0
		add.w	x_pos(a0),d0
		move.w	d0,x_pos(a1)
		move.w	y_pos(a0),y_pos(a1)
		move.w	largegrassplatform.origY(a0),d0
		addq.w	#5,d0
		move.w	d0,largegrassplatform.origY(a1)
		move.w	a0,parent3(a1)

.return
		rts

; =============== S U B R O U T I N E =======================================

; init
ObjDat_LargeGrassPlatform:	subObjMainData Obj_LargeGrassPlatform.action, bit2mask(render_flags.level), 0, 128, 0, 5, 0, 2, FALSE, Map_LargeGrassPlatform
; ---------------------------------------------------------------------------

		; data
		incfile.ba	LargeGrassPlatform_Data1, "Objects/Environ/Large Grassy Platform/Object Data/Heightmap1.bin"
		incfile.ba	LargeGrassPlatform_Data2, "Objects/Environ/Large Grassy Platform/Object Data/Heightmap2.bin"
		incfile.ba	LargeGrassPlatform_Data3, "Objects/Environ/Large Grassy Platform/Object Data/Heightmap3.bin"
; ---------------------------------------------------------------------------

		; mappings
		include "Objects/Environ/Large Grassy Platform/Object Data/Map - Large Grassy Platform.asm"
