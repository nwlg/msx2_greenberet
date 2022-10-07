    
BOSS4MASTER_NUMBER_BURNERS              equ         4       ;number + 1
BOSS4MASTER_DELAY_FINISHING             equ         40  




InitBoss4Master:
        ld      (ix+ACTOR.YLevel),BOSS4MASTER_NUMBER_BURNERS
        ld      [ix+ACTOR.Counter],BOSS4MASTER_DELAY_FINISHING
        xor     a
        ld      [BossHelperGenericVar],a
        ret



LogicBoss4Master:
        call    Boss1TruckBackgroundStrategy

        ld      a,[BossHelperGenericVar]
        or      a
        ret     nz

        ld      a,(ix+ACTOR.YLevel)     
        dec     a
        jr.     z,.aboutToFinish                     ;next sub status!!
        ld      (ix+ACTOR.YLevel),a

        
;C -  Actor ID
;B -  Parameter
;DE - WorldX
;H  - Y
        cpl
        and     #01
        ld      b,a
        ;ld      c,a
        ld      de,(map_step_counter+1)
        ld      hl,16
        add     hl,de                       ;X left edge of the screen 
        ex      de,hl
        ;ld      b,RIGHT_DIRECTION           ;facing at

        ld      hl,BossHelperGenericVar
        inc     [hl]

        ld      h,ON_SCREEN_Y_FLOOR
        ld      c,ENEMY_BOSS_4_BURNER_ID
        jp   	AddEnemy        

.aboutToFinish:
        dec     [ix+ACTOR.Counter]
        ret     nz

        xor      a
        ld       [new_actor_ptr],a              ;it's going to be the subsubstatus for GameNextStage

        call    MuteSound

        jr.     nextSubStatus