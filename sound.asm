; -----------------------------------------------------------
; sound.asm - the effects (acmelib sfx1: TED voice 2), mixed with
; the music by its player
; -----------------------------------------------------------

ACMELIB_SFX1_MIXED = 1
!src "lib/acmelib/core/plus4/sfx1.asm"

SFX_MOVE   = 0           ; the cursor moves
SFX_OK     = 1           ; a choice is taken
SFX_BAD    = 2           ; not possible
SFX_CASH   = 3           ; money in
SFX_NEXT   = 4           ; the calendar jumps
SFX_FAMILY = 5           ; a family moment

;           move  ok    bad   cash  next  family
sfxn_lo:  !byte $65, $46, $5c, $8c, $30, $f6
sfxn_hi:  !byte $03, $03, $00, $03, $02, $02
sfxslide: !byte $00, $09, $fa, $07, $0a, $05
sfxwave:  !byte $20, $20, $20, $20, $60, $20
sfxdec:   !byte 1, 2, 2, 2, 2, 4
sfxdur:   !byte 3, 8, 12, 10, 12, 24

!src "lib/acmelib/core/plus4/sfx1_vars.asm"

; ---- play effect A ----
!macro sfx .n {
    lda #.n
    jsr sfx_play
}

; ---- fire held (start_edge) ----
start_pressed:
    lda joyb
    and #JOY_FIRE
    rts
