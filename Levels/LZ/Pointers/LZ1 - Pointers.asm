; ---------------------------------------------------------------------------
; LZ1 level pointer data
; ---------------------------------------------------------------------------

		; Level init
		dc.l LZ1_Resize								; Resize
		dc.l LZ1_WaterResize							; Water resize
		dc.l 0									; After boss

		; Animate palette
		dc.l AnPal_LZ								; Animate palette main code
		dc.l 0									; Animate palette scripts

		; Animate tiles
		dc.l 0									; Animate tiles init
		dc.l AnimateTiles_LZ							; Animate tiles main code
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
		LZ1_128x128_KosP, \
		Chunk_table+$4600, \
		LZ1_Layout_FG_KosP, \
		0, \
		LZ_Layout_BG_Unc, \
		0, \
		0, \
		LZ_Solid_Unc, \
		0, \
		0, \
		LZ1_Objects_Unc, \
		0, \
		0, \
		LZ1_Rings_Unc, \
		0, \
		0, \
		PalID_LZ, \
		PalID_WaterLZ, \
		mus_LZ, \
		TRUE

		; Floor
		dc.l AngleArray								; Angle map
		dc.l HeightMaps								; Height maps
		dc.l HeightMapsRot							; Height maps rotated

		; PLC
		dc.l PLC_LZ1_Primary							; PLC1
		dc.l PLC_LZ1_Secondary							; PLC2
		dc.l PLC_Animals_LZ1							; PLC animals

		; Level size
		dc.w $100								; Level xstart
		dc.w $1BBF								; Level xend
		dc.w 0									; Level ystart
		dc.w $530								; Level yend

		; Starting water height
		dc.w $B8

		; Players palette
		dc.b PalID_Sonic
		dc.b PalID_Knuckles

		; Players water palette
		dc.b PalID_WaterSonicLZ
		dc.b PalID_WaterKnucklesLZ

		; Players start location
		binclude "Levels/LZ/Start Location/Sonic/Act 1.bin"
		binclude "Levels/LZ/Start Location/Knuckles/Act 1.bin"

		; Debug Mode
	if (GameDebug)&&(~~GameDebugAlt)
		dc.l Debug_LZ1								; Debug Mode
	else
		dc.l 0									; Unused
	endif
