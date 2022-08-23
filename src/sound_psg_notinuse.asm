
SONG0_START_PAGE    equ    4
SONG0_START_OFFSET  equ    music

tabla_musica:			; db pagina,flags (b0=1 -> repeticion)
						; dw offset					
		db	SONG0_START_PAGE, 1
		dw	SONG0_START_OFFSET






tabla_sfx:




play_frame:
		ld		a,[music_current_song]
		inc		a
		jp		z,.play_sfx
		;para megarom		
		ld		a,[music_current_page]
		ld		[#9000],a
		inc		a
		ld		[#B000],a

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
		jr.		z,.done

		ld		a,[sfx_current_page]
		ld		[#9000],a
		inc		a
		ld		[#B000],a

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
		ld		a,(CurrentStageMapMegaromPage)
		ld		[#9000],a
		inc		a
		ld		[#B000],a		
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
		ld		[#9000],a
		inc		a
		ld		[#B000],a			
			jp		play_frame.loop
command_new_block_sfx:
			;para megarom
			ld		hl,#8000
			ld		[replayer_sfx_current_index],hl
			ld		a,[sfx_current_page]
			inc		a
			ld		[sfx_current_page],a
		ld		[#9000],a
		inc		a
		ld		[#B000],a			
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
		ld		[#9000],a
		inc		a
		ld		[#B000],a
	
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
		ld		[#9000],a
		inc		a
		ld		[#B000],a		

[2]	inc		hl
	;Saltamos al registro bajo del offset (ej: 00 80 <-- #8000)	
	ld		a,[hl]
	ld		[replayer_sfx_current_index+0],a
	inc		hl
	ld		a,[hl]
	ld		[replayer_sfx_current_index+1],a

	ret



