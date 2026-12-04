; ---------------------------------------------------------------------------
; SBZ events
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================

SBZ3_ForegroundInit:
		st	(Disable_wall_grab).w						; disable Knuckles wall grab

; =============== S U B R O U T I N E =======================================

SBZ2_ForegroundInit:

.level_size	:= $800

		; set
		move.w	#.level_size-1,(Screen_Y_wrap_value).w
		move.w	#(.level_size-1)&$FFF0,(Camera_Y_pos_mask).w
		move.w	#((.level_size-1)>>(7-2))&$FFFC,(Layout_row_index_mask).w	; set layout y size: $7FF

		; update FG
		bsr.w	Reset_FGTileOffsetPositionHScroll
		bra.w	Refresh_PlaneFullHScroll

; =============== S U B R O U T I N E =======================================

SBZ2_ForegroundEvent:
		move.w	(Screen_shaking_offset).w,d0					; shake foreground
		add.w	d0,(Camera_Y_pos_copy).w

		; update FG
		bra.w	Draw_FGAsYouMove

; =============== S U B R O U T I N E =======================================

SBZ2_BackgroundInit:

		; set BG ypos
		move.w	(Camera_Y_pos_copy).w,d0
		move.w	d0,(Events_bg).w
		move.w	d0,(Events_bg+2).w
		bsr.s	SBZ2_Deform

		; update BG
		bsr.w	Reset_BGTileOffsetPositionHScroll
		bsr.w	Refresh_PlaneFullHScroll

		; deform
		bra.w	PlainDeformation

; =============== S U B R O U T I N E =======================================

SBZ2_BackgroundEvent:
		tst.b	(Background_event_flag).w
		bne.s	SBZ2_Transition
		bsr.s	SBZ2_Deform

		; update BG
		bsr.w	Draw_BGAsYouMove

		; deform
		bsr.w	PlainDeformation
		jmp	(ShakeScreen_Setup).w
; ---------------------------------------------------------------------------

SBZ2_Transition:
		clr.b	(Background_event_flag).w
		rts

; =============== S U B R O U T I N E =======================================

SBZ2_Deform:

		; yscroll
		lea	(Events_bg).w,a1
		move.w	(Camera_Y_pos_copy).w,d0
		move.w	(Screen_Y_wrap_value).w,d3
		addq.w	#1,d3								; wrap size
		move.w	d3,d2
		lsr.w	d2								; wrap half size
		bsr.w	Adjust_BGDuringLoop
		move.w	-(a1),d0							; 100% to d0 ($1000) ; Events_bg+2
		move.w	(Screen_shaking_offset).w,d1					; shake data to d1
		sub.w	d1,d0
		asr.w	#3,d0								; get 12.5% ($200)
		add.w	d1,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w					; save 12.5%

		; xscroll
		move.w	(Camera_X_pos_copy).w,d0					; 100% to d0 ($1000)
		asr.w	#2,d0								; get 25% ($400)
		move.w	d0,(Camera_X_pos_BG_copy).w					; save 25%
		rts
