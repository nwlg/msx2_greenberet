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
													;b6 = Collidable for killing by another actor (skeleton is not, item bazooka jumping is not)
													;b5 = It's shot. Basically if kills prota but cannot be stabbed
													;b4 = 1->don't draw sprite
													;b3 = Collidable with enemies (firethrower fire, granade explosion, bazooka bullet)
													;b2 = Pickable. Prota may pick this actor up
													;b1 = Stabbable by prota if 1
													;b0 = Use callback routine when this actor is killed exiting screen or by prota
										;ControlFlags
SpriteId								byte		;from 0 to N
LogicUpdatePtr							word
KillLogicPtr							word		;called when life is 0 (at UpdateAllActors)
CallbackIfKillOutScreenOrByProtaPtr 	word		;this is mainly for child final bosses
ShapeInfoPtr							word
UpdateScenesPtr							word
RestoringBackgrounStrategyPtr			word
XCenterOffset							byte		;drawing offsets
YCenterOffset							byte
;------		INITIALSATION_ACTOR_BLOCK_SIZE bytes 





YLevel				byte	
Counter				BYTE	
		


ANIM_CNT			BYTE
CollisionCfg		BYTE

Parameter			BYTE

Direction		 	BYTE	;0right1left
firstSpriteId   	BYTE

	ENDS

