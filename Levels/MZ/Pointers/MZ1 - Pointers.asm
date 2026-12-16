; ---------------------------------------------------------------------------
; MZ1 level pointer data
; ---------------------------------------------------------------------------

		; Level init
		dc.l MZ1_Resize								; Resize
		dc.l 0									; Water resize
		dc.l 0									; After boss

		; Animate palette
		dc.l 0									; Animate palette main code
		dc.l 0									; Animate palette scripts

		; Animate tiles
		dc.l 0									; Animate tiles init
		dc.l AnimateTiles_MZ							; Animate tiles main code
		dc.l AniPLC_MZ								; Animate tiles PLC scripts

		; Level setup
		dc.l MZ1_ForegroundInit							; Foreground init
		dc.l Draw_FGAsYouMove							; Foreground event
		dc.l MZ1_BackgroundInit							; Background init
		dc.l MZ1_BackgroundEvent						; Background event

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
		MZ_8x8_KosPM, \
		0, \
		MZ_16x16_Unc, \
		0, \
		0, \
		Chunk_table, \
		MZ_128x128_KosP, \
		MZ1_128x128_KosP, \
		Chunk_table+$3F00, \
		MZ1_Layout_FG_KosP, \
		0, \
		MZ1_Layout_BG_Unc, \
		0, \
		0, \
		MZ_Solid_Unc, \
		0, \
		0, \
		MZ1_Objects_Unc, \
		0, \
		0, \
		MZ1_Rings_Unc, \
		0, \
		0, \
		PalID_MZ, \
		PalID_WaterMZ, \
		mus_MZ

		; Floor
		dc.l AngleArray								; Angle map
		dc.l HeightMaps								; Height maps
		dc.l HeightMapsRot							; Height maps rotated

		; PLC
		dc.l PLC_MZ1_Primary							; PLC1
		dc.l PLC_MZ1_Secondary							; PLC2
		dc.l PLC_Animals_MZ1							; PLC animals

		; Level size
		dc.w 0									; Level xstart
		dc.w $19BF								; Level xend
		dc.w 0									; Level ystart
		dc.w $1D0								; Level yend

		; Starting water height
		dc.w $1000

		; Players palette
		dc.b PalID_Sonic
		dc.b PalID_Knuckles

		; Players water palette
		dc.b PalID_WaterSonic
		dc.b PalID_WaterKnuckles

		; Players start location
		binclude "Levels/MZ/Start Location/Sonic/Act 1.bin"
		binclude "Levels/MZ/Start Location/Knuckles/Act 1.bin"

		; Debug Mode
	if (GameDebug)&&(~~GameDebugAlt)
		dc.l Debug_MZ1								; Debug Mode
	else
		dc.l 0									; Unused
	endif
