; acmelib test program 3: the Plus/4 modules (core/plus4) of the Blessing frame, run by plus4_test.go
;   acme -f cbm -o plus4.prg test/plus4.asm            sfx1 alone
;   acme -f cbm -DSWITCHES=1 -o plus4.prg test/plus4.asm   with the tracker mixing it

!source "core/plus4/hw.asm"

SCREEN  = $0c00
COLRAM  = $0800
COLOFF  = ((>COLRAM) - (>SCREEN)) & $ff
CHARSET = $5000
SHTAB   = $5400
CH_DYN  = $60

JOY_UP    = 1
JOY_DOWN  = 2
JOY_LEFT  = 4
JOY_RIGHT = 8
JOY_FIRE  = 16

musptr = $eb
shl    = $ed
shr    = $ef
dynptr = $f1
shptr  = $f3
txtlo  = $f5
txthi  = $f6
bgptr  = $f7
updvec = $f9
scrlo  = $fb
scrhi  = $fc
collo  = $fd
colhi  = $fe

!macro setupd .addr {
    lda #<.addr
    sta updvec
    lda #>.addr
    sta updvec+1
}

* = $1001
!word basic_end, 10
!byte $9e
!text "4109", 0
basic_end
!word 0
start
    rts

!ifdef SWITCHES {
ACMELIB_SFX1_MIXED = 1
}
!source "core/plus4/sfx1.asm"
sfxn_lo:  !byte $a5, $1c
sfxn_hi:  !byte $03, $03
sfxslide: !byte $00, $0c
sfxwave:  !byte $20, $60
sfxdec:   !byte $01, $02
sfxdur:   !byte $04, $0a
!source "core/plus4/sfx1_vars.asm"

!ifdef SWITCHES {
DRUM_NLO = $80
DRUM_NHI = $03
opt_music: !byte 1
!source "core/plus4/tracker.asm"
ins_vol:  !byte 6, 5
ins_dec:  !byte 2, 0
ins_vdep: !byte 0, 2
ins_vdel: !byte 0, 3
tune_speed:  !byte 3
tune_ordalo: !byte <ord_a
tune_ordahi: !byte >ord_a
tune_ordblo: !byte <ord_b
tune_ordbhi: !byte >ord_b
tune_insa:   !byte 0
tune_insb:   !byte 1
ord_a: !word pat_a, 0
ord_b: !word pat_b, 0
pat_a: !byte O2+NA, 2, MDRUM, 4, MEND
pat_b: !byte O4+NA, 4, MREST, 2, MEND
!source "core/plus4/tracker_vars.asm"
}

!source "core/plus4/joy_keys.asm"
joyb:   !byte 0
joyb2:  !byte 0
keyrow: !byte 0
jtmp:   !byte 0

!source "core/common/row_ptr.asm"
!source "core/common/mul40.asm"
!source "core/plus4/softspr.asm"
!source "core/plus4/softspr_vars.asm"
shapes: !byte $ff, $81, $81, $81, $81, $81, $81, $ff

!source "core/plus4/fade.asm"
statbg:   !byte 0
bflash:   !byte 0
borbase:  !byte 0
fadecnt:  !byte 0
fadehalf: !byte 0
fadevec:  !word faded
faded:
    inc fade_hit
    rts
fade_hit: !byte 0
