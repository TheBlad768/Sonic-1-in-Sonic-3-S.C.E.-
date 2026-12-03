; ---------------------------------------------------------------------------
; Object 58 - giant spiked balls (SYZ)
; ---------------------------------------------------------------------------

; dynamic object variables

	dsset animations_addr								; pretend we're in the RAM

bigspikeball.origX			ds.w 1						; original x-axis position (2 bytes)
bigspikeball.origY			ds.w 1						; original y-axis position (2 bytes)
bigspikeball.radius			ds.w 1						; radius of circular (2 bytes)
bigspikeball.speed			ds.w 1						; rotation speed (2 bytes)

	dsreset										; stop pretending and reset the program counter

; =============== S U B R O U T I N E =======================================

Obj_BigSpikeBall:

		; init
		movem.l	ObjDat_BigSpikeBall(pc),d0-d3					; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.b	#collision_type.npc.hurt,collision_type(a0)			; set big spike ball collision type
		move.w	#makeWord(32/2,32/2),collision_height(a0)			; set height and width collision
		move.w	x_pos(a0),bigspikeball.origX(a0)
		move.w	y_pos(a0),bigspikeball.origY(a0)

		; subtype
		moveq	#signextendB($F0),d1						; read only the 1st digit
		and.b	subtype.byte(a0),d1						; get object type
		ext.w	d1
		asl.w	#3,d1								; multiply by 8
		move.w	d1,bigspikeball.speed(a0)					; set object speed
		move.b	status(a0),d0
		ror.b	#2,d0

		andi.b	#( \
			bit2mask(status.npc.x_flip) | \
			bit2mask(status.npc.y_flip) \
		)<<6,d0

		move.b	d0,angle(a0)
		move.b	#$50,bigspikeball.radius(a0)					; set radius of circle motion

.move

		; types
		moveq	#7,d0								; read only the 2nd digit
		and.b	subtype.byte(a0),d0						; get object type
		beq.s	.draw								; if zero, branch
		add.w	d0,d0
		jsr	.index-2(pc,d0.w)

.draw

		; draw and delete
		moveq	#-$80,d0							; round down to nearest $80
		and.w	bigspikeball.origX(a0),d0					; get object position
		jmp	(Sprite_CheckDeleteTouch3.skipxpos).w

; =============== S U B R O U T I N E =======================================

.index
		bra.s	.type01								; 1
		bra.s	.type02								; 2
; ---------------------------------------------------------------------------

		; type03								; 3
		move.w	bigspikeball.speed(a0),d0
		add.w	d0,angle(a0)
		move.b	angle(a0),d0
		jsr	(GetSineCosine).w
		move.w	bigspikeball.radius(a0),d2
		move.w	d2,d3
		muls.w	d0,d2
		swap	d2
		muls.w	d1,d3
		swap	d3
		move.w	bigspikeball.origY(a0),d0
		add.w	d2,d0
		move.w	d0,y_pos(a0)							; move object circularly
		move.w	bigspikeball.origX(a0),d1
		add.w	d3,d1
		move.w	d1,x_pos(a0)
		rts
; ---------------------------------------------------------------------------

.type01
		moveq	#0,d0
		move.b	(Oscillating_Data+$C).w,d0
		btst	#status.npc.x_flip,status(a0)
		beq.s	.noflip1
		neg.w	d0
		addi.w	#$60,d0

.noflip1
		move.w	bigspikeball.origX(a0),d1
		sub.w	d0,d1
		move.w	d1,x_pos(a0)							; move object horizontally

.type00
		rts
; ---------------------------------------------------------------------------

.type02
		moveq	#0,d0
		move.b	(Oscillating_Data+$C).w,d0
		btst	#status.npc.x_flip,status(a0)
		beq.s	.noflip2
		neg.w	d0
		addi.w	#$80,d0

.noflip2
		move.w	bigspikeball.origY(a0),d1
		sub.w	d0,d1
		move.w	d1,y_pos(a0)							; move object vertically
		rts

; =============== S U B R O U T I N E =======================================

; init
ObjDat_BigSpikeBall:		subObjMainData Obj_BigSpikeBall.move, bit2mask(render_flags.level), 0, 48, 48, 4, $396, 0, FALSE, Map_BigSpikeBall
; ---------------------------------------------------------------------------

		; mappings
		include "Objects/Environ/Big Spike Ball/Object Data/Map - Big Spike Ball.asm"
