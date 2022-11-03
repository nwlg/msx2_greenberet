
GRENADE_EXPLOSION_COUNTER           equ        2


GRENADE_EXPLOSION_STATUS_WAITING_0    equ         0
GRENADE_EXPLOSION_STATUS_WAITING_1    equ         1

InitGranadeExplosion:
            ld      (ix+ACTOR.Status), GRENADE_EXPLOSION_STATUS_WAITING_0
            ld      (ix+ACTOR.Counter), GRENADE_EXPLOSION_COUNTER
            
            ld      a,SFX_EXPLOSION
		    jp      play_sfx_number
            

LogicGranadeExplosion:
            dec     (ix+ACTOR.Counter)
            push    af

            ld      a,(ix+ACTOR.Status)
            or      a
            jr      nz,1f
;.0
            pop     af
            ret     nz
            inc     (ix+ACTOR.Status)   ;next status
            ld      (ix+ACTOR.Counter), GRENADE_EXPLOSION_COUNTER
            ld      (ix+ACTOR.SpriteId), SCENE_EXPLOSION_1
            ret
1:            
            pop     af
            ret     nz
            ld      (ix+ACTOR.Life),0           ;Kill
            ret 