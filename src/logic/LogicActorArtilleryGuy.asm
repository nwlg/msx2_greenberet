ARTILLERY_GUY_SHOOT_MAX_COUNTER         equ     100


InitArtilleryGuy:
            ld      (ix+ACTOR.Counter), ARTILLERY_GUY_SHOOT_MAX_COUNTER
            ld      (ix+ACTOR.Direction), LEFT_DIRECTION
            ret



LogicArtilleryGuy:
            dec     (ix+ACTOR.Counter)
            ret     nz
            ld      (ix+ACTOR.Counter), ARTILLERY_GUY_SHOOT_MAX_COUNTER
            ret