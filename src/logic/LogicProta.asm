PROTA_RIGHT_SPEED       equ     SCROLL_SPEED
PROTA_LEFT_SPEED       equ     -SCROLL_SPEED


PROTA_UPDOWNSTAIRS_SPEED        EQU     #0400


;States
PROTA_STATUS_IDLE                       equ             0
PROTA_STATUS_WALKING                    equ             1
PROTA_STATUS_STABBING_STANDINGUP        equ             2
PROTA_STATUS_DUCKING                    equ             3
PROTA_STATUS_STABBING_DUCKING           equ             4
PROTA_STATUS_JUMPING                    equ             5
PROTA_STATUS_STAIRS                     equ             6
PROTA_STATUS_FALLING                    equ             7       




/*
                                                L               R               U               D               Ust             Dst             Stab
PROTA_STATUS_IDLE                               WALKING         WALKING         JUMPING         DUCKING         STAIRS          STAIRS          STABBING_STANDINGUP
PROTA_STATUS_WALKING                            WALKING         WALKING         JUMPING         DUCKING         STAIRS          STAIRS          STABBING_STANDINGUP
PROTA_STATUS_STABBING_STANDINGUP                STABBING_ST..UP STABBING_ST..UP STABBING_ST..UP STABBING_ST..UP STABBING_ST..UP STABBING_ST..UP STABBING_ST..UP
PROTA_STATUS_DUCKING                    
PROTA_STATUS_STABBING_DUCKING           
PROTA_STATUS_JUMPING                    
PROTA_STATUS_STABBING_JUMPING           
PROTA_STATUS_STAIRS                     





*/

;prevInit:
;        call    InitProta.common
 ;       ret



InitProta:        
        ld              [ix+ACTOR.Direction],RIGHT_DIRECTION
        xor             a
        ld              [ProtaJustFinishUpStair],a
.common:        
        xor             a
        ld              [ProtaStabCounter],a
        ld              [ProtaStabCounterWentDown],a
 
        call            ProtaUpdateDirectionIfPressed

        call            SetActorLevel
        call            ProtaResetSpriteIdByDirection       
        ld              [ix+ACTOR.Status],PROTA_STATUS_IDLE
        ld              de,0
        ld              hl,0
        jp              SetActorSpeed


kkdelavaca:
                ld              a,PROTA_STATUS_DUCKING
                ld              [ix+ACTOR.Status],a
                xor             a
                ld              [ProtaStabCounter],a                
                ld              [ProtaStabCounterWentDown],a                
                jr.             LogicProta.ProtaCheckStatus
                

LogicProta:
                ld              hl,ProtaStabCounter
                ld              a,(hl)
                or              a
                jr.             z,.prevProtaCheckStatus


                ld              a,[ix+ACTOR.Status]             ;?jumping????
                cp              PROTA_STATUS_JUMPING
                jr              z,.ProtaCheckStatus


                ;so if we are here ProtaStabCounter>0 
                ld              a,[ControlStatus] 
                bit             4,a                     ;control pressed?
                jr.             nz,1f
                ;if ducking ... keep ducking
                ld              a,[ix+ACTOR.Status]             ;
                cp              PROTA_STATUS_STABBING_DUCKING
                jr              z,kkdelavaca
                ld              a,[ControlStatus] 
                bit             1,a
                jr              nz,kkdelavaca                   ;no stabbing
                jr              InitProta.common
                
