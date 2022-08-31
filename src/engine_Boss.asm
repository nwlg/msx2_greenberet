


BossEngine:
		xor 	a
        ld		(framePainted),a	

;;;update just prota
		call	UpdateJustProtaBeforePaintingBackground		;pushes scroll too 
		call	EngineMoveProta

		;call	DecideIfWeNeedScrollRequest

		;ld		hl,requests
		;bit		0,(hl)
		;call	nz,UpdateScrollIfRequest	
		call	update_sprites_offsets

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
		;paint prota
		ld		ix,prota
		call	PaintActorOnScreen


		call	ActorSpawner

		;update and paint the remaining actors
		call	UpdateAllActors
		//call	CheckActorCollision
		call	CheckBazookaBulletCollision

		call	WaitCopyToFinish
		call	flip_drawing_displaying_pages
		ld	    a,1
		ld	    (framePainted),a
        ret




