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
        ret

LogicBoss3Master:

        ld      a,[number_of_vblanks]
        and     00000111b
        jr      nz,1f

        ld              a,SFX_GYROCOPTER
	call	        play_sfx_number	
1:

        ld      a,[ix+ACTOR.Status]
        or      a
        jr.     nz,LogicBoss2Master.status_raining_end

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
        ret