1:                
                
                dec             (hl)                    ;pulsado->dec counter



                ld              a,[hl]
                or              a
                ;jr              z,.nopressed
                ;ret
                ret              nz
                
                ;if you are here it's because stabbing counter is over

                ; ld              a,[ix+ACTOR.Status]
                ; cp              PROTA_STATUS_IDLE
                ; jp              z,InitProta.common
                ; cp              PROTA_STATUS_STABBING_STANDINGUP                
                ; jp              z,InitProta.common
                ; cp              PROTA_STATUS_WALKING
                ; jp              z,InitProta.common
                ld              a,[ControlStatus]       ;1s2TRLDU
                bit             1,a                     ;still ducking?
                jr.             z,InitProta.common


                ;ok so down control is pressed but
                ;also check if there is ladder below
                call            ProtaCheckStairsPointB  
                jr.             nz,1f
                ;ladder below                
                xor             a
                ld              [ProtaStabCounterWentDown],a
                ld              (ix+ACTOR.Status),PROTA_STATUS_STAIRS
                jp              ProtaActionDown

1:              ;no ladder below... duck
                ld              a,1
                ld              [ProtaStabCounterWentDown],a
                ld              (ix+ACTOR.Status),PROTA_STATUS_DUCKING
                jr              .ProtaCheckStatus



.prevProtaCheckStatus:
                ld              a,[ProtaStabCounterWentDown]
                or              a
                ld              a,0
                ld              [ProtaStabCounterWentDown],a
                jr.             nz,InitProta.common


.ProtaCheckStatus:

        ld		a,(ix+ACTOR.Status)
	call	        jumpIndex
        dw              ProtaStatusIdle
        dw              ProtaStatusWalking
        dw              ProtaStatusStabbingStandingup
        dw              ProtaStatusDucking
        dw              ProtaStatusStabbingDucking
        dw              ProtaStatusJumping
        dw              ProtaStatusStairs
        dw              ProtaFallingDown



ProtaStatusIdle:
        ld              a,(ix+ACTOR.Status)
        cp              PROTA_STATUS_FALLING
        jr              z,1f

        call            CheckActorStepOnFloor
        jr.             nc,.setfallingstate

1:
        ld              a,[ControlStatus]       ;012TRLDU
        cp              00011010b        ;right stab and down
        jr.             z,ProtaActionDown.nostairs
        cp              00010110b        ;left stab and down ;PROTA_STATUS_STABBING_DUCKING
        
        jr.             z,ProtaActionDown.nostairs          
        bit             4,a
        jr.             nz,ProtaActionStab
        bit             5,a
        jr.             nz,ProtaActionFireBazooka
        and             00111111b
        call	        jumpIndex
        dw              ProtaActionIdle
        dw              ProtaActionUp
        dw              ProtaActionDown
        dw              ProtaActionNothing;.upDown
        dw              ProtaActionLeft
        dw              ProtaActionLeftUp
        dw              ProtaActionLeftDown
        dw              ProtaActionNothing;.leftUpDown
        dw              ProtaActionRight
        dw              ProtaActionRightUp
        dw              ProtaActionRightDown
        dw              ProtaActionNothing;.rightUpDown
        dw              ProtaActionNothing
        dw              ProtaActionNothing
        dw              ProtaActionNothing
        dw              ProtaActionNothing

.setfallingstate:
        ld              (ix+ACTOR.Status),PROTA_STATUS_FALLING
        ld              de,ACTOR_FALLING_SPEED
        jp              SetActorSpeedY
ProtaActionNothing:
        ret
ProtaActionIdle:
                xor             a
                ld              (ix+ACTOR.Moving),a
                ld              (requests),a
                ld              [ProtaJustFinishUpStair],a
                ld              de,00
                jp              SetActorSpeedX

ProtaActionUp:        
        ;ix already set
        call            ProtaCheckStairsPointA
        jr              nz,.nostairs
        ;start going upstairs
        ld              [ix+ACTOR.Status],PROTA_STATUS_STAIRS
        ld              (ix+ACTOR.Moving),1
        ld              (ix+ACTOR.SpriteId),SCENE_PLAYER_STAIRS_0
        ld		de,#0000
        call		SetActorSpeedX
        ld		de,-PROTA_UPDOWNSTAIRS_SPEED
        jp		SetActorSpeedY

