;=================================================================
;= VDP-Routines ==================================================
;=================================================================
;
;
;Set VDP port #98 to start writing from address AHL (17-bit)
;
SetVdp_Write: rlc     h
              rla
              rlc     h
              rla
              srl     h
              srl     h
              di
              out     (#99),a       ;set bits 15-17
              ld      a,14+128
              out     (#99),a
              ld      a,l           ;set bits 0-7
              nop
              out     (#99),a
              ld      a,h           ;set bits 8-14
              or      64            ; + write access
              ei
              out     (#99),a       
              ret

;VDP must previously be set up
;hl		source
;de		bytes block size		
myldirvm:

                ld      c,VDP_DATA
myldirvm_lp:
				ld		a,[hl]
				out		[c],a
                inc		hl
                dec		de
                ld		a,d
                or		e
                jp		nz,myldirvm_lp	

                ret


;use first SetVdp_Write
;b - filling value
;de - size
VramFill:
				ld      c,VDP_DATA
.loop:
				out		[c],b
                dec		de
                ld		a,d
                or		e
                jp		nz,.loop	
				ret



;
;Set the VDP's palette to the palette HL points to
;Changes: AF, BC, HL (=updated)
;
SetPalet:     xor     a             ;Set p#pointer to zero.
              ;di
              out     (#99),a
              ld      a,16+128
              ;ei
              out     (#99),a
              ld      c,#9A
              DW      #A3ED,#A3ED,#A3ED,#A3ED   ;32x OUTI instruction
              DW      #A3ED,#A3ED,#A3ED,#A3ED   ; (faster than OTIR)
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              ret





WaitCopyToFinish:
			ld	a,2
			di
			out	(#99),a		;select s#2
			ld	a,15+128
			out	(#99),a
			in	a,(#99)
			rra
			ld 	a,0		;back to s#0, enable ints
			out	(#99),a
			ld	a,15+128
			ei
			out	(#99),a		;loop if vdp not ready (CE)
			jp	c,WaitCopyToFinish
			ret

;hl - copy str
DoCopyCurrentDrawingPage:
DoCopy:
		ld		a,[drawing_page]			;#00 or #01
		push	de
		push	hl

		ld		de,7
		add		hl,de						;dst Y high byte
	
		ld		[hl],a

		pop		hl
		pop		de

;
;Fast DoCopy, by Grauw
;In:  HL = pointer to 15-byte VDP command data
;Out: HL = updated
;
DoCopy_plain:		ld	a,32
			di
			out	(#99),a
			ld	a,17+128
			out	(#99),a
			ld	c,#9B

VDPready:
			ld	a,2
			di
			out	(#99),a		;select s#2
			ld	a,15+128
			out	(#99),a
			in	a,(#99)
			rra
			ld 	a,0		;back to s#0, enable ints
			out	(#99),a
			ld	a,15+128
			ei
			out	(#99),a		;loop if vdp not ready (CE)
			jp	c,VDPready
			
			;di
			;call	VDPready_wait
			DW	#A3ED,#A3ED,#A3ED,#A3ED	  ;15x OUTI
			DW	#A3ED,#A3ED,#A3ED,#A3ED	  ; (faster than OTIR)
			DW	#A3ED,#A3ED,#A3ED,#A3ED
			DW	#A3ED,#A3ED,#A3ED
			;ei
			ret



DoCopy_plain_short:
			ld	a,36
			di
			out	(#99),a
			ld	a,17+128
			out	(#99),a
			ld	c,#9B

VDPready_short:
			ld	a,2
			di
			out	(#99),a		;select s#2
			ld	a,15+128
			out	(#99),a
			in	a,(#99)
			rra
			ld 	a,0		;back to s#0, enable ints
			out	(#99),a
			ld	a,15+128
			ei
			out	(#99),a		;loop if vdp not ready (CE)
			jp	c,VDPready_short
			
			;di
			;call	VDPready_wait
			DW	#A3ED,#A3ED,#A3ED,#A3ED	  ;13x OUTI
			DW	#A3ED,#A3ED,#A3ED,#A3ED	  ; (faster than OTIR)
			DW	#A3ED,#A3ED,#A3ED,#A3ED
			DW	#A3ED
			;ei
			ret



;Display page A in screen 5
setpage:
;            ld a,e
            add a,a ;x32
            add a,a
            add a,a
            add a,a
            add a,a
            add a,31
            di
            out (0x99),a
            ld a,2+128
            ei
            out (0x99),a
            ret
;a - Value, b - Reg
VDPWriteReg:
            out (0x99),a
			ld	a,128
            add	b
            out (0x99),a
			ret


setup_vdp_sprites_bit:
/*
 1f800 - 20000	patterns  (R#6 0011 1111)
 1f600 - 1f728  attribs   (R#5 1110 1111   R#11 0000 0011)
 1f400 - 1f600	colors	

*/

		;sprites base patterns address
		ld	a,00111111b					;1f800 - 20000	patterns
		di
		out	(#99),a
		ld	A,6+128
		ei
		out	(#99),a

		;sprites base attribs address
		ld	a,11101111b					;1f600 - 1f728 attribs
		di
		out	(#99),a						;low address
		ld	A,5+128
		ei
		out	(#99),a


		ld	a,00000011b					;high address
		di
		out	(#99),a
		ld	A,11+128
		ei
		out	(#99),a
		ret



; HL = vdp command data
; DE = graphic buffer
render_hmmc:
;;;;;;;;;;;;BEWARE!!!! IT'S WRITTING ON THE STRUCTURE!!!!!
	;ld hl,COMMAND_HMMC ; vdp command data
	;ld de,GRAPHIC ; graphic to dump

.waitvdp: 
	ld a,2
	call ReadReg
	and 1
	jr nz,.waitvdp ; wait till the VDP is free
	xor a
	call ReadReg ; "resets" VDP register reading
	push	hl
	pop		ix
	ld a,[de]
[4]	sra	a
	ld [ix+8],a ; sets first byte ... BEWARE!!!! IT'S WRITTING ON THE STRUCTURE!!!!!
	ld a,36 ; first register to write
	out ($99),a
	ld a,17+128 ; autoincrement mode
	out ($99),a
	ld c,$9B
	REPEAT 11
	outi ; executes 11 out's, 1 for every reg
	ENDREPEAT
	ld a,44+128
	out ($99),a
	ld a,17+128 ; sets register to write data and sets autoincrement
	out ($99),a
	;inc de
	ex de,hl ; HL now points to graphic
.waittrans: 
	ld a,2
	call ReadReg ; reads S#2
	bit 0,a
	jp z,.endvdp ; the command is over
	bit 7,a
	jp z,.waittrans ; still not ready to transfer next byte
	ld	a,[hl]
	and	#0f	
	out	[#9b],a
	inc	hl
.waittrans2:
	ld a,2
	call ReadReg ; reads S#2
	bit 0,a
	jp z,.endvdp ; the command is over
	bit 7,a
	jp z,.waittrans2 ; still not ready to transfer next byte
	ld	a,[hl]
[4]	sra	a
	out	[#9b],a

	
	;outi ; dump data (faster!)
	jp .waittrans ; loop
.endvdp: 
	xor a
	call ReadReg ; "resets" VDP
	;ei ; finish enabling interrupts
	ret
;
; Name : ReadReg
; Description : Reads VDP
; Input : A=n (VDP register)
; Output : A=S#n
;
ReadReg: 
	out ($99),a
	ld a,15+128
	out ($99),a
	in a,($99)
	ret		


;ints must be disabled	
enable_line_interrupt:
	ld		a,#16
    out 	(#99),a
    ld 		a,0+128
    out 	(#99),a
	ret		
		
disable_line_interrupt:
	ld		a,#06
    out 	(#99),a
    ld 		a,0+128
    out 	(#99),a
	ret		

;a - line number
line_interrupt_Set_Line:
		;ld		a,212			;line
		out 	(#99),a
		ld 		a,19+128
		out 	(#99),a
		ret


DisableScreen:
	ld		a,#22
	ld		b,1
	;a - Value, b - Reg
	jp		VDPWriteReg

EnableScreen:
	ld		a,#62
	ld		b,1
	;a - Value, b - Reg
	jp		VDPWriteReg


;
;		set screen mode
;		
;		a=screen mode		
;		
set_screen_mode_5:

		ld	a,#06
		out	(#99),a
		ld	A,0+128
		out	(#99),a			
        
		ld	a,#0a
		out	(#99),a
		ld	A,8+128
		out	(#99),a	

		xor	a
		out	(#99),a
		ld	A,9+128
		out	(#99),a	

		ret		