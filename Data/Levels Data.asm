; ===========================================================================
; Levels pointer data
; ===========================================================================

LevelLoadPointer:

		; GHZ
		include "Levels/GHZ/Pointers/GHZ1 - Pointers.asm"
		include "Levels/GHZ/Pointers/GHZ2 - Pointers.asm"
		include "Levels/GHZ/Pointers/GHZ3 - Pointers.asm"
		include "Levels/GHZ/Pointers/GHZ1 - Pointers.asm"			; unused

		; MZ
		include "Levels/MZ/Pointers/MZ1 - Pointers.asm"
		include "Levels/MZ/Pointers/MZ2 - Pointers.asm"
		include "Levels/MZ/Pointers/MZ3 - Pointers.asm"
		include "Levels/MZ/Pointers/MZ1 - Pointers.asm"				; unused

		; SYZ
		include "Levels/SYZ/Pointers/SYZ1 - Pointers.asm"
		include "Levels/SYZ/Pointers/SYZ2 - Pointers.asm"
		include "Levels/SYZ/Pointers/SYZ3 - Pointers.asm"
		include "Levels/SYZ/Pointers/SYZ1 - Pointers.asm"			; unused

		; LZ
		include "Levels/LZ/Pointers/LZ1 - Pointers.asm"
		include "Levels/LZ/Pointers/LZ2 - Pointers.asm"
		include "Levels/LZ/Pointers/LZ3 - Pointers.asm"
		include "Levels/LZ/Pointers/SBZ3 - Pointers.asm"

		; SLZ
		include "Levels/SLZ/Pointers/SLZ1 - Pointers.asm"
		include "Levels/SLZ/Pointers/SLZ2 - Pointers.asm"
		include "Levels/SLZ/Pointers/SLZ3 - Pointers.asm"
		include "Levels/SLZ/Pointers/SLZ1 - Pointers.asm"			; unused

		; SBZ
		include "Levels/SBZ/Pointers/SBZ1 - Pointers.asm"
		include "Levels/SBZ/Pointers/SBZ2 - Pointers.asm"
		include "Levels/SBZ/Pointers/Final - Pointers.asm"
		include "Levels/SBZ/Pointers/SBZ1 - Pointers.asm"			; unused

		zonewarning LevelLoadPointer,((Level_data_addr_RAM_end-Level_data_addr_RAM)*4)

; ===========================================================================
; Compressed level graphics - tile, primary patterns and block mappings
; ===========================================================================

