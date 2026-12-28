; -----------------------------------------------------------
; pic.asm - the pictures: WarpEngine Paint's packed multicolor
; pictures (gfx/pic_*.asm, gfx/hub.asm) drawn into a band of
; rows, and the raster band that shows those rows in bitmap mode
; -----------------------------------------------------------
;
; A packed picture (the format Paint writes): the number of distinct 4x8 cells (0 = 256), their
; 8 bitmap bytes each, then one run-length stream of three tables of 1000 entries each, cell by
; cell, row by row: the cell's dictionary index, its two colour codes (the screen) and their
; luminances (the colour RAM). A stream byte below $80 is followed by that many plus one literal bytes; a byte
; b of $80 or more by one byte repeated b - $7d times.
;
; Every picture is a whole 160x200 canvas, drawn where it shows on the screen; the rest is the
; background. A picture is drawn at the top of its canvas; pic_draw puts its top rows at any
; screen row, and clears the bitmap of the row above and below, where the raster switches.

; ---- read the next byte of the run-length stream ----
rl_get:
    lda rl_n
    bne rg_have
    ldy #0
    lda (rl_ptr),y
    inc rl_ptr
    bne rg_a
    inc rl_ptr+1
rg_a:
    cmp #$80
    bcs rg_run
    adc #1               ; a literal run of A+1 bytes
    sta rl_n
    lda #0
    sta rl_rep
    beq rg_have
rg_run:
    sbc #$7d             ; carry set: a repeat of A-$7d
    sta rl_n
    ldy #0
    lda (rl_ptr),y
    sta rl_val
    inc rl_ptr
    bne rg_b
    inc rl_ptr+1
rg_b:
    lda #1
    sta rl_rep
rg_have:
    dec rl_n
    lda rl_rep
    bne rg_rep
    ldy #0
    lda (rl_ptr),y
    inc rl_ptr
    bne rg_c
    inc rl_ptr+1
rg_c:
    rts
rg_rep:
    lda rl_val
    rts

!src "lib/still-loading-core/core/pic_stream.asm"

; ---- draw the packed picture at A/X (lo/hi): its top pic_h rows to the screen rows from pic_row
; on; the bitmap of the row above and of the row below is cleared ----
pic_draw:
    sta pd_src
    stx pd_src+1
    lda pd_src           ; the dictionary at src+1, the stream after it
    clc
    adc #1
    sta pd_dict
    lda pd_src+1
    adc #0
    sta pd_dict+1
    lda pd_src           ; cells (0 = 256): the stream starts 8 bytes a cell later
    sta rl_ptr
    lda pd_src+1
    sta rl_ptr+1
    ldy #0
    lda (rl_ptr),y
    sta tmp2
    lda #0
    sta tmp3
    lda tmp2
    bne pd_n
    inc tmp3
pd_n:
    asl tmp2
    rol tmp3
    asl tmp2
    rol tmp3
    asl tmp2
    rol tmp3
    lda pd_dict
    clc
    adc tmp2
    sta rl_ptr
    lda pd_dict+1
    adc tmp3
    sta rl_ptr+1
    lda #0
    sta rl_n
    ; the empty rows around it
    ldx pic_row
    beq pd_noabove
    dex
    jsr clear_bmrow
pd_noabove:
    lda pic_row
    clc
    adc pic_h
    cmp #25
    bcs pd_nobelow
    tax
    jsr clear_bmrow
pd_nobelow:
    ; -- the band's cells black while it is drawn --
    lda pic_row
    sta tmp4
pd_black:
    ldx tmp4
    jsr row_ptr
    ldy #39
    lda #0
pd_bcol:
    sta (scrlo),y
    sta (collo),y
    dey
    bpl pd_bcol
    inc tmp4
    lda tmp4
    sec
    sbc pic_row
    cmp pic_h
    bcc pd_black
    ; -- pass 1: the cells' bitmap bytes --
    lda pic_row
    jsr bm_row_ptr
    lda pic_h
    jsr times40
