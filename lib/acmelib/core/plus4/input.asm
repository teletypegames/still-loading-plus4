; acmelib core/plus4/input - joysticks and keyboard
;
; The calls of core/c64/input on the Plus/4: read_input sets joy (port 2: bit 0 up, 1 down,
; 2 left, 3 right, 4 fire), joy_new (pressed this frame) and key (the PETSCII key that went
; down this frame, 0 for none; the cursor keys and DEL repeat); with ACMELIB_JOY1 also joy1 /
; joy1_new for port 1. wait_release waits until nothing is held, any_press says (C set)
; whether fire, space or return was pressed this frame.
;
; It scans the matrix itself: the KERNAL's SCNKEY selects the joysticks together with the
; key columns, so a joystick reads as keys, and it can move the character set (C= + SHIFT).
;
; The game gives (before this file):
;   joy, joy_new, key, tmp1, frame_count (for TESTKEYS), wait_frame (irq.asm),
;   joy1, joy1_new (with ACMELIB_JOY1), the names of core/plus4/hw.asm
; Switches:
;   ACMELIB_JOY1   read the joystick in port 1 too
;   TESTKEYS       a test build: every 64th frame a key from test_keys, the file
;                  testkeys.asm (!text "...", 0) in a folder given to ACME with -I;
;                  a space stands for the fire button, a cursor key for the joystick too

JOY_UP      = $01
JOY_DOWN    = $02
JOY_LEFT    = $04
JOY_RIGHT   = $08
JOY_FIRE    = $10

KEY_RETURN  = $0d
KEY_SPACE   = $20
KEY_STOP    = $03
KEY_DEL     = $14
KEY_UP      = $91
KEY_DOWN    = $11
KEY_LEFT    = $9d
KEY_RIGHT   = $1d
KEY_WAIT    = 16                        ; frames before a held cursor key repeats, and between repeats
KEY_STEP    = 4

read_input
!ifdef ACMELIB_JOY1 {
        lda #$fb                        ; the latch line of joystick 1
        jsr read_stick
        tax
        lda joy1
        eor #$ff
        sta tmp1
        txa
        and tmp1
        sta joy1_new
        stx joy1
}
        lda #$fd                        ; and of joystick 2
        jsr read_stick
        tax
        lda joy
        eor #$ff
        sta tmp1
        txa
        and tmp1
        sta joy_new
        stx joy
        jsr scan_keys
!ifdef TESTKEYS {
        lda frame_count
        and #$3f
        bne +
        ldx test_pos
        lda test_keys,x
        beq +
        inc test_pos
        sta key
        cmp #KEY_SPACE
        bne +
        lda #JOY_FIRE                   ; space stands for the fire button
        sta joy_new
+       ldx #4
-       lda key
        cmp test_dirs-1,x
        bne +
        lda test_joys-1,x
        sta joy
        sta joy_new
+       dex
        bne -
}
        rts
!ifdef TESTKEYS {
test_pos !byte 0
test_dirs !byte KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT
test_joys !byte JOY_UP, JOY_DOWN, JOY_LEFT, JOY_RIGHT
test_keys !source "testkeys.asm"
}

; read_stick: A = the joystick on latch line A as JOY_* bits
read_stick
        ldx #$ff                        ; no key column
        stx KBD_COLS
        sta TED_KBD
        lda TED_KBD
        eor #$ff
        tax
        and #$0f
        sta tmp1
        txa
        and #$c0                        ; fire is bit 6 on one port, bit 7 on the other
        beq +
        lda #JOY_FIRE
+       ora tmp1
        rts

; scan_keys: key = the key that went down since the last scan
scan_keys
        lda #0
        sta key
        ldx #0
        lda #$fe
        sta ks_col
ks_next lda ks_col
        sta KBD_COLS
        lda #$ff                        ; the joysticks stay out
        sta TED_KBD
        lda TED_KBD
        eor #$ff
        sta ks_row
        beq ks_skip
        ldy #8
-       lsr ks_row
        bcc +
        lda key_codes,x
        bne ks_found
+       inx
        dey
        bne -
        beq ks_col_done
ks_skip txa
        clc
        adc #8
        tax
ks_col_done
        sec
        rol ks_col
        cpx #64
        bcc ks_next
        lda #0                          ; nothing is held
        sta ks_last
        rts
ks_found
        cmp ks_last
        beq +
        sta ks_last                     ; a new key
        sta key
        ldy #KEY_WAIT
        sty ks_rep
        rts
+       dec ks_rep
        bne ++
        ldy #KEY_STEP
        sty ks_rep
        ldy #5
-       cmp key_repeats-1,y
        beq +
        dey
        bne -
        rts
+       sta key
++      rts
ks_col  !byte 0
ks_row  !byte 0
ks_last !byte 0
ks_rep  !byte 0
key_repeats !byte KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_DEL

; the unshifted keys by column and row; 0: a shift, control or Commodore key
key_codes
        !byte $14, $0d, $5c, $8c, $85, $89, $86, $40
        !byte $33, $57, $41, $34, $5a, $53, $45, 0
        !byte $35, $52, $44, $36, $43, $46, $54, $58
        !byte $37, $59, $47, $38, $42, $48, $55, $56
        !byte $39, $49, $4a, $30, $4d, $4b, $4f, $4e
        !byte $11, $50, $4c, $91, $2e, $3a, $2d, $2c
        !byte $9d, $2a, $3b, $1d, $1b, $3d, $2b, $2f
        !byte $31, $13, 0, $32, $20, 0, $51, $03

; wait_release: waits until no key and no joystick input is held
wait_release
-       jsr wait_frame
        jsr read_input
        lda joy
!ifdef ACMELIB_JOY1 {
        ora joy1
}
        ora ks_last
        bne -
        rts

; any_press: C set when fire, space or return was pressed this frame
any_press
        lda joy_new
!ifdef ACMELIB_JOY1 {
        ora joy1_new
}
        and #JOY_FIRE
        bne +
        lda key
        cmp #KEY_SPACE
        beq +
        cmp #KEY_RETURN
        beq +
        clc
        rts
+       sec
        rts
