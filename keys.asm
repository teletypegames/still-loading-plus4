; -----------------------------------------------------------
; keys.asm - the keyboard: read_key for core/ui.asm
; -----------------------------------------------------------

KEY_BACK = $1b           ; ESC

; ---- the keyboard: key = the PETSCII of a key pressed this frame (0 none), RUN/STOP is ESC;
; return and the cursor keys act like the joystick ----
read_key:
    ldx #4
    lda key
    cmp #KEY_STOP
    bne rk_loop
    lda #KEY_BACK
    sta key
rk_loop:
    cmp act_codes,x
    beq rk_bit
    dex
    bpl rk_loop
    rts
rk_bit:
    lda joynew
    ora act_bits,x
    sta joynew
    rts
act_codes: !byte KEY_RETURN, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT
act_bits:  !byte JOY_FIRE, JOY_UP, JOY_DOWN, JOY_LEFT, JOY_RIGHT
