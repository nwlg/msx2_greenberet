
; BEWARE OF THIS !!!Using CollisionCfg and Parameter as pointer to table!!!!

BOSS3GYRO_SPEED_X           equ         #0500
BOSS3GYRO_SPEED_Y           equ         #0300



InitBoss3Gyrocopter:
        inc     (ix+ACTOR.Moving)
        ld      hl,Boss3MovementTable
        ld      (ix+ACTOR.CollisionCfg+0),l
        ld      (ix+ACTOR.CollisionCfg+1),h
        
        jp      Boss3GyrocopterConsumeMovementTable




LogicBoss3Gyrocopter:
        dec     (ix+ACTOR.Counter)
        ret     nz
        jp      Boss3GyrocopterConsumeMovementTable
 



;sets up actor speed, spriteid and counter
Boss3GyrocopterConsumeMovementTable:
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
        db  40-8
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right

        db  10-3
        dw  BOSS3GYRO_SPEED_Y, #0000        ;going down

        db  40-8
        dw  #0000, -BOSS3GYRO_SPEED_X        ;going left

        db  10-3
        dw  BOSS3GYRO_SPEED_Y, #0000        ;going down


        db  40-8
        dw  #0000, BOSS3GYRO_SPEED_X        ;going right

        db  10-3
        dw  BOSS3GYRO_SPEED_Y, #0000        ;going down

        db  40-1-8
        dw  #0000, -BOSS3GYRO_SPEED_X        ;going left

        db  7*3+2
        dw  -BOSS3GYRO_SPEED_Y, #0000        ;going up

        db  #ff ;end