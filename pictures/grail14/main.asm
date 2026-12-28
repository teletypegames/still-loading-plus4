; -----------------------------------------------------------
; the picture and the story of the first C64: grail14 on the disk, loaded to
; LOADBUF (core/showcase.asm)
; -----------------------------------------------------------

!src "lib/acmelib/core/plus4/hw.asm"
!src "defs.asm"

* = LOADBUF
    !byte 9              ; its rows
    !byte $67            ; $ff16, the bit pair 11 (we.paint.json's d022)
    !word picture
!src "lib/still-loading-core/core/gen/grail14.asm"
picture:
!src "gfx/grail_number1.asm"
!if * > LOADBUF + LOADBUF_SIZE { !error "the picture takes more than its place" }
