BOSS1TRUCK_SPEED            equ     #0400
BOSS1TRUCK_RUNNING_TIME     equ     40+1+3+2+1


InitBoss1Truck:
        ld      (ix+ACTOR.Counter), BOSS1TRUCK_RUNNING_TIME
        ld      (ix+ACTOR.Status),0

        ld      (ix+ACTOR.Moving),1

        ;   DE = SpeedX
        ;   HL = SpeedY
        ld      de,BOSS1TRUCK_SPEED
        ld      hl,#0000
        jp      SetActorSpeed



LogicBoss1Truck:
        ld      a,(ix+ACTOR.Status)        
        call    jumpIndex
        dw      .status_truck_running
        dw      .status_truck_standing_by

.status_truck_running:
        dec     (ix+ACTOR.Counter)
        ret     nz

        ld      de,#0000
        call    SetActorSpeedX
        
        inc      (ix+ACTOR.Status)

.status_truck_standing_by:
        ret