
PARACHUTE_PRE_STAY_TIME     equ     4


InitParachutePre:
        ld      (ix+ACTOR.Counter),PARACHUTE_PRE_STAY_TIME
        ret



LogicParachutePre:
        dec     (ix+ACTOR.Counter)
        ret     nz
        ;;;ld      (ix+ACTOR.Life),0
        ;ret
        ld		c,ENEMY_PARACHUTE_ID
		;ld		b,(ix+ACTOR.Direction)
		ld		e,(ix+ACTOR.XWorld+0)
		ld		d,(ix+ACTOR.XWorld+1)
        ld      hl,8
        add     hl,de
        ex      de,hl
		ld		a,(ix+ACTOR.Y)
        add     8
        ld      h,a
		call  	AddEnemy
        jp      DismissActor

        