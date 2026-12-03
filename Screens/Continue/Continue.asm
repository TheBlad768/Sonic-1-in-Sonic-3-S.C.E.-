; ---------------------------------------------------------------------------
; Continue
; ---------------------------------------------------------------------------

; RAM

	dsset ramaddr(Palette_cycle_counters)						; pretend we're in the RAM

Continue.countdown					ds.w 1
Continue.routine					ds.b 1
Continue.countdown_numbers				ds.b 1
Continue.countdown_update				ds.b 1

	dsreset										; stop pretending and reset the program counter

; ---------------------------------------------------------------------------

Continue_VDP: vdplistheader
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
Continue_VDP_end

; =============== S U B R O U T I N E =======================================

ContinueScreen:
		music	cmd_Stop							; stop music
		jsr	(Clear_KosPlus_Module_Queue).w					; clear KosPlusM PLCs
		ResetDMAQueue								; clear DMA queue
		jsr	(Pal_FadeToBlack).w
		disableInts
		move.l	#VInt,(V_int_addr).w
		move.l	#HInt,(H_int_addr).w
		disableDisplay
		jsr	(Clear_DisplayData).w
		lea	Continue_VDP(pc),a1
		jsr	(Load_VDP).w
		clearRAM Object_RAM, Object_RAM_end					; clear the object RAM
		clearRAM Lag_frame_count, Lag_frame_count_end				; clear variables
		clearRAM Camera_RAM, Camera_RAM_end					; clear the camera RAM
		clearRAM Oscillating_variables, Oscillating_variables_end		; clear variables

		; clear
		move.b	d0,(Water_full_screen_flag).w
		move.b	d0,(Water_flag).w
		move.b	d0,(Special_bonus_entry_flag).w
		move.b	d0,(Intro_flag).w

		; load main art
		lea	PLC_Continue(pc),a5
		jsr	(LoadPLC_Raw_KosPlusM).w

.artsize	:= (ArtUnc_TitleCardLargeText_end-ArtUnc_TitleCardLargeText)&$FFFF

		; load text art
		QueueStaticDMA ArtUnc_TitleCardLargeText,.artsize,tiles_to_bytes($347)

		; set
		move.l	#VInt_Fade,(V_int_ptr).w					; set VInt pointer

.waitplc
		st	(V_int_flag).w							; set VInt flag
		jsr	(Process_KosPlus_Queue).w
		jsr	(Wait_VSync.skip).w
		jsr	(Process_KosPlus_Module_Queue).w
		tst.w	(KosPlus_modules_left).w
		bne.s	.waitplc							; wait for KosPlusM queue to clear

		; set
		move.w	#(11*60)-1,(Demo_timer).w					; set to wait

		; load Sonic palette
		lea	(Pal_Sonic).l,a1
		lea	(Target_palette).w,a2
		jsr	(PalLoad_Line16).w

		move.w	#$222,-2(a2)							; fix black color

		; load main palette
		lea	(Pal_Continue).l,a1
		jsr	(PalLoad_Line32).w

		; load Knuckles palette
		lea	(Pal_Knuckles).l,a1
		jsr	(PalLoad_Line16).w

		move.w	#$222,-2(a2)							; fix black color...

		; load text
		lea	Credits_TextCONTINUE(pc),a1

		; VRAM shift (font pos in VRAM) ; large and small font
		move.l	#makeLong( \
		make_art_tile($347,2,TRUE), \
		make_art_tile($347,2,TRUE) \
		),d5

		bsr.w	Credits_LoadText

		; check players
		move.w	(Player_mode).w,d0
		cmpi.w	#PlayerModeID_Knuckles,d0					; is Knuckles?
		bhs.s	.main								; if yes, branch
		cmpi.w	#PlayerModeID_Sonic,d0						; is Sonic alone?
		bne.s	.notsa								; if not, branch
		move.l	#Obj_Continue_SonicAlone,(Player_1+code_addr).w			; create Sonic alone
		bra.s	.main
; ---------------------------------------------------------------------------

.notsa
		move.l	#Obj_Continue_SonicWTails,(Player_1+code_addr).w		; create Sonic and Tails
		move.l	#Obj_Continue_TailsWSonic,(Player_2+code_addr).w

