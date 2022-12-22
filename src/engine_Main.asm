


; #####                        #####                                   #                              
;#     #   ##   #    # ###### #     # #####   ##   ##### #    #  ####  #        ####   ####  #  ####  
;#        #  #  ##  ## #      #         #    #  #    #   #    # #      #       #    # #    # # #    # 
;#  #### #    # # ## # #####   #####    #   #    #   #   #    #  ####  #       #    # #      # #      
;#     # ###### #    # #            #   #   ######   #   #    #      # #       #    # #  ### # #      
;#     # #    # #    # #      #     #   #   #    #   #   #    # #    # #       #    # #    # # #    # 
; #####  #    # #    # ######  #####    #   #    #   #    ####   ####  #######  ####   ####  #  ####  

GameStatusLogic:

        ld      hl, TickCounter
        inc     (hl)                    ; Incrementa contador de interaciones
                

        call    UpdateControls

        ld      bc,(GameStatus)     ;b SubStatus   c GameStatus

        ld      a, c                ; GameStatus
        call    jumpIndex

		dw		LogicOpening
		dw		nextStatus;LogicWait
        dw      LogicMenu
		dw		LogicAboutToStartGame
        dw      LogicStartNewGame
        dw      LogicGame			;main stuff
		dw		LogicBeforeGameOver
        dw      LogicGameOver


;hl - structure
;
PaintRectangleByColor:
		ret

; return
;	Zflag-> not pressed, NZ-> pressed
CheckIfFireIsPressed:
		ld		a,(ControlStatus)			;1s2TRLDU
		and		00110000b
		ret

; return
;	Zflag-> not pressed, NZ-> pressed
CheckIfPauseIsPressed:
		ld		a,(ControlStatus)			;x12TRLDU
		and		01000000b
		ret

/*
c current
p previous

pc
00	0	
01	1				not p and c
10	0
11	0

1s2TRLDU
00101010 and 11110000 = 00110000   c
						01010000   p  
						10101111   not p
						00100000   not p and c
*/

UpdateControls:
        call    update_controllers_status
		ld		b,a
		and		11110000b			;we care just on triggers, no directions
		ld		d,a					;save for previous_control_status
        ;A current control status
		ld		hl,PreviousControlStatus	;already CPL applied
		and		(hl)
		ld		c,a					;save to mix/OR with direcctions
		ld		a,b
		and		00011111b			;get just directions
		or		c
		ld      (ControlStatus),a

		ld		a,d					;save previous_control_status CPL applied
		cpl		
		ld		(hl),a
	    ret





;controls
; directions - cursors or joystick directions
; X or joystick Fire 1  - shooting  
; Y or joystick Fire 2  - use
; S						- extra
;
;


;depends on the next rountine
;	returns 
;	a - x12TRLDU			-T joystick trigger 1 (key z), 2 joystick trigger 2 (key x), 1 is F1
;
update_controllers_status:
		call	check_8th_keyboard_row					;directions
[4]		rrc		a
		ld		b,a		;save for later  xxxTRDUL
		
		and		#01		;save L
		sla		a
		sla		a		;now 00000L00
		ld		c,a		;save for later
		
		ld		a,b		;again we've got xxxxRDUL. I am interested on leaving 000000DU on a
		srl		a
		and		00000011b
						;we've got 000000DU on a
		or		c		;now we've got 00000LDU
		ld		c,a		;save for later
		
		ld		a,b
		and		00001000b ;we've got 0000R000
		or		c
		; A has got xxxxTRLDU
		ld		c,a

		ld		a,b
		and		00010000b	;space
		or		c
		;finally		000TRLDU    
		

			
		ld		b,a		;save for later
		call	check_4th_keyboard_row			;check M
												;xxxxxMxx
		and		00000100b
[3]		rlca									;xxMxxxxx
		or		b
		ld		b,a								;save for later

		call	check_6th_keyboard_row	;F1? xx1xxxx
		and		00100000b
		rlca
		or		b
		ld		b,a

		call	read_joy_0
		and		00111111b	;we want just 002TRLDU  from joystick		(2 is second trigger)
		or		b			;added 0SZXRLDU from keyboard

		ret


