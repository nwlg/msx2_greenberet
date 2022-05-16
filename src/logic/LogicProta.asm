PROTA_RIGHT_SPEED       equ     SCROLL_SPEED
PROTA_LEFT_SPEED       equ     -SCROLL_SPEED


InitProta:
        ld              [ix+ACTOR.Direction],0

        ret



LogicProta:
                ld              hl,ProtaStabCounter
                ld              a,(hl)
                or              a
                jr              z,.nostabbing
                dec             (hl)
                ret             nz
                ld              a,[ix+ACTOR.Direction]       
                or              a
                jr.             z,.setrightscene
;.setleftscene:
                ld              [ix+ACTOR.SpriteId],SCENE_PLAYER_LEFT_0
                ret
.setrightscene:
                ld              [ix+ACTOR.SpriteId],SCENE_PLAYER_RIGHT_0                
                ret

.nostabbing:
		ld              a,[ControlStatus]       ;1s2TRLDU
                bit             4,a
                jr.             nz,.stab
		bit             3,a                     ;R?
		jr.	        nz,.right
                bit             2,a
                jr.             nz,.left

		jr.	        .stop

.right
                ld              a,RIGHT_DIRECTION
                ld              b,SCENE_PLAYER_RIGHT_0
                call            CheckIfDirectionChangedAndUpdateSpriteId

                ld              a,1
                ld              (ix+ACTOR.Moving),a
                ;Set player speed
                ld              de,PROTA_RIGHT_SPEED
                jp              SetActorSpeedX

.left:
                ld              a,LEFT_DIRECTION
                ld              b,SCENE_PLAYER_LEFT_0
                call            CheckIfDirectionChangedAndUpdateSpriteId

                ld              [ix+ACTOR.Direction],1
                ld              (ix+ACTOR.Moving),1
                xor             a
                ld              (requests),a

                ld              de,PROTA_LEFT_SPEED
                jp              SetActorSpeedX


.stab:
                ld              a,[ProtaStabCounter]
                or              a
                ret             nz
                ld              a,PROTA_STAB_COUNTER_MAX
                ld              [ProtaStabCounter],a  ;set stab counter 
                xor             a
                ld              (ix+ACTOR.Moving),a
                ld              a,[ix+ACTOR.Direction]
                or              a
                jr              nz,.stableft
;.stabright:
                ld              (ix+ACTOR.SpriteId),SCENE_PLAYER_SLASH_RIGHT_0
                ret
.stableft:
                ld              (ix+ACTOR.SpriteId),SCENE_PLAYER_SLASH_LEFT_0
                ret


.stop:
                xor             a
                ld              (ix+ACTOR.Moving),a
                ld              (requests),a
                ld              de,00
                jp              SetActorSpeedX





UpdateProtaScene:
                ld              a,(ix+ACTOR.Moving)
                or              a
                ret             z

                ld              b,1
                jp              Anim4FramesActor



; a - current direction, 0 for example
; b - new scene if needed SCENE_PLAYER_RIGHT_0 for example
CheckIfDirectionChangedAndUpdateSpriteId:
                cp              [ix+ACTOR.Direction] ;old direction
                ret             z
                ld              [ix+ACTOR.Direction],a
                ld              [ix+ACTOR.SpriteId],b
                ret
