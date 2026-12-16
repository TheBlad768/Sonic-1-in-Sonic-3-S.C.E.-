; ---------------------------------------------------------------------------
; Labyrinth Zone - Water tunnels
; ---------------------------------------------------------------------------

WaterTunPos		= 512

; =============== S U B R O U T I N E =======================================

LZ_WaterTunLocs_Index: offsetTable
		offsetTableEntry.w LZ1_WaterTunLocs					; 0
		offsetTableEntry.w LZ2_WaterTunLocs					; 2
		offsetTableEntry.w LZ3_WaterTunLocs					; 4
		offsetTableEntry.w SBZ3_WaterTunLocs					; 6

LZ1_WaterTunLocs:									; min x, min y, max x, max y, x velo, y velo, player can influence which axis flag (set = x, clear = y)
		dc.w 2-1
		dc.w $A80+WaterTunPos, $300, $C10+WaterTunPos, $380
		dc.w $F80+WaterTunPos, $100, $1410+WaterTunPos, $180
LZ1_WaterTunLocs_end

LZ2_WaterTunLocs:									; min x, min y, max x, max y, x velo, y velo, player can influence which axis flag (set = x, clear = y)
		dc.w 1-1
		dc.w $460+WaterTunPos, $400, $710+WaterTunPos, $480
LZ2_WaterTunLocs_end

LZ3_WaterTunLocs:									; min x, min y, max x, max y, x velo, y velo, player can influence which axis flag (set = x, clear = y)
		dc.w 1-1
		dc.w $A20+WaterTunPos, $600, $1610+WaterTunPos, $6E0
LZ3_WaterTunLocs_end

SBZ3_WaterTunLocs:									; min x, min y, max x, max y, x velo, y velo, player can influence which axis flag (set = x, clear = y)
		dc.w 1-1
		dc.w $C80, $600, $13D0, $680
SBZ3_WaterTunLocs_end

; ---------------------------------------------------------------------------
; Labyrinth Zone - Slide speeds
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================

Slide_Speeds_Index: offsetTable
		offsetTableEntry.w Slide_Speeds1					; 0 ; act 1
		offsetTableEntry.w Slide_Speeds2					; 2 ; act 2
		offsetTableEntry.w Slide_Speeds3					; 4 ; act 3
		offsetTableEntry.w Slide_Speeds1					; 6 ; act 4 (unused)

Slide_Speeds1:
		dc.b $A, $A, $A, $A, $A, $A						; right
Slide_Speeds1_end

Slide_Speeds2:
		dc.b $A, $A, $A, $A, $A, $A, $A, $A, $A, $A, $A, $A, $A, $A		; right
		dc.b -$A, -$A, -$A, -$A, -$A, -$A, -$A, -$A				; left
Slide_Speeds2_end

Slide_Speeds3:
		dc.b $A, $A, $A, $A, $A, $A, $A, $A, $A, $A, $A, $A, $A, $B, $B, $B, $B, $B, $B, $B	; right
		dc.b -$C, -$C, -$C, -$C, -$C, -$C, -$B, -$B, -$B, -$B, -$B, -$B, -$B, -$B, -$B, -$B	; left
Slide_Speeds3_end

	even

; ---------------------------------------------------------------------------
; Labyrinth Zone - Slide chunks
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================

Slide_Chunks_Index: offsetTable
		offsetTableEntry.w Slide_Chunks1_start					; act 1
		offsetTableEntry.w Slide_Chunks2_start					; act 2
		offsetTableEntry.w Slide_Chunks3_start					; act 3
		offsetTableEntry.w Slide_Chunks1_start					; act 4 (unused)

Slide_Chunks1:
		dc.w $1AC, $1AD, $1AF, $1B0, $1B1, $22D					; right
Slide_Chunks1_end
		dc.w ((Slide_Chunks1_end-Slide_Chunks1)/2)-1
Slide_Chunks1_start

Slide_Chunks2:
		dc.w $14D, $14E, $150, $151, $152, $158, $164, $165, $167, $168, $169, $16A, $1B2, $1B3		; right
		dc.w $171, $172, $173, $174, $175, $176, $177, $178						; left
Slide_Chunks2_end
		dc.w ((Slide_Chunks2_end-Slide_Chunks2)/2)-1
Slide_Chunks2_start

Slide_Chunks3:
		dc.w $124, $125, $127, $128, $129, $12F, $139, $13A, $13D, $13E, $13F, $25E, $25F, $14F, $150, $152, $155, $15B, $15C, $15D	; right
		dc.w $163, $164, $165, $168, $169, $16A, $182, $183, $184, $185, $186, $187, $188, $24D, $24E, $24F				; left
Slide_Chunks3_end
		dc.w ((Slide_Chunks3_end-Slide_Chunks3)/2)-1
Slide_Chunks3_start

	if (Slide_Speeds1_end-Slide_Speeds1) <> ((Slide_Chunks1_end-Slide_Chunks1)/2)
		fatal "Chunks 1 data are not equal!"
	endif

	if (Slide_Speeds2_end-Slide_Speeds2) <> ((Slide_Chunks2_end-Slide_Chunks2)/2)
		fatal "Chunks 2 data are not equal!"
	endif

	if (Slide_Speeds3_end-Slide_Speeds3) <> ((Slide_Chunks3_end-Slide_Chunks3)/2)
		fatal "Chunks 3 data are not equal!"
	endif