.main
		move.l	#Obj_Continue_Knuckles,(Reserved_object_3+code_addr).w		; create Knuckles for Sonic and Tails

		; create countdown object
		jsr	(Create_New_Object).w
		bne.s	.notfree
		move.l	#Obj_Continue_Countdown,code_addr(a1)
		move.w	a1,(Continue.countdown).w					; save parent

		; create stars object
		jsr	(Create_New_Object_4).w
		bne.s	.notfree
		move.l	#Obj_Continue_Stars,code_addr(a1)

.notfree

		; load icons object
		bsr.w	Continue_LoadIcons
		jsr	(Process_Objects).w
		jsr	(Render_Sprites).w
		music	mus_Continue
		move.l	#Continue_LoadNumbers,(V_int_extra_ptr).w			; set VInt extra pointer
		move.l	#VInt_MenuCustom,(V_int_ptr).w					; set VInt pointer
		jsr	(Wait_VSync).w
		enableDisplay
		jsr	(Pal_FadeFromBlack).w

.loop
		st	(V_int_flag).w							; set VInt flag
		jsr	(Process_KosPlus_Queue).w
		jsr	(Wait_VSync.skip).w
		jsr	(Process_Objects).w
		jsr	(Render_Sprites).w
		jsr	(Process_KosPlus_Module_Queue).w
		move.b	(Continue.routine).w,d0						; load Continue routine
		beq.s	.loop
		subq.b	#1,d0
		beq.s	.back

		; exit to Sega screen
		move.b	#GameModeID_SegaScreen,(Game_mode).w				; set screen mode to Sega
		rts
; ---------------------------------------------------------------------------

.back
		move.b	#GameModeID_LevelScreen,(Game_mode).w				; set screen mode to Level

		; set
		move.b	#3,(Life_count).w
		move.l	#5000,(Next_extra_life_score).w

		; clear
		moveq	#0,d0
		move.w	d0,(Ring_count).w
		move.l	d0,(Timer).w
		move.l	d0,(Score).w
		subq.b	#1,(Continue_count).w						; subtract 1 from number of continue
		rts

