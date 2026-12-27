; acmelib core/plus4/hw - the names of the Plus/4's TED, KERNAL entries and colours
;
; Only constants: no bytes. The colour names are the C64's (core/c64/hw.asm) as TED
; attributes (luminance << 4 | hue), so a game's colour tables carry over.

; TED
TED_T1LO    = $ff00                     ; timer 1, low byte: free-running
TED_CTL1    = $ff06
TED_CTL2    = $ff07                     ; bit 7: 256 characters (no hardware inverse)
TED_KBD     = $ff08                     ; keyboard and joystick latch: a write strobes it
TED_IRQ     = $ff09                     ; interrupt flags: write 1 to clear
TED_IMASK   = $ff0a                     ; interrupt enable, bit 0: raster compare bit 8
TED_RCMP    = $ff0b                     ; raster compare, low 8 bits
TED_CURH    = $ff0c                     ; the hardware cursor's place, bits 8-9
TED_CURL    = $ff0d
TED_S1FL    = $ff0e                     ; voice 1 pitch, low 8 bits
TED_S2FL    = $ff0f                     ; voice 2 pitch, low 8 bits
TED_S2FH    = $ff10                     ; voice 2 pitch, bits 8-9
TED_SND     = $ff11                     ; noise 2 ($40), square 2 ($20), voice 1 ($10), volume 0-8
TED_CHR     = $ff12                     ; bits 0-1: voice 1 pitch bits 8-9; bit 2: characters from ROM
TED_CHRB    = $ff13                     ; bits 2-7: the character set's page
TED_VIDB    = $ff14                     ; bits 3-7: the colour RAM's page (the screen is $0400 above)
TED_BG      = $ff15
TED_BORDER  = $ff19
TED_RASTER  = $ff1d                     ; raster line, low 8 bits
ROM_IN      = $ff3e                     ; a write banks the ROMs in over $8000-$fcff
RAM_IN      = $ff3f                     ; a write banks the RAM in
KBD_COLS    = $fd30                     ; keyboard column select, 0 = selected

; KERNAL
IRQVEC      = $0314                     ; the ROM's interrupt jumps through it, A X Y saved
LAST_DEVICE = $ae
SETMSG      = $ff90
READST      = $ffb7
SETLFS      = $ffba
SETNAM      = $ffbd
OPEN        = $ffc0
CLOSE       = $ffc3
CHKIN       = $ffc6
CHKOUT      = $ffc9
CLRCHN      = $ffcc
CHRIN       = $ffcf
CHROUT      = $ffd2
LOAD        = $ffd5
SAVE        = $ffd8
IRQ_EXIT_SHORT = $fcbe                  ; the ROM bank (kept in $fb) and the registers back, rti

; colours
BLACK       = $00
WHITE       = $71
RED         = $32
CYAN        = $53
PURPLE      = $44
GREEN       = $45
BLUE        = $26
YELLOW      = $67
ORANGE      = $48
BROWN       = $29
LRED        = $52
DGREY       = $21
GREY        = $41
LGREEN      = $65
LBLUE       = $5d
LGREY       = $51
