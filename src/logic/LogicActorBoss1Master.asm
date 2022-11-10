;This entity manages all boss orchestration 
;it shouldn't have visual representation but it should spawns/kills/count other actors



BOSS1MASTER_STATUS_START_TRUCK              equ     0
BOSS1MASTER_STATUS_TRUCK_RUNNING            equ     1
BOSS1MASTER_STATUS_TRUCK_STOPPED            equ     2
BOSS1MASTER_STATUS_WAVE_REST_0              equ     3
BOSS1MASTER_STATUS_FIRST_WAVE               equ     4
BOSS1MASTER_STATUS_WAVE_REST_1              equ     5
BOSS1MASTER_STATUS_SECOND_WAVE              equ     6
BOSS1MASTER_STATUS_WAVE_REST_2              equ     7
BOSS1MASTER_STATUS_THIRD_WAVE               equ     8
BOSS1MASTER_STATUS_WAVE_REST_3              equ     9
BOSS1MASTER_STATUS_END                      equ     10




BOSS1MASTER_TRUCK_RUNNING_TIME              equ     BOSS1TRUCK_RUNNING_TIME+20
BOSS1MASTER_DELAY_0                         equ     20

InitBoss1Master:
        ld      hl,Boss1MasterEnemies
        ld      (TempData2),hl
        ld      (ix+ACTOR.Status), BOSS1MASTER_STATUS_START_TRUCK
        ret

LogicBoss1Master:
        ld      a,(ix+ACTOR.Status)        
        call    jumpIndex
        dw      .status_start_truck
        dw      .status_truck_running
        dw      .status_truck_stopped    
        dw      .status_delay_0  
        dw      .status_first_wave        
        dw      .status_delay_0 
        dw      .status_first_wave
        dw      .status_delay_0 
        dw      .status_first_wave
        dw      .status_setlastdelay
        dw      .wait_once_all_killed_and_exit

.status_start_truck:
;C -  Actor ID
;B -  Parameter
;DE - WorldX
;H  - Y
        ld		de,(map_step_counter+1)
        ld      hl,56-20-16-8
        add     hl,de                       ;X left edge of the screen 
        ex      de,hl

        ld      c,ENEMY_BOSS_1_TRUCK_ID
        ;b
        ld		h,ON_SCREEN_Y_FLOOR
        call   	AddEnemy

        ld      (ix+ACTOR.Counter),BOSS1MASTER_TRUCK_RUNNING_TIME
        inc     (ix+ACTOR.Status)
        ret

.status_truck_running:
        dec     (ix+ACTOR.Counter)
        ret     nz        
        inc     (ix+ACTOR.Status)
        ret

.status_truck_stopped:
        ld      (ix+ACTOR.Counter),BOSS1MASTER_DELAY_0
        inc     (ix+ACTOR.Status)
        ret    


.status_delay_0:
        dec     (ix+ACTOR.Counter)
        ret     nz        
        inc     (ix+ACTOR.Status)
        ld      (ix+ACTOR.Counter),BOSS1MASTER_DELAY_0/2
        ld      (ix+ACTOR.Direction),4
        ret

.status_first_wave:
        dec     (ix+ACTOR.Counter)
        ret     nz 
        ld      a,(ix+ACTOR.Direction)
        call    jumpIndex
        dw      .status_first_wave_end
        dw      .status_first_wave_ene_0
        dw      .status_first_wave_ene_1
        dw      .status_first_wave_ene_2
        dw      .status_first_wave_ene_2
.status_first_wave_end:
        jr.     .status_truck_stopped

.status_first_wave_ene_0:
        call    .getNextEnemy
        jr.     1f        
.status_first_wave_ene_1:
        call    .getNextEnemy
        jr.     1f        
.status_first_wave_ene_2:
        call    .getNextEnemy
1:      
        ld      c,a
        ld		de,(map_step_counter+1)
        ld      hl,128+64+16+6
        add     hl,de                       ;X left edge of the screen 
        ex      de,hl
        ;de ready

        ld      hl,BossHelperGenericVar
        inc     [hl]

        ld      b,LEFT_DIRECTION
        ld		h,ON_SCREEN_Y_FLOOR
        call   	AddEnemy

        ld      iy,[new_actor_ptr]
        set     0,[iy+ACTOR.ControlFlags]       ;setting ready for boss child death callback

        dec     (ix+ACTOR.Direction)
        ld      (ix+ACTOR.Counter),BOSS1MASTER_DELAY_0/2
        ret        
        
.status_setlastdelay:
         ld      (ix+ACTOR.Counter),BOSS1MASTER_DELAY_0*2
         inc     (ix+ACTOR.Status)
         ret
.wait_once_all_killed_and_exit:
        ;do nothing at the moment
        ld      a,[BossHelperGenericVar]
        or      a        
        ret     nz
        
        dec     (ix+ACTOR.Counter)
        ret     nz  

        call    MuteSound

        xor      a
        ld       [new_actor_ptr],a              ;it's going to be the subsubstatus for GameNextStage
        jr.     nextSubStatus
      


.getNextEnemy:
         ld     hl,(TempData2)
         ld     a,(hl)
         inc    hl
         ld     (TempData2),hl
         ret



Boss1MasterEnemies:
        db      ENEMY_REGULARGUY_ID, ENEMY_REGULARGUY_ID, ENEMY_JUMPINGGUY_ID, ENEMY_REGULARGUY_ID
        db      ENEMY_JUMPINGGUY_ID, ENEMY_REGULARGUY_ID, ENEMY_JUMPINGGUY_ID, ENEMY_REGULARGUY_ID
        db      ENEMY_JUMPINGGUY_ID, ENEMY_JUMPINGGUY_ID, ENEMY_JUMPINGGUY_ID, ENEMY_JUMPINGGUY_ID                