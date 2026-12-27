; acmelib test program 4: the Plus/4 modules (core/plus4) of the board games' frame, run by
; plus4_test.go (the same calls as core/c64's; the text modules are core/c64/screen)
;   acme -f cbm -o board.prg test/plus4_board.asm
;   acme -f cbm -DSWITCHES=1 -o board.prg test/plus4_board.asm

!source "core/plus4/hw.asm"

SCREEN   = $0c00
COLRAM   = $0800
COLOFF   = ((>COLRAM) - (>SCREEN)) & $ff
CH_SPACE = 32
CH_ZERO  = 48
TUNE_STEP   = 4
TUNE_LENGTH = 4
!if COLOFF != $fc { !error "COLOFF" }

ptr1 = $02
ptr2 = $04
ptr3 = $06
tmp1 = $08
tmp2 = $09
tmp6 = $0a

!ifdef SWITCHES {
ACMELIB_JOY1       = 1
ACMELIB_MUSIC_PREF = 1
}

* = $1001
!word basic_end, 10
!byte $9e
!text "4109", 0
basic_end
!word 0
start
        rts

!source "core/plus4/irq.asm"
!source "core/plus4/input.asm"
!source "core/plus4/sfx.asm"
!source "core/plus4/sfx_freq.asm"
!source "core/c64/screen/rows.asm"
!source "core/c64/screen/text.asm"
!source "core/c64/screen/clear.asm"

frame_count !word 0
frame_flag  !byte 0
joy         !byte 0
joy_new     !byte 0
joy1        !byte 0
joy1_new    !byte 0
key         !byte 0
sp_col      !byte 0
text_col    !byte WHITE
music_pref  !byte 1
sfx_plo     !byte $00, $f0
sfx_phi     !byte $03, $02
sfx_step    !byte 0, $fe
sfx_wave    !byte $20, $60
sfx_dec     !byte 2, 1
sfx_len     !byte 3, 5
tune_lead   !byte 34, 0, 0, 0
tune_bass   !byte 10, 0, 0, 0
