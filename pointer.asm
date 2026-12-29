; -----------------------------------------------------------
; pointer.asm - the hand that points at things in the garage,
; drawn into the picture; what it covers is in POINTSAVE.
; gfx/pointer.asm has it in 3 * 3 cells: the bit pair %11 white
; (the band's colour, which the garage's picture does not use),
; %00 black, %01 see-through
; -----------------------------------------------------------
POINTER_COLS  = 3
POINTER_LINES = 18

pt_shown: !byte 0
pt_point: !byte 0        ; the point it is at
pt_y:     !byte 0        ; its first line on the picture
pt_x:     !byte 0        ; the column * 4 it works on
pt_cell:  !byte 0        ; and that one's first byte in the cells
pt_nod:   !byte 0, 1, 2, 1 ; it nods, a step each eight frames

; ---- to the point ui_hot; NEXT and MENU have none ----
pointer_show:
    jsr pointer_hide
    ldx ui_hot
    cpx #HOT_NEXT
    bcs pt_done
    stx pt_point
    lda #WHITE
    sta band_ink
    lda #1
    sta pt_shown
pt_out:
    lda ui_flash
    lsr
    lsr
    lsr
    and #3
    tay
    ldx pt_point
    lda point_line,x
    clc
    adc pt_nod,y
    sta pt_y
    lda #1
    bne pt_draw
pointer_hide:
    lda pt_shown
    beq pt_done
    lda #0
    sta pt_shown
    beq pt_draw
pt_done:
    rts

; ---- a frame: the next step of its nod ----
pointer_move:
    lda pt_shown
    beq pt_done
    lda ui_flash
    and #7
    bne pt_done
    jsr pt_draw          ; A = 0: off
    jmp pt_out

; ---- A = 1: the hand onto the picture, 0: what was under it ----
pt_draw:
    sta tmp3
    ldx pt_point
    lda point_col,x
    asl
    asl
    sta pt_x
    lda #0
pt_column:
    sta pt_cell
    lda pt_y
    lsr
    lsr
    lsr
    clc
    adc #HUB_ROW
    jsr bm_row_ptr
    lda pt_x
    asl
    bcc pt_near
    inc pd_dst+1
    clc
pt_near:
    adc pd_dst
    sta ptr3
    lda pd_dst+1
    adc #0
    sta ptr3+1
    lda pt_y
    and #7
    tay
    ldx pt_cell
    lda #POINTER_LINES
    sta tmp1
pt_line:
    lda tmp3
    beq pt_restore
    lda (ptr3),y
    sta POINTSAVE,x
    lda pointer,x
    lsr
    eor #$ff
    and pointer,x
    and #%01010101       ; the see-through dots
    sta tmp4
    asl
    ora tmp4
    sta tmp5
    and POINTSAVE,x
    sta tmp4
    lda tmp5
    eor #$ff
    and pointer,x
    ora tmp4
    bcc pt_put           ; (always: no bit went out)
pt_restore:
    lda POINTSAVE,x
pt_put:
    sta (ptr3),y
    inx
    txa
    and #7
    bne pt_down
    txa                  ; the cell below
    clc
    adc #(POINTER_COLS - 1) * 8
    tax
pt_down:
    iny
    cpy #8
    bne pt_same
    ldy #0
    lda ptr3
    clc
    adc #<320
    sta ptr3
    lda ptr3+1
    adc #>320
    sta ptr3+1
pt_same:
    dec tmp1
    bne pt_line
    lda pt_x
    clc
    adc #4
    sta pt_x
    lda pt_cell
    clc
    adc #8
    cmp #POINTER_COLS * 8
    beq pt_drawn
    jmp pt_column
pt_drawn:
    rts
