


proc captureOnInt {} {
	global fp
	
	puts -nonewline $fp [debug read_block memory 0x6554 16]	
}


proc captureOnIntStart {} {
	global wp_id
	global fp
	
	set wp_id [debug set_watchpoint write_io 0x0f {} {captureOnInt}]
	
	set fp [open /tmp/scc.out w]
	fconfigure $fp -translation binary
	
}


proc captureOnIntEnd {} {
	global fp
	
	close $fp	
	
	
}



