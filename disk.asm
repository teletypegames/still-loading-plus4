; -----------------------------------------------------------
; disk.asm - the records on the disk: SL.REC, on the drive the
; game came from. The KERNAL is banked in for it, so this file
; and all it hands over (names, the buffer) lie below $8000
; -----------------------------------------------------------

REC_START = rec_score_lo
REC_END   = rec_grails + 15
REC_LEN   = REC_END - REC_START
!if TAPEBUF + REC_LEN > $03f2 { !error "the records do not fit the tape buffer" }

; ---- the ROMs in, their interrupt only counting frames ----
disk_begin:
    sei
    sta ROM_IN
    lda #<irq_rom
    sta IRQVEC
    lda #>irq_rom
    sta IRQVEC+1
    cli
    rts

; ---- the RAM back, the raster interrupt from its top ----
disk_end:
    sei
    sta RAM_IN
    lda #$02
    sta TED_IMASK
    jsr irq_first
    cli
    rts

irq_rom:
    lda #$ff
    sta TED_IRQ
    inc frame
    jmp IRQ_EXIT_SHORT

rec_load:
    ldx #REC_LEN - 1     ; no file, no records
    lda #0
rl_clear:
    sta REC_START,x
    dex
    bpl rl_clear
    jsr disk_begin
    lda #rec_namel
    ldx #<rec_fname
    ldy #>rec_fname
    jsr SETNAM
    lda #1
    ldx drive
    ldy #0               ; load to the address given
    jsr SETLFS
    lda #0
    ldx #<TAPEBUF
    ldy #>TAPEBUF
    jsr LOAD
    php
    jsr disk_end
    plp
    bcs rl_done
    ldx #REC_LEN - 1
rl_copy:
    lda TAPEBUF,x
    sta REC_START,x
    dex
    bpl rl_copy
rl_done:
    rts

rec_save:
    ldx #REC_LEN - 1
rs_copy:
    lda REC_START,x
    sta TAPEBUF,x
    dex
    bpl rs_copy
    jsr disk_begin
    lda #rec_scrl        ; scratch the old file first
    ldx #<rec_scratch
    ldy #>rec_scratch
    jsr SETNAM
    lda #15
    ldx drive
    ldy #15
    jsr SETLFS
    jsr OPEN
    lda #15
    jsr CLOSE
    lda #rec_namel
    ldx #<rec_fname
    ldy #>rec_fname
    jsr SETNAM
    lda #1
    ldx drive
    ldy #0
    jsr SETLFS
    lda #<TAPEBUF
    sta ptr1
    lda #>TAPEBUF
    sta ptr1+1
    lda #ptr1
    ldx #<(TAPEBUF + REC_LEN)
    ldy #>(TAPEBUF + REC_LEN)
    jsr SAVE
    jmp disk_end

rec_fname: !text "SL.REC"
rec_namel = * - rec_fname
rec_scratch: !text "S0:SL.REC"
rec_scrl = * - rec_scratch
!if * > $8000 { !error "disk.asm must lie below the ROMs" }
