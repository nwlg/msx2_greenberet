; #####  ####### ######  #     #  #####  #######  #####  
;#     #    #    #     # #     # #     #    #    #     # 
;#          #    #     # #     # #          #    #       
; #####     #    ######  #     # #          #     #####  
;      #    #    #   #   #     # #          #          # 
;#     #    #    #    #  #     # #     #    #    #     # 
; #####     #    #     #  #####   #####     #     ##### 


	STRUCT	ACTOR
Id		    		BYTE				    
Status		    	BYTE
Ydec		    	BYTE
Y		    		BYTE
Xdec		    	BYTE
X		    		BYTE
SpeedYdec	    	BYTE
SpeedY		    	BYTE
SpeedXdec	    	BYTE
SpeedX		    	BYTE
XWorlddec			BYTE
XWorld				WORD
VisualStatus		BYTE				;READONLY ;Bit 7 - 0 no visible, 1 visible


;-----
Moving									byte	; 0 not moving
Life									byte
ControlFlags							byte		;b7 =  
													;b6 = Collidable (skeleton is not)
													;b5 = It's shot
													;b4 = 1->don't draw sprite
													;b3 = 
													;b2 = 
													;b1 = 
													;b0 = 
										;ControlFlags
SpriteId								byte		;from 0 to N
LogicUpdatePtr							word
KillLogicPtr							word
ClippingStrateyPtr 						word
ShapeInfoPtr							word
UpdateScenesPtr							word
usable_script_table_index				byte
backgroundCollisionListPtr				word		;1byte=list size, nbytes=passable iso objects ids

;------		INITIALSATION_ACTOR_BLOCK_SIZE bytes 






Counter				BYTE	
		


ANIM_CNT			BYTE
CollisionCfg		BYTE

Parameter			BYTE

Direction		 	BYTE	;0right1left
firstSpriteId   	BYTE

	ENDS

