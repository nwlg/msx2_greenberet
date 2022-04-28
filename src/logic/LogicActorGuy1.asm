;ix - actor structure ptr
LogicGuy1:
					ld		a,(ix+ACTOR.Status)
					call	jumpIndex
					dw		.moveright
					dw		.moveleft
					
.moveright:
					ld		a,(ix+ACTOR.X)
					cp		255-24
					jr.		c,.carryon
					ld		de,-#0480
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),12
					ld		(ix+ACTOR.Status),1
					jr.		.carryon
							
.moveleft:				
					ld		a,(ix+ACTOR.X)
					cp		16+16
					jr.		nc,.carryon
					ld		de,#0480
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),8
					ld		(ix+ACTOR.Status),0
					;jr.		.carryon
					
.carryon:
					jp		UpdateGeneralGuySprite
