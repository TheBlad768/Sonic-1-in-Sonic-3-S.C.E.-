; ---------------------------------------------------------------------------
; LZ events
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================

LZ3_ForegroundInit:

		; restore wave splash object
		tst.b	(Last_star_post_hit).w						; have any starpost been hit?
		beq.s	.first								; if not, branch
		move.l	#Obj_WaveSplash,(Wave_Splash+code_addr).w			; create wave splash object

.first

.level_size	:= $800

		; set
		move.w	#.level_size-1,(Screen_Y_wrap_value).w
		move.w	#(.level_size-1)&$FFF0,(Camera_Y_pos_mask).w
		move.w	#((.level_size-1)>>(6-1))&$FFFE,(Layout_row_index_mask).w	; set layout y size: $7FF

; =============== S U B R O U T I N E =======================================

LZ1_ForegroundInit:

		; update FG
		bsr.w	Reset_FGTileOffsetPositionHScroll
		bra.w	Refresh_PlaneFullHScroll

; =============== S U B R O U T I N E =======================================

LZ1_ForegroundEvent:
		move.w	(Screen_shaking_offset).w,d0					; shake foreground
		add.w	d0,(Camera_Y_pos_copy).w

		; update FG
		bra.w	Draw_FGAsYouMove

; =============== S U B R O U T I N E =======================================

LZ1_BackgroundInit:
		bsr.s	LZ1_Deform

		; update BG
		bsr.w	Reset_BGTileOffsetPositionHScroll
		moveq	#0,d1								; Camera_X_pos_BG_copy
		bsr.w	Refresh_PlaneFullHScroll

		; deform
		bra.s	LZ1_ApplyDeformWater

; =============== S U B R O U T I N E =======================================

LZ1_BackgroundEvent:
		tst.b	(Background_event_flag).w
		bne.s	LZ1_Transition
		bsr.s	LZ1_Deform

		; update BG
		lea	(Camera_Y_pos_BG_copy).w,a6
		lea	(Camera_Y_pos_BG_rounded).w,a5
		moveq	#0,d1								; Camera_X_pos_BG_copy
		moveq	#gameplay_plane_width/block_width,d6
		bsr.w	Draw_TileRow

		; deform
		bsr.s	LZ1_ApplyDeformWater
		jmp	(ShakeScreen_Setup).w
; ---------------------------------------------------------------------------

LZ1_Transition:
		clr.b	(Background_event_flag).w
		rts

; =============== S U B R O U T I N E =======================================

LZ1_Deform:

		; yscroll
		move.w	(Camera_Y_pos_copy).w,d0					; 100% to d0 ($1000)
		move.w	(Screen_shaking_offset).w,d1					; shake data to d1
		sub.w	d1,d0
		and.w	(Screen_Y_wrap_value).w,d0					; camera limit 50% ($800)
		asr.w	d0								; get 25% ($400)
		add.w	d1,d0
		andi.w	#$3FF,d0							; size limit 25% (BG = $400 pixels)
		move.w	d0,(Camera_Y_pos_BG_copy).w					; save 25%

		; xscroll
		move.w	(Camera_X_pos_copy).w,d0					; 100% to d0 ($1000)
		asr.w	d0								; get 50% ($800)
		move.w	d0,(Camera_X_pos_BG_copy).w					; save 50.0%
		rts

; =============== S U B R O U T I N E =======================================

LZ1_ApplyDeformWater:

		; water scroll
		move.w	(Camera_Y_pos_copy).w,d0
		bmi.s	.normal								; vertical wrapping fix
		move.w	(Water_level).w,d1
		sub.w	d0,d1
		bls.s	.waterfull							; if completely underwater, only do water deformation
		cmpi.w	#screen_height,d1
		blt.s	.water

.normal

		; if water isn't showing at all, only do non-water deformation
		bra.w	PlainDeformation
; ---------------------------------------------------------------------------

.water

		; write normal scroll before meeting water position
		lea	LZ1_DeformArray(pc),a4
		lea	(Camera_X_pos_BG_copy).w,a5
		subq.w	#1,d1								; 223-1
		bsr.w	ApplyBGDeformation3
		pea	(a1)								; save H_scroll_buffer+normal position

		; foreground deformation
		lea	(H_scroll_table).w,a1						; load water buffer
		lea	LZ1_FGDeformDelta(pc),a6
		move.w	(Water_level).w,d0
		subi.w	#screen_height-2,d1
		neg.w	d1
		move.w	(Level_frame_counter).w,d2
		add.w	d0,d2
		add.w	d0,d2
		andi.w	#$1FE,d2
		adda.w	d2,a6
		move.w	(Camera_X_pos_copy).w,d6
		neg.w	d6
		bsr.w	MakeFGDeformArray
		movea.l	(sp)+,a1							; load H_scroll_buffer+normal position

		; background deformation
		lea	(H_scroll_table).w,a2						; load water buffer
		lea	LZ1_DeformArray(pc),a4
		lea	(Camera_X_pos_BG_copy).w,a5
		lea	LZ1_BGDeformDelta(pc),a6
		move.w	(Water_level).w,d0
		sub.w	(Camera_Y_pos_copy).w,d0
		add.w	(Camera_Y_pos_BG_copy).w,d0
		move.w	(Level_frame_counter).w,d2
		add.w	d0,d2
		add.w	d0,d2
		andi.w	#$1FE,d2
		adda.w	d2,a6
		bra.w	ApplyFGandBGDeformation
; ---------------------------------------------------------------------------

.waterfull

		; foreground deformation
		lea	(H_scroll_table).w,a1						; load water buffer
		lea	LZ1_FGDeformDelta(pc),a6
		move.w	#screen_height-1,d1						; set screen size
		move.w	(Level_frame_counter).w,d2
		add.w	d0,d2
		add.w	d0,d2
		andi.w	#$1FE,d2
		adda.w	d2,a6
		move.w	(Camera_X_pos_copy).w,d6
		neg.w	d6
		bsr.w	MakeFGDeformArray

		; background deformation
		lea	(H_scroll_table).w,a2						; load water buffer
		lea	LZ1_DeformArray(pc),a4
		lea	(Camera_X_pos_BG_copy).w,a5
		lea	LZ1_BGDeformDelta(pc),a6
		move.w	(Camera_Y_pos_BG_copy).w,d0
		move.w	(Level_frame_counter).w,d2
		add.w	d0,d2
		add.w	d0,d2
		andi.w	#$1FE,d2
		adda.w	d2,a6
		bra.w	ApplyFGandBGDeformation3
; ---------------------------------------------------------------------------

LZ1_DeformArray:	dc.w $7FFF	; foreground and background ; end marker

		incfile.ba	LZ1_FGDeformDelta, "Levels/LZ/Misc/LZ Scroll FG Data.bin"
		incfile.ba	LZ1_BGDeformDelta, "Levels/LZ/Misc/LZ Scroll BG Data.bin"
