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
            call    EnableScreen
            jp      nextSubStatus


LogicOpening2:
			;clean page 0, load bitmap on page 1
            call    DisableScreen

			;Clean VRAM
			ld		hl,hmmv_clean_page0
			call	DoCopy_plain_short
			call	WaitCopyToFinish


            call    disable_line_interrupt


			;
			;intermission
			;
            di
            ld      a,50            
			;SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a          
            SetK5Bank34 50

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





LogicWait:
            call    LogicWaitCommon
            ret     z
            jp      nextStatus

LogicWaitCommon:
            call    CheckIfFireIsPressed ;	Zflag-> not pressed, NZ-> pressed
            ret     z
            call    MuteSound
            jp      DisableScreen
 
 
LogicWaitSub:            
            call    LogicWaitCommon
            ret     z
            jp      nextSubStatus