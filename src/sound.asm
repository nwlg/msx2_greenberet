


SCC_SWITCH	EQU	$988F;          ON/OFF SWITCH CHANNEL 1 TO 5 	
SCC_CHIP	EQU	$9880		;'PUERTOS' RAM DE LOS REGISTROS SCC EN EL CHIP
SCC_WAV_MEM		EQU		#9800




init_sound_system:
		call	KDETECTSCC
		;scc megarom page is already selected and stored at SCCSLOT
		call	UNMUTE_SCC

		;jp	    cleanSCCandPSGregs

cleanSCCandPSGregs:
		;clean mem regs copy
		ld		hl,PSG_REGS
		ld		de,PSG_REGS+1
		ld		(hl),0
		ld		bc,15+16-1
		ldir
		ret        





;call per interrupt
play_soundsystem_frame:
		call	new_out
		call  	play_frame
.common:
		ld		a,[CurrentStageMapMegaromPage]
		ld		[#9000],a
		inc		a
		ld		[#B000],a
		ret


UnMuteSound:
		ld		hl,replayer_flags
		set		7,(hl)
		ret

MuteSound:
		;no music!
		ld		a,#ff
		ld		[music_current_song],a
		ld		hl,replayer_flags
		res		7,(hl)
		ld		a,10111111b			;PSG mixer disable everything
		ld		[PSG_REGS+7],a
		call	cleanSCCandPSGregs
		;jp	new_out


new_out:

			ld		h,#80		;mem page 2
			ld		a,[SCCSLOT]
			call	myEnaslt
			
		ld		a,#3f
		ld		[#9000],a		

		ld		hl,SCC_REGS
		ld		de,SCC_CHIP
		ld		bc,15;16
		ldir

			ld		h,#80		;mem page 2
			ld		a,[ROMSLOT]
			call	myEnaslt


;psg

				;port 7 ... let's be safe!
				ld		hl,PSG_REGS+7
				ld		a,[hl]
				or		10000000b
				and		10111111b				;force bits 7-6 to 1-0
				ld		[hl],a

				XOR     A
LOUT_PSG_PORT:				
				LD      C,$A0
                LD      HL,PSG_REGS
LOUT:			OUT     [C],A
                INC     C
                OUTI 
                DEC     C
                INC     A
                CP      13
                JR      NZ,LOUT
                OUT     [C],A
                LD      A,[HL]
                AND     A
                RET     Z
                INC     C
                OUT     [C],A
                XOR     A
                LD      [PSG_REGS+13],A	
			ret






play_frame:
		ld		a,[current_song_made_of_chunks]
		inc		a
		jp		z,.play_sfx
		;para megarom		
		ld		a,[music_current_page]
		ld		[#b000],a

		xor		a
		ld		[frame_over],a

.loop:
		ld		a,[frame_over]
		or		a
		jp		nz,.play_sfx
		
		ld		hl,[replayer_current_index]
		ld		a,[hl]
		
		inc		hl
		ld		[replayer_current_index],hl
		
        /*
        BYTE    COMMAND bit1, COMMAND bit0/PSG, SCC, PSG Channel A Volumen, MIXER, NOISE freq, PSG Channel A Freq bit1 high byte, PSG Channel A  Freq bit0 lowbyte
        8 bits:         _           _           _       _       _           _                       _                       _
        Commands (2 bits):
            00       - no command: there is not PSG info
            01       - no command: there is PSG info
            11111101 - command: block end
            11111110 - command: tune end
            11111111 - command: end of frame

        next bytes if there is PSG according previous bit flags ... beware of mixer!
        next byte if there is SCC
        2 BYTES , useful 14 bits

        ....

        */

        /*
        The idea is populate & update PSGPerInt and SCCPerInt per frame and then save changes

         VGM commands for PSG & SCC are
         PSG:  #A0 #REGISTER #VALUE
         SCC:  #D2
                #0x00 - waveform                                            ;I won't use this ... skip and warning!
                #0x01 - frequency
                #0x02 - volume
                #0x03 - key on/off
                #0x04 - waveform (0x00 used to do SCC access, 0x04 SCC+)
                #0x05 - test register

                next byte offset into category
                next byte value

        From OpenMSX's VGM recorder
        variable music_data
        if       {0x9800 <= $::wp_last_address && $::wp_last_address < 0x9880} {
            append music_data [binary format cccc 0xD2 0x0 [expr {$::wp_last_address - 0x9800}] $::wp_last_value]
        } elseif {0x9880 <= $::wp_last_address && $::wp_last_address < 0x988A} {
            append music_data [binary format cccc 0xD2 0x1 [expr {$::wp_last_address - 0x9880}] $::wp_last_value]
        } elseif {0x988A <= $::wp_last_address && $::wp_last_address < 0x988F} {
            append music_data [binary format cccc 0xD2 0x2 [expr {$::wp_last_address - 0x988A}] $::wp_last_value]
        } elseif {$::wp_last_address == 0x988F} {
            append music_data [binary format cccc 0xD2 0x3 0x0 $::wp_last_value]
        }


        reminder
        # if 9800h is written, waveform channel 1   is set in 9800h - 981fh, 32 bytes
        # if 9820h is written, waveform channel 2   is set in 9820h - 983fh, 32 bytes
        # if 9840h is written, waveform channel 3   is set in 9840h - 985fh, 32 bytes
        # if 9860h is written, waveform channel 4,5 is set in 9860h - 987fh, 32 bytes
        # if 9880h is written, frequency channel 1 is set in 9880h - 9881h, 12 bits
        # if 9882h is written, frequency channel 2 is set in 9882h - 9883h, 12 bits
        # if 9884h is written, frequency channel 3 is set in 9884h - 9885h, 12 bits
        # if 9886h is written, frequency channel 4 is set in 9886h - 9887h, 12 bits
        # if 9888h is written, frequency channel 5 is set in 9888h - 9889h, 12 bits
        # if 988ah is written, volume channel 1 is set, 4 bits
        # if 988bh is written, volume channel 2 is set, 4 bits
        # if 988ch is written, volume channel 3 is set, 4 bits
        # if 988dh is written, volume channel 4 is set, 4 bits
        # if 988eh is written, volume channel 5 is set, 4 bits
        # if 988fh is written, channels 1-5 on/off, 1 bit

         */		
		
		bit		7,a		;1 command, 0 no command
		jr.		z,.nocommand
;command
		inc		a		;#ff? wait next frame
		jp		z,command_wait_frame
		inc		a		;#fe ? means end
		jp		z,command_end
		inc		a		;;fd? new block
		jp		z,command_new_block
		jp		command_no_implemented
		
.nocommand:
		bit		6,a
		jr.		z,.scc
		;consume control/psg byte
		;BYTE    COMMAND bit1, COMMAND bit0/PSG, SCC, PSG Channel A Volumen, MIXER, NOISE freq, PSG Channel A Freq bit1 high byte, PSG Channel A  Freq bit0 lowbyte
		ld		de,PSG_REGS+0				;starts at psg channel A freq lowbyte		
		rrca		;PSG Channel A freq low byte?
		;call	c,psg_set_freq_channelA_low
		SETMUSICREGVAL
		inc		de
		
		rrca		;PSG Channel A freq high byte?
		;call	c,psg_set_freq_channelA_high
		SETMUSICREGVAL
		
		ld		de,PSG_REGS+6				;noise freq	
		rrca	
		;call	c,psg_set_freq_noise
		SETMUSICREGVAL
		inc		de
		
		rrca								;Channel A mixer
		call	c,psg_set_mixer				
		inc		de
		
		rrca									;channel A vol
		;call	c,psg_set_vol_channelA
		SETMUSICREGVAL
		
		;PSG done
		rrca				;SCC data?
		jr.		nc,.frame_end
.scc:
		ld		a,(hl)			;first SCC byte header (scc from 0-7)
		inc		hl				;skipping second scc header byte (previously pushed)
		push	hl			;(*)
		inc		hl				;pointing at first scc data item
		ld		de,SCC_REGS

		repeat 8
		rrca					;next bit
		;call	c,scc_set_value
		SETMUSICREGVAL
		inc		de				;next dest (regardless current was used)
		endrepeat		

		ex		de,hl		;save current hl on de
		pop		hl			;(*)
		ld		a,(hl)		;second scc header byte
		ex		de,hl		;right hl for scc data
		ld		de,SCC_REGS+8

		repeat 7
		rrca					;next bit
		;call	c,scc_set_value
		SETMUSICREGVAL
		inc		de				;next dest (regardless current was used)
		endrepeat		
		;one more but without "inc de"
		rrca					;next bit
		;call	c,scc_set_value
		SETMUSICREGVAL
		push	hl
		;ends with hl pointing at next frame

		ld		c,a
		ld		hl,SCC_REGS+#E		;vol channel 5
		ld		a,[scc_volumen_factor]
		ld		b,a

		;fix volumen
		;	a for second byte header initially is like this
		;		X54321FF , X we don't care , F freq channel 5, 54321 are channel volume bits
		;  after last rrca a= 54321FFX
		;  let's do the other way round
		; c = a
		;  rlc c
		repeat 5		
		rlc c	
		SCC_FIX_VOL
		dec		hl
		endrepeat

		pop		hl

.frame_end:
		ld		[replayer_current_index],hl		
		ld		a,1
		ld		(frame_over),a		
		jp		.loop
		
		
		
.command:
		inc		a		;#ff? wait next frame
		jp		z,command_wait_frame
		inc		a		;#fe ? means end
		jp		z,command_end
		inc		a		;;fd? new block
		jp		z,command_new_block
		jp		command_no_implemented




;;;; now SFXs
.play_sfx:
		ld		a,[sfx_current_sfx]		;sfx 255 means there is not sfx
		inc		a
		ret		z
		
		SetK5Bank34 SFX_PAGE

		xor		a
		ld		[frame_over],a

.loop_sfx:
		ld		a,[frame_over]
		or		a
		jp		nz,.done
		
		ld		hl,[replayer_sfx_current_index]
		ld		a,[hl]
		inc		hl
		ld		[replayer_sfx_current_index],hl
;;;;

		bit		7,a		;1 command, 0 no command
		jr.		z,.nocommand_sfx
;command
		inc		a		;#ff? wait next frame
		jp		z,.done
		inc		a		;#fe ? means end
		jp		nz,command_no_implemented
.command_end_sfx:
		ld		a,#ff
		ld		[sfx_current_sfx],a
		ld		a,10111111b
		ld		[PSG_REGS+7],a
		jr.     .done
		
.nocommand_sfx:
		;bit		6,a
		;jr.		z,.sfx_C						;no PSG info-> done for this frame		;TODO:optimize... this shouldn't ever happen!!
		;consume control/psg byte
		;BYTE    COMMAND bit1, COMMAND bit0/PSG, SCC, PSG Channel B Volumen, MIXER channel B, NOISE freq, PSG Channel B Freq bit1 high byte, PSG Channel B  Freq bit0 lowbyte
		ld		de,PSG_REGS				;starts at psg channel A| freq lowbyte		
		rrca		;PSG Channel A freq low byte?
		SETMUSICREGVAL
		inc		de
		
		rrca		;PSG Channel A freq high byte?
		SETMUSICREGVAL
		
		ld		de,PSG_REGS+6				;noise freq	
		rrca	
		SETMUSICREGVAL
		inc		de
		
		rrca									;Channel A mixer
		call	c,psg_set_mixer				
		
		ld		de,PSG_REGS+8				;Channel A vol
		rrca										
		SETMUSICREGVAL
		;No SCC Data for sure
		
		ld		[replayer_sfx_current_index],hl	
;;;;


.done:
		;para megarom - como no tendremos que reestablecer cambio de datos <-> musica, no hace falta
		;ld		a,1
		;ld		[#77FF],a		


		ret


psg_set_mixer:
		push	af
		;ld		b,(hl)				;7
		ld		b,10110110b
		ld		a,(hl)
		or		b
		ex		de,hl				;4
		ld		(hl),a
		ex		de,hl				;4
		inc		hl					;6
		pop		af
		ret							;10

		
; ;hl - 	SCC_REG 
; ;a - bits header
; ;b - vol factor
; scc_fix_vol:
; 		ex		af,af'
; 		ld		a,(hl)
; 		sub		b
; 		jr		nc,1f
; 		xor		a
; 1:
; 		ld		(hl),a
; 		ex		af,af'
; 		ret



command_wait_frame:
			ld		a,1
			ld		[frame_over],a		;!=0
			jp		play_frame.loop


command_wait_frame_sfx:
			ld		a,1
			ld		[frame_over],a		;!=0
			jp		play_frame.loop_sfx





command_end:
			;call	cleanSCCandPSGregs
			jp		play_next_chunk



command_end_sfx:
			ld		a,255
			ld		[sfx_current_sfx],a		
			ret




command_new_block_sfx:
command_no_implemented:
			;production code
			push	hl
			push	de
			push	bc
			ld		hl,PSG_REGS
			ld		[hl],0
			ld		de,PSG_REGS+1
			ld		bc,14			;clean PSG 
			ldir
			pop		bc
			pop		de
			pop		hl
			jp		command_end_sfx
			;testing code
			;jp		$



command_new_block:
			;para megarom
			ld		hl,#A000
			ld		[replayer_current_index],hl
			ld		a,[music_current_page]
			inc		a
			ld		[music_current_page],a
			ld		[#B000],a			
			jp		play_frame.loop

;we must not find this command
; command_new_block_sfx:
; 			;para megarom
; 			ld		hl,#A000
; 			ld		[replayer_sfx_current_index],hl
; 			ld		a,[sfx_current_page]
; 			inc		a
; 			ld		[sfx_current_page],a
; 			ld		[#B000],a			
; 			jp		play_frame.loop_sfx






; a - music number
play_sfx_number:
	;ld		b,a
	;ld		a,[sfx_current_sfx]
	;inc		a
	;ret		nz		;don't play it if already in use
.alwaysplay
	;ld		a,b
	ld		[sfx_current_sfx],a
	ld		hl,tabla_sfx
	add		a,a
	call	ADD_A_HL
	ld		a,[hl]
	ld		[replayer_sfx_current_index+0],a
	inc		hl
	ld		a,[hl]
	ld		[replayer_sfx_current_index+1],a	
	ret




; a - music number		
play_song:	
        ld              [current_song_made_of_chunks],a
        ld              de,songs_list
        ld              h,0
        ld              l,a
        add             hl,hl   ;x2
        add             hl,de
        ld              e,[hl]
        inc             hl
        ld              d,[hl]       
        ld              [first_current_music_made_of_chunks_pattern_list_ptr],de
        push			de
        call            .init_sound_vars
        pop				de
.restart_from_offset:
        ld              [current_music_made_of_chunks_pattern_list_ptr],de
        ld              a,[de]                          ;chunk number
        call           	setup_new_chunk
		jp				play_frame


.init_sound_vars:	
	;load SCC waves
	ld		a,[current_song_made_of_chunks]
	rlca						;x2
	ld		e,a
	ld		d,0
	ld		ix,TABLA_SCC_WAVES
	add		ix,de
	ld		l,[ix+0]
	ld		h,[ix+1]
	
	;ld		a,55				;sfxs & waves
	;ld		[#B000],a			;they start at #A000
	
	
	ld		a,#3f
	ld		[#9000],a

	;unmute 5 scc channels			
	ld		a,#1f
	LD		[SCC_SWITCH],A		;activates all channels on SCC			

	;hl set
	LD      DE,SCC_WAV_MEM
	LD      BC,$20*4
	LDIR			
	
	
	jp		cleanSCCandPSGregs



;a - chunk number
setup_new_chunk:       
        ld              de,music_chunks_offsets_table
        ld              h,0
        ld              l,a
        add             hl,hl
        add             hl,de
        ld              e,[hl]
        inc             hl
        ld              d,[hl]
        ld		[replayer_current_index],de

        ld              hl,music_chunks_rompage_table
        call            ADD_A_HL
        ld              a,[hl]
        ld		[music_current_page],a
        ret


play_next_chunk:
        ld              hl,[current_music_made_of_chunks_pattern_list_ptr]
        inc             hl
        ld              a,[hl]
		inc				a		;255?	REPEAT_TOKEN
		jr              z,.restart_song_from_begining
		inc				a		;254?	STOP_TOKEN
		jr              z,.stop_song
		
		ld              [current_music_made_of_chunks_pattern_list_ptr],hl		
		sub				2
		cp				128
		jr.				c,setup_new_chunk
		sub				128 ;chunk position on SONGX chunks list 128=0,129=1,...
		            
        ld              de,[first_current_music_made_of_chunks_pattern_list_ptr]
        call            ADD_DE_A
        jp              play_song.restart_from_offset


.restart_song_from_begining:
        ld              a,[current_song_made_of_chunks]
        jp              play_song

.stop_song:
		jp				MuteSound			







;DETECCION DEL SCC - KONAMI

KDETECTSCC:     LD     	BC,$0400
                LD     	HL,$FCC1
JC3B8:          PUSH   	BC
                PUSH   	HL
                LD     	A,[HL]
                BIT    	7,A
                JR     	NZ,JC3C5
                LD     	A,C
                CALL   	JC3E5
                JR     	JC3C8
JC3C5:          CALL   	JC3D5
JC3C8:          POP    	 HL
                POP    	 BC

                RET    	 C
                INC    	 HL
                INC    	 C
                DJNZ   	 JC3B8
                LD     	 A,$FF
                LD     	 [SCCSLOT],A
                RET
JC3D5:          AND    	 $80
                OR     	 C

                LD     	 B,04
JC3DA:          PUSH   	 BC
                CALL   	 JC3E5
                POP    	 BC
                RET    	 C
                ADD    	 A,$04
                DJNZ   	 JC3DA
                RET

JC3E5:          LD     	 [SCCSLOT],A
                CALL   	 JC401
                ;PUSH  	  AF
                ;LD    	  A,[$F342]
                ;LD    	  H,$80
                ;CALL  	  $0024
                ;POP   	  AF
                JR     	 NC,JC3FC
                LD     	 A,[SCCSLOT]
                SCF
                RET

JC3FC:          LD     	 A,[SCCSLOT]
                AND    	 A
                RET

JC401:          LD     	 H,$80
                CALL   	 $0024 ; enaslt_mio
                LD     	 A,02
                LD     	 [$9000],A
                CALL   	 JC415
                JR     	 C,JC420
                LD     	 A,$3F
                LD     	 [$9000],A

JC415:          LD     	 HL,$9800
                LD      A,[HL]
                CPL
                LD      [HL],A
                CP      [HL]
                JR      NZ,JC420
                SCF
                RET
JC420:          OR      A
                RET



UNMUTE_SCC:		LD	A,00011111B
				LD	[SCC_SWITCH],A
				RET















;alarm
CHUNK0_START_PAGE    equ    2+20
CHUNK0_START_OFFSET  equ    #A000 

;intermission
CHUNK1_START_PAGE    equ    2+20
CHUNK1_START_OFFSET  equ    #ACD1 

;menu
CHUNK2_START_PAGE    equ    3+20
CHUNK2_START_OFFSET  equ    #B2C8 

;tune0_chunk0
CHUNK3_START_PAGE    equ    5+20
CHUNK3_START_OFFSET  equ    #A2C7 

;tune0_chunk1
CHUNK4_START_PAGE    equ    6+20
CHUNK4_START_OFFSET  equ    #A9A7 

;tune1_chunk0
CHUNK5_START_PAGE    equ    13+20
CHUNK5_START_OFFSET  equ    #A302 

;tune1_chunk1
CHUNK6_START_PAGE    equ    14+20
CHUNK6_START_OFFSET  equ    #AAB1 

;tune2_chunk0
CHUNK7_START_PAGE    equ    24+20
CHUNK7_START_OFFSET  equ    #AB50 

;tune2_chunk1
CHUNK8_START_PAGE    equ    24+20
CHUNK8_START_OFFSET  equ    #BBE5  






music_chunks_offsets_table:
        dw      CHUNK0_START_OFFSET
        dw      CHUNK1_START_OFFSET
        dw      CHUNK2_START_OFFSET
        dw      CHUNK3_START_OFFSET
        dw      CHUNK4_START_OFFSET        
		dw      CHUNK5_START_OFFSET
		dw      CHUNK6_START_OFFSET
		dw      CHUNK7_START_OFFSET
		dw      CHUNK8_START_OFFSET

music_chunks_rompage_table:
        db      CHUNK0_START_PAGE
        db      CHUNK1_START_PAGE
        db      CHUNK2_START_PAGE
        db      CHUNK3_START_PAGE
        db      CHUNK4_START_PAGE                        
		db      CHUNK5_START_PAGE                        
		db      CHUNK6_START_PAGE                        
		db      CHUNK7_START_PAGE
		db      CHUNK8_START_PAGE

REPEAT_TOKEN                    equ     255
STOP_TOKEN						equ		254		;mutes and stops replayer
REPEAT_FROM_CHUNK_SLOT_1        equ     128+1
REPEAT_FROM_CHUNK_SLOT_2        equ     128+2
REPEAT_FROM_CHUNK_SLOT_3        equ     128+3


SONG0:   db      0, 3, 4, REPEAT_FROM_CHUNK_SLOT_2
SONG1:   db      0, 5, 6, REPEAT_FROM_CHUNK_SLOT_2
SONG2:   db      0, 7, 8, REPEAT_FROM_CHUNK_SLOT_2
SONG3:   db      1, STOP_TOKEN
SONG4:   db      2, REPEAT_TOKEN

songs_list:     dw      SONG0
                dw      SONG1
                dw      SONG2
				dw      SONG3
				dw      SONG4
    



SFXS_BASE_OFFSET  equ    #8000 


sfx0_offset        equ 0x0000 + SFXS_BASE_OFFSET   			;knife4_n
sfx1_offset        equ 0x0043 + SFXS_BASE_OFFSET			;knife3_n
sfx2_offset        equ 0x007a + SFXS_BASE_OFFSET			;w_pick_n
sfx3_offset        equ 0x019b + SFXS_BASE_OFFSET			;flame1_n
sfx4_offset        equ 0x023e + SFXS_BASE_OFFSET			;rocket_n
sfx5_offset        equ 0x02f9 + SFXS_BASE_OFFSET			;granade_n
sfx6_offset        equ 0x03a2 + SFXS_BASE_OFFSET			;bomb_n
sfx7_offset        equ 0x0427 + SFXS_BASE_OFFSET			;helicopter_n
sfx8_offset        equ 0x05f0 + SFXS_BASE_OFFSET			;death2_n
sfx9_offset        equ 0x0771 + SFXS_BASE_OFFSET			;gun_n
sfx10_offset       equ 0x07ea + SFXS_BASE_OFFSET			;bosses_n




;All sfx in the same PSG channel (A)
SFX_STABBING		equ			0
SFX_STABBING2		equ			1
SFX_PICK			equ			2
SFX_FLAME			equ			3
SFX_ROCKET			equ			4
SFX_GRANADE			equ			5
SFX_BOMB			equ			6
SFX_GYROCOPTER		equ			7
SFX_DEATH			equ			8
SFX_GUN				equ			9
SFX_BOSSES			equ			10


tabla_sfx:
	dw	sfx0_offset	;knife4_n
	dw	sfx1_offset ;knife3_n
	dw	sfx2_offset ;w_pick_n
	dw	sfx3_offset ;flame1_n
	dw	sfx4_offset ;rocket_n
	dw	sfx5_offset ;granade_n
	dw	sfx6_offset ;bomb_n
	dw	sfx7_offset ;helicopter_n
	dw	sfx8_offset ;death2_n
	dw	sfx9_offset ;gun_n
	dw	sfx10_offset ;bosses_n


TABLA_SCC_WAVES:
	dw	WAVES_PACK_0 
	dw	WAVES_PACK_0
	dw	WAVES_PACK_0
	dw	WAVES_PACK_0
	dw	WAVES_PACK_0

WAVES_PACK_0:
				incbin	"../resources/waves.dat"


