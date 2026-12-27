; acmelib core/plus4/sfx_freq - the note table of core/plus4/sfx.asm: freq_lo, freq_hi, the same
; 48 notes (C2 to B5, note 1 = C2) as core/c64/sfx_freq as 10-bit TED pitches
; (1024 - 111861 / Hz, PAL); the TED starts at about 110 Hz, so notes 1-9 are an octave up.

freq_lo
        !byte $a9, $d9, $06, $31, $59, $7f, $a3, $c5, $e5, $07, $40, $76
        !byte $a9, $d9, $06, $31, $59, $7f, $a3, $c5, $e5, $04, $20, $3b
        !byte $54, $6c, $83, $98, $ad, $c0, $d2, $e3, $f3, $02, $10, $1e
        !byte $2a, $36, $42, $4c, $56, $60, $69, $71, $79, $81, $88, $8f
freq_hi
        !byte $00, $00, $01, $01, $01, $01, $01, $01, $01, $00, $00, $00
        !byte $00, $00, $01, $01, $01, $01, $01, $01, $01, $02, $02, $02
        !byte $02, $02, $02, $02, $02, $02, $02, $02, $02, $03, $03, $03
        !byte $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03
