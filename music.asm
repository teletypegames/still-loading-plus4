; -----------------------------------------------------------
; music.asm - the songs on acmelib's tracker: TED voice 2 the
; bass, the drum and the effects, voice 1 the melody
; -----------------------------------------------------------

INS_BASS = 0             ; plucked
INS_LEAD = 1             ; held, with a little vibrato
INS_BELL = 2             ; ringing out

DRUM_NLO = $80           ; the drum's noise pitch
DRUM_NHI = $03

!source "lib/acmelib/core/plus4/tracker.asm"

ins_vol:  !byte 5, 6, 7  ; the volume a note starts at
ins_dec:  !byte 3, 12, 6 ; frames a step down
ins_vdep: !byte 0, 1, 0
ins_vdel: !byte 0, 12, 0

!src "lib/still-loading-core/core/base/songs.asm"

!source "lib/acmelib/core/plus4/tracker_vars.asm"
