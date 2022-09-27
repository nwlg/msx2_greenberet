;#                              #######                                      
;#        ####   ####  #  ####  #     # #####  ###### #    # # #    #  ####  
;#       #    # #    # # #    # #     # #    # #      ##   # # ##   # #    # 
;#       #    # #      # #      #     # #    # #####  # #  # # # #  # #      
;#       #    # #  ### # #      #     # #####  #      #  # # # #  # # #  ### 
;#       #    # #    # # #    # #     # #      #      #   ## # #   ## #    # 
;#######  ####   ####  #  ####  ####### #      ###### #    # # #    #  ####


LogicOpening:          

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
            jp      nextStatus


LogicWait:
            call    CheckIfFireIsPressed ;	Zflag-> not pressed, NZ-> pressed
            ret     z
            call    MuteSound
            call    DisableScreen
            jp      nextStatus