;		Attribute	| Filename	| Folder

		; GHZ
		incfile.ba	GHZ_8x8_KosPM, "Levels/GHZ/Tiles/Primary.kospm"
		incfile.ba	GHZ_16x16_Unc, "Levels/GHZ/Blocks/Primary.unc"
		incfile.ba	GHZ_128x128_KosP, "Levels/GHZ/Chunks/Primary.kosp"
		incfile.ba	GHZ1_128x128_KosP, "Levels/GHZ/Chunks/Act 1 Secondary.kosp"
		incfile.ba	GHZ2_128x128_KosP, "Levels/GHZ/Chunks/Act 2 Secondary.kosp"
		incfile.ba	GHZ3_128x128_KosP, "Levels/GHZ/Chunks/Act 3 Secondary.kosp"

		; MZ
		incfile.ba	MZ_8x8_KosPM, "Levels/MZ/Tiles/Primary.kospm"
		incfile.ba	MZ_16x16_Unc, "Levels/MZ/Blocks/Primary.unc"
		incfile.ba	MZ_128x128_KosP, "Levels/MZ/Chunks/Primary.kosp"
		incfile.ba	MZ1_128x128_KosP, "Levels/MZ/Chunks/Act 1 Secondary.kosp"
		incfile.ba	MZ3_128x128_KosP, "Levels/MZ/Chunks/Act 3 Secondary.kosp"

		; SYZ
		incfile.ba	SYZ_8x8_KosPM, "Levels/SYZ/Tiles/Primary.kospm"
		incfile.ba	SYZ_16x16_Unc, "Levels/SYZ/Blocks/Primary.unc"
		incfile.ba	SYZ_128x128_KosP, "Levels/SYZ/Chunks/Primary.kosp"
		incfile.ba	SYZ1_128x128_KosP, "Levels/SYZ/Chunks/Act 1 Secondary.kosp"
		incfile.ba	SYZ2_128x128_KosP, "Levels/SYZ/Chunks/Act 2 Secondary.kosp"
		incfile.ba	SYZ3_128x128_KosP, "Levels/SYZ/Chunks/Act 3 Secondary.kosp"

		; LZ
		incfile.ba	LZ_8x8_KosPM, "Levels/LZ/Tiles/Primary.kospm"
		incfile.ba	LZ_16x16_Unc, "Levels/LZ/Blocks/Primary.unc"
		incfile.ba	LZ_128x128_KosP, "Levels/LZ/Chunks/Primary.kosp"
		incfile.ba	LZ1_128x128_KosP, "Levels/LZ/Chunks/Act 1 Secondary.kosp"
		incfile.ba	LZ2_128x128_KosP, "Levels/LZ/Chunks/Act 2 Secondary.kosp"
		incfile.ba	LZ3_128x128_KosP, "Levels/LZ/Chunks/Act 3 Secondary.kosp"
		incfile.ba	SBZ3_128x128_KosP, "Levels/LZ/Chunks/SBZ3 Secondary.kosp"

		; SLZ
		incfile.ba	SLZ_8x8_KosPM, "Levels/SLZ/Tiles/Primary.kospm"
		incfile.ba	SLZ_16x16_Unc, "Levels/SLZ/Blocks/Primary.unc"
		incfile.ba	SLZ_128x128_KosP, "Levels/SLZ/Chunks/Primary.kosp"

		; SBZ
		incfile.ba	SBZ_8x8_KosPM, "Levels/SBZ/Tiles/Primary.kospm"
		incfile.ba	SBZ_16x16_Unc, "Levels/SBZ/Blocks/Primary.unc"
		incfile.ba	SBZ_128x128_KosP, "Levels/SBZ/Chunks/Primary.kosp"
		incfile.ba	SBZ1_128x128_KosP, "Levels/SBZ/Chunks/Act 1 Secondary.kosp"
		incfile.ba	SBZ2_128x128_KosP, "Levels/SBZ/Chunks/Act 2 Secondary.kosp"

		; Ending
		incfile.ba	Ending_128x128_KosP, "Levels/GHZ/Chunks/Ending.kosp"

; ===========================================================================
; Collision data
; ===========================================================================

;		Attribute	| Filename	| Folder

		; Main
		incfile.ba	AngleArray, "Data/Misc/Floor/Angle Map.bin"
		incfile.ba	HeightMaps, "Data/Misc/Floor/Height Maps.bin"
		incfile.ba	HeightMapsRot, "Data/Misc/Floor/Height Maps Rotated.bin"

; ===========================================================================
; Level collision data
; ===========================================================================

;		Attribute	| Filename	| Folder

		; GHZ
		incfile.ba	GHZ_Solid_Unc, "Levels/GHZ/Collision/Primary.unc"

		; MZ
		incfile.ba	MZ_Solid_Unc, "Levels/MZ/Collision/Primary.unc"

		; SYZ
		incfile.ba	SYZ_Solid_Unc, "Levels/SYZ/Collision/Primary.unc"

		; LZ
		incfile.ba	LZ_Solid_Unc, "Levels/LZ/Collision/Primary.unc"

		; SLZ
		incfile.ba	SLZ_Solid_Unc, "Levels/SLZ/Collision/Primary.unc"

		; SBZ
		incfile.ba	SBZ_Solid_Unc, "Levels/SBZ/Collision/Primary.unc"

; ===========================================================================
; Level layout data
; ===========================================================================

