;#     #    #     #####  ######  #######  #####  
;##   ##   # #   #     # #     # #     # #     # 
;# # # #  #   #  #       #     # #     # #       
;#  #  # #     # #       ######  #     #  #####  
;#     # ####### #       #   #   #     #       # 
;#     # #     # #     # #    #  #     # #     # 
;#     # #     #  #####  #     # #######  ##### 

		MACRO SetK5Bank34 megaromPage
; Write gfx9000 register
; modifies: A
		LD	A,megaromPage
		ld	(#9000), A
		inc	a
		ld	(#B000), A
		ENDM


macro	block	1
;	page	@1
	org		0xA000
	incbin	@"../resources/basename_@1"
	DEFS	#c000-$	
endmacro


macro	SETMUSICREGVAL
		jr		nc,1f
		ld		b,(hl)				;7
		ex		de,hl				;4
		ld		(hl),b				;7
		ex		de,hl				;4
		inc		hl					;6
1:		
endmacro


macro	SCC_FIX_VOL
;hl - 	SCC_REG 
;c - bits header
;b - vol factor
		;ex		af,af'
		ld		a,(hl)
		sub		b
		jr		nc,1f
		xor		a
1:
		ld		(hl),a
		;ex		af,af'
endmacro


		MACRO	ENEMY_L0 type, timeNext
			db	#00,timeNext,		#01,type, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
		ENDM
		MACRO	ENEMY_L1 type, timeNext
			db	#00,timeNext,		#01,type, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR_2
		ENDM
		MACRO	ENEMY_L2 type, timeNext
			db	#00,timeNext,		#01,type, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR_3	
		ENDM
		MACRO	ENEMY_R0 type, timeNext
			db	#00,timeNext,		#01,type, RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR
		ENDM
		MACRO	ENEMY_R1 type, timeNext
			db	#00,timeNext,		#01,type, RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR_2
		ENDM
		MACRO	ENEMY_R2 type, timeNext
			db	#00,timeNext,		#01,type, RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR_3
		ENDM



;;;;;;;;;;;;;;;;;;;; G9K MACROS BEGIN

		MACRO G9kReadReg register
; Read Gfx9000 register
; Result in A
		LD	A,register
		OUT	(G9K_REG_SELECT),A
		IN	A,(G9K_REG_DATA)
		ENDM


		MACRO	G9kCmdWait
; Wait for command execution completion
; Modifies A
		IN	A,(G9K_STATUS)
		RRA
		JR	C,$-3
		ENDM

		MACRO G9kWriteReg register,data
; Write gfx9000 register
; modifies: A
		LD	A,register
		OUT	(G9K_REG_SELECT),A
		LD	A,data
		OUT	(G9K_REG_DATA),A
		ENDM




        MACRO G9kWaitVsync
; Wait for Vsync
                IN      A,(G9K_STATUS)
                AND     A,G9K_STATUS_VR
		JR	NZ,$-4

                IN      A,(G9K_STATUS)
                AND     A,G9K_STATUS_VR
		JR	Z,$-4
                ENDM
		

		MACRO G9kWaitComReady	
; Wait for Command data ready	
		IN      A,(G9K_STATUS)
		RLA
		JR	NC,$-3
		ENDM


;add A to HL	
		MACRO 	ADD_HL_A
		add	a,l
		ld	l,a
		jr	nc,1f
		inc	h
1		
		ENDM	



macro	GET_BIT_FROM_BITSTREAM
	add	a,a		; shift out new bit
	jp	nz,.done	; if remaining value isn't zere, we're done
	
	ld	a,[hl]		; get 8 bits from bitstream
	inc	hl		; increase source data address
	
	rla                     ; [bit 0 will be set!!!!]
.done:
endmacro


;;;;;;;;;;;;;;;;;;;; G9K MACROS END
