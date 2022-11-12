
; BEWARE OF THIS !!!Using CollisionCfg and Parameter as pointer to table!!!!

BOSS3GYRO_SPEED_X           equ         #0500
BOSS3GYRO_SPEED_Y           equ         #0300
BOSS3GYRO_SHOTTING_RATIO    equ         #3


InitBoss3Gyrocopter:
        inc     (ix+ACTOR.Moving)
        ld      hl,Boss3MovementTable
        ld      (ix+ACTOR.CollisionCfg+0),l
        ld      (ix+ACTOR.CollisionCfg+1),h
        ld      (ix+ACTOR.firstSpriteId),BOSS3GYRO_SHOTTING_RATIO
        
        jp      Boss3GyrocopterConsumeMovementTable




LogicBoss3Gyrocopter:
        dec     (ix+ACTOR.Counter)
        ret     nz
        ;jp      Boss3GyrocopterConsumeMovementTable
 



;sets up actor speed, spriteid and counter
Boss3GyrocopterConsumeMovementTable:

        ;ld      hl,MainLogicCounter
        ;ld      a,(hl)
        ;cp      GYROCOPTER_MAX_BOMBS
        ;jr      nc,1f                   ;too many bombs

        ld      a,(ix+ACTOR.Y)
        cp      52;60;80;100
        jr      nc,1f           ;too low

        dec     (ix+ACTOR.firstSpriteId)
        jr      nz,1f
        
        ld      (ix+ACTOR.firstSpriteId),BOSS3GYRO_SHOTTING_RATIO
        ld      a,r
        and     00000001b
        jr      nz,1f

        ld      a,[current_number_of_actors]
        cp      8               ;never lot of bombs
        jr      nc,1f                   ;if not bomb, carry on with bau

        ;inc     (hl)
        
        ;release bomb!
        ld      c,ENEMY_BOSS_3_FALLING_SHELL
        ld	e,(ix+ACTOR.XWorld+0)
        ld	d,(ix+ACTOR.XWorld+1)            
        ld	h,(ix+ACTOR.Y)
        ;ld	a,(ix+ACTOR.Y)
        ;add     8
        ;ld      h,a
        call   	AddEnemy

1:        


        ld      l,(ix+ACTOR.CollisionCfg+0)
        ld      h,(ix+ACTOR.CollisionCfg+1)
        ld      a,(hl)
        inc     a
        jr      nz,1f
        ld      hl,Boss3MovementTable       ;reset
        ld      a,(hl)
1:        
        ld      (ix+ACTOR.Counter),a        ;how much time at this speed
        inc     hl
        ex      de,hl           ;save for now on DE

        push    ix
        pop     bc
        ld      hl,ACTOR.SpeedYdec
        add     hl,bc
        ex      de,hl           ;hl source, de dest... ready!
[4]     ldi
        ld      (ix+ACTOR.CollisionCfg+0),l
        ld      (ix+ACTOR.CollisionCfg+1),h           ;next pointer
        

        bit     7,(ix+ACTOR.SpeedX) ;if 1-> negative -> left Sprite Id
        jr      z,.right
        ;left
        ld      (ix+ACTOR.SpriteId), SCENE_HELI_LEFT_0
        ret
.right:
        ld      (ix+ACTOR.SpriteId), SCENE_HELI_RIGHT_0
        ret




Boss3MovementTable:
            ;delay, speedY, speedX
        ; db  40-8
        ; dw  #0000, BOSS3GYRO_SPEED_X        ;going right
        db  2
        dw  BOSS3GYRO_SPEED_Y, BOSS3GYRO_SPEED_X        ;going right down

        db  6-2
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right

        db  2
        dw  -BOSS3GYRO_SPEED_Y, BOSS3GYRO_SPEED_X        ;going right up

        db  6-2
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right

        db  2
        dw  BOSS3GYRO_SPEED_Y, BOSS3GYRO_SPEED_X        ;going right down

        db  6-2
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right

        db  2
        dw  -BOSS3GYRO_SPEED_Y, BOSS3GYRO_SPEED_X        ;going right up

        db  6-2-1
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right



        db  10-3
        dw  BOSS3GYRO_SPEED_Y, #0000        ;going down



        ; db  40-8-2
        ; dw  #0000, -BOSS3GYRO_SPEED_X        ;going left
        db  2
        dw  BOSS3GYRO_SPEED_Y, -BOSS3GYRO_SPEED_X        ;going left down

        db  6-2
        dw  #0000, -BOSS3GYRO_SPEED_X        ;going left

        db  2
        dw  -BOSS3GYRO_SPEED_Y, -BOSS3GYRO_SPEED_X        ;going left up

        db  6-2
        dw  #0000, -BOSS3GYRO_SPEED_X        ;going left

        db  2
        dw  BOSS3GYRO_SPEED_Y, -BOSS3GYRO_SPEED_X        ;going left down

        db  6-2
        dw  #0000, -BOSS3GYRO_SPEED_X        ;going left

        db  2
        dw  -BOSS3GYRO_SPEED_Y, -BOSS3GYRO_SPEED_X        ;going left up

        db  6-2-1
        dw  #0000, -BOSS3GYRO_SPEED_X        ;going left



        db  10-3
        dw  BOSS3GYRO_SPEED_Y, #0000        ;going down



        ; db  40-8-2
        ; dw  #0000, BOSS3GYRO_SPEED_X        ;going right
        db  2
        dw  BOSS3GYRO_SPEED_Y, BOSS3GYRO_SPEED_X        ;going right down

        db  6-2
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right

        db  2
        dw  -BOSS3GYRO_SPEED_Y, BOSS3GYRO_SPEED_X        ;going right up

        db  6-2
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right

        db  2
        dw  BOSS3GYRO_SPEED_Y, BOSS3GYRO_SPEED_X        ;going right down

        db  6-2
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right

        db  2
        dw  -BOSS3GYRO_SPEED_Y, BOSS3GYRO_SPEED_X        ;going right up

        db  6-2-1
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right


        db  8
        dw  BOSS3GYRO_SPEED_Y, #0000        ;going right down


        db  (7*3+1)+1;-8+4 ;-10-3;+2
        dw  -BOSS3GYRO_SPEED_Y, #0000        ;going up

        db  40-1-8-2
        dw  #0000, -BOSS3GYRO_SPEED_X        ;going left

;        db  10-3
;        dw  -BOSS3GYRO_SPEED_Y, #0000        ;going up
/*
        db  10-3
        dw  BOSS3GYRO_SPEED_Y, #0000        ;going down

        db  40-1-8-2
        dw  #0000, -BOSS3GYRO_SPEED_X        ;going left

        db  7*3+1;+2
        dw  -BOSS3GYRO_SPEED_Y, #0000        ;going up
*/
        db  #ff ;end