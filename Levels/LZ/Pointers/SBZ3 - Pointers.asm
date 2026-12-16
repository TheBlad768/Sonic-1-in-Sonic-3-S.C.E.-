; ---------------------------------------------------------------------------
; SBZ3 (LZ4) level pointer data
; ---------------------------------------------------------------------------

		; Level init
		dc.l SBZ3_Resize							; Resize
		dc.l SBZ3_WaterResize							; Water resize
		dc.l 0									; After boss

		; Animate palette
		dc.l AnPal_LZ								; Animate palette main code
		dc.l 0									; Animate palette scripts

		; Animate tiles
		dc.l 0									; Animate tiles init
		dc.l 0									; Animate tiles main code
		dc.l -1									; Animate tiles PLC scripts

		; Level setup
		dc.l LZ1_ForegroundInit							; Foreground init
		dc.l LZ1_ForegroundEvent						; Foreground event
		dc.l LZ1_BackgroundInit							; Background init
		dc.l LZ1_BackgroundEvent						; Background event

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
		LZ_8x8_KosPM, \
		0, \
		LZ_16x16_Unc, \
		0, \
		0, \
		Chunk_table, \
		LZ_128x128_KosP, \
		SBZ3_128x128_KosP, \
		Chunk_table+$4C00, \
		SBZ3_Layout_FG_KosP, \
		0, \
		LZ_Layout_BG_Unc, \
		0, \
		0, \
		LZ_Solid_Unc, \
		0, \
		0, \
		SBZ3_Objects_Unc, \
		0, \
		0, \
		SBZ3_Rings_Unc, \
		0, \
		0, \
		PalID_SBZ3, \
		PalID_WaterSBZ3, \
		mus_SBZ, \
		TRUE

		; Floor
		dc.l AngleArray								; Angle map
		dc.l HeightMaps								; Height maps
		dc.l HeightMapsRot							; Height maps rotated

		; PLC
		dc.l PLC_LZ4_Primary							; PLC1
		dc.l PLC_LZ4_Secondary							; PLC2
		dc.l PLC_Animals_LZ1							; PLC animals

		; Level size
		dc.w 0									; Level xstart
		dc.w $15C0								; Level xend
		dc.w 0									; Level ystart
		dc.w $720								; Level yend

		; Starting water height
		dc.w $228

		; Players palette
		dc.b PalID_Sonic
		dc.b PalID_Knuckles

		; Players water palette
		dc.b PalID_WaterSonicSBZ
		dc.b PalID_WaterKnucklesSBZ

		; Players start location
		binclude "Levels/LZ/Start Location/Sonic/SBZ3.bin"
		binclude "Levels/LZ/Start Location/Knuckles/SBZ3.bin"

		; Debug Mode
	if (GameDebug)&&(~~GameDebugAlt)
		dc.l Debug_LZ1								; Debug Mode
	else
		dc.l 0									; Unused
	endif
