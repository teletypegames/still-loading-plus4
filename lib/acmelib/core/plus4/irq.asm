; acmelib core/plus4/irq - the raster interrupt below the screen: sound and the frame tick
;
; The calls of core/c64/irq on the TED: irq_init installs irq_bottom in the KERNAL's vector
; and leaves only the raster interrupt on; irq_bottom calls sound_tick, counts frame_count
; and sets frame_flag; wait_frame waits for the next one, wait_frames for A of them. The
; ROMs stay banked in, and $fb belongs to the KERNAL (its ROM bank): keep pointers off it.
;
; The game gives (before this file): frame_count (2 bytes), frame_flag, tmp6, sound_tick,
;   and the names of core/plus4/hw.asm
; Switches:
;   ACMELIB_RASTER_BOT  its raster line (default 205: the text rows are lines 4-203)
;   ACMELIB_WAIT_TMP    the counter of wait_frames (default tmp6)

!ifndef ACMELIB_RASTER_BOT { ACMELIB_RASTER_BOT = 205 }
!ifndef ACMELIB_WAIT_TMP { ACMELIB_WAIT_TMP = tmp6 }

irq_init
        sei
        lda #<irq_bottom
        sta IRQVEC
        lda #>irq_bottom
        sta IRQVEC+1
        lda #ACMELIB_RASTER_BOT
        sta TED_RCMP
        lda #$02                        ; the raster interrupt alone, compare bit 8 = 0
        sta TED_IMASK
        lda #$ff
        sta TED_IRQ
        cli
        rts

irq_bottom
        lda #$ff
        sta TED_IRQ
        cld
        jsr sound_tick
        inc frame_count
        bne +
        inc frame_count+1
+       lda #1
        sta frame_flag
        jmp IRQ_EXIT_SHORT

; wait_frame: waits for the next bottom interrupt
wait_frame
        lda #0
        sta frame_flag
-       lda frame_flag
        beq -
        rts

; wait_frames: waits A frames
wait_frames
        sta ACMELIB_WAIT_TMP
-       jsr wait_frame
        dec ACMELIB_WAIT_TMP
        bne -
        rts
