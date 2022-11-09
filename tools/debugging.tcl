#source /home/bitvision/GAMES/MSX/dev/MUTANTS/MSX/scripts/follow_shooting.tcl
proc follow_shooting {} {
	global after_time_id
	
	osd configure btvlayer.punto0 -relx [peek 0xc422] -rely [peek 0xc420] 
	
	set after_time_id [after frame follow_shooting]
}

osd_widgets::msx_init btvlayer
osd create rectangle btvlayer.punto0 -x 0 -y 0 -w 1 -h 1 -rgb 0xffffff
follow_shooting
