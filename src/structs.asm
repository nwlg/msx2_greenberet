; #####  ####### ######  #     #  #####  #######  #####  
;#     #    #    #     # #     # #     #    #    #     # 
;#          #    #     # #     # #          #    #       
; #####     #    ######  #     # #          #     #####  
;      #    #    #   #   #     # #          #          # 
;#     #    #    #    #  #     # #     #    #    #     # 
; #####     #    #     #  #####   #####     #     ##### 


	STRUCT	ACTOR
ID		    	BYTE				    
Status		    BYTE
Ydec		    BYTE
Y		    	BYTE
Xdec		    BYTE
X		    	BYTE
Moving		    BYTE				    ; 0=Does not move
SpeedYdec	    BYTE
SpeedY		    BYTE
SpeedXdec	    BYTE
SpeedX		    BYTE

SpriteId		BYTE					;0-15 for this demo
Counter			BYTE	
		
LogicUpdatePtr	WORD	

ANIM_CNT		BYTE
enemy_direction BYTE
firstSpriteId   BYTE
	ENDS

/*
		STRUCT ACTOR
id								byte		;#00 means slot available


;all these stuff is 2D
Ydec 		    	BYTE
Y 		    		BYTE	;center
Xdec 		    	BYTE
X 		    		BYTE	;center
SpeedYdec 	    	BYTE
SpeedY 		    	BYTE
SpeedXdec 	    	BYTE
SpeedX 		    	BYTE

character_tmp_isoX				word	;X top left on screen location
character_tmp_isoY				word	;Y top left on screen location
character_tmp_isoY_center		word	;Y sprite center on screen location
;-----
Moving									byte	; 0 not moving
Life									byte
ControlFlags							byte		;b7:killing this actor(0no,1yes), (if it's dying) 
													;b6 = Check player shots(0no,1yes)
													;b5 = Check player collision(0no,1yes)
													;b4 = Script_controlled, 0 not, 1 yes
													;b3 = Player controlled, 0 not, 1 yes
													;b2 = Usable, 0 not, 1 yes (must be collisionable b5=1)
													;b1 = Update on conversation on, 0 no 1 yes
													;b0 = Animate on conversation on, 0 no 1 yes
										;ControlFlags
SpriteId								byte		;from 0 to N
LogicUpdatePtr							word
kill_logic_ptr							word
shot_collision_ptr						word
shape_info_ptr							word
update_scenes_ptr						word
usable_script_table_index				byte
backgroundCollisionListPtr				word

;------		17 bytes 
ActorScriptedKillScriptNumber			byte		;parameter for ActorScriptedKill
													;b6: 	no collision with player shots if NOT set
WrittingPageWhenStartedKillingActor		byte		;used just when ControlFlags bit7 is on					
ANIM_CNT								byte
Counter									byte
Status									byte
Parameter								byte

character_prev_Isopx_X_queue	ds 4
character_prev_Isopx_Y_queue	ds 4		
character_scene_queue			ds 2


advancing						byte
enemy_direction					byte	;0right 1down 2left 3up

firstSpriteId					byte	;this is for 4 directions, 4 frames per direction
local_value_0					byte
local_value_1					byte

foo								ds	128-53;64-47

		ENDSTRUCT
;128 bytes!
*/