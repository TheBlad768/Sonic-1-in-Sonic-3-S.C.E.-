; ---------------------------------------------------------------------------
; Final (SBZ3) level pointer data
; ---------------------------------------------------------------------------

		; Level init
		dc.l FZ_Resize								; Resize
		dc.l 0									; Water resize
		dc.l 0									; After boss

		; Animate palette
		dc.l AnPal_SBZ								; Animate palette main code
		dc.l 0									; Animate palette scripts

		; Animate tiles
		dc.l 0									; Animate tiles init
		dc.l 0									; Animate tiles main code
		dc.l -1									; Animate tiles PLC scripts

		; Level setup
		dc.l SBZ3_ForegroundInit						; Foreground init
		dc.l SBZ2_ForegroundEvent						; Foreground event
		dc.l SBZ2_BackgroundInit						; Background init
		dc.l SBZ2_BackgroundEvent						; Background event

		; Art 1st 8x8 data, 2nd 8x8 data
		; Blocks pointer, 1st 16x16 data, 2nd 16x16 data
		; Chunks pointer, 1st 128x128 data, 2nd 128x128 data
		; Layout FG pointer, 1st data, 2nd data
		; Layout BG pointer, 1st data, 2nd data
		; Solid pointer, 1st data, 2nd data
		; Objects pointer, 1st data, 2nd data
		; Rings pointer, 1st data, 2nd data
		; Palette, Water palette, Music, Water flag (disabled by default)
		levartptrs \
		SBZ_8x8_KosPM, \
		0, \
		SBZ_16x16_Unc, \
		0, \
		0, \
		Chunk_table, \
		SBZ_128x128_KosP, \
		SBZ2_128x128_KosP, \
		Chunk_table+$4500, \
		SBZ2_Layout_FG_KosP, \
		0, \
		SBZ2_Layout_BG_Unc, \
		0, \
		0, \
		SBZ_Solid_Unc, \
		0, \
		0, \
		Final_Objects_Unc, \
		0, \
		0, \
		Final_Rings_Unc, \
		0, \
		0, \
		PalID_SBZ2, \
		PalID_WaterSBZ3, \
		mus_FinalBoss

		; Floor
		dc.l AngleArray								; Angle map
		dc.l HeightMaps								; Height maps
		dc.l HeightMapsRot							; Height maps rotated

		; PLC
		dc.l PLC_SBZ3_Primary							; PLC1
		dc.l PLC_SBZ3_Secondary							; PLC2
		dc.l PLC_Animals_SBZ1							; PLC animals

		; Level size
		dc.w $2280								; Level xstart
		dc.w $2660								; Level xend
		dc.w $510								; Level ystart
		dc.w $510								; Level yend

		; Starting water height
		dc.w $1000

		; Players palette
		dc.b PalID_Sonic
		dc.b PalID_Knuckles

		; Players water palette
		dc.b PalID_WaterSonic
		dc.b PalID_WaterKnuckles

		; Players start location
		binclude "Levels/SBZ/Start Location/Sonic/Final.bin"
		binclude "Levels/SBZ/Start Location/Knuckles/Final.bin"

		; Debug Mode
	if (GameDebug)&&(~~GameDebugAlt)
		dc.l Debug_SBZ1								; Debug Mode
	else
		dc.l 0									; Unused
	endif