;		Attribute	| Filename	| Folder

		; GHZ
		incfile.ba	GHZ1_Layout_FG_KosP, "Levels/GHZ/Layout/Act 1 Foreground.kosp"
		incfile.ba	GHZ2_Layout_FG_KosP, "Levels/GHZ/Layout/Act 2 Foreground.kosp"
		incfile.ba	GHZ3_Layout_FG_KosP, "Levels/GHZ/Layout/Act 3 Foreground.kosp"
		incfile.ba	GHZ_Layout_BG_Unc, "Levels/GHZ/Layout/Primary Background.unc"

		; MZ
		incfile.ba	MZ1_Layout_FG_KosP, "Levels/MZ/Layout/Act 1 Foreground.kosp"
		incfile.ba	MZ2_Layout_FG_KosP, "Levels/MZ/Layout/Act 2 Foreground.kosp"
		incfile.ba	MZ3_Layout_FG_KosP, "Levels/MZ/Layout/Act 3 Foreground.kosp"
		incfile.ba	MZ1_Layout_BG_Unc, "Levels/MZ/Layout/Act 1 Background.unc"
		incfile.ba	MZ2_Layout_BG_Unc, "Levels/MZ/Layout/Act 2 Background.unc"
		incfile.ba	MZ3_Layout_BG_Unc, "Levels/MZ/Layout/Act 3 Background.unc"

		; SYZ
		incfile.ba	SYZ1_Layout_FG_KosP, "Levels/SYZ/Layout/Act 1 Foreground.kosp"
		incfile.ba	SYZ2_Layout_FG_KosP, "Levels/SYZ/Layout/Act 2 Foreground.kosp"
		incfile.ba	SYZ3_Layout_FG_KosP, "Levels/SYZ/Layout/Act 3 Foreground.kosp"
		incfile.ba	SYZ_Layout_BG_Unc, "Levels/SYZ/Layout/Primary Background.unc"

		; LZ
		incfile.ba	LZ1_Layout_FG_KosP, "Levels/LZ/Layout/Act 1 Foreground.kosp"
		incfile.ba	LZ2_Layout_FG_KosP, "Levels/LZ/Layout/Act 2 Foreground.kosp"
		incfile.ba	LZ3_Layout_FG_KosP, "Levels/LZ/Layout/Act 3 Foreground.kosp"
		incfile.ba	SBZ3_Layout_FG_KosP, "Levels/LZ/Layout/SBZ3 Foreground.kosp"
		incfile.ba	LZ_Layout_BG_Unc, "Levels/LZ/Layout/Primary Background.unc"

		; SLZ
		incfile.ba	SLZ1_Layout_FG_KosP, "Levels/SLZ/Layout/Act 1 Foreground.kosp"
		incfile.ba	SLZ2_Layout_FG_KosP, "Levels/SLZ/Layout/Act 2 Foreground.kosp"
		incfile.ba	SLZ3_Layout_FG_KosP, "Levels/SLZ/Layout/Act 3 Foreground.kosp"
		incfile.ba	SLZ_Layout_BG_Unc, "Levels/SLZ/Layout/Primary Background.unc"

		; SBZ
		incfile.ba	SBZ1_Layout_FG_KosP, "Levels/SBZ/Layout/Act 1 Foreground.kosp"
		incfile.ba	SBZ2_Layout_FG_KosP, "Levels/SBZ/Layout/Act 2 Foreground.kosp"
		incfile.ba	SBZ1_Layout_BG_Unc, "Levels/SBZ/Layout/Act 1 Background.unc"
		incfile.ba	SBZ2_Layout_BG_Unc, "Levels/SBZ/Layout/Act 2 Background.unc"

		; Ending
		incfile.ba	Ending_Layout_FG_KosP, "Levels/GHZ/Layout/Ending Foreground.kosp"
		incfile.ba	Ending_Layout_BG_Unc, "Levels/GHZ/Layout/Ending Background.unc"

; ===========================================================================
; Level objects data
; ===========================================================================

		; ObjectTerminat
		ObjectLayoutBoundary

