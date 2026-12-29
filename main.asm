; -----------------------------------------------------------
; Still Loading - a retro-business sim for the Commodore Plus/4
; main.asm: start, the raster interrupt, the main loop
; -----------------------------------------------------------

!src "lib/acmelib/core/plus4/hw.asm"
!src "defs.asm"
!src "hooks.asm"

* = $1001
    !word basic_end, 2027
    !byte $9e
    !text "4109"
    !byte 0
basic_end:
    !word 0

start:
    sei
    cld
    ldx #$ff
    txs
    lda #0               ; the KERNAL prints nothing over the game
    jsr SETMSG
    jsr copy_charset
    sta RAM_IN           ; from here on the RAM is under the ROMs
    lda #BLACK
    sta TED_BORDER
    sta TED_BG
    lda #$08             ; the screen's tables at $0800
    sta TED_VIDB
    lda #>CHARSET
    sta TED_CHRB
    lda #$ff             ; no hardware cursor
    sta TED_CURH
    sta TED_CURL
    lda #0
    sta band_r1
    sta frame
    sta fheld
    sta joy
    sta joyprev
    sta TED_CHR
    jsr irq_text
    ldx #0               ; the year's state
    txa
clr_state:
!for i, 0, 7 {
    sta STATE + i*$100,x
}
    inx
    bne clr_state
    jsr sfx_init
    lda #<irq_ram
    sta RAM_IRQ
    lda #>irq_ram
    sta RAM_IRQ+1
    lda #$02             ; the raster interrupt alone, compare bit 8 = 0
    sta TED_IMASK
    jsr irq_first
    cli
!ifdef AUTOPLAY {
    jmp selftest_run
} else {
    lda LAST_DEVICE      ; the drive the game came from
    cmp #8
    bcs st_drive
    lda #8
st_drive:
    sta drive
    lda #1
    sta ui_len
    lda #0
    sta in_year
    jsr rec_load
    jsr music_init
    lda #0
    jsr music_play       ; the title song from the splash on
    jsr intro_init
}

; ---- the main loop: one pass a frame ----
main_loop:
    jsr wait_frame
!ifndef AUTOPLAY {
    jsr game_input
    jsr read_key
    jsr read_repeat
}
    jsr sfx_update
!ifndef AUTOPLAY {
    jsr music_update
}
    jsr ml_update
    jmp main_loop
ml_update:
    jmp (updvec)

; ---- the ROM's characters into the RAM, the Hungarian letters over graphics characters the game
; does not use; the ROMs are in, so this lies below $8000 ----
copy_charset:
    ldx #0
cc_loop:
    !for page, 0, 3 {
    lda CHARS_ROM + page * $100,x
    sta CHARSET + page * $100,x
    }
    inx
    bne cc_loop
    ldx #accents_end - accents
cc_accents:
    lda accents - 1,x
    sta CHARSET + FIRST_ACCENT * 8 - 1,x
    dex
    bne cc_accents
    rts
!src "gfx/accents.asm"
accents_end:

wait_frame:
    lda frame
wf_loop:
    cmp frame
    beq wf_loop
    rts

!ifndef AUTOPLAY {
; ---- joystick 2 and the space bar: joyb held, joynew pressed this frame ----
game_input:
    jsr read_input
    lda ks_last          ; the key held down
    cmp #KEY_SPACE
    bne gi_stick
    lda #JOY_FIRE
    bne gi_held
gi_stick:
    lda #0
gi_held:
    ora joy
    sta joyb
    tax
    eor joyprev
    and joyb
    ora joy_new
    sta joynew
    stx joyprev
    rts
}

; ============================================================
; the raster interrupt: a band of rows in bitmap mode, the rest text
; ============================================================

; ---- the first interrupt of a frame is the next one ----
irq_first:
    lda #<irq_top
    sta irqvec
    lda #>irq_top
    sta irqvec+1
    lda #RAS_TOP
    sta TED_RCMP
    lda #$ff
    sta TED_IRQ
    rts

irq_ram:
    pha
    txa
    pha
    tya
    pha
    cld
    lda #$ff
    sta TED_IRQ
    jmp (irqvec)

