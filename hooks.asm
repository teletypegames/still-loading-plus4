; -----------------------------------------------------------
; hooks.asm - what lib/still-loading-core asks of the machine:
; macros and names (its README lists them; no bytes)
; -----------------------------------------------------------

BORDER = TED_BORDER
SEED_TIMER  = TED_T1LO
SEED_RASTER = TED_RASTER
PHONE_PIC_ROW  = 14      ; row 23's bitmap runs under the I/O area
PHONE_MENU_ROW = 11

; ---- tables of the flashing point's code ----
!macro hub_light_tables {
}

; ---- the garage's picture into rows 0 .. HUB_ROWS-1 (pic_row and pic_h are set), and a copy of its colours for the flashing point ----
!macro hub_draw {
    lda #HUB_INK
    sta band_ink
    lda #<hub
    ldx #>hub
    jsr pic_draw
    ldx #0               ; the picture's luminances, for the flashing point
.copy:
    !for p, 0, 2 {
    lda COLRAM + p * 200,x
    sta HUBLUM + p * 200,x
    }
    inx
    cpx #200
    bne .copy
}

; ---- the status bar is drawn, A = 0: the picture may show ----
!macro hub_shown {
}

; ---- row X of the picture: ptr1 the colour bytes on the screen, ptr3 the ones as drawn ----
!macro hub_light_row {
    lda mul40lo,x
    sta ptr1
    clc
    adc #<HUBLUM
    sta ptr3
    lda mul40hi,x
    pha
    adc #>HUBLUM
    sta ptr3+1           ; the picture's luminances of the row
    pla
    clc
    adc #>COLRAM
    sta ptr1+1
}

; ---- A = a colour byte as drawn ----
!macro hub_light_get {
    lda (ptr3),y
}

; ---- A = a colour byte as drawn -> A = the same, lighter (uses tmp4) ----
!macro hub_lighter {
    pha                  ; both two steps up, 7 at most
    and #$07
    clc
    adc #2
    cmp #8
    bcc .low
    lda #7
.low:
    sta tmp4
    pla
    and #$70
    clc
    adc #$20
    bpl .high
    lda #$70
.high:
    ora tmp4
}

; ---- the end of text_mode: wait until the whole screen shows text ----
!macro text_mode_done {
    jmp wait_frame
}
