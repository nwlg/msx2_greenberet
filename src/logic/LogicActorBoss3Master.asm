BOSS3MASTER_DELAY_BETWEEN_COPTERS       equ         30
BOSS3MASTER_NUMBER_COPTERS              equ         4       ;number + 1

InitBoss3Master:
        ;xor     a
        ;ld      (MainLogicCounter),a
        ld      (ix+ACTOR.Counter),BOSS3MASTER_DELAY_BETWEEN_COPTERS
        ld      (ix+ACTOR.YLevel),BOSS3MASTER_NUMBER_COPTERS
        ret

LogicBoss3Master:
        dec     (ix+ACTOR.Counter)
        ret     nz

        ld      (ix+ACTOR.Counter),BOSS3MASTER_DELAY_BETWEEN_COPTERS

        ld      a,(ix+ACTOR.YLevel)
        dec     a
        ret     z
        ld      (ix+ACTOR.YLevel),a

        
;C -  Actor ID
;B -  Parameter
;DE - WorldX
;H  - Y
        ld      c,a
        ld		de,(map_step_counter+1)
        ld      hl,32+16
        add     hl,de                       ;X left edge of the screen 
        ex      de,hl
        ld      h,16+16
        ld      c,ENEMY_BOSS_3_GYROCOPTER_ID
        jp   	AddEnemy        


  