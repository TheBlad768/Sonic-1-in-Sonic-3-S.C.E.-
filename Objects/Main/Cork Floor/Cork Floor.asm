; ---------------------------------------------------------------------------
; Cork Floor (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

	dsset animations_addr								; pretend we're in the RAM

; players
corkfloor.p1_yvel			ds.w 1						; Sonic's y velocity (2 bytes)
corkfloor.p2_yvel			ds.w 1						; Tails's y velocity (2 bytes)
corkfloor.p1_anim			ds.b 1						; Sonic's animation (1 byte)
corkfloor.p2_anim			ds.b 1						; Tails's animation (1 byte)

; main
corkfloor.bonus				ds.w 1						; bonus counter (2 bytes)
corkfloor.frag_ptr			ds.l 1						; (4 bytes)

	dsreset										; stop pretending and reset the program counter

; =============== S U B R O U T I N E =======================================

Obj_CorkFloor:

		; init
		movem.l	ObjDat_CorkFloor(pc),d0-d3					; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.l	#CorkFloor_Speeds,corkfloor.frag_ptr(a0)

		; check
		tst.b	subtype.byte(a0)
		bne.s	.solid
		move.l	#CorkFloor_Bottom,code_addr(a0)					; break from the bottom
		bra.w	CorkFloor_Bottom
; ---------------------------------------------------------------------------

.solid
		move.w	(Chain_bonus_counter).w,corkfloor.bonus(a0)			; copy chain bonus counter
		move.b	(Player_1+anim).w,corkfloor.p1_anim(a0)				; copy Sonic's animation
		move.b	(Player_2+anim).w,corkfloor.p2_anim(a0)				; copy Tails's animation

		; solid
		moveq	#$B,d1
		add.b	width_pixels(a0),d1
		moveq	#0,d2
		move.b	height_pixels(a0),d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	x_pos(a0),d4
		jsr	(SolidObjectFull).w

		; check standing
		moveq	#standing_mask,d0
		and.b	status(a0),d0							; is Sonic or Tails standing on the object?
		bne.s	.smash								; if yes, branch

.draw
		jmp	(Sprite_OnScreen_Test).w
; ---------------------------------------------------------------------------

.smash
		cmpi.b	#standing_mask,d0						; is Sonic and Tails standing on the object?
		bne.s	.checkTails							; if not, branch
		cmpi.b	#AniIDSonAni_Roll,corkfloor.p1_anim(a0)				; is Sonic rolling?
		beq.s	.checkroll							; if yes, branch
		cmpi.b	#AniIDSonAni_Roll,corkfloor.p2_anim(a0)				; is Tails rolling?
		bne.s	.draw								; if not, branch

.checkroll
		lea	(Player_1).w,a1							; a1=character
		move.b	corkfloor.p1_anim(a0),d0
		bsr.s	.checkroll2
		lea	(Player_2).w,a1							; a1=character
		move.b	corkfloor.p2_anim(a0),d0
		bsr.s	.checkroll2
		bra.s	.getbonus
; ---------------------------------------------------------------------------

.checkTails
		move.b	d0,d1
		andi.b	#p1_standing,d1
		beq.s	.getbonus2
		cmpi.b	#AniIDSonAni_Roll,corkfloor.p1_anim(a0)				; is Tails rolling?
		bne.s	.draw								; if not, branch
		lea	(Player_1).w,a1							; a1=character
		bsr.s	.setroll
		bra.s	.getbonus

; =============== S U B R O U T I N E =======================================

.checkroll2
		cmpi.b	#AniIDSonAni_Roll,d0
		bne.s	.notroll

.setroll
		bset	#status.player.rolling,status(a1)
		move.w	#bytes_to_word(28/2,14/2),y_radius(a1)				; set y_radius and x_radius
		move.b	#AniIDSonAni_Roll,anim(a1)
		move.w	#-$300,y_vel(a1)

.notroll
		bset	#status.player.in_air,status(a1)
		bclr	#status.player.on_object,status(a1)
		move.b	#PlayerID_Control,routine(a1)
		rts

; =============== S U B R O U T I N E =======================================

.getbonus2
		andi.b	#p2_standing,d0
		beq.s	.draw
		cmpi.b	#AniIDSonAni_Roll,corkfloor.p2_anim(a0)
		bne.w	.draw
		lea	(Player_2).w,a1							; a1=character
		bsr.s	.setroll

.getbonus
		move.w	corkfloor.bonus(a0),(Chain_bonus_counter).w
		andi.b	#~(standing_mask)&$FF,status(a0)

		; break
		movea.l	corkfloor.frag_ptr(a0),a4					; use fragments that move
		addq.b	#1,mapping_frame(a0)
		move.l	#.fall,code_addr(a0)
		jsr	(BreakObjectToPieces).l

		; draw score...

.fall
		tst.b	render_flags(a0)						; object visible on the screen?
		bpl.s	.delete								; if not, branch

		MoveSprite , $18							; make obj fall

		; draw
		jmp	(Draw_Sprite).w
; ---------------------------------------------------------------------------

.delete
		jmp	(Delete_Current_Object).w

; =============== S U B R O U T I N E =======================================

CorkFloor_Bottom:
		move.w	(Player_1+y_vel).w,corkfloor.p1_yvel(a0)			; copy Sonic's speed
		move.w	(Player_2+y_vel).w,corkfloor.p2_yvel(a0)			; copy Tails's speed

		; solid
		moveq	#$B,d1
		add.b	width_pixels(a0),d1
		moveq	#0,d2
		move.b	height_pixels(a0),d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	x_pos(a0),d4
		jsr	(SolidObjectFull).w

		; check bottom
		swap	d6
		andi.w	#touch_bottom_mask,d6						; are Sonic or Tails touching the bottom?
		bne.s	.smash								; if yes, branch

.draw
		jmp	(Sprite_OnScreen_Test).w
; ---------------------------------------------------------------------------

.smash
		move.b	d6,d0
		andi.b	#p1_touch_bottom,d0						; is Tails touching the bottom?
		beq.s	.checkTails							; if yes, branch

		; check player roll
		lea	(Player_1).w,a1							; a1=character
		move.w	corkfloor.p1_yvel(a0),y_vel(a1)					; set Sonic's speed
		andi.b	#p2_touch_bottom,d6
		beq.s	.break
		lea	(Player_2).w,a1							; a1=character
		move.w	corkfloor.p2_yvel(a0),y_vel(a1)					; set Tails's speed
		bra.s	.break
; ---------------------------------------------------------------------------

.checkTails
		andi.b	#p2_touch_bottom,d6
		beq.s	.draw
		lea	(Player_2).w,a1							; a1=character
		move.w	corkfloor.p2_yvel(a0),y_vel(a1)					; set Tails's speed

.break

		; clear player standing
		jsr	(Displace_PlayerOffObject).w					; release Player from object

		; break
		movea.l	corkfloor.frag_ptr(a0),a4					; CorkFloor_Speeds
		addq.b	#1,mapping_frame(a0)
		move.l	#Obj_CorkFloor.fall,code_addr(a0)
		jsr	(BreakObjectToPieces).l
		bra.w	Obj_CorkFloor.fall
; ---------------------------------------------------------------------------

CorkFloor_Speeds:

		; x-speed, y-speed
		dc.w -$100, -$200
		dc.w $100, -$200
		dc.w -$E0, -$1C0
		dc.w $E0, -$1C0
		dc.w -$C0, -$180
		dc.w $C0, -$180
		dc.w -$A0, -$140
		dc.w $A0, -$140
		dc.w -$80, -$100
		dc.w $80, -$100
		dc.w -$60,  -$C0
		dc.w $60,  -$C0

; =============== S U B R O U T I N E =======================================

; init
ObjDat_CorkFloor:	subObjMainData Obj_CorkFloor.solid, setBit(render_flags.level), 0, 80, 32, 5, 1, 2, FALSE, Map_CorkFloor
; ---------------------------------------------------------------------------

		; mappings
		include "Objects/Main/Cork Floor/Object Data/Map - Cork Floor.asm"
