ARTILLERY_GUY_SHOOT_MAX_COUNTER         equ     40


InitArtilleryGuy:            
            ld      (ix+ACTOR.Direction), LEFT_DIRECTION
            jr.     LogicArtilleryGuy.common
            



LogicArtilleryGuy:
            dec     (ix+ACTOR.Counter)
            ret     nz

.common:            
            ld      c,ENEMY_ARTILLERY_SHELL
        	ld		e,(ix+ACTOR.XWorld+0)
            ld		d,(ix+ACTOR.XWorld+1)
            ld		h,(ix+ACTOR.Y)
            call   	AddEnemy

            ld      (ix+ACTOR.Counter), ARTILLERY_GUY_SHOOT_MAX_COUNTER
            ret