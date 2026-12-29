; -----------------------------------------------------------
; the family album: Sunshine smiles about the garage. photo5 on
; the disk, loaded to LOADBUF (core/album.asm)
; -----------------------------------------------------------

!src "lib/acmelib/core/plus4/hw.asm"
!src "defs.asm"

* = LOADBUF
    !byte 11             ; its rows
    !byte $61            ; $ff16, the bit pair 11 (we.paint.json's d022)
    !word picture
picture:
!src "gfx/photo_smiling.asm"
!if * > LOADBUF + LOADBUF_SIZE { !error "the picture takes more than its place" }
