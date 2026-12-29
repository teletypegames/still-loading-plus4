; -----------------------------------------------------------
; defs.asm - the machine's memory, chips and own zero page; the
; game's constants and variables are in still-loading-core
; -----------------------------------------------------------

; ---- memory: the RAM under the ROMs is in ($ff3f), the KERNAL only for the disk (disk.asm) ----
;   $0800 the colours, $0c00 the screen, $1001-$a4ff the program, $a500 a saved year on its way in,
;   $ab00 a language's texts, $d400 the characters, $d800 the year's state,
;   $e000 the bitmap (its rows 0-22: the I/O is at $fd00)
COLRAM   = $0800         ; attributes: luminance << 4 | colour; a bitmap's luminances
SCREEN   = $0c00         ; screen codes; a bitmap's colour codes
COLOFF   = $fc           ; (>COLRAM) - (>SCREEN)
!if COLOFF != (((>COLRAM) - (>SCREEN)) & $ff) { !error "COLOFF does not match the screen and colour RAM" }
BITMAP   = $e000
POINTSAVE = $f680        ; 72: what the hand in the garage covers: in the bitmap's rows 18-19, which show no picture
                         ; on the hub
LOADBUF  = $a500         ; a saved year on its way in, until it is known to be whole; a picture from the disk
LOADBUF_SIZE = $600
HUBKEEP  = $f7d0         ; 1200: the colours of the garage's picture, in the same rows
CATSAVE  = $fc80         ; 48: the cat without its tail
TEXTS    = $ab00         ; the language file's place (english/, magyar/)
TEXTS_SIZE = $2900
CHARSET  = $d400         ; 128 characters: the ROM's, with the Hungarian letters
CHR_TEXT   = $00         ; $ff12: characters from the RAM; bits 0-1 are voice 1's pitch
CHR_BITMAP = $38         ; $ff12: the bitmap at $e000, from the RAM
CHARS_ROM  = $d400       ; the ROM's lower and upper case set
CTL1_TEXT   = $1b        ; $ff06: 25 rows, the screen on
CTL1_BITMAP = $3b
CTL2_TEXT   = $08        ; $ff07: 40 columns
CTL2_MULTI  = $18
TED_MULTI   = $ff16      ; the bit pair 11 of a multicolor bitmap
RAM_IRQ  = $fffe         ; 2: the CPU's interrupt vector, in the RAM
CLS_COLOR = LGREY
DIM       = $31          ; the C64's dark grey: acmelib's DGREY is too dark for text
RAS_TOP  = 208           ; raster line of the top interrupt: right below the text rows (lines 4-203) and a band's end (206
                         ; at most), so that the hand in the garage is drawn before the picture's first line
STATE     = $d800        ; the state of a year

; ---- the machine's own zero page ----
musptr  = $d8            ; 2: the tracker's pattern pointer ($fb is the KERNAL's)
joy     = $da            ; acmelib's input: the stick, its new bits
joy_new = $db
irqvec  = $dc            ; 2: the next raster interrupt's handler

!src "lib/still-loading-core/core/base/defs.asm"
frame_count = frame      ; acmelib's name for it
!if STATE_END > BITMAP { !error "the year's state runs into the bitmap" }
