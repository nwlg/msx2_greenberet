;#                              #     #                      
;#        ####   ####  #  ####  ##   ## ###### #    # #    # 
;#       #    # #    # # #    # # # # # #      ##   # #    # 
;#       #    # #      # #      #  #  # #####  # #  # #    # 
;#       #    # #  ### # #      #     # #      #  # # #    # 
;#       #    # #    # # #    # #     # #      #   ## #    # 
;#######  ####   ####  #  ####  #     # ###### #    #  ####


LogicMenu:
            call    DisableScreen
            call    disable_line_interrupt
            SetK5Bank34 4
            ld		hl,bitmap_GBeretMenu_pal
            call	SetPalet

            di
            ld      a,18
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
            ld      hl,#8000
            di
            call	myldirvm

            xor     a
            call    setpage
            call    EnableScreen
            jp      nextStatus
