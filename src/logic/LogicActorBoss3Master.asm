BOSS3MASTER_DELAY_BETWEEN_COPTERS       equ         30
BOSS3MASTER_NUMBER_COPTERS              equ         4       ;number + 1

BOSS3MASTER_STATUS_REGULAR_OPERATION    equ             0
BOSS3MASTER_STATUS_WAITING_TO_FINISH    equ             1


InitBoss3Master:
        ld      [ix+ACTOR.Status],BOSS3MASTER_STATUS_REGULAR_OPERATION

        ld      (ix+ACTOR.Counter),BOSS3MASTER_DELAY_BETWEEN_COPTERS
        ld      (ix+ACTOR.YLevel),BOSS3MASTER_NUMBER_COPTERS
        xor     a
        ld      [BossHelperGenericVar],a
        ld      [ix+ACTOR.Parameter],a  ;it says if gyrocopter sfx must be played or not (not when all of them are dead)                
        ret

LogicBoss3Master:

        ld      a,[number_of_vblanks]
        and     00000111b
        jr      nz,1f

        ld      a,[ix+ACTOR.Parameter]
        or      a
        jr      nz,1f
        ld              a,SFX_GYROCOPTER
	call	        play_sfx_number	
1:

        ld      a,[ix+ACTOR.Status]
        or      a
        jr.     nz,.before_status_raining_end

        dec     (ix+ACTOR.Counter)
        ret     nz


		;ld              a,SFX_GYROCOPTER
		;call	        play_sfx_number	


        ld      (ix+ACTOR.Counter),BOSS3MASTER_DELAY_BETWEEN_COPTERS

        ld      a,(ix+ACTOR.YLevel)
        dec     a
        jp      z,.next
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

        ld      hl,BossHelperGenericVar
        inc     [hl]

        ld      h,16+16
        ld      c,ENEMY_BOSS_3_GYROCOPTER_ID
      
        jp   	AddEnemy        


.next:
        inc     [ix+ACTOR.Status]
        ld      [ix+ACTOR.Counter],BOSS4MASTER_DELAY_FINISHING        ;last delay
        ret


.before_status_raining_end:

        ;do nothing at the moment
        ld      a,[BossHelperGenericVar]
        or      a
        ret     nz

        ;ld      a,#ff
        ;ld      [sfx_current_sfx],a             ;stop potential background heli sfx
        ld      [ix+ACTOR.Parameter],1

        ;all enemies killed
        ;wait some time
        dec     [ix+ACTOR.Counter]
        ret     nz
        ;time over
        ;next !!!!
        call    MuteSound

        xor      a
        ld       [new_actor_ptr],a              ;it's going to be the subsubstatus for GameNextStage
        jr.     nextSubStatus
      