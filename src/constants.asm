; #####  ####### #     #  #####  #######    #    #     # #######  #####  
;#     # #     # ##    # #     #    #      # #   ##    #    #    #     # 
;#       #     # # #   # #          #     #   #  # #   #    #    #       
;#       #     # #  #  #  #####     #    #     # #  #  #    #     #####  
;#       #     # #   # #       #    #    ####### #   # #    #          # 
;#     # #     # #    ## #     #    #    #     # #    ##    #    #     # 
; #####  ####### #     #  #####     #    #     # #     #    #     ##### 


ROMSLOT                     equ     #FFFE
RAMSLOT                     equ     #FFFD
THISSLT                     equ     #FFFC
TMP                         equ     #FFFB


STACK_POINTER               equ     #FFE0
MEM_START:                  equ     #C000
MEM_END:                    equ     #FC00

VDP_ADDR equ 0x99
VDP_DATA equ 0x98		

PSG_A	equ	0a0h	;reg address
PSG_W	equ	0a1h	;reg data WR
PSG_R	equ	0a2h	;reg data


ENASLT:   		equ 024h
RSLREG: 		equ 0138h
CLIKSW:			equ 0xF3DB
RDSLT:			equ	#000C
EXPTBL:         equ #FCC1
RG1SAV			equ	#F3E0
RG9SAV			equ	#FFE8
SNSMAT		    equ #0141


;------------------------------



HINT:   		            EQU     #FD9F

MAX_ACTORS                  equ     10

CACHE_COLUMNS			    equ		31;27
CACHE_ROWS				    equ		16

SCENE_CHANGE_COUNTER	    equ		3
NUMBER_OF_TICKS_PER_FRAME	equ	    3;5;4
SCROLL_SPEED			    equ		#0300;#0280


INITIALSATION_ACTOR_BLOCK_SIZE  equ 17

ISO_SPRITES_X_BASE_0        equ     0
ISO_SPRITES_Y_BASE_0        equ     768

RIGHT_DIRECTION             equ     0
LEFT_DIRECTION              equ     1