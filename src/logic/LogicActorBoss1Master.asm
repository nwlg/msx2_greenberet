;This entity manages all boss orchestration 
;it shouldn't have visual representation but it should spawns/kills/count other actors



BOSS1MASTER_STATUS_START_TRUCK              equ     0
BOSS1MASTER_STATUS_TRUCK_RUNNING            equ     1
BOSS1MASTER_STATUS_TRUCK_STOPPED            equ     2
BOSS1MASTER_STATUS_FIRST_WAVE               equ     3
BOSS1MASTER_STATUS_WAVE_REST_0              equ     4
BOSS1MASTER_STATUS_SECOND_WAVE              equ     5
BOSS1MASTER_STATUS_WAVE_REST_1              equ     6
BOSS1MASTER_STATUS_THIRD_WAVE               equ     7
BOSS1MASTER_STATUS_END                      equ     8




BOSS1MASTER_TRUCK_RUNNING_TIME              equ     BOSS1TRUCK_RUNNING_TIME+20


InitBoss1Master:
        ld      (ix+ACTOR.Status), BOSS1MASTER_STATUS_START_TRUCK
        ret

LogicBoss1Master:
        ld      a,(ix+ACTOR.Status)        
        call    jumpIndex
        dw      .status_start_truck
        dw      .status_truck_running
        dw      .status_truck_stopped              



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
        ret    