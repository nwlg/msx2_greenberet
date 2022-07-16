	output "psgbtv.rom"
	
	




CLIKSW:			equ 0xF3DB
RSLREG: 		equ 0138h
ENASLT:   		equ 024h
RDSLT 			EQU	#0C
WRSLT 			EQU	#14
RG1SAV			equ	#F3E0
RG9SAV			equ	#FFE8
EXPTBL			EQU	#FCC1		



SNSMAT			equ	#0141
	
	org	#4000
	
	
romheader:
		byte "AB"
		word BEGIN
		word 0,0,0,0,0,0
		
		
			
BEGIN:
		di
		im 		1
		ld 		sp,0xF380

		;call	stop_vdp_ints		;no vdp ints please

		xor		a					
		ld		[#6000],a
		inc		a
		ld		[#77FF],a			;openMSX to autodetect ASCII16 needs to see many accesses to #6000 and #77FF

		call	clean_mem

		call	search_slotset		;we will have rom from #4000 up to #c000 and slotvar with page 2 rom slot value

		xor		a
		ld		[CLIKSW],a


		;set VPD 60Hz vblank interrupts		
		ld		a,[RG9SAV+8]		;reg 9 BIOS copy
		and		11111101b
		ld		[RG9SAV+8],a		;reg 9 BIOS copy
		;a ready	(value)			;reg 9, bit 1 ... 0->60hz 1->50Hz
		di
		out	(0x99),a
		ld	A,9+128					;reg 9
		ei
		out	(0x99),a


		;;;we need to detect OPLL & init if not internal FM
		;; check on this : http://www.z80st.es/blog/2011/08/09-sobre-deteccion-de-fm-en-los-msx

		ld		a,255
		ld		[sfx_current_sfx],a

		ld		a,0
		call	start_music_number
		
		call   	setIM2tableAndHook		
		
		ei
		
				
.loop:	
		xor		a			;row 0
		call	SNSMAT
		cpl					;invert A
		bit		0,a
		jr		nz,.key_0
		bit		1,a
		jr		nz,.key_1
		bit		2,a
		jr		nz,.key_2
		jr		.loop


.key_0:
		xor		a
		call	start_sfx_number
		jr.		.loop
.key_1:
		ld		a,1
		call	start_sfx_number
		jr.		.loop		
.key_2:
		ld		a,2
		call	start_sfx_number
		jr.		.loop





isr:
		push	af
		push	hl
		push	bc

		in		a,(0x99)			;just in case there is something pending here
		
		
;[8000]		nop
		
				
		;border color A
;		LD		A,$13
;		OUT     (099H),A
;		LD      A,#07
;		OR      10000000B
;		OUT     (099H),A
		
		call	play_frame

		;border color A        
;		LD		A,$01
;		OUT     (099H),A
;		LD      A,#07
;		OR      10000000B
;		OUT     (099H),A

		pop		bc
		pop		hl
		pop		af
		ei
		ret









play_frame:
		ld		a,[music_current_song]
		inc		a
		jp		z,.play_sfx
		;para megarom		
		ld		a,[music_current_page]
		ld		[#77FF],a

		xor		a
		ld		[frame_over],a

.loop:
		ld		a,[frame_over]
		or		a
		jp		nz,.play_sfx
		
		ld		hl,[replayer_current_index]
		ld		a,[hl]
		
		inc		hl
		ld		[replayer_current_index],hl
		
		cp		#40					;command if >#40
		jr		nc,.command
		;no command, just port/value pair
		
		out		[#a0],a
		ld		a,[hl]					
		out		[#a1],a			;pair sent
		inc		hl
		ld		[replayer_current_index],hl		
		jp		.loop
		
.command:
		inc		a		;#ff? wait next frame
		jp		z,command_wait_frame
		inc		a		;#fe ? means end
		jp		z,command_end
		inc		a		;;fd? new block
		jp		z,command_new_block
		jp		command_no_implemented




;;;; now SFXs
.play_sfx:
		ld		a,[sfx_current_sfx]
		inc		a
		ret		z

		ld		a,[sfx_current_page]
		ld		[#77FF],a

		xor		a
		ld		[frame_over],a

.loop_sfx:
		ld		a,[frame_over]
		or		a
		jp		nz,.done
		
		ld		hl,[replayer_sfx_current_index]
		ld		a,[hl]
		
		inc		hl
		ld		[replayer_sfx_current_index],hl
		
		cp		#40					;command if >#40
		jr		nc,.command_sfx
		;no command, just port/value pair
		
		out		[#a0],a
		ld		a,[hl]			
		out		[#a1],a			;pair sent
		inc		hl
		ld		[replayer_sfx_current_index],hl		
		jp		.loop_sfx
		
.command_sfx:
		inc		a		;#ff? wait next frame
		jp		z,command_wait_frame_sfx
		inc		a		;#fe ? means end
		jp		z,command_end_sfx
		inc		a		;;fd? new block
		jp		z,command_new_block_sfx
		jp		command_no_implemented


.done:
		;para megarom - como no tendremos que reestablecer cambio de datos <-> musica, no hace falta
		;ld		a,1
		;ld		[#77FF],a		


		ret


		





command_wait_frame:
			ld		a,1
			ld		[frame_over],a		;!=0
			jp		play_frame.loop


command_wait_frame_sfx:
			ld		a,1
			ld		[frame_over],a		;!=0
			jp		play_frame.loop_sfx





command_end:
			ld		a,[music_loop]
			and		a
			jp		nz,.skip
			ld		a,255
			ld		[music_current_song],a		
			ret				
.skip			
			ld		a,[music_current_song]
			call	start_music_number			
			jp		play_frame.loop

command_end_sfx:
			ld		a,255
			ld		[sfx_current_sfx],a		
			ret





command_no_implemented:
			jp		$



command_new_block:
			;para megarom
			ld		hl,#8000
			ld		[replayer_current_index],hl
			ld		a,[music_current_page]
			inc		a
			ld		[music_current_page],a
			ld		[#77FF],a			
			jp		play_frame.loop
command_new_block_sfx:
			;para megarom
			ld		hl,#8000
			ld		[replayer_sfx_current_index],hl
			ld		a,[sfx_current_page]
			inc		a
			ld		[sfx_current_page],a
			ld		[#77FF],a			
			jp		play_frame.loop_sfx












; a - music number		
start_music_number:	
	; todo : se puede optimizar, para no guardar todo el rato la cancion por la que vamos
	ld		[music_current_song],a

	;a*4
[2]	rlca
	ld		c,a
	ld		b,0
	ld		hl,tabla_musica
	add		hl,bc
	;Esto es para MEGAROM 
	ld		a,[hl]
	ld		[music_current_page],a
	ld		[#77FF],a				; para el banco  Bank 2: 7000h - 77FFh (7000h and 77FFh used) - 77FF -> Por el OpenMSX
	
	inc		hl
	ld		a,[hl]
	ld		[music_loop],a
	
	inc		hl
	;Saltamos al registro bajo del offset (ej: 00 80 <-- #8000)	
	ld		a,[hl]
	ld		[replayer_current_index+0],a
	inc		hl
	ld		a,[hl]
	ld		[replayer_current_index+1],a
	
	ret






; a - music number
start_sfx_number:
	ld		[sfx_current_sfx],a
	
	;a*4
[2]	rlca
	ld		c,a
	ld		b,0
	ld		hl,tabla_sfx
	add		hl,bc
	;Esto es para MEGAROM 
	ld		a,[hl]
	ld		[sfx_current_page],a
	ld		[#77FF],a		

[2]	inc		hl
	;Saltamos al registro bajo del offset (ej: 00 80 <-- #8000)	
	ld		a,[hl]
	ld		[replayer_sfx_current_index+0],a
	inc		hl
	ld		a,[hl]
	ld		[replayer_sfx_current_index+1],a

	ret








setIM2tableAndHook:

; disable interrupts while we're install ours
; set up the interrupt jump table to jump to $9A9A
	
	ld a,#f0
	ld (#f000),a
	ld hl,#f000
	ld de,#f001	
	ld bc,256				;OJO... la tabla son 257 bytes!!! Tocatelaspelotas!!!
	ldir	
	
	ld		a,#c3
	ld		[#f0f0],a
	ld		hl,isr
	ld		[#f0f1],hl
	
	ld a,$f0
	ld I,a
; set interrupt mode 2
	im 2

	ret






stop_vdp_ints:	
	;di
	;y aqui desactivamos las interrupciones del vdp del MSX (ya no nos importa que fuese a 50Hz o 60Hz)
	ld	a,[RG1SAV]
	and	11011111b					;disables interrupt
	ld	[RG1SAV],a
	out	(#99),a
	ld	A,1+128
	;ei
	out	(#99),a	
	ret








; -----------------------
; SEARCH_SLOTSET
; Posiciona en pagina 2
; Nuestro ROM.
; -----------------------

search_slotset:
		call search_slot
		jp ENASLT


; -----------------------
; SEARCH_SLOT
; Busca slot de nuestro rom
; -----------------------

search_slot:

	call RSLREG
	rrca
	rrca
	and 3
	ld c,a
	ld b,0
	ld hl,0FCC1h
	add hl,bc
	ld a,(hl)
	and 080h
	or c
	ld c,a
	inc hl
	inc hl
	inc hl
	inc hl
	ld a,(hl)
	and 0Ch
	or c
	ld h,080h
	ld (slotvar),a
	ret
	
	


		
clean_mem:		
		xor		a
		ld		hl,#c000
		ld		[hl],a
		ld 		de,#c001
		ld		bc,(mem_end - #c000) - 1
		ldir
		ret


;05FreeFlyer.vgm
SONG0_START_PAGE    equ    1
SONG0_START_OFFSET  equ    #8000 

;02Challenger1985.vgm
SONG1_START_PAGE    equ    1
SONG1_START_OFFSET  equ    #9335 

;07ExtraStage.vgm
SONG2_START_PAGE    equ    1
SONG2_START_OFFSET  equ    #B230 


tabla_musica:			; db pagina,flags (b0=1 -> repeticion)
						; dw offset					
		db	SONG0_START_PAGE, 1
		dw	SONG0_START_OFFSET
		
		db	SONG1_START_PAGE, 1
		dw	SONG1_START_OFFSET
		
		db	SONG2_START_PAGE, 1
		dw	SONG2_START_OFFSET


	
;psg_menu.vgm						; se cargan los sonidos en el bank 2 (pagina 3 del megarom)
SFX0_START_PAGE    equ    3
SFX0_START_OFFSET  equ    #8000 

;psg_behead.vgm
SFX1_START_PAGE    equ    3
SFX1_START_OFFSET  equ    #803E 

;psg_come_on.vgm
SFX2_START_PAGE    equ    3
SFX2_START_OFFSET  equ    #8065 



tabla_sfx:
		db	SFX0_START_PAGE, 0
		dw	SFX0_START_OFFSET
		
		db	SFX1_START_PAGE, 0
		dw	SFX1_START_OFFSET
		
		db	SFX2_START_PAGE, 0
		dw	SFX2_START_OFFSET


	ds	#8000 - $			;page 0 ends













macro	block	1
;	page	@1
	org		0x8000
	incbin	@"../music_psg_block.dat__@1"
	DEFS	#c000-$	
endmacro





;page 1 and more
	block 	0			;page 1
/*
	block 	1			;page 2
	block 	2			;page 1
	block 	3			;page 2
	block 	4			;page 1
	block 	5			;page 2
	block 	6			;page 1
	block 	7			;page 2
	block 	8			;page 1
	block   9 			;page 2
	block 	10			;page 1
	block 	11			;page 2
	block 	12			;page 1
	block 	13			;page 2
	block 	14			;page 1
	block 	15			;page 2
	block 	16			;page 1
	block 	17			;page 2
	block 	18			;page 1
	block   19 			;page 2
	block 	20			;page 1
	block 	21			;page 2
	block 	22			;page 1
	block 	23			;page 2
	block 	24			;page 1
	block 	25			;page 2
	block 	26			;page 1
	block 	27			;page 2
*/



	
	

;RAM

slotvar					equ			#c000								;1
replayer_current_index	equ			slotvar						+ 1		;2
music_current_page		equ 		replayer_current_index 		+ 2		;1
music_loop				equ			music_current_page 	   		+ 1		;1
music_current_song		equ			music_loop			   		+ 1		;1
frame_over				equ 		music_current_song 	   		+ 1		;1
FMSLT					equ			frame_over		   			+ 1  	;1
THISSLT					equ			FMSLT			   			+ 1		;1

replayer_sfx_current_index		equ			THISSLT							+ 1		;2
sfx_current_page				equ 		replayer_sfx_current_index 		+ 2		;1
sfx_current_sfx					equ			sfx_current_page			   	+ 1		;1

mem_end							equ			sfx_current_sfx					+ 1
