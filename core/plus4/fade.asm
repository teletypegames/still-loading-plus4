; acmelib core/plus4/fade - fade to black: eight passes walk every colour RAM cell one luminance
; step down (luminance 0 goes black), half a screen a frame, then control jumps to fadevec, the
; next screen's init routine. fade_start, fade_update (the state update while it runs).
;
; The game gives (before this file): COLRAM, the macro setupd (the state update vector), statbg,
; bflash, borbase, spren (bytes, cleared: the status band $ff, the border, the actors), fadevec
; (2 bytes, not across a page end), fadecnt, fadehalf.

fade_start:
    lda #$ff
    sta statbg           ; no status band while fading
    lda #0
    sta bflash
    sta borbase
    sta fadecnt
    sta fadehalf
    +setupd fade_update
    rts

!macro fadecell .addr {
    lda .addr,x
    and #$7f
    cmp #$10
    bcc .black
    sbc #$10             ; one luminance step darker
    bcs .store
.black:
    lda #0               ; luminance 0: black
.store:
    sta .addr,x
}

fade_update:
    lda fadehalf         ; half the color RAM per frame
    eor #1
    sta fadehalf
    bne fu_hi
    ldx #0
fu_lo:
    +fadecell COLRAM
    +fadecell COLRAM+$100
    inx
    bne fu_lo
    rts
fu_hi:
    ldx #0
fu_hi2:
    +fadecell COLRAM+$200
    +fadecell COLRAM+$2e8
    inx
    bne fu_hi2
    inc fadecnt
    lda fadecnt
    cmp #8               ; luminance 7 is black after eight
    bne fu_stay
    lda #0
    sta spren
    jmp (fadevec)        ; its rts returns to the main loop
fu_stay:
    rts
