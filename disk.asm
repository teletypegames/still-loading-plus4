; -----------------------------------------------------------
; disk.asm - the ROMs in and out around the disk calls of
; still-loading-core (core/disk.asm). The KERNAL covers the RAM
; from $8000 on, so both files lie below it
; -----------------------------------------------------------
ROMS = $8000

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
