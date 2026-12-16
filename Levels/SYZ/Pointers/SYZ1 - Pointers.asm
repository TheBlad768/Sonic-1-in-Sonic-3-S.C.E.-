; ---------------------------------------------------------------------------
; SYZ1 level pointer data
; ---------------------------------------------------------------------------

		; Level init
		dc.l SYZ1_Resize							; Resize
		dc.l 0									; Water resize
		dc.l 0									; After boss

		; Animate palette
		dc.l AnimatePalette_DoAniPal						; Animate palette main code
		dc.l AniPalette_SYZ							; Animate palette scripts

		; Animate tiles
		dc.l 0									; Animate tiles init
		dc.l AnimateTiles_DoAniPLC						; Animate tiles main code
		dc.l AniPLC_SYZ								; Animate tiles PLC scripts

		; Level setup
		dc.l SYZ1_ForegroundInit						; Foreground init
		dc.l Draw_FGAsYouMove							; Foreground event
		dc.l SYZ1_BackgroundInit						; Background init
		dc.l SYZ1_BackgroundEvent						; Background event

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
		SYZ_8x8_KosPM, \
		0, \
		SYZ_16x16_Unc, \
		0, \
		0, \
		Chunk_table, \
		SYZ_128x128_KosP, \
		SYZ1_128x128_KosP, \
		Chunk_table+$4500, \
		SYZ1_Layout_FG_KosP, \
		0, \
		SYZ_Layout_BG_Unc, \
		0, \
		0, \
		SYZ_Solid_Unc, \
		0, \
		0, \
		SYZ1_Objects_Unc, \
		0, \
		0, \
		SYZ1_Rings_Unc, \
		0, \
		0, \
		PalID_SYZ, \
		PalID_WaterSYZ, \
		mus_SYZ

		; Floor
		dc.l AngleArray								; Angle map
		dc.l HeightMaps								; Height maps
		dc.l HeightMapsRot							; Height maps rotated

		; PLC
		dc.l PLC_SYZ1_Primary							; PLC1
		dc.l PLC_SYZ1_Secondary							; PLC2
		dc.l PLC_Animals_SYZ1							; PLC animals

		; Level size
		dc.w 0									; Level xstart
		dc.w $24C0								; Level xend
		dc.w 0									; Level ystart
		dc.w $420								; Level yend

		; Starting water height
		dc.w $1000

		; Players palette
		dc.b PalID_Sonic
		dc.b PalID_Knuckles

		; Players water palette
		dc.b PalID_WaterSonic
		dc.b PalID_WaterKnuckles

		; Players start location
		binclude "Levels/SYZ/Start Location/Sonic/Act 1.bin"
		binclude "Levels/SYZ/Start Location/Knuckles/Act 1.bin"

		; Debug Mode
	if (GameDebug)&&(~~GameDebugAlt)
		dc.l Debug_SYZ1								; Debug Mode
	else
		dc.l 0									; Unused
	endif
