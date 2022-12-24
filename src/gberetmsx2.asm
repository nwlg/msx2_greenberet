    output  sak.rom



	include		"macros.asm"
	include     "memory.sym"

;MEGAROM MAPPER K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 K5 !!!!
    	org	#4000
	
;megarom page 0	
romheader:
		byte "AB"
		word BEGIN
		word 0,0,0,0,0,0

        db      "GREEN BERET MSX2 ... OOPS! I MEAN SAK 2023"


;save current rom slot on ROMSLOT
figure_where_rom_is:
;[#f001 will contain the rom ExxxxSSPP		
	call #0138 ;RSLREG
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
	;ld h,080h
	ld (ROMSLOT),a
	ret		
		


;leaves where RAM is available for memory page0 on #f000
;where rom is already set at #f001
figure_where_ram_is:
        ld      a,#FF
        ld      (THISSLT),a
        ld      (RAMSLOT),a
.loop:
        push    af
        call    SIGSLOT
        pop bc			;restore previous THISSLT on b
        ld  a,(THISSLT)
        cp  b
        jr. z,.noMore
        cp  #ff
        jr. z,.noMore
        call    checkIfRAMAvailable
        or  a
        ld  a,(THISSLT)
        jr. z,.loop
;.found:
        ld  a,(THISSLT)
        ld  (RAMSLOT),a
        ret

.noMore:
        jp  $


/*

         ****************************************
         * SIGSLOT                              *
         * RETURNS IN A THE NEXT SLOT           *
         * INIT THISSLT HAS TO BE #FF.          *
         * IF NO MORE SLOTS, IT RETURNS A=#FF.  *
         * AVOID ROM SLOT. $GEN GENERIC         *
         ****************************************
*/
SIGSLOT  CALL   .GEN                              
         LD     HL,#f001
         CP     (HL)
         RET    NZ
.GEN     LD     A,(THISSLT) 
         CP     #FF
         JR     NZ,.SIGSLT
         LD     A,(EXPTBL)
         AND    %10000000
         LD     (THISSLT),A
         RET
.SIGSLT  LD     A,(THISSLT)
         CP     010001111B
         JR     Z,.NOMASLT
         CP     %00000011
         JR     Z,.NOMASLT
         BIT    7,A
         JR     NZ,.SLTEXP
.SLTSIMP AND    %00000011
         INC    A
         LD     C,A
         LD     B,0
         LD     HL,EXPTBL
         ADD    HL,BC
         LD     A,(HL)
         AND    %10000000
         OR     C
         LD     (THISSLT),A
         RET
.SLTEXP
         LD     C,A
         AND    %00001100
         CP     %00001100
         LD     A,C
         JR     Z,.SLTSIMP
         ADD    A,%00000100
         LD     (THISSLT),A
         RET
.NOMASLT LD     A,#FF
         RET



;BEWARE OF THIS ROUTINE!!! IT MUST BE CONFIGURED!!!!! ****************** !!!!!
;return
;		a - 0 not available, 1 available
checkIfRAMAvailable:
		ld		a,[THISSLT]
        ;********************************* WARNING !!!!!!!!!!! TO BE CONFIGURED!!!! ************************************
		ld		hl,#8000			;search for RAM at page 2
        ;********************************* WARNING !!!!!!!!!!! TO BE CONFIGURED!!!! END ************************************        
		call	 0x24;myEnaslt
        ;********************************* WARNING !!!!!!!!!!! TO BE CONFIGURED!!!! ************************************	
		ld		hl,#8000            ;it's going to try to writen on RAM page 2
        ;********************************* WARNING !!!!!!!!!!! TO BE CONFIGURED!!!! END ************************************
		ld		a,[hl]
		cpl
		ld		[hl],a
		cp		[hl]
		jr		nz,.noRAM
		cpl
		ld		[hl],a		;restore original
		ld		a,1
		ret
.noRAM:
		xor		a
		ret


PSL_STAT        equ     $A8
SSL_REGS:       equ     $FFFF
SLTTBL:         equ     $FCC5



myEnaslt_before_phase:
    phase      MEM_END - (myEnaslt_after_phase - myEnaslt_before_phase)

myEnaslt:
;-------------------------------------
; similar to $0024 ENASLT
; you control EI/DI ... here those are not touched
; Selects a slot in the page specified by an address.
; Input:   A  = slot ID: ExxxSSPP
;               E  = expanded flag
;               SS = secondary slot number (only if expanded)
;               PP = primary slot number
;          HL = H bit 7, bit 6 sets cpu page 0,1,2,3

;enaslt_mio2:
		ld		b,a			;save for later
		ld		a,h
		and		11000000b
[2]		rlca
		ld		h,a
		
		ld		a,b

		bit		7,a
		jr		z,.nosubslot
		;subslot
		ld		a,b
		ld		c,a				;save on c too
		and		00000011b
		ld		b,a
		ld		a,c
		and		00001100b
		ld		c,a				;b primary, c secondary

		ld		a,h			;page number?
		or		a
		jr		z,.is0
		dec		a
		jr		z,.is1
		dec		a
		jr		z,.is2
		;is3
		ld		a,[#ffff]
		cpl
		and		00111111b
[4]		rlc		c
		jp		.common_sublsot
			
.is2:
		ld		a,[#ffff]
		cpl
		and		11001111b
[2]		rlc		c
		jp		.common_sublsot
		
.is1:
		ld		a,[#ffff]
		cpl
		and		11110011b
		jp		.common_sublsot

.is0:
		ld		a,[#ffff]
		cpl
		and		11111100b
[2]		rrc		c


.common_sublsot:
		or		c
		ld		[#ffff],a
		jp		.coming_from_subslot

		

.nosubslot:		
		ld		a,b
		and		00000011b
		ld		b,a
.coming_from_subslot:
		ld		a,h			;page number?
		or		a
		jr		z,.nosubslotis0
		dec		a
		jr		z,.nosubslotis1
		dec		a
		jr		z,.nosubslotis2
		;nosubslotis3
[2]		rrc		b
		in		a,[#a8]
		and		00111111b
		jp		.end
.nosubslotis2:		
[4]		rlc		b
		in		a,[#a8]
		and		11001111b
		jp		.end
		
.nosubslotis1:		
[2]		rlc		b
		in		a,[#a8]
		and		11110011b
		jp		.end		
.nosubslotis0:		
;[4]		rrc		b
		in		a,[#a8]
		and		11111100b;11001111b	
.end:	
		or		b
		out		[#a8],a

		ret

    dephase
myEnaslt_after_phase:




setIM2tableAndHook:

; disable interrupts while we're install ours
	di
; from #f000 to #f100 we set #f0 (so jumping address to #f0f0
	
	ld hl,#f000
	ld a,h			;a=#f0
	ld (hl),a
	ld de,#f001	
	ld bc,256				;OJO... la tabla son 257 bytes!!! Tocatelaspelotas!!!
	ldir

	ld		a,#c3
	ld		[#f0f0],a
	ld		hl,isr
	ld		[#f0f1],hl
	
; set $99 into I
	ld a,$f0
	ld I,a
; set interrupt mode 2
	im 2
	
	;ei
	ret



init_mem:
		SetK5Bank34 4
        ld      hl,memory_initial_values
        ld      de,mem_start
        ld      bc,mem_end - mem_start
        ldir    
		SetK5Bank34 2
        ret



check_msx_version:
		ld		a,[#002d]
		or		a
		ret		nz
			
		;a is 0
		call	#005F			;screen 0
		
		ld		hl,#0508		;xy
		call	#00C6			;locate
		ld		hl,msx1_msg_0
		call	print_msg
		
		ld		hl,#080a		;xy
		call	#00C6			;locate
		ld		hl,msx1_msg_1
		call	print_msg
		
		jr		$
		
;hl - ptr to string (ends with 0)
print_msg:
		ld		a,[hl]
		or		a
		ret		z
		call	#00A2		
		inc		hl
		jr.		print_msg
		
		
msx1_msg_0:
		db	"This game is designed to run",0
msx1_msg_1:
		db	"on MSX2/MSX2+/MSX TurboR",0
		

;######  #######  #####  ### #     # 
;#     # #       #     #  #  ##    # 
;#     # #       #        #  # #   # 
;######  #####   #  ####  #  #  #  # 
;#     # #       #     #  #  #   # # 
;#     # #       #     #  #  #    ## 
;######  #######  #####  ### #     # 
BEGIN:
     
        di
        im 		1
        ld 		sp,0xF380

        ld      a,#c9
        ld      (#fd9f),a			;Sony HB-G900P BIOS is ...simply shit 

        call    check_msx_version

;clean memory

        xor     a
        ld      (#5000),a
        inc     a
        ld      (#7000),a			;K5

        xor     a
        ld      (CLIKSW),a          ;keyboard click sound off

		;screen 7 for opening
        ld      a,7
        call    #5f


        ld		bc,#0a08			;disable hw sprites
        call	#0047		;WRTVDP
        
        ld		bc,#0107			;border color 1
        call	#0047		;WRTVDP

        ld		bc,#0009			;vdp 60hz & 192 lines
        call	#0047		;WRTVDP

        xor     a
        ld      [scc_volumen_factor],a
        ld      [cheat_lives],a        

        ld	a,6
        call	SNSMAT		;is F1 pressed?
        bit	5,a
        jr.	z,no_r800

;;;;;;;;;;;;Turbo R
CHGCPU	equ	0180h
 
ENATURBO:
        ld	A,(CHGCPU)
        cp	0C3h
        ld	a,82h              ; can be ld a,81h for R800 ROM if you wish
        call	z,CHGCPU
		;
;;;;;;;;;;;;End TurboR

no_r800:

        xor     a               ;row zero -> numbers!
        call	SNSMAT		;numbers 1,2 and 3
        bit	1,a
        jr.	z,.reduce1
        bit     2,a
        jr.	z,.reduce2        
        bit     3,a
        jr.	z,.reduce3            
        jr      2f

.reduce1:
        ld      a,1
        jr      1f
.reduce2:
        ld      a,2
        jr      1f
.reduce3:
        ld      a,3
1:        
        ld      [scc_volumen_factor],a

2:    
        ;booting pressing F1 -> cheat infinite lives!
        ld      a,6               ;row zero -> numbers!
        call	SNSMAT		;numbers 1,2 and 3
        bit	5,a
        jr.	nz,1f
        ld      a,1
        ld      [cheat_lives],a
1:


        di

        call    figure_where_rom_is             ;populates ROMSLOT
        call    figure_where_ram_is             ;populates RAMSLOT

        ;ROM 32KB
        ld      hl,#8000
        ld      a,(ROMSLOT)
        call    0x24;myEnaslt                   ;we still have BIOS

        ;NEW STACK POINTER
        ld      sp,STACK_POINTER

        di

        call    init_mem   

        call    init_sound_system

        ;sets myEnaslt routine at the end of top MEM
        ld      hl,myEnaslt_before_phase
        ld      de,myEnaslt
        ld      bc,myEnaslt_after_phase - myEnaslt_before_phase
        ldir

        ;set pag0 to RAM                        ??????????????????????????????????????????????????????????????????????????????????????? BEWARE OF THIS !!!!
        ;ld      hl,#0000
        ;ld      a,(RAMSLOT)
        ;call    myEnaslt

        ;BIOS is not needed from here!!!!!

        ld      a,2
        ld      (#9000),a			
        inc     a
        ld      (#B000),a			

        xor     a
        ld      [replayer_flags],a
        ld      [GameEngineStarted],a
        call	setIM2tableAndHook		;disables interrupts

        ld      a,#ff
        ld      [music_current_song],a
        ld      [sfx_current_sfx],a

        ld      hl,0
        ld      [hiscore_bin],hl
        ld      [record_0000+0],hl
        ld      [record_0000+2],hl

        call    DisableScreen ; it's done above
        ei




MainLoop:
        jr      MainLoop









;###  #####  ######  
; #  #     # #     # 
; #  #       #     # 
; #   #####  ######  
; #        # #   #   
; #  #     # #    #  
;###  #####  #     #
isr:

	push	hl
        push	de
        push	bc
        push	af
        exx
        ex		af,af'
        push	hl
        push	de
        push	bc
        push	af
        push	iy
        push	ix


	xor     a               ;VDP Reg Status #0
	out     (#99),a
	ld      a,128+15
	out     (#99),a
	in      a,(#99)
        bit     7,a
        jr.     z,line_interrupt
/*
	;; if bit 0 of register S#1 is 1, this is a line interrupt
	;; read S#1:
	ld      a,1  ; read S#1
	out     (#99),a
	ld      a,128+15
	out     (#99),a
	in      a,(#99)

	rrca
	jp              c,line_interrupt
*/
        ;VBLANK
        call            vertical_retrace

.end:



        pop ix
        pop iy
        pop af
        pop bc
        pop de
        pop	hl
        ex	af,af'
        exx
        pop af
        pop bc
        pop de
        pop hl        

        ei
        ret






;#     # ####### ######  ####### ###  #####     #    #               ######  ####### ####### ######     #     #####  ####### 
;#     # #       #     #    #     #  #     #   # #   #               #     # #          #    #     #   # #   #     # #       
;#     # #       #     #    #     #  #        #   #  #               #     # #          #    #     #  #   #  #       #       
;#     # #####   ######     #     #  #       #     # #               ######  #####      #    ######  #     # #       #####   
; #   #  #       #   #      #     #  #       ####### #               #   #   #          #    #   #   ####### #       #       
;  # #   #       #    #     #     #  #     # #     # #               #    #  #          #    #    #  #     # #     # #       
;   #    ####### #     #    #    ###  #####  #     # #######         #     # #######    #    #     # #     #  #####  ####### 
vertical_retrace:

        
		ld		hl,number_of_vblanks
		inc		[hl]

        ;play music/sfx
       
        ld              hl,replayer_flags
        di
        bit             7,(hl)
        call	        nz,play_soundsystem_frame
        ei
        
        ld              a,[GameEngineStarted]
        or              a
        jr.             z,.end

        xor             a
        ld	        [hline],a
        ld		a,134
        ;call	        line_interrupt_Set_Line
        	out 	(#99),a
		ld 		a,19+128
		out 	(#99),a
       

        ld		hl,vblank_flag
        ld		(hl),1
        ld		hl,ticks
        inc		(hl)


        ;ld		a,(hl)
        ;cp		NUMBER_OF_TICKS_PER_FRAME
        ;jr 		c,.end
        ld		a,(framePainted)
        or		a
        jr		z,.end

        ld		a,(ticks)
        cp		NUMBER_OF_TICKS_PER_FRAME
        ret 		c
        xor             a
        ld 		(ticks),a


        call            dump_sprites_attribs_on_vram


/** FOLLOWING
; https://msx.org/forum/msx-talk/development/showing-horizontal-lines-with-set-adjust-vdp-register
*/
/*******************/
;       ; Set VDP R15 -> S2 (status register 2).
;       ; Set VDP R17 -> R18 (indirect register access).
;       ; C = #9B (VDP port 3).
;       ; H = 32 (check HR bit).
;       ; E = Value to write into VDP R18.

; 	ld      a,2              ;VDP Reg Status #2
; 	out     (#99),a
; 	ld      a,128+15
; 	out     (#99),a

;     ld a,18      ; add +128 for no auto increment
;     ;di
;     out (#99),a
;     ld a,17 + 128
;     ;ei
;     out (#99),a


;         ld		a,[map_step_counter+1]
;         ld              [hline_map_step_counter],a
;         and		00000111b

;         ld      e,a
;         ld      c,#9B
;         ld      h,32

; .LOOP: IN   A,(#99)
;       AND  H            ; Check HR bit.
;       JP   Z,.LOOP

;       INC  IX           ; 12 T-states (dummy delay).

;       OUT  (C),E        ; 14 T-states.

/****************
*/
        ld		a,[map_step_counter+1]
        ld              [hline_map_step_counter],a
        push            af
	ld      a,2              ;VDP Reg Status #2
	out     (#99),a
	ld      a,128+15
	out     (#99),a

.LOOP: IN   A,(#99)
      AND  32            ; Check HR bit.
      JP   Z,.LOOP              ;so here we are waiting for finishing drawing horizontal line, so border starts to be drawn

        pop             af
        and		00000111b
        out		(#99),a
        ld		A,18+128
        out		(#99),a			;set adjust
;
        ld		a,[displaying_page]
        ld              [hline_displaying_page],a
        call	        setpage		
        
	ld      a,0              ;VDP Reg Status #0
	out     (#99),a
	ld      a,128+15
	out     (#99),a


.end:
        

        ld      hl, GameTickFlag        ; Si el bit0 esta a 1 no se ejecuta la  l�gica del juego
	bit	0,(hl)
        jr      nz, .skip              ; No ha terminado la iteraci�n anterior y se ha producido otra interrupci�n

        inc     (hl)

        call    GameStatusLogic

	xor	a
        ld      (GameTickFlag), a       ; Ha terminado de ejecutarse la l�gica del juego

.skip:
        xor     a
        ld      [VerticalRetrace],a
	ret





line_interrupt:

;ack
	ld      a,1               ;VDP Reg Status #1
	out     (#99),a
	ld      a,128+15
	out     (#99),a
	in      a,(#99)

        ld              a,[hline]
        or              a
        jr              z,.still_0
;so we are in 192
  
/** FOLLOWING
; https://msx.org/forum/msx-talk/development/showing-horizontal-lines-with-set-adjust-vdp-register
*/
/*******************/
;       ; Set VDP R15 -> S2 (status register 2).
;       ; Set VDP R17 -> R18 (indirect register access).
;       ; C = #9B (VDP port 3).
;       ; H = 32 (check HR bit).
;       ; E = Value to write into VDP R18.

; 	ld      a,2              ;VDP Reg Status #2
; 	out     (#99),a
; 	ld      a,128+15
; 	out     (#99),a

;     ld a,18      ; add +128 for no auto increment
;     ;di
;     out (#99),a
;     ld a,17 + 128
;     ;ei
;     out (#99),a


;         ld              a,[hline_map_step_counter]
;         and		00000111b

;         ld      e,a
;         ld      c,#9B
;         ld      h,32

; .LOOP: IN   A,(#99)
;       AND  H            ; Check HR bit.
;       JP   Z,.LOOP

;       INC  IX           ; 12 T-states (dummy delay).

;       OUT  (C),E        ; 14 T-states.        


        /****************
        */
        ;set adjust
        ld		a,[hline_map_step_counter]
        push            af
	ld      a,2              ;VDP Reg Status #2
	out     (#99),a
	ld      a,128+15
	out     (#99),a

.LOOP: IN   A,(#99)
      AND  32            ; Check HR bit.
      JP   Z,.LOOP      ;so here we are waiting for finishing drawing horizontal line, so border starts to be drawn

        pop             af

        and		00000111b
        out		(#99),a
        ld		A,18+128
        out		(#99),a			;set adjust

;        
        ld		a,[hline_displaying_page]
        ;call	        setpage
            add a,a ;x32
            add a,a
            add a,a
            add a,a
            add a,a
            add a,31
            out (0x99),a
            ld a,2+128
            out (0x99),a



	ld      a,0              ;VDP Reg Status #0
	out     (#99),a
	ld      a,128+15
	out     (#99),a


        jp              isr.end
.still_0:
        ;next line
        ld		a,180
        ld              [hline],a

		out 	(#99),a
		ld 		a,19+128
		out 	(#99),a

        ;call	        line_interrupt_Set_Line        



/** FOLLOWING
; https://msx.org/forum/msx-talk/development/showing-horizontal-lines-with-set-adjust-vdp-register
*/
/*******************/
;       ; Set VDP R15 -> S2 (status register 2).
;       ; Set VDP R17 -> R18 (indirect register access).
;       ; C = #9B (VDP port 3).
;       ; H = 32 (check HR bit).
;       ; E = Value to write into VDP R18.

; 	ld      a,2              ;VDP Reg Status #2
; 	out     (#99),a
; 	ld      a,128+15
; 	out     (#99),a

;     ld a,18      ; add +128 for no auto increment
;     ;di
;     out (#99),a
;     ld a,17 + 128
;     ;ei
;     out (#99),a


;         ld      e,#0f
;         ld      c,#9B
;         ld      h,32

; .LOOP2: IN   A,(#99)
;       AND  H            ; Check HR bit.
;       JP   Z,.LOOP2

;       INC  IX           ; 12 T-states (dummy delay).

;       OUT  (C),E        ; 14 T-states.

        /****************
        */
        ;set adjust
        ld              a,#0f
 
        push            af
	ld      a,2              ;VDP Reg Status #2
	out     (#99),a
	ld      a,128+15
	out     (#99),a

.LOOP2: IN   A,(#99)
      AND  32            ; Check HR bit.
      JP   Z,.LOOP2     ;so here we are waiting for finishing drawing horizontal line, so border starts to be drawn

        pop             af

 
        out		(#99),a
        ld		A,18+128
        out		(#99),a			
;        


	ld      a,0              ;VDP Reg Status #0
	out     (#99),a
	ld      a,128+15
	out     (#99),a



        ;xor             a               ;always show page 0, scoreboard is always here
        ;call	        setpage	
            ld  a,31
            out (0x99),a
            ld a,2+128
            out (0x99),a

        jp              isr.end











        include         "vdpMSX2.asm"
        include         "engine_Includes.asm"
        include         "sound.asm"







tiles2copycoordsTable:
		incbin	"../resources/maplookuptable8x8.dat"
StageResources:
        ;byte   K5 megarom start page, bits 7-4 not in use bits 3-0 floor tiles max
        ;word   pointer at tileset bitmap
        ; be aware stage map always starts at #8000
        ;Stage 1
        db      10,12
        dw      bitmap_tileset_map_0
        ;Stage 2
        db      12,7
        dw      bitmap_tileset_map_1
        ;Stage 3
        db      14,7
        dw      bitmap_tileset_map_2
        ;Stage 4
        db      16,14
        dw      bitmap_tileset_map_3


StageMaxXWorld:
                ;word max  map_step_counter
                ;bytes upper rect color, lower rect color
        dw      1815+1-2
        db      #ee,#ee; 14,14
        
        dw      3030+1-2
        db      #ee,#ee; 14,14
        
        dw      2520+1-2-3
        db      #ff,#ee; 15,14
        
        dw      3159+1-2
        db      #77,#88; 7,8



        ds  #8000-$
;megarom page 0,1 END



;megarom page 2,3
        org #8000        
intermission_bitmap_0:
                incbin  "../resources/intermissions_256x144.raw_0"
intermission_bitmap_0_end:
        ds  #C000-$
;megarom page 2,3 END

;megarom page 4,5
        org #8000
        ;db  "PAGE 4 5"
sfx_data:
                incbin  "../resources/sfx_data.dat"
sfx_data_end:
memory_initial_values:
	incbin		"memory.out"
memory_initial_values_end:
bitmap_GBeretMenu_pal:
                incbin	"../resources/GBeretMenu.pal"
bitmap_GBeretOpening_pal:
                incbin	"../resources/Opening/SAK.pi7",7
bitmap_tileset_pal:
		incbin	"../resources/palette.pal"
dashboard:
                incbin  "../resources/dashboard_224x35.raw"
dashboard_end:
intermission_bitmap_1:
                incbin  "../resources/intermissions_256x144.raw_1"
intermission_bitmap_1_end:
intermission_pal:
                incbin  "../resources/intermissions.pal"
intermission_pal_end:
branding_pal:
                incbin  "../resources/branding.pal"
branding_pal_end:
gameover_bitmap:
                incbin  "../resources/gameover_256x8.raw"
gameover_bitmap_end:
                include  "EnemiesSpawnLocation.asm"

        ds  #C000-$
;megarom page 4,5 END


;megarom page 6,7
        org #8000
sprites:
		incbin	"../resources/test_sprites_256x192.raw_0"
        ds  #C000-$
;megarom page 6,7 END


;megarom page 8,9
        org #8000
sprites2:
		incbin	"../resources/test_sprites_256x192.raw_1"
sprites2_end:      
branding_bitmap_1:
                incbin	"../resources/branding_256x156.raw_1"
branding_bitmap_1_end:
        ds  #C000-$
;megarom page 8,9 END
;megarom page 10,11
        org #8000
map_0:		
		incbin	"../resources/GB_map1.dat_256X14_transposed.dat"
bitmap_tileset_map_0:
		incbin	"../resources/GB_tileset1_256x64.raw"                
        ds  #C000-$
;megarom page 10,11 END
;megarom page 12,13
        org #8000
map_1:		
		incbin	"../resources/GB_map2.dat_408X14_transposed.dat"
bitmap_tileset_map_1:
		incbin	"../resources/GB_tileset2_256x64.raw"        
        ds  #C000-$
;megarom page 12,13 END
;megarom page 14,15
        org #8000
map_2:		
		incbin	"../resources/GB_map3.dat_346X14_transposed.dat"
bitmap_tileset_map_2:
		incbin	"../resources/GB_tileset3_256x64.raw"        
        ds  #C000-$
;megarom page 14,15 END
;megarom page 16,17
        org #8000
map_3:		
		incbin	"../resources/GB_map4.dat_424X14_transposed.dat"
bitmap_tileset_map_3:
		incbin	"../resources/GB_tileset4_256x64.raw"
        ds  #C000-$
;megarom page 16,17 END

;megarom page 18,19
        org #8000
                incbin	"../resources/GBeretMenu_256x192.raw_0"
        ds  #C000-$              
;megarom page 18,19 END
;megarom page 20,21
        org #8000
;;;;;;;;;;;;;;;                incbin	"../resources/GBeretOpening_256x192.raw_0"
                incbin	"../resources/GBeretMenu_256x192.raw_1"
        ds  #C000-$
;megarom page 20,21 END

;megarom page 22,23
        ;org #8000
;;;;;;;;;opening_second_half:                
                ;;;;;;;;incbin	"../resources/GBeretOpening_256x192.raw_1"
        ;ds  #C000-$
;megarom page 22,23 END

;megarom page 22 ...
	block 	0			;page 22
	block 	1			;page 23
	block 	2			;page 24
	block 	3			;page 25
	block 	4			;page 26
	block 	5			;page 27
	block 	6			;page 28
	block 	7			;page 29
	block 	8			;page 30
	block 	9			;page 31
	block 	10			;page 32
	block 	11			;page 33
	block 	12			;page 34
	block 	13			;page 35
	block 	14			;page 36
	block 	15			;page 37
	block 	16			;page 38
	block 	17			;page 39
	block 	18			;page 40	
        block 	19			;page 41
	block 	20			;page 42
	block 	21			;page 43
	block 	22			;page 44
	block 	23			;page 45
	block 	24			;page 46
	block 	25			;page 47

;megarom page 48,49
        org #8000
branding_bitmap_0:        
                incbin	"../resources/branding_256x156.raw_0"       
        ds  #C000-$
;megarom page 48,49 END

;megarom page 50,51, 52,53, 54,55, 56
        org #8000      
                incbin	"../resources/Opening/SAK.si7",7
        ds  #8000+(7*8*1024)-$                
;megarom page 50,51, 52,53, 54,55, 56 END
;megarom page 57,58, 59,60, 61,62, 63
        org #8000      
                incbin	"../resources/Opening/SAK.sj7",7
        ds  #8000+(7*8*1024)-$                
;megarom page 57,58, 59,60, 61,62, 63 END



;megarom page 64,65 - 72
                incbin	"../resources/credits_256x704.raw"       
;megarom page 64,65 - 72 END

;;;be careful ... SCC is here ... megarom page 63 !!!!


/*
;megarom page 52,53
        org #8000
credits_bitmap_0:        
                incbin	"../resources/credits_256x768.raw_0"       
        ds  #C000-$
;megarom page 52,53 END
;megarom page 54,55
        org #8000
credits_bitmap_1:        
                incbin	"../resources/credits_256x768.raw_1"       
        ds  #C000-$
;megarom page 54,55 END
;megarom page 56,57
        org #8000
credits_bitmap_2:        
                incbin	"../resources/credits_256x768.raw_2"       
        ds  #C000-2
;megarom page 56,57 END
;megarom page 58,59
        org #8000
credits_bitmap_3:        
                incbin	"../resources/credits_256x768.raw_3"       
        ds  #C000-$
;megarom page 58,59 END
;megarom page 60,61
        org #8000
credits_bitmap_4:        
                incbin	"../resources/credits_256x768.raw_4"       
        ds  #C000-$
;megarom page 60,61 END
;megarom page 62,63
        org #8000
credits_bitmap_5:        
                incbin	"../resources/credits_256x768.raw_5"       
        ds  #C000-2
;megarom page 62,63 END
*/