; ---------------------------------------------------------------------------
; Countdown (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_Countdown:
		move.b	#9+1,(Continue.countdown_numbers).w				; set 10 seconds
		move.l	#.main,code_addr(a0)

.main
		move.b	(Ctrl_1_pressed).w,d0
		or.b	(Ctrl_2_pressed).w,d0
		bmi.s	.pstart								; if start was pressed, skip ahead

		; wait
		subq.w	#1,wait_timer(a0)
		bpl.s	.return
		move.w	#60-1,wait_timer(a0)

		; sub and draw numbers
		move.b	(Continue.countdown_numbers).w,d0
		subq.b	#1,d0
		bmi.s	.end
		move.b	d0,(Continue.countdown_numbers).w
		st	(Continue.countdown_update).w
		rts
; ---------------------------------------------------------------------------

.end
		move.b	#2,(Continue.routine).w
		rts
; ---------------------------------------------------------------------------

.pstart
		bset	#3,state_flags(a0)						; set "press start" flag
		move.l	#.return,code_addr(a0)

.return
		rts

; ---------------------------------------------------------------------------
; Sonic (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_SonicWTails:

		; init
		movem.l	ObjDat_Continue_SonicWTails(pc),d0-d3				; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.w	#spriteScreenPositionX((screen_width/2)-8),x_pos(a0)
		move.w	#spriteScreenPositionY((screen_height/2)+48),y_pos(a0)

.main
		movea.w	(Continue.countdown).w,a1
		btst	#3,state_flags(a1)						; is Start was pressed?
		bne.s	.pstart								; if yes, branch

		; anim
		moveq	#0,d0
		btst	#4,(V_int_run_count.byte).w					; 0 or $10
		beq.s	.setanim
		addq.b	#1,d0

.setanim
		move.b	d0,mapping_frame(a0)
		jmp	(Draw_Sprite).w
; ---------------------------------------------------------------------------

.pstart
		move.l	#.rotation,code_addr(a0)
		move.l	#Map_Sonic,mappings_addr(a0)
		move.w	#make_art_tile(ArtTile_Player_1,0,FALSE),art_tile(a0)
		clr.b	(Player_prev_frame).w
		move.b	#$5A,mapping_frame(a0)
		move.b	#6,anim_frame_timer(a0)
		bra.s	.draw
; ---------------------------------------------------------------------------

.rotation

		; wait
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	.draw
		addq.b	#6+1,anim_frame_timer(a0)

		; anim
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#2,d0								; next data
		cmpi.b	#(.aniraw_end-.aniraw),d0
		bhs.s	.setrun
		move.b	d0,anim_frame(a0)
		lea	.aniraw(pc,d0.w),a2
		move.b	(a2)+,mapping_frame(a0)
		bclr	#render_flags.x_flip,render_flags(a0)				; clear flipx
		tst.b	(a2)
		beq.s	.draw
		bset	#render_flags.x_flip,render_flags(a0)				; set flipx

.draw
		jsr	(Sonic_Load_PLC).l
		jmp	(Draw_Sprite).w
; ---------------------------------------------------------------------------

.setrun
		move.l	#.waitrun,code_addr(a0)
		move.w	#makeWord(0,1),anim(a0)
		move.w	#$600,ground_vel(a0)
		move.w	#(1<<4)-1,wait_timer(a0)					; set wait
		bra.s	.draw
; ---------------------------------------------------------------------------

.aniraw		; frame, flipx flag
		dc.b $5A, 1
		dc.b $59, 1
		dc.b $55, 0
		dc.b $56, 0
		dc.b $57, 0
.aniraw_end
; ---------------------------------------------------------------------------

.waitrun
		jsr	(Sonic_Animate).l
		subq.w	#1,wait_timer(a0)
		bmi.s	.startrun
		bra.s	.draw
; ---------------------------------------------------------------------------

.startrun
		move.l	#.run,code_addr(a0)
		bra.s	.draw
; ---------------------------------------------------------------------------

.run
		jsr	(Sonic_Animate).l
		addq.w	#6,x_pos(a0)
		cmpi.w	#spriteScreenPositionX(screen_width+32),x_pos(a0)
		bhs.s	.stoprun
		bra.s	.draw
; ---------------------------------------------------------------------------

.stoprun
		move.l	#.draw,code_addr(a0)
		bra.s	.draw

; ---------------------------------------------------------------------------
; Sonic Alone (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_SonicAlone:

		; init
		movem.l	ObjDat_Continue_SonicAlone(pc),d0-d3				; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.w	#spriteScreenPositionX(screen_width/2),x_pos(a0)
		move.w	#spriteScreenPositionY((screen_height/2)+48),y_pos(a0)

.main
		movea.w	(Continue.countdown).w,a1
		btst	#2,state_flags(a1)						; Knuckles run to the middle of the screen?
		bne.s	.setrun								; if yes, branch
		lea	AniRaw_5CBC5(pc),a1

.anim
		jsr	(Animate_RawNoSSTCheckResult).w

.draw
		jsr	(Sonic_Load_PLC).l
		jmp	(Draw_Sprite).w
; ---------------------------------------------------------------------------

.setrun
		move.l	#.waitrun,code_addr(a0)
		move.b	#$BA,mapping_frame(a0)
		move.w	#(1<<3)-1,wait_timer(a0)					; set wait
		bra.s	.draw
; ---------------------------------------------------------------------------

.waitrun
		subq.w	#1,wait_timer(a0)
		bpl.s	.draw
		move.l	#.run,code_addr(a0)
		move.b	#$21,mapping_frame(a0)
		bra.s	.draw
; ---------------------------------------------------------------------------

.run
		addq.w	#6,x_pos(a0)
		cmpi.w	#spriteScreenPositionX(screen_width+32),x_pos(a0)
		bhs.s	.stoprun
		lea	AniRaw_5CBB4(pc),a1
		bra.s	.anim
; ---------------------------------------------------------------------------

.stoprun
		move.b	#1,(Continue.routine).w						; set screen routine
		move.l	#.draw,code_addr(a0)
		bra.s	.draw

; ---------------------------------------------------------------------------
; Tails (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_TailsWSonic:

		; init
		movem.l	ObjDat_Continue_TailsWSonic(pc),d0-d3				; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.w	#spriteScreenPositionX((screen_width/2)+12),x_pos(a0)
		move.w	#spriteScreenPositionY((screen_height/2)+48),y_pos(a0)

.waitstart
		movea.w	(Continue.countdown).w,a1
		btst	#3,state_flags(a1)						; is Start was pressed?
		bne.s	.pstart								; if yes, branch

		; anim
		moveq	#5,d0
		btst	#5,(V_int_run_count.byte).w					; 0 or $20
		beq.s	.setframe
		addq.b	#1,d0

.setframe
		move.b	d0,mapping_frame(a0)
		jmp	(Draw_Sprite).w
; ---------------------------------------------------------------------------

.pstart
		move.l	#.main,code_addr(a0)
		addq.w	#4,y_pos(a0)							; fix pos

		; create tails
		move.l	#Obj_Tails_Tail,(Tails_tails+code_addr).w
		move.w	a0,(Tails_tails+parent).w

		; create fix for tails
		move.l	#Obj_Continue_Tails_tails_Fix,(Dust+code_addr).w

.main
		move.l	#.wait,code_addr(a0)
		move.l	#Map_Tails,mappings_addr(a0)

		; set priority and art_tile
		move.l	#makeLong( \
		priority_5, \
			make_art_tile(ArtTile_Player_2,0,FALSE) \
		),priority(a0)

		clr.b	(Player_prev_frame_P2).w
		move.w	#makeWord(5,0),anim(a0)						; set anim and prev_anim
		move.w	#makeWord($AD,0),mapping_frame(a0)				; set frame and clear anim_frame
		move.w	#$28-1,wait_timer(a0)						; set wait
		bra.s	.anim
; ---------------------------------------------------------------------------

.wait
		subq.w	#1,wait_timer(a0)
		bpl.s	.anim
		move.l	#.waitrun,code_addr(a0)

		; set run
		clr.b	anim(a0)
		move.w	#$600,ground_vel(a0)
		move.w	#$14-1,wait_timer(a0)						; set wait

.waitrun
		subq.w	#1,wait_timer(a0)
		bpl.s	.anim
		move.l	#.run,code_addr(a0)

.anim
		jsr	(Tails_Animate).l
		jsr	(Tails_Load_PLC).l
		jmp	(Draw_Sprite).w
; ---------------------------------------------------------------------------

.run
		addq.w	#6,x_pos(a0)
		cmpi.w	#spriteScreenPositionX(screen_width+32),x_pos(a0)
		blo.s	.anim
		move.b	#1,(Continue.routine).w						; set screen routine
		bra.s	.anim

; ---------------------------------------------------------------------------
; Tails tails fix (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_Tails_tails_Fix:
		bclr	#2,(Tails_tails+render_flags).w
		jmp	(Delete_Current_Object).w

; ---------------------------------------------------------------------------
; Knuckles (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_Knuckles:

		; check
		cmpi.w	#PlayerModeID_Knuckles,(Player_mode).w				; is Knuckles?
		bhs.s	.setKnux							; if yes, branch

		; for Sonic and Tails
		move.w	#spriteScreenPositionX(-64),x_pos(a0)
		move.w	#spriteScreenPositionX((screen_height/2)+48),y_pos(a0)

		; next
		move.l	#.main,code_addr(a0)
		bra.s	.main
; ---------------------------------------------------------------------------

.setKnux

		; init
		movem.l	ObjDat_Continue_Knuckles(pc),d0-d3				; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.w	#spriteScreenPositionX((screen_width/2)-4),x_pos(a0)
		move.w	#spriteScreenPositionY((screen_height/2)+48),y_pos(a0)

.waitstart
		move.w	#$2F,wait_timer(a0)						; set wait
		movea.w	(Continue.countdown).w,a1
		btst	#3,state_flags(a1)						; is Start was pressed?
		beq.s	.wait								; if not, branch
		move.l	#.wait,code_addr(a0)

		; create egg robo
		jsr	(Create_New_Object).w
		bne.s	.wait
		move.l	#Obj_Continue_EggRobo,code_addr(a1)

.wait
		subq.w	#1,wait_timer(a0)
		bpl.s	.anim
		move.l	#.main,code_addr(a0)

.anim
		lea	AniRaw_5CBC0(pc),a1
		jsr	(Animate_RawNoSST).w
		jmp	(Draw_Sprite).w
; ---------------------------------------------------------------------------

.main
		movem.l	ObjDat_Continue_Knuckles2(pc),d0-d3				; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.b	#7,mapping_frame(a0)
		clr.b	anim_frame_timer(a0)
		clr.b	anim_frame(a0)
		bra.s	.draw
; ---------------------------------------------------------------------------

.waitstart2
		movea.w	(Continue.countdown).w,a1
		btst	#3,state_flags(a1)						; is Start was pressed?
		bne.s	.pstart								; if yes, branch

.draw
		bsr.s	Knuckles_Load_PLC_Continue
		jmp	(Draw_Sprite).w
; ---------------------------------------------------------------------------

.pstart
		move.l	#.run,code_addr(a0)

.run
		move.w	x_pos(a0),d0
		addq.w	#6,d0
		move.w	d0,x_pos(a0)
		movea.w	(Continue.countdown).w,a1
		cmpi.w	#spriteScreenPositionX(screen_width/2),d0
		blo.s	.checkpos
		bset	#2,state_flags(a1)						; set Knuckles in the middle of the screen flag

.checkpos
		cmpi.w	#spriteScreenPositionX(screen_width+32),d0
		bhs.s	.stoprun
		lea	AniRaw_5CBB4(pc),a1
		jsr	(Animate_RawNoSSTCheckResult).w
		bra.s	.draw
; ---------------------------------------------------------------------------

.stoprun
		move.l	#.draw,code_addr(a0)
		cmpi.w	#PlayerModeID_Knuckles,(Player_mode).w				; is Knuckles?
		blo.s	.draw								; if not, branch
		move.b	#1,(Continue.routine).w						; set screen routine
		bra.s	.draw

; ---------------------------------------------------------------------------
; Knuckles (DPLC)
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================

Knuckles_Load_PLC_Continue:
		moveq	#0,d0
		move.b	mapping_frame(a0),d0						; get the frame number
		cmp.b	ros_prev_frame(a0),d0						; if frame number remains the same as before, don't do anything
		beq.s	.return
		move.b	d0,ros_prev_frame(a0)

		; load
		add.w	d0,d0
		lea	(DPLC_Knuckles).l,a2
		adda.w	(a2,d0.w),a2
		move.w	(a2)+,d5
		subq.w	#1,d5
		bmi.s	.return
		move.w	#tiles_to_bytes(ArtTile_CutsceneKnuckles),d4
		move.l	#dmaSource(ArtUnc_Knuckles),d6

.readentry
		moveq	#0,d1
		move.w	(a2)+,d1
		move.w	d1,d3
		move.w	d3,-(sp)
		move.b	(sp)+,d3
		andi.w	#$F0,d3
		addi.w	#$10,d3
		andi.w	#$FFF,d1
		lsl.l	#4,d1
		add.l	d6,d1
		move.w	d4,d2
		add.w	d3,d4
		add.w	d3,d4
		jsr	(Add_To_DMA_Queue).w
		dbf	d5,.readentry

.return
		rts

; ---------------------------------------------------------------------------
; Egg Robo (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_EggRobo:

		; init
		lea	ObjDat_919A6(pc),a1
		jsr	(SetUp_ObjAttributes).w
		move.b	#render_flags.y_flip,render_flags(a0)				; flipx
		move.l	#.main,code_addr(a0)
		move.w	#spriteScreenPositionX(-32),x_pos(a0)
		move.w	#spriteScreenPositionY(screen_height/2),y_pos(a0)
		move.w	#$600,x_vel(a0)
		jsr	(Swing_Setup1).w
		lea	Child1_EggRobo_Misc(pc),a2
		jsr	(CreateChild1_Normal).w

		; load egg robo badnik art
		QueueKosPlusModule	ArtKosPlusM_EggRoboBadnik, $500, 1
; ---------------------------------------------------------------------------

.main
		jsr	(Swing_UpAndDown).w
		jsr	(MoveSprite2).w
		pea	(Draw_Sprite).w

		; anim
		moveq	#1,d0
		btst	#0,(V_int_run_count.byte).w					; 0 or 1
		beq.s	.skip
		moveq	#3,d0

.skip
		move.b	d0,mapping_frame(a0)
		rts

; ---------------------------------------------------------------------------
; Egg Robo legs (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_EggRobo_Legs:

		; init
		lea	ObjDat3_919BE(pc),a1
		jsr	(SetUp_ObjAttributes3).w
		move.l	#.main,code_addr(a0)

		; check
		movea.w	parent3(a0),a1							; a1=parent object
		btst	#render_flags.level,render_flags(a1)				; is parent uses screen coordinates flag?
		bne.s	.main								; if yes, branch
		bclr	#render_flags.level,render_flags(a0)				; clear screen coordinates flag

.main
		jsr	(Refresh_ChildPositionAdjusted).w
		moveq	#6,d0
		move.w	y_vel(a1),d1
		bmi.s	.setframe
		moveq	#5,d0
		cmpi.w	#$20,d1
		blo.s	.setframe
		moveq	#4,d0

.setframe
		move.b	d0,mapping_frame(a0)
		jmp	(Child_Draw_Sprite).w

; ---------------------------------------------------------------------------
; Egg Robo gun (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_EggRobo_Gun:

		; init
		lea	ObjDat3_919C4(pc),a1
		jsr	(SetUp_ObjAttributes3).w
		move.l	#.main,code_addr(a0)

		; check
		movea.w	parent3(a0),a1							; a1=parent object
		btst	#render_flags.level,render_flags(a1)				; is parent uses screen coordinates flag?
		bne.s	.main								; if yes, branch
		bclr	#render_flags.level,render_flags(a0)				; clear screen coordinates flag

.main
		jsr	(Refresh_ChildPositionAdjusted).w
		jmp	(Child_Draw_Sprite).w

; ---------------------------------------------------------------------------
; Stars (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_Stars:

		; init
		movem.l	ObjDat_Continue_Stars(pc),d0-d3					; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object
		move.b	#7,mapping_frame(a0)
		move.w	#spriteScreenPositionX(screen_width/2),x_pos(a0)
		move.w	#spriteScreenPositionY((screen_height/2)+5),y_pos(a0)

		; draw
		jmp	(Draw_Sprite).w

; ---------------------------------------------------------------------------
; Load icons
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================

Continue_LoadIcons:
		moveq	#0,d6
		move.b	(Continue_count).w,d6
		beq.s	.return
		cmpi.b	#9,d6
		blo.s	.create
		moveq	#9,d6								; create 9 icons (max)

.create
		subq.w	#1,d6								; fix dbf
		moveq	#0,d2
		jsr	(Create_New_Object).w
		bne.s	.return

.loop
		move.l	#Obj_Continue_Icons,code_addr(a1)
		move.w	d2,subtype(a1)
		addq.w	#2,d2

		; create next object
		jsr	(Create_New_Object_4).w						; find next free object slot
		dbne	d6,.loop

.return
		rts

; ---------------------------------------------------------------------------
; Tails tails icons (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_Tails_tails_Icons:

		; init
		movem.l	ObjDat_Continue_Tails_tails_Icons(pc),d0-d3			; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object

.main
		lea	AniRaw_5CBBB(pc),a1
		jsr	(Animate_RawNoSST).w
		jmp	(Draw_Sprite).w

; ---------------------------------------------------------------------------
; Icons (Object)
; ---------------------------------------------------------------------------

; dynamic object variables

; =============== S U B R O U T I N E =======================================

Obj_Continue_Icons:

		; init
		movem.l	ObjDat_Continue_Icons(pc),d0-d3					; copy data to d0-d3
		movem.l	d0-d3,code_addr(a0)						; set data from d0-d3 to current object

		; check
		cmpi.w	#PlayerModeID_Knuckles,(Player_mode).w
		blo.s	.notKnux
		ori.w	#palette_line_3,art_tile(a0)					; for Knuckles

.notKnux
		bsr.s	Continue_Icons_GetPos
		move.w	#spriteScreenPositionY((screen_height/2)-24),y_pos(a0)
		bsr.s	Continue_Icons_LoadAnim

.main
		moveq	#0,d0
		btst	#4,(V_int_run_count.byte).w					; 0 or $10
		beq.s	.skip
		addq.w	#1,d0

.skip
		movea.l	animations_addr(a0),a1
		move.b	(a1,d0.w),mapping_frame(a0)
		jmp	(Draw_Sprite).w

; =============== S U B R O U T I N E =======================================

Continue_Icons_GetPos:
		move.w	subtype(a0),d0
		move.w	.xpos(pc,d0.w),x_pos(a0)
		rts
; ---------------------------------------------------------------------------

.xpos
		dc.w spriteScreenPositionXCentered(0)		; 1
		dc.w spriteScreenPositionXCentered((16*1)+8)	; 2
		dc.w spriteScreenPositionXCentered((-16*2)+8)	; 3
		dc.w spriteScreenPositionXCentered(16*3)	; 4
		dc.w spriteScreenPositionXCentered(-16*3)	; 5
		dc.w spriteScreenPositionXCentered((16*4)+8)	; 6
		dc.w spriteScreenPositionXCentered((-16*5)+8)	; 7
		dc.w spriteScreenPositionXCentered(16*6)	; 8
		dc.w spriteScreenPositionXCentered(-16*6)	; 9

; =============== S U B R O U T I N E =======================================

Continue_Icons_LoadAnim:
		move.w	(Player_mode).w,d4
		cmpi.w	#PlayerModeID_Tails,d4						; is Tails?
		bne.s	.notTails							; if not, branch

		; create tails tails icons
		lea	Child6_Continue_Tails_tails_Icons(pc),a2
		jsr	(CreateChild6_Simple).w

.notTails
		add.w	d4,d4
		add.w	d4,d4
		move.l	.index(pc,d4.w),animations_addr(a0)
		rts
; ---------------------------------------------------------------------------

.index
		dc.l byte_5CBAE		; 0 (Sonic and Tails)
		dc.l byte_5CBAE		; 1 (Sonic)
		dc.l byte_5CBB0		; 2 (Tails)
		dc.l byte_5CBB2		; 3 (Knuckles)
		dc.l byte_5CBB2		; 4 (Knuckles and Tails)

byte_5CBAE:	dc.b 0, 1		; frames
byte_5CBB0:	dc.b 2, 3
byte_5CBB2:	dc.b 7, 8

; ---------------------------------------------------------------------------
; Load numbers (VInt)
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================

Continue_LoadNumbers:
		tst.b	(Continue.countdown_update).w					; does the numbers need updating?
		beq.s	.return								; if not, branch
		clr.b	(Continue.countdown_update).w

		; get countdown numbers
		move.b	(Continue.countdown_numbers).w,d0
		move.b	d0,d1								; copy numbers

		; calc left number (0)
		andi.w	#$F0,d0
		addq.w	#1,d0								; VRAM shift (numbers pos in VRAM)
		move.w	d0,d2
		swap	d0
		move.w	d2,d0
		addq.w	#1,d0								; next tile

		; calc right number (9)
		andi.w	#$F,d1
		add.w	d1,d1
		addq.w	#1,d1								; VRAM shift (numbers pos in VRAM)
		move.w	d1,d2
		swap	d1
		move.w	d2,d1
		addq.w	#1,d1								; next tile
		move.w	#regAutoIncr($80),VDP_control_port-VDP_control_port(a5)		; VRAM increment at $80 bytes (draw tiles vertically)

		; row increment value
		move.l	#vdpCommDelta( \
		planeLoc(64,1,0) \
		),d4

		; draw numbers
		locVRAM	(VRAM_Plane_A_Name_Table+$726),d2
		move.l	d2,VDP_control_port-VDP_control_port(a5)			; set pos
		move.l	d0,VDP_data_port-VDP_data_port(a6)				; left number
		add.l	d4,d2								; next pos
		move.l	d2,VDP_control_port-VDP_control_port(a5)			; set pos
		move.l	d1,VDP_data_port-VDP_data_port(a6)				; right number

		; exit
		move.w	#regAutoIncr(2),VDP_control_port-VDP_control_port(a5)		; VRAM increment at 2 bytes (draw tiles horizontally)

.return
		rts

; =============== S U B R O U T I N E =======================================

; init
ObjDat_Continue_SonicWTails:			subObjMainData Obj_Continue_SonicWTails.main, 0, 0, 40, 24, 5, $8C, 0, FALSE, Map_ContinueSprites
ObjDat_Continue_SonicAlone:			subObjMainData Obj_Continue_SonicAlone.main, 0, 0, 40, 24, 5, ArtTile_Player_1, 0, FALSE, Map_Sonic
ObjDat_Continue_TailsWSonic:			subObjMainData Obj_Continue_TailsWSonic.waitstart, 0, 0, 40, 32, 4, $8C, 0, FALSE, Map_ContinueSprites
ObjDat_Continue_Knuckles:			subObjMainData Obj_Continue_Knuckles.waitstart, 0, 0, 48, 32, 4, $8C, 3, FALSE, Map_ContinueSprites
ObjDat_Continue_Knuckles2:			subObjMainData Obj_Continue_Knuckles.waitstart2, 0, 0, 96, 64, 1, ArtTile_CutsceneKnuckles, 3, FALSE, Map_Knuckles
ObjDat_919A6:					subObjData Map_EggRoboBadnik, $500, 0, TRUE, 48, 40, 5, 1, collision_type.npc.none, 0, 0
ObjDat3_919BE:					subObjData FALSE, FALSE, 0, FALSE, 32, 24, 5, 6, collision_type.npc.none, 0, 0
ObjDat3_919C4:					subObjData FALSE, FALSE, 0, FALSE, 24, 32, 5, 2, collision_type.npc.none, 0, 0
ObjDat3_919CA:					subObjData FALSE, FALSE, 0, FALSE, 8, 64, 5, 7, collision_type.npc.none, 0, 0
ObjDat_Continue_Stars:				subObjMainData Draw_Sprite, 0, 0, 16, 16, 7, $8C, 1, FALSE, Map_ContinueSprites
ObjDat_Continue_Tails_tails_Icons:		subObjMainData Obj_Continue_Tails_tails_Icons.main, 0, 0, 16, 16, 5, $D9, 0, FALSE, Map_ContinueIcons
ObjDat_Continue_Icons:				subObjMainData Obj_Continue_Icons.main, 0, 0, 16, 16, 7, $D9, 0, FALSE, Map_ContinueIcons

Child6_Continue_Tails_tails_Icons:
		dc.w 1-1
		dc.l Obj_Continue_Tails_tails_Icons
Child1_EggRobo_Misc:
		dc.w 2-1
		dc.l Obj_Continue_EggRobo_Legs
		dc.b -12, 28
		dc.l Obj_Continue_EggRobo_Gun
		dc.b -28, -4

AniRaw_5CBB4:	dc.b 2, $21, $22, $23, $24, arfIndex, arfEnd
AniRaw_5CBBB:	dc.b 8, 4, 5, 6, arfEnd
AniRaw_5CBC0:	dc.b $B, 2, 2, 4, arfEnd
AniRaw_5CBC5:	dc.b $B, $BD, $BE, arfIndex, arfEnd
	even

Credits_TextCONTINUE:
		creditstr $F292, "C O N T I N U E"
		creditstr_end								; end marker

PLC_Continue: plrlistheader
		plreq 1, ArtKosPlusM_ContinueDigits
		plreq $8C, ArtKosPlusM_ContinueSprites
		plreq $D9, ArtKosPlusM_ContinueIcons
		plrlistend								; end marker
; ---------------------------------------------------------------------------

		; mappings
		include "Screens/Continue/Object Data/Map - Player Sprites.asm"
		include "Screens/Continue/Object Data/Map - Player Icons.asm"
		include "Screens/Continue/Object Data/Map - Egg Robo Badnik.asm"
