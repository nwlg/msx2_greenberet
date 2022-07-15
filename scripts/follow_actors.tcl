#source /home/bitvision/GAMES/MSX/PORTS/GBERET/GREEN_BERET_MSX2/scripts/follow_actors.tcl
proc follow_shooting {} {
	global after_time_id
	
	set valy [expr {[peek 0xc42a] + 16}]
	
	#osd configure btvlayer.punto0 -relx [peek 0xc42c] -rely $valy 
	osd configure btvlayer.punto0 -relx [peek 0xc4b7] -rely [peek 0xc4b5] 
	#osd configure btvlayer.punto1 -relx [peek 0xc4b7] -rely [peek 0xc4b5] 
	
	set after_time_id [after frame follow_shooting]
}

osd_widgets::msx_init btvlayer
osd create rectangle btvlayer.punto0 -x 0 -y 0 -w 1 -h 1 -rgb 0xffffff
#osd create rectangle btvlayer.punto1 -x 0 -y 0 -w 1 -h 1 -rgb 0xffffff
follow_shooting
