; acmelib core/plus4/softspr - up to eight 8x8 software sprites on the TED's 40x25 characters
;
; Every actor lives on the character grid and glides toward its cell: each frame its shape is
; shifted to its pixel offset, composed over the glyphs it covers into dynamic characters, and
; those are stamped on the screen. spr_init builds the shift tables (3.5K); set_target turns
; the cell tgc, tgr into the pixels tgxl / tgxh, tgy; spr_jump puts actor X there, spr_glide
; moves it at most gspd pixels a frame; spr_draw stamps the enabled actors, spr_restore puts
; the covered cells back. Call spr_restore before anything reads or writes the screen, and
; clear ncells after a clear_screen.
;
; The game gives (before this file): the zero page pointers scrlo/scrhi, collo/colhi,
; txtlo/txthi, bgptr, dynptr, shptr, shl, shr (2 bytes each), row_ptr (core/common), COLOFF,
; CHARSET (128 characters in RAM, the hardware inverse on), CH_DYN (the first of 32 characters,
; CH_DYN * 8 on a page), SHTAB (14 free pages); after it softspr_vars.asm and the shapes at
; `shapes`, 8 bytes each.
; Per actor: sprcol (colour), sprshape (shape number), sprmode (1 = covers its cell), and its
; bit in spren.

spr_init:
    ; the shift tables: for every shift 1-7 and byte, the bits
    ; that stay in the left char and those that spill right
    lda #<SHTAB
    sta scrlo
    sta collo
    lda #>SHTAB
    sta scrhi
    clc
    adc #1
    sta colhi
    lda #1
    sta scnt
gs_tab:
    ldy #0
gs_byte:
    sty stmp
    lda #0
    sta bgmask
    ldx scnt
gs_shift:
    lsr stmp
    ror bgmask
    dex
    bne gs_shift
    lda stmp
    sta (scrlo),y
    lda bgmask
    sta (collo),y
    iny
    bne gs_byte
    inc scrhi
    inc scrhi
    inc colhi
    inc colhi
    inc scnt
    lda scnt
    cmp #8
    bne gs_tab
    rts

; ============================================================
; software sprite engine - positions are screen pixels:
; x 0-319 (sprxl/sprxh), y 0-199 (spry), cell (0,0) top-left
; ============================================================

; grid cell (tgc, tgr) -> pixel target tgxl/tgxh, tgy
set_target:
    lda #0
    sta tgxh
    lda tgc
    asl
    rol tgxh
    asl
    rol tgxh
    asl
    rol tgxh
    sta tgxl
    lda tgr
    asl
    asl
    asl
    sta tgy
    rts

; actor X snaps straight onto the target
spr_jump:
    lda tgxl
    sta sprxl,x
    lda tgxh
    sta sprxh,x
    lda tgy
    sta spry,x
    rts

; actor X slides gspd pixels per axis toward the target; the
; actors re-target every frame, so the distance always fits in
; a signed byte and a step never overshoots
spr_glide:
    lda tgxl
    sec
    sbc sprxl,x
    sta dtmp
    lda tgxh
    sbc sprxh,x          ; the high byte only carries the sign
    lda dtmp
    beq sg_y
    bmi sg_left
    cmp gspd             ; rightward: step = min(distance, speed)
    bcc sg_rgo
    lda gspd
sg_rgo:
    clc
    adc sprxl,x
    sta sprxl,x
    bcc sg_y
    inc sprxh,x
    jmp sg_y
sg_left:
    eor #$ff             ; leftward: the same on the distance
    clc
    adc #1
    cmp gspd
    bcc sg_lgo
    lda gspd
sg_lgo:
    sta dtmp
    lda sprxl,x
    sec
    sbc dtmp
    sta sprxl,x
    bcs sg_y
    dec sprxh,x
sg_y:
    lda tgy
    sec
    sbc spry,x
    beq sg_done
    bmi sg_up
    cmp gspd
    bcc sg_dgo
    lda gspd
sg_dgo:
    clc
    adc spry,x
    sta spry,x
    rts
sg_up:
    eor #$ff
    clc
    adc #1
    cmp gspd
    bcc sg_ugo
    lda gspd
sg_ugo:
    sta dtmp
    lda spry,x
    sec
    sbc dtmp
    sta spry,x
sg_done:
    rts



!macro compose {         ; one row of the dynamic char
    lda (bgptr),y
    eor bgmask
    ora (txtlo),y
    sta (dynptr),y
    iny
}

; ---- lift the actors off the screen: every cell spr_draw
; stamped gets its char and color back, last stamped first,
; so overlapping actors unwind correctly ----
spr_restore:
    ldx ncells
    beq sr_done
sr_loop:
    dex
    lda sv_lo,x
    sta scrlo
    sta collo
    lda sv_hi,x
    sta scrhi
    clc
    adc #COLOFF
    sta colhi
    ldy #0
    lda sv_ch,x
    sta (scrlo),y
    lda sv_col,x
    sta (collo),y
    cpx #0
    bne sr_loop
    stx ncells
sr_done:
    rts

; ---- stamp every enabled actor: the shape shifted to its
; pixel offset covers up to four cells; each gets a dynamic
; char holding the maze glyph underneath or-ed with the
; shape's slice (the cursor covers its cell instead), painted
; in the actor's color ----
spr_draw:
    lda #0
    sta ncells
    sta dynnext
    sta sdi
