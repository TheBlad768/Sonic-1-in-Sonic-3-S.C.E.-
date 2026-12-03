; ---------------------------------------------------------------------------
; Object 30 - large green glass blocks (MZ)
; ---------------------------------------------------------------------------

; dynamic object variables

	dsset animations_addr								; pretend we're in the RAM

glassblock.origY			ds.w 1						; original y-axis position (2 bytes)
glassblock.dist				ds.w 1						; distance block moves when switch is pressed (2 bytes)
glassblock.flag1			ds.b 1						; (1 byte)
glassblock.flag2			ds.b 1						; (1 byte)
glassblock.timer			ds.w 1						; current time remaining (2 bytes)
glassblock.timer2			ds.b 1						; (1 byte)

	dsreset										; stop pretending and reset the program counter

; =============== S U B R O U T I N E =======================================

Obj_GlassBlock:

		; init
		movem.l	ObjDat_GlassBlock(pc),d0-d3					; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.w	y_pos(a0),glassblock.origY(a0)
		move.w	#$90,glassblock.dist(a0)

		; set sub objects (block and reflector)
		move.w	#2,mainspr_childsprites(a0)					; set number of child sprites

		; sub objects
		lea	sub2_x_pos(a0),a1						; $16-$23 bytes reserved
		move.w	x_pos(a0),(a1)+							; xpos
		move.w	y_pos(a0),(a1)+							; ypos
		move.w	#2,(a1)+							; frame (reflect)
		move.w	x_pos(a0),(a1)+							; xpos
		move.w	y_pos(a0),(a1)+							; ypos
		move.w	#1,(a1)								; frame (block)
		cmpi.b	#3,subtype.byte(a0)						; is object type 0/1/2?
		blo.s	.block012							; if yes, branch
		move.w	#3,(a1)								; frame (block)
		move.b	#112/2,height_pixels(a0)

.block012
		moveq	#7,d0
		and.b	subtype.byte(a0),d0
		beq.s	.solid								; if zero, branch
		add.w	d0,d0
		move.w	Glass_TypeIndex-2(pc,d0.w),d0
		jsr	Glass_TypeIndex(pc,d0.w)

.solid
		moveq	#$B,d1
		add.b	width_pixels(a0),d1
		moveq	#0,d2
		move.b	height_pixels(a0),d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	x_pos(a0),d4
		jsr	(SolidObjectFull).w
		jmp	(Sprite_OnScreen_Test).w

; =============== S U B R O U T I N E =======================================

Glass_TypeIndex: offsetTable
		offsetTableEntry.w Glass_Type01						; 1
		offsetTableEntry.w Glass_Type02						; 2
		offsetTableEntry.w Glass_Type03						; 3
		offsetTableEntry.w Glass_Type04						; 4
; ---------------------------------------------------------------------------

Glass_Type01:
		moveq	#0,d0
		move.b	(Oscillating_Data+$10).w,d0
		moveq	#$40,d1
		bra.s	loc_B514
; ---------------------------------------------------------------------------

Glass_Type02:
		moveq	#0,d0
		move.b	(Oscillating_Data+$10).w,d0
		moveq	#$40,d1
		neg.w	d0
		add.w	d1,d0

loc_B514:
		move.w	glassblock.origY(a0),d2
		sub.w	d0,d2

		; move main object
		move.w	d2,y_pos(a0)

		; move sub object 1
		move.w	d2,sub3_y_pos(a0)

		; move sub object 2
		neg.w	d0
		add.w	d1,d0
		lsr.b	d0
		addi.w	#$20,d0
		move.w	glassblock.origY(a0),d2
		sub.w	d0,d2
		move.w	d2,sub2_y_pos(a0)
		rts
; ---------------------------------------------------------------------------

Glass_Type03:
		moveq	#standing_mask,d0
		and.b	status(a0),d0							; is Sonic or Tails standing on the object?
		bne.s	loc_B54E							; if yes, branch
		bclr	#0,glassblock.flag1(a0)
		bra.s	loc_B582
; ---------------------------------------------------------------------------

loc_B54E:
		tst.b	glassblock.flag1(a0)
		bne.s	loc_B582
		move.b	#1,glassblock.flag1(a0)
		bset	#0,glassblock.flag2(a0)
		beq.s	loc_B582
		bset	#7,glassblock.flag1(a0)
		move.w	#$10,glassblock.timer(a0)
		move.b	#$A,glassblock.timer2(a0)
		cmpi.w	#$40,glassblock.dist(a0)
		bne.s	loc_B582
		move.w	#$40,glassblock.timer(a0)

loc_B582:
		tst.b	glassblock.flag1(a0)
		bpl.s	loc_B5AA
		tst.b	glassblock.timer2(a0)
		beq.s	loc_B594
		subq.b	#1,glassblock.timer2(a0)
		bne.s	loc_B5AA

loc_B594:
		tst.w	glassblock.dist(a0)
		beq.s	loc_B5A4
		subq.w	#1,glassblock.dist(a0)
		subq.w	#1,glassblock.timer(a0)
		bne.s	loc_B5AA

loc_B5A4:
		bclr	#7,glassblock.flag1(a0)

loc_B5AA:
		move.w	glassblock.dist(a0),d0
		bra.s	loc_B5EE
; ---------------------------------------------------------------------------

Glass_Type04:
		tst.b	glassblock.flag1(a0)
		bne.s	loc_B5E0
		lea	(Level_trigger_array).w,a2
		moveq	#0,d0
		move.b	subtype.byte(a0),d0						; load object type number
		lsr.w	#4,d0								; read only the first nybble
		tst.b	(a2,d0.w)							; has switch number d0 been pressed?
		beq.s	loc_B5EA							; if not, branch
		move.b	#1,glassblock.flag1(a0)

loc_B5E0:
		tst.w	glassblock.dist(a0)
		beq.s	loc_B5EA
		subq.w	#2,glassblock.dist(a0)

loc_B5EA:
		move.w	glassblock.dist(a0),d0

loc_B5EE:
		move.w	glassblock.origY(a0),d2
		sub.w	d0,d2

		; move main object
		move.w	d2,y_pos(a0)

		; move sub object 1
		move.w	d2,sub3_y_pos(a0)

		; move sub object 2
		moveq	#0,d0
		move.b	(Oscillating_Data+$10).w,d0

	if GlassBlockReflect
		; fix ypos
		subi.w	#$10-2,d0
	else
		subi.w	#$10,d0
	endif

		sub.w	d0,d2
		move.w	d2,sub2_y_pos(a0)
		rts

; =============== S U B R O U T I N E =======================================

; init
ObjDat_GlassBlock:	subObjMainData \
				Obj_GlassBlock.block012, \
					bit2mask(render_flags.level) | \
					bit2mask(render_flags.multi_sprite), \
				0, 144, 64, 2, $300, 2, TRUE, Map_GlassBlock
; ---------------------------------------------------------------------------

		; mappings
		include "Objects/Environ/Glass Block/Object Data/Map - Glass Block.asm"