.nostairs:
        ld              a,[ProtaJustFinishUpStair]
        or              a
        ret             nz
        ;starts jumping
        ld              [ix+ACTOR.Status],PROTA_STATUS_JUMPING
        ld		(ix+ACTOR.Counter), JUMPINGGUY_JUMP_MAX_STEP_COUNTER
        ld              (ix+ACTOR.Moving),1
        ;save Y level
        call            SetActorLevel
        ld		de,-JUMPINGGUY_JUMP_INITAL_IMPULSE
        jp		SetActorSpeedY


ProtaActionDown:
        ;ix already set
        call            ProtaCheckStairsPointB
        jr              nz,.nostairs
        ;start going upstairs
        ld              [ix+ACTOR.Status],PROTA_STATUS_STAIRS
        ld              (ix+ACTOR.Moving),1
        ld              (ix+ACTOR.SpriteId),SCENE_PLAYER_STAIRS_0
        ld		de,#0000
        call		SetActorSpeedX
        ld		de,PROTA_UPDOWNSTAIRS_SPEED
        jp		SetActorSpeedY

.nostairs
        ld              a,[ControlStatus]       ;1s2TRLDU
        bit             4,a                     ;stabbing?
        jr.             z,.dontstartstabbing

        ld              a,[ProtaStabCounterWentDown]
        or              a
        ld              a,0
        ld              [ProtaStabCounterWentDown],a            ;skip once
        jr              nz,.dontstartstabbing

        ;start ducking stabbing 
        ld              [ix+ACTOR.Status],PROTA_STATUS_STABBING_DUCKING
        ;ld              a,[ProtaStabCounter]
        ;or              a
        ;jr              nz,.knifealreadyout2
		ld              a,SFX_STABBING2
		call	        play_sfx_number
;.knifealreadyout2:

        ld              a,PROTA_STAB_COUNTER_MAX
        ld              [ProtaStabCounter],a  ;set stab counter 

        ld              de,#0000
        call            SetActorSpeedX
        ;scene
        ld              a,[ix+ACTOR.Direction]
        ld              b,SCENE_PLAYER_DUCKING_SLASHING_RIGHT_0
        add             a,b
        ld              (ix+ACTOR.SpriteId),a
        ret        


.dontstartstabbing:        
        ld              [ix+ACTOR.Status],PROTA_STATUS_DUCKING
        ld              de,#0000
        call            SetActorSpeedX

        call            ProtaUpdateDirectionIfPressed

        ld              a,[ix+ACTOR.Direction]
        or              a
        ld		a,[bazooka_sprite_offset]
        jr              nz,.left
        add             SCENE_PLAYER_DUCKING_RIGHT_0
        ld              [ix+ACTOR.SpriteId],a
        ret
.left:
        add             SCENE_PLAYER_DUCKING_LEFT_0
        ld              [ix+ACTOR.SpriteId],a
        ret
        

ProtaUpdateDirectionIfPressed:
        ld              a,[ControlStatus]       ;1s2TRLDU
        bit             2,a
        jr.             nz,.ducking_to_face_left
        bit             3,a
        ret             z
        ld              a,RIGHT_DIRECTION
        jr              1f
.ducking_to_face_left:
        ld              a,LEFT_DIRECTION
1:
        ld              [ix+ACTOR.Direction],a
        ret




ProtaActionLeft:
                call            ProtaFixJumpJustAfterLadder

                ld              a,LEFT_DIRECTION
                ld              b,SCENE_PLAYER_LEFT_0
                call            CheckIfDirectionChangedAndUpdateSpriteId

                ld              [ix+ACTOR.Direction],1
                ld              (ix+ACTOR.Moving),1
                xor             a
                ld              (requests),a

                ld              [ix+ACTOR.Status],PROTA_STATUS_WALKING

                ld              de,PROTA_LEFT_SPEED
                jp              SetActorSpeedX
