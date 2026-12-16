; ---------------------------------------------------------------------------
; SLZ2 level pointer data
; ---------------------------------------------------------------------------

		; Level init
		dc.l SLZ2_Resize							; Resize
		dc.l 0									; Water resize
		dc.l 0									; After boss

		; Animate palette
		dc.l AnimatePalette_DoAniPal						; Animate palette main code
		dc.l AniPalette_SLZ							; Animate palette scripts

		; Animate tiles
		dc.l 0									; Animate tiles init
		dc.l 0									; Animate tiles main code
		dc.l -1									; Animate tiles PLC scripts

		; Level setup
		dc.l SLZ1_ForegroundInit						; Foreground init
		dc.l Draw_FGAsYouMove							; Foreground event
		dc.l SLZ1_BackgroundInit						; Background init
		dc.l SLZ1_BackgroundEvent						; Background event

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
		SLZ_8x8_KosPM, \
		0, \
		SLZ_16x16_Unc, \
		0, \
		0, \
		Chunk_table, \
		SLZ_128x128_KosP, \
		0, \
		Chunk_table+$3D00, \
		SLZ2_Layout_FG_KosP, \
		0, \
		SLZ_Layout_BG_Unc, \
		0, \
		0, \
		SLZ_Solid_Unc, \
		0, \
		0, \
		SLZ2_Objects_Unc, \
		0, \
		0, \
		SLZ2_Rings_Unc, \
		0, \
		0, \
		PalID_SLZ, \
		PalID_WaterSLZ, \
		mus_SLZ

		; Floor
		dc.l AngleArray								; Angle map
		dc.l HeightMaps								; Height maps
		dc.l HeightMapsRot							; Height maps rotated

		; PLC
		dc.l PLC_SLZ2_Primary							; PLC1
		dc.l PLC_SLZ2_Secondary							; PLC2
		dc.l PLC_Animals_SLZ1							; PLC animals

		; Level size
		dc.w 0									; Level xstart
		dc.w $21BF								; Level xend
		dc.w 0									; Level ystart
		dc.w $640								; Level yend

		; Starting water height
		dc.w $1000

		; Players palette
		dc.b PalID_Sonic
		dc.b PalID_Knuckles

		; Players water palette
		dc.b PalID_WaterSonic
		dc.b PalID_WaterKnuckles

		; Players start location
		binclude "Levels/SLZ/Start Location/Sonic/Act 2.bin"
		binclude "Levels/SLZ/Start Location/Knuckles/Act 2.bin"

		; Debug Mode
	if (GameDebug)&&(~~GameDebugAlt)
		dc.l Debug_SLZ1								; Debug Mode
	else
		dc.l 0									; Unused
	endif
