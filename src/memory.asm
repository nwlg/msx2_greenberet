;#     # ####### #     # ####### ######  #     # 
;##   ## #       ##   ## #     # #     #  #   #  
;# # # # #       # # # # #     # #     #   # #   
;#  #  # #####   #  #  # #     # ######     #    
;#     # #       #     # #     # #   #      #    
;#     # #       #     # #     # #    #     #    
;#     # ####### #     # ####### #     #    # 



	include		"constants.asm"
	include		"structs.asm"


    org     #c000
mem_start:    

;slotvar                 db  0
GameTickFlag                db  0
TickCounter					db	0
ControlStatus               db  0	;1s2TRLDU
GameStatus                  db	0
SubStatus                   db	0

PreviousControlStatus		db	0

GameEngineStarted			db	0
VerticalRetrace				db	0
;----------------------
CurrentStage				db	0		;0-3
Lives						db	0		;0-3
CurrentStageMapMegaromPage	db	0
CurrentMaxWalkingTileIdLadderLeft		db	0
CurrentMaxWalkingTileIdLadderRight		db	0
CurrentMaxWalkingTileId		db	0
CurrentStageMaxXWorld		dw	0
vblank_flag					db	0
ticks						db	0
number_of_vblanks			db	0
hline						db	0
hline_map_step_counter		db	0
hline_displaying_page		db	0

replayer_flags				db	0		;b7 - 1 on , 0 off
replayer_current_index		dw	0
music_current_page			db	0
music_loop					db	0
music_current_song			db	0
frame_over					db	0
replayer_sfx_current_index	dw	0
sfx_current_sfx				db	0
score_0000					ds	4
prev_score_0000				ds	4
score_bin					dw	0
prev_score_bin				dw	0
hiscore_bin					dw	0

SCCSLOT					db	0
PSG_REGS					ds 15
SCC_REGS					ds 16
current_music_made_of_chunks_pattern_list_ptr		ds 2
first_current_music_made_of_chunks_pattern_list_ptr	ds 2
current_song_made_of_chunks							db 0


actor_spawner_next			dw	0	;next map_step_counter
actor_spawner_ptr			dw	0
actor_spawner_stop			db	0	;0 false 1 true
topleft_map_pivote			dw	0
map_step_counter			ds  3			;[map_step_counter+0] is fixed point fractional bit
									;[map_step_counter+1] lower byte integer bit
									;[map_step_counter+2] higher byte integer bit
current_offset				db	0	;0-7
drawing_page				db	0
displaying_page				db	0
last_offset_buffer_0		db	0			;0 or 1
last_offset_buffer_1		db	0			;0 or 1
framePainted				db	0			;0 no , 1 yes



current_cache_ptr			dw	0
							ds	16*2	;TODO remove
						;## 16
cache0						ds CACHE_ROWS*CACHE_COLUMNS		;it's transposed
							ds	16*2	;TODO remove
						;## 16	
cache1						ds CACHE_ROWS*CACHE_COLUMNS		;it's transposed
							ds	16*2
						;## 16
hmmm_str					ds 15			;sx,sy	;dx,dy ;nx,ny	0,0,#D0
hmmm_small_str				ds 15			;sx,sy	;dx,dy ;nx,ny	0,0,#D0
lmmm_str					ds 15			;sx,sy	;dx,dy ;nx,ny	0,0,#98
short_copy_str				ds 11
hmmm_bazooka_str			ds 15
hmmm_lives_str				ds 15
hmmm_stage_str				ds 15
hmmm_score_str				ds 15
hmmm_hiscore_str			ds 15

prota						ds ACTOR
bazookaBullet				ds ACTOR
actors						ds ACTOR*MAX_NUMBER_ACTORS	;actors list + end token
							db #ff		;this is the end of the list


ProtaStabCounter			db  0	;countdown ,0->no stabbing
ProtaStabCounterWentDown	db	0	;0-> it wasn't , 1-> wait 1 loop frame to allow stabbing
ProtaJustFinishUpStair		db	0   ;0-> not at all, 1-> yes
requests					db	0	;bit0 ->1 scroll request
ProtaCurrentPlatform		db	0
PreviousMap_step_counter	dw	0
CurrentNotMovingBeforeAutoSpawningTime	db	0
current_number_of_actors:	db	0
TempData					dw	0
TempData2					dw	0
MainLogicCounter			db	0
BossHelperGenericVar		db	0
new_actor_ptr				dw	0

bazooka_load				db	0
bazooka_sprite_offset		db	0
bazooka_bullet_in_action	db	0
bazooka_type				db	0	;0 fire, 1 bullet, 2 grenade


sprites_attribs_buffer		ds	18*4		;edge black sprites
enemies_spawn_location_current_stage		ds	1024, 5

mem_end:

record_0000:          		ds 4
scc_volumen_factor			db 0		;positive number to substract
cheat_lives					db 0