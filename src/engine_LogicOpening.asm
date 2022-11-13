;#                              #######                                      
;#        ####   ####  #  ####  #     # #####  ###### #    # # #    #  ####  
;#       #    # #    # # #    # #     # #    # #      ##   # # ##   # #    # 
;#       #    # #      # #      #     # #    # #####  # #  # # # #  # #      
;#       #    # #  ### # #      #     # #####  #      #  # # # #  # # #  ### 
;#       #    # #    # # #    # #     # #      #      #   ## # #   ## #    # 
;#######  ####   ####  #  ####  ####### #      ###### #    # # #    #  ####


LogicOpening:          
            ld	    a,b	; Substatus
            call	jumpIndex

            dw      LogicOpening1
            dw      LogicWaitSub
            dw      LogicOpening2
            dw      LogicOpening2BrandingBau



LogicOpening1:
            SetK5Bank34 4
            ld		hl,bitmap_GBeretOpening_pal
            call	SetPalet

            di
        ;interlaced
		ld	a,#8C
		out	(#99),a
		ld	A,9+128
		out	(#99),a			;set interlaced & alternate pages (for intelaced mode!!!) **********

		ld	a,#3F
		out	(#99),a
		ld	A,2+128
		out	(#99),a			;base pattern name table set (at #10000) ... if not , this doens't work!

		ld	a,#28
		out	(#99),a
		ld	A,8+128
		out	(#99),a			;TP bit set (color 0)


		xor	a
		out	(#99),a
		ld	A,7+128
		out	(#99),a			;back drop color to 0


    ;;;;;first half
            ld      a,52-2
            SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a
        xor     a
		ld		hl,#0000
		call	SetVdp_Write
		ld		hl,#8000
		ld		de,#4000
		call	myldirvm	
		
            ld      a,54-2
            SetK5Bank34 a
		    ld      (CurrentStageMapMegaromPage),a            
		ld		hl,#8000		
		ld		de,#4000
		call	myldirvm	
		
            ld      a,56-2
            SetK5Bank34 a
		    ld      (CurrentStageMapMegaromPage),a            
		ld		hl,#8000		
		ld		de,#4000
		call	myldirvm	

            ld      a,58-2
            SetK5Bank34 a
		    ld      (CurrentStageMapMegaromPage),a    		
		ld		hl,#8000
		ld		de,#1400;;;;;;;;;;;;;		;rest of the pic
		call	myldirvm	


    ;;;;;second half
            ld      a,59-2
            SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a
        ld      a,1
		ld		hl,#0000
		call	SetVdp_Write
		ld		hl,#8000
		ld		de,#4000
		call	myldirvm	
		
            ld      a,61-2
            SetK5Bank34 a
		    ld      (CurrentStageMapMegaromPage),a            
		ld		hl,#8000		
		ld		de,#4000
		call	myldirvm	
		
            ld      a,63-2
            SetK5Bank34 a
		    ld      (CurrentStageMapMegaromPage),a            
		ld		hl,#8000		
		ld		de,#4000
		call	myldirvm	

            ld      a,65-2
            SetK5Bank34 a
		    ld      (CurrentStageMapMegaromPage),a    		
		ld		hl,#8000
		ld		de,#1400;;;;;;;;;;;;;		;rest of the pic
		call	myldirvm	


/*
            ld      a,20
            SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a          
            xor     a
            ld		hl,#0000
            call	SetVdp_Write    ;ends EI
            ld		de,#4000
            ld      hl,#8000
            di
            call	myldirvm

            ;di
            ld      a,22
            SetK5Bank34 a            
            ld      (CurrentStageMapMegaromPage),a
            xor     a
            ld		hl,#4000
            call	SetVdp_Write                ;ends EI
            ld		de,#2000
            ld      hl,opening_second_half
            di
            call	myldirvm
            */
            call    EnableScreen
            jp      nextSubStatus


LogicOpening2:
			;clean page 0, load bitmap on page 1
            ;restore screen 5
            
        ld      a,5
        call    #5f

            call    DisableScreen


        ld		bc,#0a08			;disable hw sprites
        call	#0047		;WRTVDP
        
        ld		bc,#0007			;border color 1
        call	#0047		;WRTVDP

        ld		bc,#0009			;vdp 60hz & 192 lines
        call	#0047		;WRTVDP


			;Clean VRAM
			ld		hl,hmmv_clean_page0_fill0color
			call	DoCopy_plain_short
			call	WaitCopyToFinish

            call    disable_line_interrupt

			;
			;intermission
			;
            di
            ld      a,48
			;SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a          
            SetK5Bank34 a

			ld		hl,intermission_bitmap_0_hmmc_str
			ld		de,hmmm_small_str
			ld		bc,11
			ldir
			ld		hl,hmmm_small_str
			ld		de,branding_bitmap_0
			di
			call	render_hmmc

            SetK5Bank34 8
            ld      a,8
			;SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a          

			ld		hl,branding_bitmap_1_hmmc_str_partial
			ld		de,hmmm_small_str
			ld		bc,8
			ldir
			ld		hl,hmmm_small_str
			ld		de,branding_bitmap_1
			di
			call	render_hmmc

            SetK5Bank34 4
            ld      a,4
			;SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a          

            ld		hl,branding_pal
            call	SetPalet



            call    initCopyStr


            xor     a
            ld      [new_actor_ptr],a       ;if !=0 then end
            inc     a;A=1	
            ld		[TempData],a			;minimun counter
            


            ld		hl,INTERMISSION_SCENES_BY_INTERSTAGE
            ld		a,3
            call	getPointerHL2A
            ;ld		hl,INTERMISSION_SCENES_TABLE.3_4	;TODO: depends on stage
            ld		[TempData2],hl



            xor     a
            call    setpage
            call    EnableScreen            

            jp      nextSubStatus


LogicOpening2BrandingBau:
            ld      a,[new_actor_ptr]
            or      a
            jp      nz,nextStatus
			jp		intermission_bau





LogicAboutToStartGame:
            ld      a,[TempData2]
            call    jumpIndex

            dw      .waiting
            dw      .sfx
            dw      .delay

.waiting:
            call    CheckIfFireIsPressed ;	Zflag-> not pressed, NZ-> pressed
            ret     z
            ;next internal status on TempData2
            ld          a,1
            ld          [TempData2],a
            ret            

.sfx:
        ld          a,SFX_PICK
		call	    play_sfx_number
         ;next internal status on TempData2
        ld          a,2
        ld          [TempData2],a
        ld          a,80
        ld          [TempData2+1],a         ;delay to listen sfx
        ret

.delay:
        ld          hl,TempData2+1
        dec         [hl]
        ret         nz
            call    MuteSound
            call     DisableScreen        
        jp          nextStatus


;LogicWait:
;            call    LogicWaitCommon
;            ret     z
;            jp      nextStatus

LogicWaitCommon:
            call    CheckIfFireIsPressed ;	Zflag-> not pressed, NZ-> pressed
            ret     z
            call    MuteSound
            jp      DisableScreen
 
 
LogicWaitSub:            
            call    LogicWaitCommon
            ret     z
            jp      nextSubStatus