ProtaActionRight:                  
                call            ProtaFixJumpJustAfterLadder 
                ld              a,RIGHT_DIRECTION
                ld              b,SCENE_PLAYER_RIGHT_0
                call            CheckIfDirectionChangedAndUpdateSpriteId

                ld              a,1
                ld              (ix+ACTOR.Moving),a
       
                ld              [ix+ACTOR.Status],PROTA_STATUS_WALKING

                ;Set player speed
                ld              de,PROTA_RIGHT_SPEED
                jp              SetActorSpeedX

ProtaFixJumpJustAfterLadder:
        ld      hl,ControlStatus    ;;1s2TRLDU
        bit     0,[hl]    
        ret     nz
        xor     a
        ld      [ProtaJustFinishUpStair],a
        ret


ProtaActionLeftDown:
        ld      [ix+ACTOR.Status],PROTA_STATUS_DUCKING
        ld      de,#0000
        jp      SetActorSpeedX


ProtaActionRightUp:
        call    ProtaActionRight
;        ld      hl,ControlStatus    ;;1s2TRLDU
;        bit     0,[hl]    
;        jr      nz,1f
;        xor     a
;        ld      [ProtaJustFinishUpStair],a
;1:        
        jp      ProtaActionUp   ;will check if ProtaJustFinishUpStair ... if still true, no jump
        
ProtaActionLeftUp:
        call    ProtaActionLeft
 ;       ld      hl,ControlStatus    ;;1s2TRLDU
 ;       bit     0,[hl]    
 ;       jr      nz,1f
 ;       xor     a
 ;       ld      [ProtaJustFinishUpStair],a
;1:        
       
        jp      ProtaActionUp   ;will check if ProtaJustFinishUpStair ... if still true, no jump




ProtaActionRightDown:
        ld      [ix+ACTOR.Status],PROTA_STATUS_DUCKING
        ld      de,#0000
        jp      SetActorSpeedX


ProtaActionStab:
                
                ;se supone que stabcounter==0
                ;ld              a,[ProtaStabCounter]
                ;or              a
                ;ret             nz        

                ld              a,[ProtaStabCounterWentDown]
                or              a
                ret             nz

                ;SFX
		ld              a,SFX_STABBING
		call	        play_sfx_number

                ld              a,1
                ld              [ProtaStabCounterWentDown],a    ;flag set

                ld              a,PROTA_STAB_COUNTER_MAX
                ld              [ProtaStabCounter],a  ;set stab counter 
                xor             a
                ld              (ix+ACTOR.Moving),a
.common:                
                ld              a,[ix+ACTOR.Direction]
                or              a
                jr              nz,.stableft
;.stabright:
                ld              (ix+ACTOR.SpriteId),SCENE_PLAYER_SLASH_RIGHT_0
                ret
.stableft:
                ld              (ix+ACTOR.SpriteId),SCENE_PLAYER_SLASH_LEFT_0
                ret


ProtaActionFireBazooka:
                ld              a,[bazooka_bullet_in_action]
                or              a
                ret             nz
                ld              a,[bazooka_load]
                or              a
                ret             z
                
                push            af
                or              a
                call            nz,.throwfire
                pop             af
                sub             1
                adc             0               ;if bazooka_load was zero remains 0
                ld              [bazooka_load],a

                push            af      ;preserve flags
                
                ;delete special weapon icon

                ld              hl,weapon_icon_cleaning_table
                call            getPointerHL2A
                ;hl pointer to str
                call            DoCopy_plain_short
                pop             af

                ret             nz
                 ld              [bazooka_sprite_offset],a       ;restore original prota sprite without bazooka

;TODO!! this is not right for certain prota scenes (stabbing etc)
;ARREGLALO YA!!!!
                ld              a,[bazooka_type]
                cp              2                                       ;if granade don't restore prota sprite scene offset
                ret             z
		ld		hl,prota+ACTOR.SpriteId
	        ld              a,(hl)
                sub             PLAYER_SCENES_BAZOOKA_OFFSET
		ld		(hl),a
                ret
