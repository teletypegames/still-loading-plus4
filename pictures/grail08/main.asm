; -----------------------------------------------------------
; the picture and the story of the sealed Elite: grail08 on the disk, loaded to
; LOADBUF (core/showcase.asm)
; -----------------------------------------------------------

!src "lib/acmelib/core/plus4/hw.asm"
!src "defs.asm"

* = LOADBUF
    !byte 11             ; its rows
    !byte $18            ; $ff16, the bit pair 11 (we.paint.json's d022)
    !word picture
!src "lib/still-loading-core/core/gen/grail08.asm"
picture:
!src "gfx/grail_elite.asm"
!if * > LOADBUF + LOADBUF_SIZE { !error "the picture takes more than its place" }
