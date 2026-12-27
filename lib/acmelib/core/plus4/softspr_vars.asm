; acmelib core/plus4/softspr_vars - the variables of softspr.asm

sprxl:    !fill 8, 0     ; actor pixel positions (x low/high, y)
sprxh:    !fill 8, 0
spry:     !fill 8, 0
sprcol:   !fill 8, 0     ; actor colors
sprshape: !fill 8, 0     ; actor shape indices (SHP_*)
sprmode:  !fill 8, 0     ; 1 = covers its cell
spren:    !byte 0        ; enabled actors, one bit each
tgc:      !byte 0        ; set_target input: grid column / row
tgr:      !byte 0
tgxl:     !byte 0        ; set_target output: pixel target
tgxh:     !byte 0
tgy:      !byte 0
gspd:     !byte 0        ; spr_glide: pixels per frame
dtmp:     !byte 0        ; scratch
ncells:   !byte 0        ; cells stamped by spr_draw
dynnext:  !byte 0        ; next free dynamic char
sdi:      !byte 0        ; spr_draw: actor index
sq:       !byte 0        ;   cell quadrant 0-3
sox:      !byte 0        ;   pixel offset inside the cell
soy:      !byte 0
scx:      !byte 0        ;   the actor's top-left cell
scy:      !byte 0
scol:     !byte 0        ;   its color and mode
smode:    !byte 0
scnt:     !byte 0        ;   shift counter
stmp:     !byte 0        ;   scratch
bgcode:   !byte 0        ;   the char underneath and its inverse mask
bgmask:   !byte 0
blkl:     !fill 16, 0    ; the shifted shape at its row offset: the
blkr:     !fill 16, 0    ;   16-row block of the two columns
sv_lo:    !fill 32, 0  ; stamped cells: screen address, char, color
sv_hi:    !fill 32, 0
sv_ch:    !fill 32, 0
sv_col:   !fill 32, 0