;ret 
;	a -            xxxTRLDU	
read_joy_0:
			di
			ld		a,15
			out		[PSG_A],a
			in		a,[PSG_R]
			and		10111111b				;joy0
			
			out		[PSG_W],a				;set joy0
		
			ld		a,14
			out		[PSG_A],a
			in		a,[PSG_R]
			
			ei
			cpl
			
			ret	


;ret
;	a -			RDULxxxT
check_8th_keyboard_row:
		di
		in		a,(#aa)
		and		#f0
		or		8
		out		(#aa),a
		in		a,(#a9)
		ei
		cpl		
		
		ret	


;ret
;	a -			xxxxxMxx
check_4th_keyboard_row:
		di
		in		a,(#aa)
		and		#f0
		or		4
		out		(#aa),a
		in		a,(#a9)
		ei
		cpl
		
		ret	
	

;ret
;	a -			xx1xxxxx	1=F1
check_6th_keyboard_row:
		di
		in		a,(#aa)
		and		#f0
		or		6
		out		(#aa),a
		in		a,(#a9)
		ei
		cpl
		
		ret	
	
















;----------------------------------------------------------------------------
;
; HL = HL + (A * 2)
;
;----------------------------------------------------------------------------

ADD_HL_2A:
                        add         a, a
;---------------------------------------------------------------------------
; Suma HL + A
;---------------------------------------------------------------------------

ADD_A_HL:
ADD_HL_A:
                        add     a, l
                        ld      l, a
                        ret     nc
                        inc     h
                        ret

;---------------------------------------------------------------------------
; Suma DE + A
;---------------------------------------------------------------------------
ADD_A_DE:
ADD_DE_A:
                        add     a, e
                        ld      e, a
                        ret     nc
                        inc     d
                        ret



;---------------------------------------------------------------------------
; Jump index
;---------------------------------------------------------------------------
jumpIndex:
                        add     a, a
jumpIndex2:
                        pop     hl
                        call    getIndexHL_A
                        jp      (hl)



;---------------------------------------------------------------------------
; In:   HL = Lista de punteros
;        A = Indice 
; Out:  HL = Puntero indicado por A     
;---------------------------------------------------------------------------
getPointerHL2A:
                        add     a,a
getIndexHL_A:
                        ADD_HL_A        ;call    ADD_A_HL
                        ld      a, (hl)
                        inc     hl
                        ld      h, (hl)
                        ld      l, a
                        ret     
GetIndexDE:
GetPointerDE2A:
                        ld      l, a
                        ld      h, 0
                        add     hl, hl
                        add     hl, de
                        ld      e, (hl)
                        inc     hl
                        ld      d, (hl)
                        ret

;;;;TODO:
/*
getPointerHL2A & GET_WORD_TABLE are very similar, just 
getPointerHL2A  0<=A<=63
GET_WORD_TABLE	0<=A<=256
*/

;hl - table
; a - word index
; ret 
;  de - word  table(A) 
GET_WORD_TABLE:
	ld 		e, a
	ld 		d, 0
	add 	hl, de
	add 	hl, de
	ld 		e, (hl)
	inc 	hl
	ld 		d, (hl)
	ret

;hl - table
; a - byte index
;
; ret 
; 	a  - value byte table(A)
; uses 
;  	de 
GET_BYTE_TABLE:
	ld 		e, a
	ld 		d, 0
	add 	hl, de
	ld 		a, [hl]
	ret









;---------------------------------------------------------------------------
; Actualiza substatus
;---------------------------------------------------------------------------
nextSubStatus:
                        ld      hl, SubStatus
                        inc     (hl)
                        ret

;setGameStatus:
;                        dec     a
;                        ld      (GameStatus),a

;---------------------------------------------------------------------------
; Pasa al siguiente estado
;---------------------------------------------------------------------------
nextStatus:
                        xor     a
                        ld      hl, GameStatus
                        inc     (hl)                    ; Pasa al siguiente estado
                        inc     hl
                        ld      (hl),a                  ; Subestado inicial
                        ret             
        




;----------------------------------------------------------------------------
;
; Increment actor speed Y
;
; In:
;   DE = Speed increment
;
;----------------------------------------------------------------------------
AddActorSpeedY:
                    ld      l, (ix+ACTOR.SpeedYdec)
                    ld      h, (ix+ACTOR.SpeedY)
                    add     hl, de
                    ex      de, hl
;----------------------------------------------------------------------------
;
; Set actor speed Y
;
; In:
;    E = Speed Y dec
;    D = Speed Y
;
;----------------------------------------------------------------------------
SetActorSpeedY:
                    ld      (ix+ACTOR.SpeedYdec), e
                    ld      (ix+ACTOR.SpeedY), d
                    ret

;----------------------------------------------------------------------------
;
; Increment actor speed X
;
; In:
;   DE = Speed increment
;
;----------------------------------------------------------------------------
AddActorSpeedX:
                    ld      l, (ix+ACTOR.SpeedXdec)
                    ld      h, (ix+ACTOR.SpeedX)
                    add     hl, de
                    ex      de, hl
;----------------------------------------------------------------------------
;
; Set actor speed X
;
; In:
;    E = Speed X dec
;    D = Speed X
;
;----------------------------------------------------------------------------

SetActorSpeedX:
                    ld      (ix+ACTOR.SpeedXdec), e
                    ld      (ix+ACTOR.SpeedX), d
                    ret

;----------------------------------------------------------------------------
;
; Set actor speed
;
; In:
;   DE = SpeedX
;   HL = SpeedY
;
;----------------------------------------------------------------------------
SetActorSpeed:                                              ; ...
                    call    SetActorSpeedX                  ; DE = Speed X, HL = Speed Y
                    ex      de, hl
                    jr      SetActorSpeedY





;----------------------------------------------------------------------------
;
; Animate actor
;
; Alternates two frames
;
; In:
;    B = Timer mask  
;
;----------------------------------------------------------------------------
Anim2FramesActor:                                           ; ...
                    ld      a, (ix+ACTOR.ANIM_CNT)
                    and     b
                    ret     nz                              ; Do not animate in this iteration

                    ld      a, 1
                    xor     (ix+ACTOR.SpriteId)
                    ld      (ix+ACTOR.SpriteId), a
                    ret
/*
; Alternate 3 in a row frames
;   HL - H escena min   L escena max
;    B = Timer mask
;
;----------------------------------------------------------------------------
Anim3FramesActor:                                           ; ...
                    ld      a, (ix+ACTOR.ANIM_CNT)
                    and     b
                    ret     nz                              ; Do not animate in this iteration

                    ld      a,(ix+ACTOR.SpriteId)
                    cp		l
                    jr		z,.reset
                    inc		(ix+ACTOR.SpriteId)
                    ret
.reset:
					ld      (ix+ACTOR.SpriteId),h
					ret
*/


; Alternate 4 in a row frames
;    B = Timer mask
;
;----------------------------------------------------------------------------
Anim4FramesActor:                                           ; ...
                    ld      a, (ix+ACTOR.ANIM_CNT)
                    and     b
                    ret     nz                              ; Do not animate in this iteration

                    ld		a,(ix+ACTOR.SpriteId)
					ld		b,a
					inc		a
					and		#03
					ld		c,a
					ld		a,b
					and		11111100b
					or		c
					
                    ld      (ix+ACTOR.SpriteId), a
                    ret




; Alternate N in a row frames
;   HL - H escena min   L escena max
;    B = Timer mask
;
;----------------------------------------------------------------------------
AnimNFramesActor:                                           ; ...
                    ld      a, (ix+ACTOR.ANIM_CNT)
                    and     b
                    ret     nz                              ; Do not animate in this iteration

                    ld      a,(ix+ACTOR.SpriteId)
                    cp		l
                    jr		z,.reset
                    inc		(ix+ACTOR.SpriteId)
                    ret
.reset:
					ld      (ix+ACTOR.SpriteId),h
					ret


/*

; This is for 4 directions, 4 frames per direction actors
SetFirstSpriteByDirection:
					ld		a,(ix+ACTOR.enemy_direction)
[2]					rlca
					add		(ix+ACTOR.firstSpriteId)
					ld		(ix+ACTOR.SpriteId),a
					ret
*/


CREDITS_HW_SCROLL_START		equ		#40	;64
clear_screen_page0_WHOLEPAGE_COMMAND_HMMV:
	DW	0,0												;dx,dy
	DW	256,256											;w,h		
	DB	#11,0,#c0										;HMMV

init_COMMAND_HMMM_credits:
	DW	0,256												;sx,sy
	DW	0,0												;dx,dy	
	DW	256,8											;nx,ny
	DB	0,0,#D0											;HMMM IMP


display_credits:
		;display off
		call	DisableScreen
		
		;192 lines
		;ld		b,#09	;reg
		;ld		a,#00	;val
		;call	VDPWriteReg

		;disable sprites
		ld		b,#08	;reg
		ld		a,#2a	;val
		call	VDPWriteReg


		;scroll offset 64
		ld		b,#17						;reg ;reg #23
		ld		a,CREDITS_HW_SCROLL_START	;val
		call	VDPWriteReg

		;load resources
		ld		hl,clear_screen_page0_WHOLEPAGE_COMMAND_HMMV
		call	DoCopy_plain_short
		
		;command_pointer+0 = scroll pointer
		;command_pointer+1 = every 8
		ld		a,#40						;64
		ld		[TempData+0],a
		ld		a,8
		ld		[TempData+1],a
		
		;we're going to use COMMAND_HMMM_player as HMMM struct for copys on this scroll thingy		
		;init copy structure
		ld		hl,init_COMMAND_HMMM_credits
		ld		de,hmmm_str
		ld		bc,15
		ldir
		/*
		di		;????? TODO: maybe get rid of this guy
		ld		a,164
		ld		[prev_megarom_page],a
		ld		[#7000],a
		ld		hl,credits_palette
		call	SetPalet
		di		
		*/
		;page 1 ;start here


		xor		a
		ld		hl,#8000
		call	SetVdp_Write


		;credits bitmappage 64-72
		ld		a,64
.loopload:		
		di
		SetK5Bank34 a
		push	af		

;VDP must previously be set up
;hl		source
;de		bytes block size
		ld		hl,#8000
		ld		de,#4000
		call	myldirvm
		pop		af
		inc		a		;advance two 8KB pages
		cp		#4c
		jr		nz,.loopload
		SetK5Bank34 a
		ld		hl,#8000
		ld		de,#2000
		call	myldirvm




		;start credits music
		/*ld		a,3
		ld		(#77FF),a					;Bank 8000h - BFFFh
		ld		[prev_megarom_page],a		;saving current megarom page
		xor		a		
		;;;;;ld		c,0
		call	MUSPLAY	
		*/
		call	disable_line_interrupt
		xor		a
		call	setpage
		ei
		;enable scroll
            ld      a,4
            call    play_song
            call    UnMuteSound

		call	EnableScreen
;scroll
		ld		de,8

.loop_copy:
		ld		hl,hmmm_str
		call	DoCopy_plain

.loop8:		
		ld		a,[TempData+0]
		inc		a
		ld		[TempData+0],a
		ld		b,#17	;reg 23
		;ld		a,#00	;val
		call	VDPWriteReg		
	
		push	bc
		ld		b,10
.loopdelay2:
		push	bc
		ld		a,1
		ld		hl,VerticalRetrace
		ld		[hl],a
.loopdelay1:
		ld		a,[hl]
		or		a
		jr.		nz,.loopdelay1
		pop		bc
		djnz	.loopdelay2
		pop		bc
/*		
		;delay
		ld		hl,15;30
.delay_n_frames:
	halt	
	dec		hl
	ld		a,l
	or		h
	jr.		nz,.delay_n_frames
*/					
		ld		hl,TempData+1
		dec		[hl]
		jr		nz,.loop8	
	
		ld		a,8	
		ld		[TempData+1],a			;reset counter command_pointer+1

		ld		hl,[hmmm_str+2]
		add		hl,de
		ld		[hmmm_str+2],hl
		ld		a,h
		cp		#03
		jr		nz,1f
		ld		a,l
		cp		#b0
		jr		z,$	

1:											;HANG THE GAME!!!!!!!!!!!!!!!!!
		ld		hl,[hmmm_str+6]
		add		hl,de
		ld		h,0
		ld		[hmmm_str+6],hl
		jr.		.loop_copy

;		ret
