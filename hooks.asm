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

; ---- the garage: its colour codes and tables; the frame's bit pair is %11, one colour for the whole picture ----
HUB_YELLOW  = 7
HUB_BLUE    = 6
HUB_OFF     = 1
HUB_DAY     = 2
HUB_DAY_OFF = 1
OFF_LUMINANCE = 4        ; of what is out
!macro hub_tables {
pulse:     !byte $47, $57, $67, $77, $71, $77, $67, $57
}

; ---- the garage's picture into HUB_ROWS rows from HUB_ROW on (pic_row and pic_h are set) ----
!macro hub_draw {
    lda #<hub
    ldx #>hub
    jsr pic_cells
    jsr hub_year         ; before it shows
    jsr pic_paint
}

; ---- row X of the picture: ptr1 the colour codes, ptr4 the luminances (Y kept) ----
!macro hub_row {
    lda mul40lo+HUB_ROW,x
    sta ptr1
    sta ptr4
    lda mul40hi+HUB_ROW,x
    ora #>COLRAM
    sta ptr4+1
    ora #>SCREEN
    sta ptr1+1
}
!if (((>COLRAM) & 3) != 0) | (((>SCREEN) & (>COLRAM)) != (>COLRAM)) { !error "hub_row takes the pages apart" }

; ---- A = the bitmap's byte at (ptr3),y, the saved one at (ptr2),y ----
!macro hub_peek {
    lda (ptr3),y
}
!macro hub_peek_saved {
    lda (ptr2),y
}

; ---- the cell in column Y: the colour code tmp3 becomes another, tmp4 = the two exclusive-ored; a code's
; luminance is in the other half of its byte ----
!macro hub_recolour {
    lda (ptr1),y
    eor tmp3
    and #$0f
    bne .high
    lda tmp4
    and #$0f
    eor (ptr1),y
    sta (ptr1),y
    lda (ptr4),y
    and #$0f
    ora #OFF_LUMINANCE * 16
    sta (ptr4),y
.high:
    lda (ptr1),y
    eor tmp3
    and #$f0
    bne .done
    lda tmp4
    and #$f0
    eor (ptr1),y
    sta (ptr1),y
    lda (ptr4),y
    and #$f0
    ora #OFF_LUMINANCE
    sta (ptr4),y
.done:
}

; ---- the frame's colour is the band's: nothing to do in a cell ----
!macro hub_frame_ink {
}

; ---- the frame's colour becomes A ----
!macro hub_pulse_frame {
    sta band_ink
    rts
}

; ---- the end of text_mode: wait until the whole screen shows text ----
!macro text_mode_done {
    jmp wait_frame
}
