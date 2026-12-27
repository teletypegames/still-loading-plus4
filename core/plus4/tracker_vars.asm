; acmelib core/plus4/tracker_vars - the variables of tracker.asm (index 0 = voice 2 / bass, 1 = voice 1)

mus_on:    !byte 0       ; 0 = the voices are quiet
mus_tune:  !byte $ff     ; the tune last asked for
mus_speed: !byte 8       ; frames per tick
mus_tick:  !byte 1       ; frames left of this tick
mtmp:      !byte 0       ; scratch

ordlo:  !byte 0, 0       ; the channel's order list
ordhi:  !byte 0, 0
ordpos: !byte 0, 0       ; byte offset in it
patlo:  !byte 0, 0       ; the next event inside the pattern
pathi:  !byte 0, 0
chins:  !byte 0, 0       ; its instrument
chdur:  !byte 0, 0       ; ticks left of the sounding note
chnote: !byte 0, 0
chflo:  !byte 0, 0       ; the note's pitch, before the vibrato
chfhi:  !byte 0, 0
choutl: !byte 0, 0       ; and with it
chouth: !byte 0, 0
chwave: !byte 0, 0       ; $20 square, $40 noise
chvol:  !byte 0, 0       ; volume now, 0 = silent
chdcnt: !byte 0, 0       ; frames to the next volume step
chdrum: !byte 0, 0       ; frames left of a drum slap
chvib:  !byte 0, 0       ; vibrato depth of this note (0 = none)
chvibt: !byte 0, 0       ; frames since the note started
chvibp: !byte 0, 0       ; where it is around the circle