;		Attribute	| Filename	| Folder

		; GHZ
		incfile.boa	GHZ1_Objects_Unc, "Levels/GHZ/Object Pos/Act 1.unc"
		incfile.boa	GHZ2_Objects_Unc, "Levels/GHZ/Object Pos/Act 2.unc"
		incfile.boa	GHZ3_Objects_Unc, "Levels/GHZ/Object Pos/Act 3.unc"

		; MZ
		incfile.boa	MZ1_Objects_Unc, "Levels/MZ/Object Pos/Act 1.unc"
		incfile.boa	MZ2_Objects_Unc, "Levels/MZ/Object Pos/Act 2.unc"
		incfile.boa	MZ3_Objects_Unc, "Levels/MZ/Object Pos/Act 3.unc"

		; SYZ
		incfile.boa	SYZ1_Objects_Unc, "Levels/SYZ/Object Pos/Act 1.unc"
		incfile.boa	SYZ2_Objects_Unc, "Levels/SYZ/Object Pos/Act 2.unc"
		incfile.boa	SYZ3_Objects_Unc, "Levels/SYZ/Object Pos/Act 3.unc"

		; LZ
		incfile.boa	LZ1_Objects_Unc, "Levels/LZ/Object Pos/Act 1.unc"
		incfile.boa	LZ2_Objects_Unc, "Levels/LZ/Object Pos/Act 2.unc"
		incfile.boa	LZ3_Objects_Unc, "Levels/LZ/Object Pos/Act 3.unc"

		; SLZ
		incfile.boa	SLZ1_Objects_Unc, "Levels/SLZ/Object Pos/Act 1.unc"
		incfile.boa	SLZ2_Objects_Unc, "Levels/SLZ/Object Pos/Act 2.unc"
		incfile.boa	SLZ3_Objects_Unc, "Levels/SLZ/Object Pos/Act 3.unc"
		incfile.boa	SBZ3_Objects_Unc, "Levels/LZ/Object Pos/SBZ3.unc"

		; SBZ
		incfile.boa	SBZ1_Objects_Unc, "Levels/SBZ/Object Pos/Act 1.unc"
		incfile.boa	SBZ2_Objects_Unc, "Levels/SBZ/Object Pos/Act 2.unc"
		incfile.boa	Final_Objects_Unc, "Levels/SBZ/Object Pos/Final.unc"

		; Ending
		incfile.boa	Ending_Objects_Unc, "Levels/GHZ/Object Pos/Ending.unc"

; ===========================================================================
; Level rings data
; ===========================================================================

		; RingTerminat
		RingLayoutBoundary

;		Attribute	| Filename	| Folder

		; GHZ
		incfile.bra	GHZ1_Rings_Unc, "Levels/GHZ/Ring Pos/Act 1.unc"
		incfile.bra	GHZ2_Rings_Unc, "Levels/GHZ/Ring Pos/Act 2.unc"
		incfile.bra	GHZ3_Rings_Unc, "Levels/GHZ/Ring Pos/Act 3.unc"

		; MZ
		incfile.bra	MZ1_Rings_Unc, "Levels/MZ/Ring Pos/Act 1.unc"
		incfile.bra	MZ2_Rings_Unc, "Levels/MZ/Ring Pos/Act 2.unc"
		incfile.bra	MZ3_Rings_Unc, "Levels/MZ/Ring Pos/Act 3.unc"

		; SYZ
		incfile.bra	SYZ1_Rings_Unc, "Levels/SYZ/Ring Pos/Act 1.unc"
		incfile.bra	SYZ2_Rings_Unc, "Levels/SYZ/Ring Pos/Act 2.unc"
		incfile.bra	SYZ3_Rings_Unc, "Levels/SYZ/Ring Pos/Act 3.unc"

		; LZ
		incfile.bra	LZ1_Rings_Unc, "Levels/LZ/Ring Pos/Act 1.unc"
		incfile.bra	LZ2_Rings_Unc, "Levels/LZ/Ring Pos/Act 2.unc"
		incfile.bra	LZ3_Rings_Unc, "Levels/LZ/Ring Pos/Act 3.unc"
		incfile.bra	SBZ3_Rings_Unc, "Levels/LZ/Ring Pos/SBZ3.unc"

		; SLZ
		incfile.bra	SLZ1_Rings_Unc, "Levels/SLZ/Ring Pos/Act 1.unc"
		incfile.bra	SLZ2_Rings_Unc, "Levels/SLZ/Ring Pos/Act 2.unc"
		incfile.bra	SLZ3_Rings_Unc, "Levels/SLZ/Ring Pos/Act 3.unc"

		; SBZ
		incfile.bra	SBZ1_Rings_Unc, "Levels/SBZ/Ring Pos/Act 1.unc"
		incfile.bra	SBZ2_Rings_Unc, "Levels/SBZ/Ring Pos/Act 2.unc"

Final_Rings_Unc:	RingLayoutBoundary
	even