pd_cells:
    lda pc_n
    ora pc_n+1
    beq pd_cells_done
    jsr rl_get
    sta tmp2             ; dict + index * 8
    lda #0
    sta tmp3
    asl tmp2
    rol tmp3
    asl tmp2
    rol tmp3
    asl tmp2
    rol tmp3
    lda pd_dict
    clc
    adc tmp2
    sta ptr4
    lda pd_dict+1
    adc tmp3
    sta ptr4+1
    ldy #7
pd_copy:
    lda (ptr4),y
    sta (pd_dst),y
    dey
    bpl pd_copy
    lda pd_dst
    clc
    adc #8
    sta pd_dst
    bcc pd_c1
    inc pd_dst+1
pd_c1:
    jsr pc_dec
    jmp pd_cells
pd_cells_done:
    lda #25
    sec
    sbc pic_h
    jsr times40
    jsr rl_skip
    jsr pic_band         ; the bitmap shows, still black
    ; -- pass 2 and 3: the colour codes to the screen, the luminances to the colour RAM --
    lda #>SCREEN
    jsr pd_colours
    lda #>COLRAM
    ; fall through

!src "lib/still-loading-core/core/pic_colours.asm"

; ---- clear the bitmap's row X, and make its attributes black: the raster switches inside it.
; Row 23 runs into the I/O area at $fd00: its first 64 bytes only ----
clear_bmrow:
    txa
    pha
    jsr row_ptr
    lda #0
    ldy #39
cb_col:
    sta (scrlo),y
    sta (collo),y
    dey
    bpl cb_col
    pla
    jsr bm_row_ptr
    ldx pd_dst+1
    ldy #63
    lda #0
cb_a:
    sta (pd_dst),y
    dey
    bpl cb_a
    cpx #>(BITMAP + 23 * 320)
    bcs cb_done
    lda pd_dst           ; and the other 256
    clc
    adc #64
    sta pd_dst
    bcc cb_c
    inc pd_dst+1
cb_c:
    lda #0
    tay
cb_b:
    sta (pd_dst),y
    iny
    bne cb_b
cb_done:
    rts

; ---- (X is 22 at most: row 23's bitmap runs under the I/O area)
; ---- show rows A .. X-1 in multicolor bitmap mode (X = 0: none) ----
band_set:
    sei
    sta band_r0
    stx band_r1
    asl                  ; the switch on: two lines into the row above
    asl
    asl
    clc
    sbc #1               ; (carry clear: minus two) line 4 + 8 * row is its first
    sta band_on
    txa
    asl                  ; the switch off: two lines into the row below
    asl
    asl
    clc
    adc #6
    sta band_off
    cli
    rts

; ---- the band of the picture being drawn ----
pic_band:
    lda pic_row
    clc
    adc pic_h
    tax
    lda pic_row
    jmp band_set

!ifndef AUTOPLAY {
; ---- a picture in a band: X its number, Y its first screen row ----
pic_at:
    sty pic_row
    lda pic_inks,x
    sta band_ink
    lda pic_rows,x
    sta pic_h
    lda pic_lo,x
    pha
    lda pic_hi,x
    tax
    pla
    jmp pic_draw

; ---- the picture loaded to LOADBUF: its rows, its band_ink, the picture; Y the first screen row ----
pic_loaded:
    sty pic_row
    lda LOADBUF
    sta pic_h
    lda LOADBUF + 1
    sta band_ink
    lda #<(LOADBUF + 2)
    ldx #>(LOADBUF + 2)
    jmp pic_draw
}

!src "lib/still-loading-core/core/pic_vars.asm"
band_ink: !byte 0        ; and the colour of its bit pair 11
HUB_INK     = $32        ; the hub's
!src "lib/still-loading-core/core/pic_table.asm"
!ifndef AUTOPLAY {
pic_inks: !byte $51, $71, $16, $71, $35, $28, $71, $46, $71   ; $ff16 of each (we.paint.json's d022)
}
