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
RG8SAV: equ 0000FFE7h 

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
CHEAT_NO_HARM                   equ     0   ;1-on
CHEAT_NO_REGULAR_ENEMIES        equ     0   ;1-on
CHEAT_START_STAGE               equ     0   ;0-3
;------------------------------

EXTRA                       equ     350

HINT:   		            EQU     #FD9F

CACHE_COLUMNS			    equ		31;27
CACHE_ROWS				    equ		16

SCENE_CHANGE_COUNTER	    equ		3
NUMBER_OF_TICKS_PER_FRAME	equ	    5;5;6;3;5;4
SCROLL_SPEED			    equ		#0300;#0280
PROTA_STAB_COUNTER_MAX      equ     3;5
EXTRA_SPEED_ENEMY_ACTOR     equ     #0080
MAX_NUMBER_ACTORS           equ     16;11
OFFSET_FLAMETHROWER_FROM_PROTA  equ 14-4
;OFFSET_BAZOOKABULLET_FROM_PROTA  equ 8
Y_ACTOR_LIMIT               equ     24
PROTA_X_CLOSE_SCREEN_EDGE_RADIO equ 12
COUNTER_PREBOSS_TIME        equ     20
PROTA_STABBING_EXTRA_RADIO  equ     10

PLAYER_SCENES_BAZOOKA_OFFSET    equ 12
MAX_BEFORE_AUTOSPAWN_TIME   equ     100
NUM_ACTOR_MAX_AUTOSPAWN     equ     4

;GYROCOPTER_MAX_BOMBS        equ     4

INITIALSATION_ACTOR_BLOCK_SIZE  equ 18

ISO_SPRITES_X_BASE_0        equ     0
ISO_SPRITES_Y_BASE_0        equ     768

INTERMISSION_BITMAP_Y_BASE  equ     256
INTERMISSION_BITMAP_ON_SCREEN_X_BASE    equ     96;100  
INTERMISSION_BITMAP_ON_SCREEN_Y_BASE    equ     83-16

RIGHT_DIRECTION             equ     0
LEFT_DIRECTION              equ     1

ENEMY_RADIOUS_EXIT_SCREEN   equ     110
ON_SCREEN_Y_FLOOR           equ     88+16
ON_SCREEN_Y_FLOOR_2         equ     88+16-24-8
ON_SCREEN_Y_FLOOR_3         equ     ON_SCREEN_Y_FLOOR_2-24-8
ON_SCREEN_START_X_FROM_RIGHT     equ     #00012
ON_SCREEN_START_X_FROM_LEFT      equ     #00e8 + 4 + 2 -1

TOKEN_END                   equ     253
TOKEN_LADDER_LEFT           equ     14;12;17
TOKEN_LADDER_RIGHT           equ    15;13;18
MAX_FLOOR_ID                equ     TOKEN_LADDER_RIGHT

ACTOR_FALLING_SPEED         equ     #0400

SCORE_LAST_DIGIT_DST_X            equ  64
SCORE_LAST_DIGIT_DST_Y            equ  146+4
HISCORE_LAST_DIGIT_DST_X          equ  64+64+64+24
NUMBERS_FIRST_DIGIT_SRC_X         equ  ISO_SPRITES_X_BASE_0+176
NUMBERS_FIRST_DIGIT_SRC_Y         equ  ISO_SPRITES_Y_BASE_0+160

SFX_PAGE                          equ 4