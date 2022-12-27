


BossEngine:
		xor 	a
        ld		(framePainted),a	

;;;update just prota
		call	UpdateJustProtaBeforePaintingBackground		;pushes scroll too 
		call	EngineMoveProta

		;call	update_sprites_offsets

		ld		ix,prota
		call	fromXWorldToXScreen


		;select cache
		ld	a,[drawing_page]
		or	a
		jr	nz,.page1
;page0
		ld	de,cache0	
		jr.	.cont0
.page1:
		ld	de,cache1
		
.cont0:
		ld	[current_cache_ptr],de
		;paint background
		call	PaintBackground



		;call	ActorSpawner

		;update and paint the remaining actors
		ld		ix,actors
		call	UpdateAllActors.loop
		
		;Special weapon and prota must be the last to be painted
		ld		ix,bazookaBullet
		call	UpdateJustOneActor
		;paint prota
		call	PaintProta
		
		call	CheckProtaStabbing
		IF CHEAT_NO_HARM==0
		call	CheckActorCollision
		ENDIF
		call	CheckBazookaBulletCollision
		
		call	WaitCopyToFinish
		call	flip_drawing_displaying_pages
		ld	    a,1
		ld	    (framePainted),a

		call	CheckIfPauseIsPressed
		ret		z
		call	MuteSound
		ld		a,SFX_PICK
		call	play_sfx_number.alwaysplay

		ld		a,10
		ld		[GameStatus+1],a		
        ret





;ix - Actor str
UpdateJustOneActor:
		ld		a,(ix)
		inc		a
		ret		z			;#FF? -> end
		dec		a			
		jr		z,.next		;#00 -> not in use

		;;;;;common tasks
		inc     (ix+ACTOR.ANIM_CNT)

		ld		a,(ix+ACTOR.Life)
		or		a
		jr		nz,.stillAlive
		ld		hl,.next
		push	hl			;skip logic because is going to be killed
		ld		l,(ix+ACTOR.KillLogicPtr+0)
		ld		h,(ix+ACTOR.KillLogicPtr+1)
		jp		(hl)

.stillAlive:
		ld		hl,.backFromLogicUpdate
		push	hl
		
		ld		l,(ix+ACTOR.LogicUpdatePtr+0)
		ld		h,(ix+ACTOR.LogicUpdatePtr+1)
		jp		(hl)

.backFromLogicUpdate:
		call	EngineMoveActor

		ld		hl,.backFromUpdateScene
		push	hl
		
		ld		l,(ix+ACTOR.UpdateScenesPtr+0)
		ld		h,(ix+ACTOR.UpdateScenesPtr+1)
		jp		(hl)

.backFromUpdateScene:

		call	ChkActorExitRoom

		jp		PaintActorOnScreen

.next:
		ret