.throwfire:
                ld      a,1
                ld      [bazooka_bullet_in_action],a
		;spawn skeleton
		;C -  Actor ID
		;B -  Parameter
		;DE - WorldX
		;H  - Y
		; return
		;   [new_actor_ptr] - ptr actor str

                ld              a,[bazooka_type]
                cp              2                
                jp              z,.justgranade
                or              a
        	ld		c,BAZOOKA_FIRE_ID
                add             c
                ld              c,a

		ld		a,(ix+ACTOR.Direction)
                or              a
                ld              de,OFFSET_FLAMETHROWER_FROM_PROTA
                jr              z,1f
                ld              de,-OFFSET_FLAMETHROWER_FROM_PROTA
1:        

		ld		l,(ix+ACTOR.XWorld+0)
		ld		h,(ix+ACTOR.XWorld+1)
                add             hl,de
                ex              de,hl;data on de

;                ld              a,[bazooka_type]
 ;               cp              2                
  ;              jp              z,.justgranade


                ld              a,(ix+ACTOR.Status)
                cp              PROTA_STATUS_DUCKING
                ld              b,8-4;8
                jr              nz,1f
                ld              b,16-4;16
1:
		ld		a,(ix+ACTOR.Y)
                add             b;8
                ;ld		b,(ix+ACTOR.Direction) ; parameter ;init already checks prota
                ld              h,a
                ld              b,0
                ld              iy,bazookaBullet
                jp      	AddFixedActor                

.justgranade:
                ld		c,PROTA_GRANADE_LAUNCHED
                jr.             ThrowGranade.noId

ThrowGranade:
		;ld		b,0							;no parm
		ld		c,ITEM_BAZOOKA_ID
.noId:                
        	ld		e,(ix+ACTOR.XWorld+0)
		ld		d,(ix+ACTOR.XWorld+1)
		ld		h,(ix+ACTOR.Y)
		jp	        AddEnemy








ProtaStatusWalking:
        call            CheckActorStepOnFloor
        jr.             nc,ProtaStatusIdle.setfallingstate        
        ;so we are already walking ... let's see if this is changing or continuing
        ld              a,[ControlStatus]       ;1s2TRLDU

        cp              00011010b        ;right stab and down
        jr.             z,ProtaActionDown.nostairs
        cp              00010110b        ;left stab and down ;PROTA_STATUS_STABBING_DUCKING
        jr.             z,ProtaActionDown.nostairs        

        bit             4,a
        jr.             nz,ProtaActionStab
        bit             5,a
        jr.             nz,ProtaActionFireBazooka
        and             00111111b
        call	        jumpIndex
        dw              ProtaActionIdle
        dw              ProtaActionUp
        dw              ProtaActionDown
        dw              ProtaActionNothing;.upDown
        dw              ProtaActionLeft
        dw              ProtaActionLeftUp
        dw              ProtaActionLeftDown
        dw              ProtaActionNothing;.leftUpDown
        dw              ProtaActionRight
        dw              ProtaActionRightUp
        dw              ProtaActionRightDown
        dw              ProtaActionNothing;.rightUpDown
        dw              ProtaActionNothing
        dw              ProtaActionNothing
        dw              ProtaActionNothing
        dw              ProtaActionNothing


ProtaStatusStabbingStandingup:


ProtaStatusDucking:
        ld              a,[ControlStatus]       ;1s2TRLDU
        bit             5,a
        jr.             nz,ProtaActionFireBazooka
        bit             1,a
        jp              nz,ProtaActionDown 
        jr.             InitProta.common


ProtaStatusStabbingDucking:             ;TODO:not sure if this state is ever reached!
                ret

ProtaStatusJumping:
        ld              a,[ProtaStabCounter]
        or              a
        jr              z,1f
        ld              a,PROTA_STAB_COUNTER_MAX        ;recharge counter... we don't care about countdown
        ld              [ProtaStabCounter],a 
