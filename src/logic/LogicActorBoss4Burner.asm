BOSS4_STATUS_WALKING                    equ     0
BOSS4_STATUS_WAITING_TO_BURN            equ     1

BOSS4_WAITING_COUNTER                   equ     10
BOSS4_WALKING_COUNTER                   equ     15

BOSS4_STANDING_UP                       equ     0
BOSS4_DUCKING                           equ     1

;YLevel is actor is ducking or not  0 not, 1 yes (it's ducking)


InitBoss4Burner:
                ;SFX
		ld              a,SFX_BOSSES
		call	        play_sfx_number

            ld		(ix+ACTOR.Status),BOSS4_STATUS_WALKING
            ld      (ix+ACTOR.Counter),BOSS4_WALKING_COUNTER
            ld      [ix+ACTOR.YLevel],BOSS4_STANDING_UP

			ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a
            or      a           ;staring right don't change anything
            jr      z,.common
            ;staring left
       		ld      hl,(map_step_counter+1)
            ld      de,240
            add     hl,de                       ;X right edge of the screen 
            ld      [ix+ACTOR.XWorld+0],l
            ld      [ix+ACTOR.XWorld+1],h            

.common:
            ld      [ix+ACTOR.YLevel],BOSS4_STANDING_UP
			call	jumpIndex
			dw		.init_right
			dw		.init_left
.init_right:
            ld		[ix+ACTOR.SpriteId],SCENE_BOSS4_WALKING_RIGHT_0					
            ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR
            jp  	SetActorSpeedX										


.init_left:           
            ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR
            call	SetActorSpeedX
            ld		[ix+ACTOR.SpriteId],SCENE_BOSS4_WALKING_LEFT_0
            ret



LogicBoss4Burner:
            dec     (ix+ACTOR.Counter)
            ret     nz

            ld      a,(ix+ACTOR.Status)
            call	jumpIndex
			dw		.walking
            dw      .waitingtoburn

.walking:
            ;end walking
            ;check where is prota
            ;       if facing ... burn it
            ;       if not facing , turn around and walk towards him

            ld		iy,prota
			call	ActorOppositeActor
            or      a
            jr      nz,.isfacing
;not facing
            ld     [ix+ACTOR.Counter],BOSS4_WALKING_COUNTER ;AGAIN ... PROBLEMS IF USES () INSTEAD []
            ld      a,00000001b
            xor     (ix+ACTOR.Direction)
            ld      (ix+ACTOR.Direction),a  ;new direction
            jr.     InitBoss4Burner.common
.isfacing:
            ;burn: decide if standing up or not, and set countdown to burn
            ;ld     a,BOSS4_WAITING_COUNTER          ;TODO: investigate on this
            ;ld     (ix+ACTOR.Counter),a             ;TODO: compiler doesn't work fine here
                                                    ;TODO: try ld     (ix+ACTOR.Counter),BOSS4_WAITING_COUNTER
            ld     [ix+ACTOR.Counter],BOSS4_WAITING_COUNTER
            inc    (ix+ACTOR.Status)
            dec    (ix+ACTOR.Moving)
            ;we decide if standing up or ducking
            ld      a,(TickCounter)
            and     #01
            ld      [ix+ACTOR.YLevel],a     ;0 up, 1 ducking
            ret     z

            ld      a,[ix+ACTOR.Direction]  ;0 right , 1 left
            add     SCENE_BOSS4_DUCKING_RIGHT   ;so ducking left or ducking right
            ld      [ix+ACTOR.SpriteId],a
            ret


.waitingtoburn:
            ;burn 
            ;decide walking direction and walk

            dec     (ix+ACTOR.Status)
            ld      [ix+ACTOR.Counter],BOSS4_WALKING_COUNTER    ;TODO: realize about this : ld  (ix+ACTOR.Counter),BOSS4_WALKING_COUNTER    compiler doesn't generate the right code!!! 

        	ld		c,ENEMY_BOSS_4_BAZOOKA_FIRE_ID;BAZOOKA_FIRE_ID
		    ld		a,(ix+ACTOR.Direction)
            or      a
            ld      de,OFFSET_FLAMETHROWER_FROM_PROTA
            jr      z,1f
            ld      de,-OFFSET_FLAMETHROWER_FROM_PROTA
1:        

            ld		l,(ix+ACTOR.XWorld+0)
            ld		h,(ix+ACTOR.XWorld+1)
            add     hl,de
            ex      de,hl;data on de

            ld              a,[ix+ACTOR.YLevel]
            or              a
            ld              b,16-4
            jr              nz,1f
            ld              b,8-4
1:
     		ld		a,(ix+ACTOR.Y)
            add             b;8
            ;ld		a,(ix+ACTOR.Y)
            ;add     4
            ld      h,a
            ld      b,[ix+ACTOR.Direction]
            call    AddEnemy

            inc    (ix+ACTOR.Moving)
            
            ld		iy,prota
			call	ActorOppositeActor
            or      a
            jr      nz,.isfacing2
;not facing
            
            ld      a,00000001b
            xor     (ix+ACTOR.Direction)
            ld      (ix+ACTOR.Direction),a  ;new direction
            jr.     InitBoss4Burner.common
.isfacing2:
            ;burn: decide if standing up or not, and set countdown to burn
            ld      a,(ix+ACTOR.Direction)
            jr.     InitBoss4Burner.common

