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
ControlFlags							byte		;b7:killing this actor(0no,1yes), (if it's dying) 
													;b6 = Check player shots(0no,1yes)
													;b5 = Check player collision(0no,1yes)
													;b4 = ;;Script_controlled, 0 not, 1 yes
													;b3 = Player controlled, 0 not, 1 yes
													;b2 = ;;Usable, 0 not, 1 yes (must be collisionable b5=1)
													;b1 = ;;Update on conversation on, 0 no 1 yes
													;b0 = ;;Animate on conversation on, 0 no 1 yes
										;ControlFlags
SpriteId								byte		;from 0 to N
update_logic_ptr						word
kill_logic_ptr							word
shot_collision_ptr						word
shape_info_ptr							word
update_scenes_ptr						word
usable_script_table_index				byte
backgroundCollisionListPtr				word		;1byte=list size, nbytes=passable iso objects ids

;------		INITIALSATION_ACTOR_BLOCK_SIZE bytes 






Counter				BYTE	
		
LogicUpdatePtr		WORD	
ClippingStrateyPtr 	WORD

ANIM_CNT			BYTE
CollisionCfg		BYTE

Parameter			BYTE

enemy_direction 	BYTE
firstSpriteId   	BYTE

	ENDS

