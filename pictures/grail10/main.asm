; -----------------------------------------------------------
; the picture and the story of the Altair 8800: grail10 on the disk, loaded to
; LOADBUF (core/showcase.asm)
; -----------------------------------------------------------

!src "lib/acmelib/core/plus4/hw.asm"
!src "defs.asm"

* = LOADBUF
    !byte 11             ; its rows
    !byte $18            ; $ff16, the bit pair 11 (we.paint.json's d022)
    !word picture
!src "lib/still-loading-core/core/gen/grail10.asm"
picture:
!src "gfx/grail_altair.asm"
!if * > LOADBUF + LOADBUF_SIZE { !error "the picture takes more than its place" }
