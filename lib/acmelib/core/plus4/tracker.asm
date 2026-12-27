; acmelib core/plus4/tracker - the Blessing tracker (core/c64/tracker) on the TED: the bass on
; voice 2, the melody on voice 1. The same calls: music_init, music_play (tune A; the same tune
; keeps running), music_start, music_stop, music_update (once a frame, after sfx_update).
;
; The tunes' format is core/c64/tracker's: patterns, order lists, tune_speed, tune_ordalo ...
; tune_insb. The instruments are the TED's own, for it has square waves only and no envelope:
;   ins_vol (the volume a note starts at, 1-8), ins_dec (frames a volume step down, 0 = held),
;   ins_vdep (vibrato depth, 0 = none, 1, 2), ins_vdel (frames before the vibrato).
; Both voices share one volume, the louder one's. Notes under about 110 Hz sound an octave or
; two up. A sound effect of core/plus4/sfx1 takes voice 2 and the volume while it lasts: the
; game sets ACMELIB_SFX1_MIXED before that module, and music_update alone writes TED_SND.
;
; The game gives (before this file): the TED names (hw.asm), musptr (2 bytes of zero page),
; opt_music (0 = muted: the tune is noted, not played), DRUM_NLO, DRUM_NHI (the drum's noise
; pitch), sfx_snd (sfx1.asm); after it its instruments and tunes, then tracker_vars.asm.

; ---- note names for the pattern data ----
O1 = $10                 ; octave 1: c-1 (32.7 hz) ...
O2 = $20
O3 = $30
O4 = $40
O5 = $50
O6 = $60                 ; ... octave 6: b-6 (1975.5 hz)
NC  = 0
NCS = 1
ND  = 2
NDS = 3
NE  = 4
NF  = 5
NFS = 6
NG  = 7
NGS = 8
NA  = 9
NAS = 10
NB  = 11

MREST = 0                ; rest: gate off, the release fades it
MDRUM = 2                ; the hand drum: a noise slap
MEND  = $ff              ; end of pattern

MDRUM_LEN = 4            ; frames of a drum slap

; ---- silence both music voices, forget the tune ----
music_init:
    lda #$ff
    sta mus_tune
    ; fall through

; ---- stop the music, but remember which tune it was ----
music_stop:
    lda #0
    sta mus_on
    sta chvol
    sta chvol+1
    rts

; ---- A = tune id: start it, unless it is already running ----
music_play:
    cmp mus_tune
    bne music_start
    ldy mus_on
    bne mx_pdone         ; the same tune is on: let it run on
music_start:
    sta mus_tune
    lda opt_music
    beq music_stop       ; muted: the tune is remembered, not played
    ldy mus_tune
    lda tune_speed,y
    sta mus_speed
    lda #1
    sta mus_tick         ; the first tick lands on the next frame
    lda tune_ordalo,y    ; channel 0 follows the bass order list
    sta ordlo
    lda tune_ordahi,y
    sta ordhi
    lda tune_ordblo,y    ; channel 1 the melody's
    sta ordlo+1
    lda tune_ordbhi,y
    sta ordhi+1
    lda tune_insa,y
    sta chins
    lda tune_insb,y
    sta chins+1
    ldx #1
mx_stch:
    lda #0
    sta ordpos,x
    sta chvol,x
    sta chvib,x
    lda #1
    sta chdur,x          ; expires on the first tick
    jsr mx_nextpat
    dex
    bpl mx_stch
    lda #1
    sta mus_on
mx_pdone:
    rts

; ============================================================
; called once per frame by the main loop: the tick drives the
; notes, every frame shapes them, then the TED gets it all
; ============================================================
music_update:
    lda mus_on
    beq mx_out
    dec mus_tick
    bne mx_shape
    lda mus_speed
    sta mus_tick
    ldx #1
mx_ticks:
    jsr mx_chtick
    dex
    bpl mx_ticks
mx_shape:
    ldx #1
mx_shapech:
    jsr mx_chshape
    dex
    bpl mx_shapech

; ---- the registers: the melody on voice 1, the effect or the
; bass on voice 2, one volume over both ----
mx_out:
    lda chvol+1
    beq mx_nolead
    lda choutl+1
    sta TED_S1FL
    lda TED_CHR          ; the other bits are the display's
    and #$fc
    ora chouth+1
    sta TED_CHR
    lda #$10
mx_nolead:
    sta mtmp
    lda sfx_snd
    beq mx_bass
    ora mtmp             ; the effect: its wave and its volume
    sta TED_SND
    rts
mx_bass:
    lda chvol
    beq mx_vol
    lda choutl
    sta TED_S2FL
    lda chouth
    sta TED_S2FH
    lda chwave
    ora mtmp
    sta mtmp
mx_vol:
    lda chvol
    cmp chvol+1
    bcs mx_louder
    lda chvol+1
mx_louder:
    ora mtmp
    sta TED_SND
    rts

; ---- one tick of channel X: count the note out, then take
; the next event from the pattern ----
mx_chtick:
    dec chdur,x
    beq mx_fetch
    rts
mx_fetch:
    lda patlo,x
    sta musptr
    lda pathi,x
    sta musptr+1
    ldy #0
    lda (musptr),y
    cmp #MEND
    bne mx_event
    jsr mx_nextpat       ; the pattern ran out: on to the next
    jmp mx_fetch
