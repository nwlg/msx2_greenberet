;#                               #####                            #     #                #####                       
;#        ####   ####  #  ####  #     # #####   ##   #####  ##### ##    # ###### #    # #     #   ##   #    # ###### 
;#       #    # #    # # #    # #         #    #  #  #    #   #   # #   # #      #    # #        #  #  ##  ## #      
;#       #    # #      # #       #####    #   #    # #    #   #   #  #  # #####  #    # #  #### #    # # ## # #####  
;#       #    # #  ### # #            #   #   ###### #####    #   #   # # #      # ## # #     # ###### #    # #      
;#       #    # #    # # #    # #     #   #   #    # #   #    #   #    ## #      ##  ## #     # #    # #    # #      
;#######  ####   ####  #  ####   #####    #   #    # #    #   #   #     # ###### #    #  #####  #    # #    # ######

LogicStartNewGame:
            call    DisableScreen
            ;xor     a
            ld      a,CHEAT_START_STAGE
            ld      (CurrentStage),a
            ld      a,3
            ld      (Lives),a


        ;init copy structures
        ld	hl,hmmm_str_init
        ld	de,hmmm_str+8
        ld	bc,7		
        ldir
        ;ld	hl,hmmm_small_str_init
        ;ld	de,hmmm_small_str+8
        ;ld	bc,7		
        ;ldir

        ld	hl,lmmm_str_init
        ld	de,lmmm_str+8
        ld	bc,7		
        ldir		
        ;srcy for lmmm_str is always 8+512+256
        ld	hl,8+512+256
        ld	(lmmm_str+2),hl
        
                
		;enable hardware sprites
		ld	a,8					;value
		di
		out	(#99),a
		ld	A,8+128				;port
		ei
		out	(#99),a


        jp      nextStatus