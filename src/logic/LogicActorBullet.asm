InitBullet:
			ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a
			call	jumpIndex
			dw		.init_right
			dw		.init_left

.init_right:					
            ld		de,SCROLL_SPEED+#0040;#0280;#0100;
            jp  	SetActorSpeedX										


.init_left:
            ld		de,-SCROLL_SPEED-#0040;-#0280;-#0100;
            jp	    SetActorSpeedX

LogicBullet:
            ret
