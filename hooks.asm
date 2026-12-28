; -----------------------------------------------------------
; hooks.asm - what lib/still-loading-core asks of the machine:
; macros and names (its README lists them; no bytes)
; -----------------------------------------------------------

BORDER = TED_BORDER
SEED_TIMER  = TED_T1LO
RASTER_LINE = TED_RASTER

; ---- around the KERNAL's disk calls: the ROMs in; the code and the names lie below them ----
!macro disk_in {
    jsr disk_begin
}
!macro disk_out {
    jsr disk_end
}
; ---- A = the RAM's byte at (ptr1),y for the disk ----
!macro disk_peek {
    sei
    sta RAM_IN
    lda (ptr1),y
    sta ROM_IN
    cli
}

; ---- tables of the garage's light ----
!macro hub_light_tables {
DARK_CHROMA = $11         ; in the dark all is grey (both colour codes of a cell)
; each luminance there
dimmed:    !byte 0, 2, 0, 4, 2, 4, 5, 6
}

; ---- the garage's picture into HUB_ROWS rows from HUB_ROW on (pic_row and pic_h are set), still black: its colours
; go to HUBCHR and HUBLUM ----
!macro hub_draw {
    lda #0               ; the shared colour too, until the light comes
    sta band_ink
    lda #<hub
    ldx #>hub
    jsr pic_cells
    jsr hub_year
    jsr pic_band
    lda #>HUBCHR
    jsr pd_colours
    lda #>HUBLUM
    jsr pd_colours
}

; ---- row X of the picture: the cells' colours on the screen, ptr3 and ptr4 as drawn (Y kept) ----
!macro hub_light_row {
    lda mul40lo+HUB_ROW,x
    sta ptr1
    sta ptr2
    sta ptr3
    sta ptr4
    lda mul40hi+HUB_ROW,x
    ora #>COLRAM
    sta ptr1+1
    ora #>SCREEN
    sta ptr2+1
    lda mul40hi+HUB_ROW,x
    clc
    adc #>HUBLUM
    sta ptr3+1
    adc #(>HUBCHR) - (>HUBLUM)
    sta ptr4+1
}
!if (((>COLRAM) & 3) != 0) | (((>SCREEN) & (>COLRAM)) != (>COLRAM)) { !error "hub_light_row takes the pages apart" }

; ---- A = a colour byte as drawn ----
!macro hub_light_get {
    lda (ptr3),y
}

; ---- the light is on the point ui_hot: the third colour, one for the whole picture, is red for the car only ----
!macro hub_light_ink {
    lda #HUB_GREY
    ldx ui_hot
    cpx #HOT_CAR
    bne .ink
    lda #HUB_INK
.ink:
    sta band_ink
}

; ---- the cell in column Y in the light (tmp3 not 0) or in the dark (Y kept) ----
!macro hub_light_cell {
    lda (ptr4),y
    ldx tmp3
    bne .chroma
    lda #DARK_CHROMA
.chroma:
    sta (ptr2),y
    lda (ptr3),y
    ldx tmp3
    bne .put
    pha
    and #$07
    tax
    lda dimmed,x
    sta tmp4
    pla
    lsr
    lsr
    lsr
    lsr
    tax
    lda dimmed,x
    asl
    asl
    asl
    asl
    ora tmp4
.put:
    sta (ptr1),y
}

; ---- the end of text_mode: wait until the whole screen shows text ----
!macro text_mode_done {
    jmp wait_frame
}
