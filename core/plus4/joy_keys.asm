; acmelib core/plus4/joy_keys - read_joy: joystick 2 merged with W A S D and space, read_joy2:
; joystick 1 merged with I J K L and return, the active-high JOY_* bits in A and joyb / joyb2;
; key_col: the rows of keyboard column A (0 = selected), active low, in A and keyrow.
; The joysticks and the keyboard are strobed apart, so neither reads as the other.
;
; The game gives (before this file): joyb, joyb2, keyrow, jtmp (bytes), JOY_UP, JOY_DOWN,
; JOY_LEFT, JOY_RIGHT, JOY_FIRE (its bit values), TED_KBD, KBD_COLS (hw.asm).
; Switch ACMELIB_JOY_SCRIPT: read_joy / read_joy2 return scr_j1 / scr_j2 (the game gives them)
; instead, for scripted test builds.

; read joystick port 2 merged with w/a/s/d + space (the runner),
; active-high bits in A and joyb
read_joy:
!ifdef ACMELIB_JOY_SCRIPT {
    lda scr_j1
    sta joyb
    rts
}
    lda #$ff             ; no keyboard column: the stick alone
    sta KBD_COLS
    lda #$fd             ; strobe: joystick 2
    sta TED_KBD
    lda TED_KBD
    jsr joy_bits
    sta joyb
    lda #$fd             ; keyboard column 1: w / a / s
    jsr key_col
    and #$02             ; 'w' = up: row bit 1
    bne rj_now
    lda joyb
    ora #JOY_UP
    sta joyb
rj_now:
    lda keyrow
    and #$04             ; 'a' = left: row bit 2
    bne rj_noa
    lda joyb
    ora #JOY_LEFT
    sta joyb
rj_noa:
    lda keyrow
    and #$20             ; 's' = down: row bit 5
    bne rj_nos
    lda joyb
    ora #JOY_DOWN
    sta joyb
rj_nos:
    lda #$fb             ; 'd' = right: keyboard column 2, row bit 2
    jsr key_col
    and #$04
    bne rj_nod
    lda joyb
    ora #JOY_RIGHT
    sta joyb
rj_nod:
    lda #$7f             ; space = fire: keyboard column 7, row bit 4
    jsr key_col
    and #$10
    bne rj_nosp
    lda joyb
    ora #JOY_FIRE
    sta joyb
rj_nosp:
    lda #$ff
    sta KBD_COLS
    lda joyb
    rts

; read joystick port 1 merged with i/j/k/l + return (the wall
; spinner), active-high bits in A and joyb2
read_joy2:
!ifdef ACMELIB_JOY_SCRIPT {
    lda scr_j2
    sta joyb2
    rts
}
    lda #$ff
    sta KBD_COLS
    lda #$fb             ; strobe: joystick 1
    sta TED_KBD
    lda TED_KBD
    jsr joy_bits
    sta joyb2
    lda #$ef             ; keyboard column 4: i / j / k
    jsr key_col
    and #$02             ; 'i' = up: row bit 1
    bne rk_noi
    lda joyb2
    ora #JOY_UP
    sta joyb2
rk_noi:
    lda keyrow
    and #$04             ; 'j' = left: row bit 2
    bne rk_noj
    lda joyb2
    ora #JOY_LEFT
    sta joyb2
rk_noj:
    lda keyrow
    and #$20             ; 'k' = down: row bit 5
    bne rk_nok
    lda joyb2
    ora #JOY_DOWN
    sta joyb2
rk_nok:
    lda #$df             ; 'l' = right: keyboard column 5, row bit 2
    jsr key_col
    and #$04
    bne rk_nol
    lda joyb2
    ora #JOY_RIGHT
    sta joyb2
rk_nol:
    lda #$fe             ; return = fire: keyboard column 0, row bit 1
    jsr key_col
    and #$02
    bne rk_noret
    lda joyb2
    ora #JOY_FIRE
    sta joyb2
rk_noret:
    lda #$ff
    sta KBD_COLS
    lda joyb2
    rts

; ---- strobe keyboard column A (0 = selected) with both
; joysticks deselected; the rows come back in A and keyrow,
; active low ----
key_col:
    sta KBD_COLS
    lda #$ff
    sta TED_KBD
    lda TED_KBD
    sta keyrow
    rts

; ---- the raw joystick latch in A -> active-high direction
; bits + JOY_FIRE; only the picked port is latched, so either
; fire line counts ----
joy_bits:
    sta keyrow
    eor #$ff
    and #$0f
    sta jtmp
    lda keyrow
    and #$c0
    cmp #$c0
    beq jb_nofire
    lda jtmp
    ora #JOY_FIRE
    rts
jb_nofire:
    lda jtmp
    rts
