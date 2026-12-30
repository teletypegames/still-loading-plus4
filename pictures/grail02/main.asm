; -----------------------------------------------------------
; the picture and the story of the C65 prototype: grail02 on the disk, loaded to
; LOADBUF (core/showcase.asm)
; -----------------------------------------------------------

!src "lib/acmelib/core/plus4/hw.asm"
!src "defs.asm"

* = LOADBUF
    !byte 11             ; its rows
    !byte $61            ; $ff16, the bit pair 11 (we.paint.json's d022)
    !word picture
!src "lib/still-loading-core/core/gen/grail02.asm"
picture:
!src "gfx/grail_c65.asm"
!if * > LOADBUF + LOADBUF_SIZE { !error "the picture takes more than its place" }
