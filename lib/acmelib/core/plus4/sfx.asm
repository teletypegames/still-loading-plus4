; acmelib core/plus4/sfx - TED: sound effects on voice 2, a two-voice tune on voices 1 and 2
;
; The calls of core/c64/sfx on the TED: sound_init silences it, sfx starts effect A,
; sound_tick (from the bottom interrupt) runs the effect and steps the tune every TUNE_STEP
; frames while music_on is set; music_start (only when music_pref is set) and music_stop, or
; music_toggle without ACMELIB_MUSIC_PREF. The lead is voice 1 and the bass voice 2; an effect
; takes voice 2 while it lasts. The TED has one volume for both voices and no envelope: the
; tune's notes and the effects fade in software, and an effect sets the volume while it sounds.
;
; The game gives (before this file): the names of core/plus4/hw.asm, TUNE_STEP, TUNE_LENGTH
;   (defaults 10, 32), music_pref with ACMELIB_MUSIC_PREF; anywhere:
;   the effects: sfx_plo, sfx_phi (the 10-bit pitch: 1024 - 111861 / Hz), sfx_step (added each
;   frame, signed), sfx_wave ($20 square, $60 noise), sfx_dec (frames a volume step), sfx_len
;   the tune: tune_lead, tune_bass (TUNE_LENGTH notes, 1-48 into sfx_freq.asm's table, 0 rest)
;   and sfx_freq.asm (freq_lo, freq_hi).
; Switches:
;   ACMELIB_TUNE_VOL    the tune's volume at a note's start, 1-8 (default 6)
;   ACMELIB_TUNE_DEC    frames a volume step in a note (default 3)
;   ACMELIB_MUSIC_PREF  music_start / music_stop instead of music_toggle

!ifndef TUNE_STEP { TUNE_STEP = 10 }
!ifndef TUNE_LENGTH { TUNE_LENGTH = 32 }
!ifndef ACMELIB_TUNE_VOL { ACMELIB_TUNE_VOL = 6 }
!ifndef ACMELIB_TUNE_DEC { ACMELIB_TUNE_DEC = 3 }

sound_init
        lda #0
        sta TED_SND
        sta music_on
        sta tune_pos
        sta tune_tick
        sta tune_vol
        sta tune_gate
        sta sfx_left
        rts

; sfx: starts effect A on voice 2
sfx
        tax
        lda #0                          ; the interrupt leaves a half-set effect alone
        sta sfx_left
        lda sfx_plo,x
        sta sfx_nlo
        lda sfx_phi,x
        sta sfx_nhi
        lda sfx_step,x
        sta sfx_slide
        lda sfx_wave,x
        sta sfx_gate
        lda sfx_dec,x
        sta sfx_dcur
        sta sfx_dcnt
        lda #8
        sta sfx_vol
        lda sfx_len,x
        sta sfx_left
        rts

sound_tick
        jsr tune_run
        lda sfx_left
        beq snd_tune
        dec sfx_left
        lda sfx_nlo
        sta TED_S2FL
        lda sfx_nhi
        and #3
        sta TED_S2FH
        lda tune_gate                   ; the lead plays on under the effect
        and #$10
        ora sfx_gate
        ora sfx_vol
        sta TED_SND
        ldx #0                          ; the slide, sign-extended
        lda sfx_slide
        bpl +
        dex
+       clc
        adc sfx_nlo
        sta sfx_nlo
        txa
        adc sfx_nhi
        sta sfx_nhi
        dec sfx_dcnt
        bne +
        lda sfx_dcur
        sta sfx_dcnt
        lda sfx_vol
        cmp #2
        bcc +
        dec sfx_vol
+       rts
snd_tune
        lda bass_lo
        sta TED_S2FL
        lda bass_hi
        sta TED_S2FH
        lda tune_gate
        beq +                           ; both voices off: volume 0 too
        ora tune_vol
+       sta TED_SND
        rts

; tune_run: one frame of the tune into tune_gate, tune_vol, bass_lo / bass_hi and voice 1's pitch
tune_run
        lda music_on
        bne +
        rts
+       dec tune_dcnt
        bne +
        lda #ACMELIB_TUNE_DEC
        sta tune_dcnt
        lda tune_vol
        beq +
        dec tune_vol
+       inc tune_tick
        lda tune_tick
        cmp #TUNE_STEP
        bcs +
        rts
+       lda #0
        sta tune_tick
        sta tune_gate                   ; a note sounds for one step
        ldy tune_pos
        ldx tune_bass,y
        beq +
        lda freq_lo-1,x
        sta bass_lo
        lda freq_hi-1,x
        sta bass_hi
        lda tune_gate
        ora #$20
        sta tune_gate
        jsr tune_note
+       ldx tune_lead,y
        beq +
        lda freq_lo-1,x
        sta TED_S1FL
        lda TED_CHR                     ; the other bits are the display's
        and #$fc
        ora freq_hi-1,x
        sta TED_CHR
        lda tune_gate
        ora #$10
        sta tune_gate
        jsr tune_note
+       iny
        cpy #TUNE_LENGTH
        bcc +
        ldy #0
+       sty tune_pos
        rts
tune_note
        lda #ACMELIB_TUNE_VOL
        sta tune_vol
        lda #ACMELIB_TUNE_DEC
        sta tune_dcnt
        rts

!ifdef ACMELIB_MUSIC_PREF {
; music_start, music_stop: the tune on (when music_pref is set) or off
music_start
        lda music_pref
        beq +
        lda music_on
        bne +
        jsr tune_reset
        lda #1
        sta music_on
+       rts
music_stop
        lda #0
        sta music_on
        sta tune_gate
        rts
} else {
; music_toggle: turns the tune on or off
music_toggle
        lda music_on
        eor #1
        sta music_on
        bne tune_go
        sta tune_gate
        rts
tune_go
}
tune_reset
        lda #0
        sta tune_pos
        sta tune_tick
        sta tune_gate
        lda #ACMELIB_TUNE_DEC
        sta tune_dcnt
        rts

music_on  !byte 0
tune_pos  !byte 0
tune_tick !byte 0
tune_gate !byte 0                       ; the voices that sound: $10 the lead, $20 the bass
tune_vol  !byte 0
tune_dcnt !byte 1
bass_lo   !byte 0
bass_hi   !byte 0
sfx_left  !byte 0
sfx_nlo   !byte 0
sfx_nhi   !byte 0
sfx_slide !byte 0
sfx_gate  !byte 0
sfx_vol   !byte 0
sfx_dcur  !byte 0
sfx_dcnt  !byte 0
