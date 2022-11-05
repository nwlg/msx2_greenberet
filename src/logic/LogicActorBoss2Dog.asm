BOSS2DOG_SPEED_X            equ     #04a0
BOSS2DOG_OFFSET_LEFT_X      equ     16
BOSS2DOG_OFFSET_RIGHT_X     equ     240

InitBoss2Dog:
                ;SFX
		ld              a,SFX_BOSSES
		call	        play_sfx_number

    		ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a  ;it's needed for dying scene
            or      a
            jr      z,.left
;right
            ;scene already set
            ld      de,BOSS2DOG_OFFSET_RIGHT_X
            ld      bc,-BOSS2DOG_SPEED_X
            jr      1f
.left:
            ld      (ix+ACTOR.SpriteId), SCENE_DOG_RIGHT_0
            ld      de,BOSS2DOG_OFFSET_LEFT_X
            ld      bc,BOSS2DOG_SPEED_X

1:

            ld		hl,(map_step_counter+1)
            add     hl,de                       ;X left edge of the screen 
            ld      (ix+ACTOR.XWorld+0),l
            ld      (ix+ACTOR.XWorld+1),h

            push    bc
            pop     de
            ;ld      de,BOSS2DOG_SPEED_X
            ld      hl,0
            jp      SetActorSpeed
           


LogicBoss2Dog:
            ret


UpdateBoss2DogScene:
			ld				b,1
			jp				Anim2FramesActor
            