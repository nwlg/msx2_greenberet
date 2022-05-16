DYING_COUNTER_MAX       equ     15

InitActorDying:
        ld		a,[ix+ACTOR.Parameter]
        ld      [ix+ACTOR.Direction],a
        ld      b,SCENE_ACTOR_DYING_RIGHT_0
        add     b
        ld      [ix+ACTOR.SpriteId],a
        ld      [ix+ACTOR.Counter],DYING_COUNTER_MAX
        ret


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