BOSS3FALLINGSHELL_INIT_X_SPEED             equ #0800
BOSS3FALLINGSHELL_X_FALLING_STEPS          equ 7
BOSS3FALLINGSHELL_X_BACKFORCE_SPEED        equ #0100;BOSS3FALLINGSHELL_INIT_X_SPEED/BOSS3FALLINGSHELL_X_FALLING_STEPS
BOSS3FALLINGSHELL_Y_SPEED                  equ #0480


InitBoss3FallingShell:
        ld      (ix+ACTOR.Status),0
        ld      (ix+ACTOR.Counter),BOSS3FALLINGSHELL_X_FALLING_STEPS

        ;where is prota? left or right from me?
        ld      hl,(prota+ACTOR.XWorld+0)

        ld      e,(ix+ACTOR.XWorld+0)
        ld      d,(ix+ACTOR.XWorld+1)
        xor     a
        sbc     hl,de
        jr      c,1f
;   DE = SpeedX
;   HL = SpeedY        
        ;left
        ld      de,BOSS3FALLINGSHELL_INIT_X_SPEED        
        ld      (ix+ACTOR.Direction+0),-BOSS3FALLINGSHELL_X_BACKFORCE_SPEED & #FF
        ld      (ix+ACTOR.Direction+1),(-BOSS3FALLINGSHELL_X_BACKFORCE_SPEED>>8) & #FF
        jr      2f
1:
        ld      de,-BOSS3FALLINGSHELL_INIT_X_SPEED        
        ld      (ix+ACTOR.Direction+0),BOSS3FALLINGSHELL_X_BACKFORCE_SPEED & #FF
        ld      (ix+ACTOR.Direction+1),(BOSS3FALLINGSHELL_X_BACKFORCE_SPEED>>8) & #FF
        
2:       
        ld      hl,BOSS3FALLINGSHELL_Y_SPEED/2      ;starts softly falling 
        jp      SetActorSpeed




LogicBoss3FallingShell:

        ld      a,(ix+ACTOR.Status)
        or      a
        jr.     nz,.justfalling
;falling and moving X 
        dec     (ix+ACTOR.Counter)
        jr      nz,1f
        inc     (ix+ACTOR.Status)
        ;ld      de,0
        ;jp      SetActorSpeedX
        ld      hl,BOSS3FALLINGSHELL_Y_SPEED            ;falling faster
        bit     7,(ix+ACTOR.Direction+1)
        jr      z,.setXa

        ;ld      hl,BOSS3FALLINGSHELL_Y_SPEED
        ld      de,#0180
        jp      SetActorSpeed

.setXa:
        ;ld      hl,BOSS3FALLINGSHELL_Y_SPEED
        ld      de,-#0180
        jp      SetActorSpeed
        
1:        

        ld      e,(ix+ACTOR.Direction+0)
        ld      d,(ix+ACTOR.Direction+1)
        jp      AddActorSpeedX
        

.justfalling:

        ld      a,(ix+ACTOR.Y)
        cp      ON_SCREEN_Y_FLOOR
        ret     c

        ld      c,ENEMY_ARTILLERY_SHELL_EXPLOSION
        ld		e,(ix+ACTOR.XWorld+0)
        ld		d,(ix+ACTOR.XWorld+1)            
        ld		a,(ix+ACTOR.Y)
        add     8
        ld      h,a
        call   	AddEnemy

        ;ld      hl,MainLogicCounter
        ;dec     (hl)

        jr.     DismissActor
