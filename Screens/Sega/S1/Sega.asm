; ---------------------------------------------------------------------------
; Sega
; ---------------------------------------------------------------------------

Sega_VDP: vdplistheader
		dc.w regMode1(HINT_OFF|HVLATCH_OFF)					; disable HInt, HV counter, 8-color mode
		dc.w regPlaneA(VRAM_Plane_A_Name_Table)					; set foreground nametable address
		dc.w regWindow(VRAM_Plane_B_Name_Table)					; set window nametable address
		dc.w regPlaneB(VRAM_Plane_B_Name_Table)					; set background nametable address
		dc.w regBGColor(0,0)							; set background color (line 0; color 0)
		dc.w regMode3(EXINT_OFF|VSCROLL_FULL|HSCROLL_FULL)			; set full-screen vertical and horizontal scrolling
		dc.w regMode4(MODE_H40|SHADOWHILITE_OFF|INTERLACE_OFF)			; set 40cell screen size, no interlacing, no s/h
		dc.w regPlaneSize(64,32)						; set 64x32 cell nametable area (512x256)
		dc.w regWindowHLoc(DOCK_LEFT,0)						; set window H position at default
		dc.w regWindowVLoc(DOCK_TOP,0)						; set window V position at default
Sega_VDP_end

; =============== S U B R O U T I N E =======================================

SegaScreen:
		music	cmd_Stop							; stop music
		jsr	(Clear_KosPlus_Module_Queue).w					; clear KosPlusM PLCs
		ResetDMAQueue								; clear DMA queue
		jsr	(Pal_FadeToBlack).w
		disableInts
		move.l	#VInt,(V_int_addr).w
		move.l	#HInt,(H_int_addr).w
		disableDisplay
		jsr	(Clear_DisplayData).w
		lea	Sega_VDP(pc),a1
		jsr	(Load_VDP).w
		jsr	(Clear_Palette).w
		clearRAM Object_RAM, Object_RAM_end					; clear the object RAM
		clearRAM Lag_frame_count, Lag_frame_count_end				; clear variables
		clearRAM Camera_RAM, Camera_RAM_end					; clear the camera RAM
		clearRAM Oscillating_variables, Oscillating_variables_end		; clear variables

		; clear
		move.b	d0,(Water_full_screen_flag).w
		move.b	d0,(Water_flag).w
		move.b	d0,(HUD_RAM.status).w
		move.b	d0,(Extra_life_flags).w						; reset extra life ring flag
		move.b	d0,(Update_HUD_timer).w						; clear time counter update flag
		move.b	d0,(Last_star_post_hit).w
		move.b	d0,(Special_bonus_entry_flag).w
		move.b	d0,(Intro_flag).w
		move.b	d0,(Debug_mode_flag).w
		move.b	d0,(Demo_mode_flag).w
		move.b	d0,(SBZ2_player_roll).w
		move.b	d0,(Japan_credits_flag).w

		; load main art
		QueueKosPlusModule	ArtKosPlusM_Sega, 0

		; load main mapping
		EniDecomp	MapEni_Sega, RAM_start, 0, 0, FALSE			; decompress Enigma mappings

		; check console region
		tst.b	(Graphics_flags).w
		bmi.s	.skipTM
		lea	$A40(a1),a2
		lea	$4DA(a1),a3
		move.l	(a2)+,(a3)+							; remove the TM from the Sega logo if on a japan console
		move.w	(a2)+,(a3)+
		lea	$50-6(a3),a3
		move.l	(a2)+,(a3)+
		move.w	(a2)+,(a3)+

.skipTM
		copyTilemap	VRAM_Plane_B_Name_Table+$510, 192, 64
		copyTilemap	VRAM_Plane_A_Name_Table

		; init palette
		lea	(Palette_cycle_counters+2).w,a0
		move.w	#-(5*2),(a0)+
		move.l	#PalCycle_Sega,(a0)

		; load palette

	if SegaScreenFade
		lea	(Target_palette).w,a1
	else
		lea	(Normal_palette).w,a1
	endif

		move.l	#makeLong(cWhite,cWhite),d0
		moveq	#bytesToXcnt(64,(2*4)),d1

.lpal

	rept 4
		move.l	d0,(a1)+
	endr

		dbf	d1,.lpal

		; set
		move.l	#VInt_Fade,(V_int_ptr).w					; set VInt pointer

