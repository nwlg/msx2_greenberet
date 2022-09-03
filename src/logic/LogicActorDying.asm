DYING_COUNTER_MAX       equ     15

InitActorDying:
        ld      b,SCENE_ACTOR_DYING_RIGHT_0

InitActorDyingCommon:        
        ld	a,[ix+ACTOR.Parameter]
        ld      [ix+ACTOR.Direction],a
        ;b set
        add     b
        ld      [ix+ACTOR.SpriteId],a
        ld      [ix+ACTOR.Counter],DYING_COUNTER_MAX
        ret


InitActorDogDying:
        ld      b,SCENE_ACTOR_DOG_DYING_RIGHT_0
        jr.     InitActorDyingCommon

LogicActorDying:
        dec     (ix+ACTOR.Counter)
        ret     nz
        ld      (ix+ACTOR.Life),0
        ret


UpdateDyingScene:
        bit     0,(ix+ACTOR.Counter)
        jr      z,1f 
        res     4,(ix+ACTOR.ControlFlags)
        ret
1:
        set     4,(ix+ACTOR.ControlFlags)
        ret