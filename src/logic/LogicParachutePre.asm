
PARACHUTE_PRE_STAY_TIME     equ     1;4 ;actually removing this first step!


InitParachutePre:
                ;SFX
		ld              a,SFX_BOSSES
		call	        play_sfx_number

        ld      (ix+ACTOR.Counter),PARACHUTE_PRE_STAY_TIME
        ret



LogicParachutePre:
        dec     (ix+ACTOR.Counter)
        ret     nz
        ;;;ld      (ix+ACTOR.Life),0
        ;ret

        ld      hl,current_number_of_actors
        dec     (hl)

        ;we don't spawn another actor... we convert this in in jumping guy
        ;current ix is iy
;C -  Actor ID
;B -  Parameter
;DE - WorldX
;H  - Y
;iy - ptr struct
        push    ix
        pop     iy
        ld      c,ENEMY_PARACHUTE_ID
        ;ld      b,LEFT_DIRECTION
		ld		e,(ix+ACTOR.XWorld+0)
		ld		d,(ix+ACTOR.XWorld+1)
        ld      hl,8
        add     hl,de
        ex      de,hl
		ld		a,(ix+ACTOR.Y)
        add     8
        ld      h,a
        jp    AddFixedActor

        