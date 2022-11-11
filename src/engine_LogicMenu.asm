;#                              #     #                      
;#        ####   ####  #  ####  ##   ## ###### #    # #    # 
;#       #    # #    # # #    # # # # # #      ##   # #    # 
;#       #    # #      # #      #  #  # #####  # #  # #    # 
;#       #    # #  ### # #      #     # #      #  # # #    # 
;#       #    # #    # # #    # #     # #      #   ## #    # 
;#######  ####   ####  #  ####  #     # ###### #    #  ####


LogicMenu:
            call    DisableScreen
            call    DisableSprites
            call    disable_line_interrupt
            SetK5Bank34 4
            ld		hl,bitmap_GBeretMenu_pal
            call	SetPalet

        ld		bc,#0007			;border color 1
        call	#0047		;WRTVDP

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
            ld      a,20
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
            ld      [TempData2],a   ;this is for LogicAboutToStartGame
            call    setpage
            

            ld      a,4
            call    play_song
            call    UnMuteSound



            call    EnableScreen
            jp      nextStatus