irq_top:
    inc frame
    lda band_r1
    beq it_text
    lda band_r0
    bne it_later
    jsr irq_bitmap       ; the band starts at the top
    lda band_off
    ldx #<irq_off
    ldy #>irq_off
    bne it_next
it_later:
    jsr irq_text
    lda band_on
    ldx #<irq_on
    ldy #>irq_on
it_next:
    sta TED_RCMP
    stx irqvec
    sty irqvec+1
    jmp irq_done
it_text:
    jsr irq_text
irq_done:
    pla
    tay
    pla
    tax
    pla
    rti

irq_on:
    jsr irq_bitmap
    lda band_off
    sta TED_RCMP
    lda #<irq_off
    sta irqvec
    lda #>irq_off
    sta irqvec+1
    bne irq_done

irq_off:
    jsr irq_text
    jsr irq_first
    jmp irq_done

irq_bitmap:
    lda TED_CHR          ; bits 0-1 are voice 1's pitch
    and #$03
    ora #CHR_BITMAP
    sta TED_CHR
    lda band_ink
    sta TED_MULTI
    lda #CTL2_MULTI
    sta TED_CTL2
    lda #CTL1_BITMAP
    sta TED_CTL1
    rts

irq_text:
    lda #CTL1_TEXT
    sta TED_CTL1
    lda #CTL2_TEXT
    sta TED_CTL2
    lda TED_CHR
    and #$03
    ora #CHR_TEXT
    sta TED_CHR
    rts

!src "lib/still-loading-core/core/selftest.asm"

; ============================================================
!src "lib/acmelib/core/common/mul40.asm"
!src "lib/acmelib/core/common/print.asm"
!src "lib/acmelib/core/common/row_ptr.asm"
!src "lib/acmelib/core/common/cls.asm"
!src "lib/acmelib/core/common/start_edge.asm"
!src "lib/acmelib/core/plus4/input.asm"
!ifndef AUTOPLAY {
!src "disk.asm"
!src "lib/still-loading-core/core/disk.asm"
!if * > ROMS { !error "the disk code must lie below the ROMs" }
}
!src "sound.asm"
!src "lib/still-loading-core/core/text.asm"
!src "lib/still-loading-core/core/math.asm"
!src "lib/still-loading-core/core/sim.asm"
!src "lib/still-loading-core/core/sim2.asm"
!src "lib/still-loading-core/core/sim3.asm"
!src "pic.asm"
!ifndef AUTOPLAY {
!src "keys.asm"
!src "lib/still-loading-core/core/ui.asm"
!src "lib/still-loading-core/core/window.asm"
!src "lib/still-loading-core/core/center.asm"
!src "lib/still-loading-core/core/hub.asm"
!src "lib/still-loading-core/core/life.asm"
!src "lib/still-loading-core/core/family.asm"
!src "lib/still-loading-core/core/diary.asm"
!src "lib/still-loading-core/core/info.asm"
!src "lib/still-loading-core/core/help.asm"
!src "lib/still-loading-core/core/screens.asm"
!src "lib/still-loading-core/core/shop.asm"
!src "lib/still-loading-core/core/title.asm"
!src "lib/still-loading-core/core/language.asm"
!src "lib/still-loading-core/core/editions.asm"
!src "lib/still-loading-core/core/showcase.asm"
!src "lib/still-loading-core/core/album.asm"
!src "lib/still-loading-core/core/story.asm"
!src "music.asm"
!src "lib/still-loading-core/core/texts.asm"
}
!src "lib/still-loading-core/core/gen/data.asm"
!ifdef AUTOPLAY {
year_tables:            ; no language file is loaded for the self-test
!src "lib/still-loading-core/core/gen/year_2027.asm"
!src "lib/still-loading-core/core/gen/selftest_2027.asm"
}
!src "gfx/hub.asm"
!src "gfx/year_digits.asm"
!ifndef AUTOPLAY {
!src "gfx/cat.asm"
!src "gfx/pic_title.asm"
!src "gfx/pic_family.asm"
!src "gfx/pic_work.asm"
!src "gfx/pic_market.asm"
}
program_end:
!ifndef AUTOPLAY {
!if program_end > LOADBUF { !error "the program runs into the place of a loaded year" }
} else {
!if program_end > CHARSET { !error "the program runs into the characters" }
}
