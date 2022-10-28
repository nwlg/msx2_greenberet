
PARAHUTE_GUY_STATUS_WAIT            equ     0
PARAHUTE_GUY_STATUS_FALLING         equ     1


InitParachuteGuy:
        ld      (ix+ACTOR.Counter),PARACHUTE_PRE_STAY_TIME
        ld      (ix+ACTOR.Status), PARAHUTE_GUY_STATUS_WAIT
        ld      (ix+ACTOR.Direction), LEFT_DIRECTION
        ret


LogicParachuteGuy:
        ld      a,(ix+ACTOR.Status)
        dec     a
        jr      nz,.statuswait
;falling
        ld      a,(ix+ACTOR.Y)
        cp      #66
        ret     c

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
        ld      c,ENEMY_JUMPINGGUY_ID
        ld      b,LEFT_DIRECTION
		ld		e,(ix+ACTOR.XWorld+0)
		ld		d,(ix+ACTOR.XWorld+1)
        ld      h,ON_SCREEN_Y_FLOOR
        jp    AddFixedActor


.statuswait:        
        dec     (ix+ACTOR.Counter)
        ret     nz
        call    InitParachute 
        ld		a,(ix+ACTOR.Y)
        add     8          
        ld		(ix+ACTOR.Y),a
        inc     (ix+ACTOR.Moving)       ;starts to move
        inc     (ix+ACTOR.Status)       ;falling status
        ret