    
BOSS4MASTER_NUMBER_BURNERS              equ         2       ;number + 1


InitBoss4Master:
        ld      (ix+ACTOR.YLevel),BOSS4MASTER_NUMBER_BURNERS




LogicBoss4Master:
        call    Boss1TruckBackgroundStrategy
        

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
        ld      hl,16
        add     hl,de                       ;X left edge of the screen 
        ex      de,hl
        ld      b,RIGHT_DIRECTION           ;facing at
        ld      h,ON_SCREEN_Y_FLOOR
        ld      c,ENEMY_BOSS_4_BURNER_ID
        jp   	AddEnemy        