mx_event:
    sta chnote,x
    iny
    lda (musptr),y
    sta chdur,x
    lda patlo,x          ; step over the pair
    clc
    adc #2
    sta patlo,x
    bcc mx_nowrap
    inc pathi,x
mx_nowrap:
    lda #0
    sta chvib,x
    sta chvibt,x
    sta chvibp,x
    sta chdrum,x
    lda #$20
    sta chwave,x
    lda chnote,x
    cmp #MREST
    beq mx_rest
    cmp #MDRUM
    beq mx_drum
    lsr                  ; the octave (from 1) times 12 + the semitone
    lsr
    lsr
    lsr
    tay
    lda chnote,x
    and #$0f
    clc
    adc octbase-1,y
    tay
    lda notenlo,y
    sta chflo,x
    lda notenhi,y
    sta chfhi,x
    ldy chins,x
    lda ins_vol,y
    sta chvol,x
    lda ins_dec,y
    sta chdcnt,x
    lda ins_vdep,y
    sta chvib,x
    rts
mx_rest:
    lda #0
    sta chvol,x
    rts
mx_drum:
    lda #$40             ; noise: voice 2 only, so on channel 0
    sta chwave,x
    lda #DRUM_NLO
    sta chflo,x
    lda #DRUM_NHI
    sta chfhi,x
    lda #MDRUM_LEN
    sta chdrum,x
    lda #7
    sta chvol,x
    rts

; ---- channel X: take the next pattern off the order list ----
mx_nextpat:
    ldy ordpos,x
    lda ordlo,x
    sta musptr
    lda ordhi,x
    sta musptr+1
    lda (musptr),y
    sta patlo,x
    iny
    lda (musptr),y
    bne mx_npok          ; a zero page closes the list: wrap
    lda #0               ; back to the head of the list
    tay
    sta ordpos,x
    lda (musptr),y
    sta patlo,x
    iny
    lda (musptr),y
mx_npok:
    sta pathi,x
    iny
    tya
    sta ordpos,x
    rts

; ---- channel X, every frame: the volume steps down, the pitch
; wavers once the note has settled ----
mx_chshape:
    lda chflo,x
    sta choutl,x
    lda chfhi,x
    sta chouth,x
    lda chvol,x
    beq mx_vdone
    lda chdrum,x
    beq mx_tone
    dec chdrum,x
    bne mx_fall
    lda #0               ; the slap is over
    sta chvol,x
mx_vdone:
    rts
mx_fall:
    dec chvol,x
    rts
mx_tone:
    ldy chins,x
    lda ins_dec,y
    beq mx_vib           ; held
    dec chdcnt,x
    bne mx_vib
    sta chdcnt,x
    dec chvol,x
mx_vib:
    lda chvib,x
    beq mx_vdone
    lda chvibt,x
    cmp ins_vdel,y
    bcs mx_vrun
    inc chvibt,x         ; still inside the delay
    rts
mx_vrun:
    ldy chvibp,x         ; 12 frames around the circle: ~4 hz
    iny
    cpy #12
    bcc mx_vph
    ldy #0
mx_vph:
    tya
    sta chvibp,x
    lda vibtbl,y
    ldy chvib,x
    cpy #2
    bcc mx_vone
    asl                  ; depth 2: twice as wide
mx_vone:
    ldy #0
    sta mtmp
    cmp #$80
    bcc mx_vadd
    dey                  ; sign-extend the step
mx_vadd:
    clc
    adc chflo,x
    sta choutl,x
    tya
    adc chfhi,x
    sta chouth,x
    rts

; ---- tables: the first note of each octave, the notes c-1 to b-6
; as 10-bit TED pitches (1024 - 111861 / Hz, PAL), the vibrato circle ----
octbase: !byte 0, 12, 24, 36, 48, 60
notenlo:
    !byte $a9, $d9, $06, $31, $59, $7f, $a3, $c5, $e5, $07, $40, $76
    !byte $a9, $d9, $06, $31, $59, $7f, $a3, $c5, $e5, $07, $40, $76
    !byte $a9, $d9, $06, $31, $59, $7f, $a3, $c5, $e5, $04, $20, $3b
    !byte $54, $6c, $83, $98, $ad, $c0, $d2, $e3, $f3, $02, $10, $1e
    !byte $2a, $36, $42, $4c, $56, $60, $69, $71, $79, $81, $88, $8f
    !byte $95, $9b, $a1, $a6, $ab, $b0, $b4, $b9, $bd, $c0, $c4, $c7
notenhi:
    !byte $00, $00, $01, $01, $01, $01, $01, $01, $01, $00, $00, $00
    !byte $00, $00, $01, $01, $01, $01, $01, $01, $01, $00, $00, $00
    !byte $00, $00, $01, $01, $01, $01, $01, $01, $01, $02, $02, $02
    !byte $02, $02, $02, $02, $02, $02, $02, $02, $02, $03, $03, $03
    !byte $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03
    !byte $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03
vibtbl: !byte 0, 1, 1, 2, 1, 1, 0, $ff, $ff, $fe, $ff, $ff
