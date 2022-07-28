PARACHUTE_Y_SPEED        equ     #0200
PARACHUTE_X_SPEED        equ     -#0180



InitParachute:
;   DE = SpeedX
;   HL = SpeedY
        ld      de, PARACHUTE_X_SPEED
        ld      hl, PARACHUTE_Y_SPEED
        jp      SetActorSpeed

LogicParachute:
        ld      a,(ix+ACTOR.Y)
        cp      #5a
        ret     c
        ld      (ix+ACTOR.Life),0
        ret