.waitplc
		st	(V_int_flag).w							; set VInt flag
		jsr	(Process_KosPlus_Queue).w
		jsr	(Wait_VSync.skip).w
		jsr	(Process_KosPlus_Module_Queue).w
		tst.w	(KosPlus_modules_left).w
		bne.s	.waitplc							; wait for KosPlusM queue to clear

		; next
		move.l	#VInt_Main,(V_int_ptr).w					; set VInt pointer
		jsr	(Wait_VSync).w
		enableDisplay

	if SegaScreenFade
		jsr	(Pal_FadeFromBlack).w
	endif

.anipal
		jsr	(Wait_VSync).w

		; palette cycle process
		movea.l	(Palette_cycle_counters+4).w,a0
		jsr	(a0)

		; check done
		bne.s	.anipal

		; next
		jsr	(Wait_VSync).w
		music	cmd_SegaSound							; play SEGA sound

		; set
		move.l	#VInt_Sega,(V_int_ptr).w					; set VInt pointer
		move.w	#3*60,(Demo_timer).w						; set to wait for 3 seconds

.loop
		jsr	(Wait_VSync).w

		; check exit
		tst.b	(Ctrl_1_pressed).w
		bmi.s	.exit								; if start was pressed, skip ahead
		tst.w	(Demo_timer).w
		bne.s	.loop

.exit
		music	cmd_StopSega							; stop SEGA sound

		; wait stop SEGA sound
		move.l	#VInt_Main,(V_int_ptr).w					; set VInt pointer
		jsr	(Wait_VSync).w

		; credits cheat
		moveq	#btnDir+btnABC,d0						; don't check Start
		and.b	(Ctrl_1_held).w,d0
		cmpi.b	#btnAC,d0							; is button A and C held?
		seq	(Japan_credits_flag).w						; if yes, set flag

		; exit
		move.b	#GameModeID_TitleScreen,(Game_mode).w				; set screen mode to Title Screen
		rts

; ---------------------------------------------------------------------------
; Palette cycling routine - Sega logo
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================

PalCycle_Sega:
		lea	(Palette_cycle_counters).w,a0

		; get
		lea	(Pal_AniSega2_1).l,a1
		lea	(Normal_palette_line_2).w,a2
		moveq	#6-1,d1
		move.w	2(a0),d0

.find
		bpl.s	.found
		addq.w	#2,a1
		subq.w	#1,d1
		addq.w	#2,d0
		bra.s	.find
; ---------------------------------------------------------------------------

.found
		move.w	d0,d2
		andi.w	#$1E,d2
		bne.s	.skip
		addq.w	#2,d0

.skip
		cmpi.w	#$30*2,d0
		bhs.s	.skip2
		move.w	(a1)+,(a2,d0.w)

.skip2
		addq.w	#2,d0
		dbf	d1,.found

		; set
		move.w	2(a0),d0
		addq.w	#2,d0
		move.w	d0,d2
		andi.w	#$1E,d2
		bne.s	.skip3
		addq.w	#2,d0

.skip3
		cmpi.w	#($30*2)+2+2,d0
		blt.s	.skip4
		move.b	#4,(a0)								; decrement timer
		move.l	#PalCycle_Sega2,4(a0)
		moveq	#-12,d0

.skip4
		move.w	d0,2(a0)

.ndone

		; set not done flag
		moveq	#1,d0
		rts

; =============== S U B R O U T I N E =======================================

PalCycle_Sega2:
		lea	(Palette_cycle_counters).w,a0

		; check
		subq.b	#1,(a0)								; decrement timer
		bpl.s	PalCycle_Sega.ndone						; if time remains, branch
		addq.b	#4+1,(a0)							; reset timer to 4 frames

		; check
		move.w	2(a0),d0
		addi.w	#12,d0
		cmpi.w	#12*4,d0
		blo.s	.set

		; set done flag
		moveq	#0,d0
		rts
; ---------------------------------------------------------------------------

.set
		move.w	d0,2(a0)

		; set
		lea	(Pal_AniSega2_2).l,a1
		adda.w	d0,a1
		lea	(Normal_palette_line_1+4).w,a2
		move.l	(a1)+,(a2)+
		move.l	(a1)+,(a2)+
		move.w	(a1)+,(a2)
		move.w	(a1),d0

		; set
		lea	(Normal_palette_line_2+2).w,a2

	rept 2

		rept 15
			move.w  d0,(a2)+
		endr

		addq.w  #2,a2
	endr

	; last
	rept 15
		move.w  d0,(a2)+
	endr

		; set not done flag
		moveq	#1,d0
		rts
