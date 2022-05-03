PROTA_RIGHT_SPEED       equ     SCROLL_SPEED
PROTA_LEFT_SPEED       equ     -SCROLL_SPEED


InitProta:


        ret



LogicProta:
		ld              a,[ControlStatus]       ;1s2TRLDU
		ld	        bc,14
		bit             3,a                     ;R?
		jr.	        nz,.right
                bit             2,a
                jr.             nz,.left
		jr.	        .stop

.right
        
        ld              (ix+ACTOR.Moving),1
                ;Set player speed
                ld              de,PROTA_RIGHT_SPEED
                call            SetActorSpeedX



		ld		hl,[map_step_counter+0] ;takes [map_step_counter+0] and [map_step_counter+1] (fractional and lower integer byte)
		ld		de,SCROLL_SPEED
		add		hl,de
		ld		[map_step_counter+0],hl
		ld		a,[map_step_counter+2]	;higher integer byte
		adc		0						;add carry from previous add hl,de
		ld		[map_step_counter+2],a
		
		ld		hl,[map_step_counter+1] 	;integer bit
		;/8
		  ; T-Cycles: 44
		  ; Bytes: 11
		  ; Trashed: A
		  LD A, L
		  SRL H
		  RRA
		  SRL H
		  RRA
		  SRL H
		  RRA
		  LD L, A
	
		;hl*2
		add		hl,hl	
		push	hl
		;hl*4
		add		hl,hl
		push	hl
		;hl*8
		add		hl,hl		;8
		pop		de			;
		add		hl,de		;+*4
		pop		de			;
		add		hl,de		;+*2
	
		ld		de,map
		add		hl,de
		ld		[topleft_map_pivote],hl
                ret
/*x*14 = x*8 + x*4 + x*2 
	    8      4     2
	    16     8     4 = 28
	    24    12     6 = 42  
*/	    

.left:
                ld              (ix+ACTOR.Moving),1
                ld              de,PROTA_LEFT_SPEED
                jp              SetActorSpeedX

.stop:
                ld              (ix+ACTOR.Moving),0
                ld              de,00
                jp              SetActorSpeedX


UpdatePlayerScene:
                ld              a,(ix+ACTOR.Moving)
                or              a
                ret             z

                ld              b,7
                jp              Anim4FramesActor