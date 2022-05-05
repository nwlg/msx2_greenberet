PROTA_RIGHT_SPEED       equ     SCROLL_SPEED
PROTA_LEFT_SPEED       equ     -SCROLL_SPEED


InitProta:
        ld              [ix+ACTOR.Direction],0

        ret



LogicProta:
		ld              a,[ControlStatus]       ;1s2TRLDU
		;ld	        bc,14
		bit             3,a                     ;R?
		jr.	        nz,.right
                bit             2,a
                jr.             nz,.left
		jr.	        .stop

.right
                ld              a,RIGHT_DIRECTION
                ld              b,SCENE_PLAYER_RIGHT_0
                call            CheckIfDirectionChangedAndUpdateSpriteId


                ld              a,[prota+ACTOR.X]
                cp              #84
                ld              a,1
                jr              c,.skip_push_scroll
                ld              (requests),a                
.skip_push_scroll:                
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

.stop:
                xor             a
                ld              (ix+ACTOR.Moving),a
                ld              (requests),a
                ld              de,00
                jp              SetActorSpeedX





UpdatePlayerScene:
                ld              a,(ix+ACTOR.Moving)
                or              a
                ret             z

                ld              b,3
                jp              Anim4FramesActor



; a - current direction, 0 for example
; b - new scene if needed SCENE_PLAYER_RIGHT_0 for example
CheckIfDirectionChangedAndUpdateSpriteId:
                cp              [ix+ACTOR.Direction] ;old direction
                ret             z
                ld              [ix+ACTOR.Direction],a
                ld              [ix+ACTOR.SpriteId],b
                ret