1:

        ld              a,[ControlStatus]       ;1s2TRLDU
        bit             4,a        
        jr              z,1f
        ;request stabbing when jumping
                ld              a,[ProtaStabCounter]
                or              a
                jr              nz,.knifealreadyout
                ld              a,SFX_STABBING2
                call	        play_sfx_number

.knifealreadyout:
        ld              a,PROTA_STAB_COUNTER_MAX        ;recharge counter... we don't care about countdown
        ld              [ProtaStabCounter],a        
        call            ProtaActionStab.common          ;sets stabbing scene

1:
        ;;;;;;bit             5,a                           ;estas dos lineas permite saltar y disparar bazoka                  
        ;;;;;;call            nz,ProtaActionFireBazooka     ;el bazoka tiene que mejorar repintado background



                ld		de,JUMPINGGUY_JUMP_STEP
                call	        AddActorSpeedY
                dec		(ix+ACTOR.Counter)
                ret		nz
                ;stop jumping

        xor             a
        ld              [ProtaStabCounter],a                    ;just in case prota was stabbing

                ld		a,(ix+ACTOR.YLevel)
                ld		(ix+ACTOR.Y),a
                ld		de,#00
                call	        SetActorSpeedY
                ld		a,[ix+ACTOR.Direction]
                jp		InitProta.common

ProtaFallingDown:
        call            CheckActorStepOnFloor
        ret             nc
        ;stop falling
                ld		de,#00
                call	        SetActorSpeedY
                ld		a,[ix+ACTOR.Direction]
                jp		InitProta.common                

ProtaStatusStairs:
        ;ix already set
;still stairs
        ld              a,[ControlStatus]       ;1s2TRLDU
        bit             0,a
        jr              nz,.goingup
        bit             1,a
        jr              nz,.goingdown
;not moving buy in the middle of stairs
        ;abort animation
        ld              (ix+ACTOR.ANIM_CNT),9   ;odd number is enough
        ld		de,#00
        jp	        SetActorSpeedY

.goingup:
        call            ProtaCheckStairsPointA
        jp		nz,.justfinishedgoingupstairs
        ld		de,-PROTA_UPDOWNSTAIRS_SPEED
        jp	        SetActorSpeedY
.goingdown:
        call            ProtaCheckStairsPointB
        jp		nz,InitProta.common
        ld		de,PROTA_UPDOWNSTAIRS_SPEED
        jp	        SetActorSpeedY
.justfinishedgoingupstairs:
        ld              a,1
        ld              [ProtaJustFinishUpStair],a
        jp              InitProta.common       



;	ret
;		Z token found yes, NZ no found
ProtaCheckStairsPointA:
        ;ix ready
        ld              a,15                    ;bottom Y (still belongs to actor)
        ld              [TempData],a
        jp              CheckActorStepOnAnyLadder


;	ret
;		Z token found yes, NZ no found
ProtaCheckStairsPointB:
        ;ix ready
        ld              a,16                    ;first Y below actor
        ld              [TempData],a
        jp              CheckActorStepOnAnyLadder



; a - current direction, 0 for example
; b - new scene if needed SCENE_PLAYER_RIGHT_0 for example
CheckIfDirectionChangedAndUpdateSpriteId:
                cp              [ix+ACTOR.Direction] ;old direction
                ret             z
                ld              [ix+ACTOR.Direction],a
                ld		a,[bazooka_sprite_offset]                
                add             b
                ld              [ix+ACTOR.SpriteId],a
                ret

ProtaResetSpriteIdByDirection:
                ld		a,[bazooka_sprite_offset]
                ld              c,a                     ;save
                ld              a,[ix+ACTOR.Direction]
[2]             rlca            ;*4
                ld              b,SCENE_PLAYER_RIGHT_0
                add             a,b
                add             a,c
                ld              [ix+ACTOR.SpriteId],a
                ret                