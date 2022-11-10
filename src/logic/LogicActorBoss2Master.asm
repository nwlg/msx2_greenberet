


BOSS2MASTER_STATUS_RAINING_DOGS     equ      0
BOSS2MASTER_STATUS_RAINING_END      equ      1




InitBoss2Master:
        ld      hl,Boss2MasterEnemiesXWorldSpeedX
        ld      (TempData2),hl
        ld      (ix+ACTOR.Status), BOSS2MASTER_STATUS_RAINING_DOGS
        ld      (ix+ACTOR.Counter), 60  ;first delay
        xor     a
        ld      [BossHelperGenericVar],a
        ret

LogicBoss2Master:
        ld      a,(ix+ACTOR.Status)        
        call    jumpIndex
        dw      .status_raining_dogs        
        dw      .status_raining_end

.status_raining_dogs:
        dec     (ix+ACTOR.Counter)
        ret     nz
        ;consume from list
        ld      hl,(TempData2)        
        ld      a,(hl)      ;delay
        inc     a
        jr      z,.nextStatus
        ld      (ix+ACTOR.Counter),a
        inc     hl
        ld      b,(hl)
        inc     hl
        ld      (TempData2),hl

        ld      hl,BossHelperGenericVar
        inc     [hl]

        ;b parameter set
        ld      c,ENEMY_BOSS_2_DOG_ID
        ld		h,ON_SCREEN_Y_FLOOR+8
        ;de doesn't matter ... enemy will stablish that
        jp   	AddEnemy        

.nextStatus:
        inc     (ix+ACTOR.Status) 
        ret



.status_raining_end:
        ;do nothing at the moment
        ld      a,[BossHelperGenericVar]
        or      a        
        ret     nz
        
        call    MuteSound

        xor      a
        ld       [new_actor_ptr],a              ;it's going to be the subsubstatus for GameNextStage
        jr.     nextSubStatus





Boss2MasterEnemiesXWorldSpeedX:
;Delay                          BYTE (for next dog, not the current) . 255 means end!!!
;Direction                      BYTE


        db      13,LEFT_DIRECTION
        db      13,LEFT_DIRECTION
        db      13,LEFT_DIRECTION
        db      43,LEFT_DIRECTION


        db      15,RIGHT_DIRECTION
        db      15,RIGHT_DIRECTION
        db      15,RIGHT_DIRECTION
        db      43,RIGHT_DIRECTION


        db      11,LEFT_DIRECTION
        db      11,LEFT_DIRECTION
        db      11,LEFT_DIRECTION
        db      43,LEFT_DIRECTION

        db      9,RIGHT_DIRECTION
        db      9,RIGHT_DIRECTION
        db      3,LEFT_DIRECTION        
        db      9,RIGHT_DIRECTION        
        db      40,RIGHT_DIRECTION

        db      7,LEFT_DIRECTION
        db      7,RIGHT_DIRECTION
        db      7,LEFT_DIRECTION
        db      7,RIGHT_DIRECTION
        db      7,LEFT_DIRECTION
        db      12,LEFT_DIRECTION
        db      50,RIGHT_DIRECTION

        db      #ff