sd_actor:
    ldx sdi
    lda spren
    and sprbit,x
    bne sd_on
    jmp sd_next
sd_on:
    ; cell and pixel offset from the position
    lda sprxl,x
    and #7
    sta sox
    lda sprxl,x
    lsr
    lsr
    lsr
    ldy sprxh,x
    beq sd_xlo
    ora #$20
sd_xlo:
    sta scx
    lda spry,x
    and #7
    sta soy
    lda spry,x
    lsr
    lsr
    lsr
    sta scy
    lda sprcol,x
    sta scol
    lda sprmode,x
    sta smode
    lda sprshape,x
    asl
    asl
    asl
    clc
    adc #<shapes
    sta shptr
    lda #>shapes
    adc #0
    sta shptr+1
    ; the 16-row block of the two columns: the rows above and
    ; below the shape are blank...
    lda #0
    ldy soy
    beq sd_ztop_done
sd_ztop:
    dey
    sta blkl,y
    sta blkr,y
    bne sd_ztop
sd_ztop_done:
    ldy soy
sd_zbot:
    sta blkl+8,y         ; rows soy+8 .. 15
    sta blkr+8,y
    iny
    cpy #8
    bne sd_zbot
    ; ...and the shape's rows land soy down, split by sox into
    ; the two columns through the shift tables
    ldx soy
    lda sox
    beq sd_noshift
    sec
    sbc #1
    asl                  ; two pages per shift amount
    clc
    adc #>SHTAB
    sta shl+1
    clc
    adc #1
    sta shr+1
    lda #0
    sta shl
    sta shr
sd_srow:
    txa
    sec
    sbc soy
    tay
    lda (shptr),y
    tay
    lda (shl),y
    sta blkl,x
    lda (shr),y
    sta blkr,x
    inx
    txa
    sec
    sbc soy
    cmp #8
    bne sd_srow
    jmp sd_quads
sd_noshift:
    ldy #0
sd_crow:
    lda (shptr),y
    sta blkl,x
    lda #0
    sta blkr,x
    inx
    iny
    cpy #8
    bne sd_crow
sd_quads:
    ; the up to four cells the block covers
    lda #0
    sta sq
sd_quad:
    ldx sq
    lda qdx,x
    beq sd_qok1
    lda sox              ; aligned in x: no right column
    bne sd_qok1
    jmp sd_qnext
sd_qok1:
    lda qdy,x
    beq sd_qok2
    lda soy              ; aligned in y: no bottom row
    bne sd_qok2
    jmp sd_qnext
sd_qok2:
    lda qsrc_lo,x
    sta txtlo
    lda qsrc_hi,x
    sta txthi
    lda scy
    clc
    adc qdy,x
    tax
    jsr row_ptr
    ldx sq
    lda scx
    clc
    adc qdx,x
    tay
    ; remember the cell for spr_restore
    ldx ncells
    tya
    clc
    adc scrlo
    sta sv_lo,x
    lda scrhi
    adc #0
    sta sv_hi,x
    lda (scrlo),y
    sta sv_ch,x
    sta bgcode
    lda (collo),y
    sta sv_col,x
    inc ncells
    ; the glyph underneath (or eight zero bytes when the actor
    ; covers its cell); an inverse code means the glyph flipped
    lda #0
    sta bgmask
    lda smode
    bne sd_nobg
    lda bgcode
    bpl sd_bgpos
    lda #$ff
    sta bgmask
sd_bgpos:
    lda bgcode
    and #$7f
    sta stmp
    lda #0
    sta bgptr+1
    lda stmp
    asl
    rol bgptr+1
    asl
    rol bgptr+1
    asl
    rol bgptr+1
    sta bgptr
    lda bgptr+1
    clc
    adc #>CHARSET
    sta bgptr+1
    jmp sd_compose
sd_nobg:
    lda #<zero8
    sta bgptr
    lda #>zero8
    sta bgptr+1
sd_compose:
    ; the dynamic char: glyph | shape slice
    lda dynnext
    asl
    asl
    asl
    sta dynptr
    lda #>(CHARSET+CH_DYN*8)
    sta dynptr+1
    sty stmp             ; keep the screen column
    ldy #0
    +compose
    +compose
    +compose
    +compose
    +compose
    +compose
    +compose
    +compose
    ldy stmp
    lda dynnext
    clc
    adc #CH_DYN
    sta (scrlo),y
    lda scol
    sta (collo),y
    inc dynnext
sd_qnext:
    inc sq
    lda sq
    cmp #4
    beq sd_next
    jmp sd_quad
sd_next:
    inc sdi
    lda sdi
    cmp #8
    beq sd_done
    jmp sd_actor
sd_done:
    rts

sprbit: !byte 1, 2, 4, 8, 16, 32, 64, 128
qdx:    !byte 0, 1, 0, 1     ; the four cells: top-left, top-right,
qdy:    !byte 0, 0, 1, 1     ; bottom-left, bottom-right
qsrc_lo: !byte <blkl, <blkr, <(blkl+8), <(blkr+8)
qsrc_hi: !byte >blkl, >blkr, >(blkl+8), >(blkr+8)
zero8:  !fill 8, 0

!if (CH_DYN*8) & $ff != 0 { !error "the dynamic chars must start on a page" }

