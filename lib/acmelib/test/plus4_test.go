package test

import (
	"bytes"
	"testing"
)

func eachPlus4(t *testing.T, file string, f func(t *testing.T, p *prog, switches bool)) {
	for name, flags := range variants {
		t.Run(name, func(t *testing.T) {
			p := loadFile(t, file, flags...)
			p.m.ted = &tedKeys{}
			p.m.ram[0xfcbe] = 0x60 // IRQ_EXIT_SHORT: back to the caller
			f(t, p, flags != nil)
		})
	}
}

func TestPlus4BoardInput(t *testing.T) {
	eachPlus4(t, "test/plus4_board.asm", func(t *testing.T, p *prog, switches bool) {
		read := func() (byte, byte, byte) {
			p.call("read_input", 0, 0, 0)
			return p.peek("joy", 0), p.peek("joy_new", 0), p.peek("key", 0)
		}
		p.m.ted.joy2 = 0x81 // up and fire
		if j, n, k := read(); j != 0x11 || n != 0x11 || k != 0 {
			t.Fatalf("joystick 2: %02x %02x, key %02x", j, n, k)
		}
		if j, n, _ := read(); j != 0x11 || n != 0 {
			t.Fatalf("a held joystick is new once: %02x %02x", j, n)
		}
		p.m.ted.joy2, p.m.ted.joy1 = 0, 0x48 // joystick 1: right and fire
		j, _, k := read()
		if j != 0 || k != 0 || (p.peek("joy1_new", 0) == 0x18) != switches {
			t.Fatalf("joystick 1: joy %02x, key %02x, joy1_new %02x", j, k, p.peek("joy1_new", 0))
		}
		p.m.ted.joy1 = 0
		for _, c := range []struct {
			col, row int
			want     byte
		}{{0, 1, 0x0d}, {1, 2, 'A'}, {7, 0, '1'}, {7, 4, ' '}, {7, 7, 3}, {5, 3, 0x91}, {4, 4, 'M'}} {
			p.m.ted.rows = [8]byte{}
			read()
			p.m.ted.rows[c.col] = 1 << c.row
			if _, _, k := read(); k != c.want {
				t.Fatalf("key %d/%d: %02x, want %02x", c.col, c.row, k, c.want)
			}
			if _, _, k := read(); k != 0 {
				t.Fatalf("key %02x again without a new press", c.want)
			}
		}
		p.m.ted.rows = [8]byte{1: 0x80} // shift alone is no key
		if _, _, k := read(); k != 0 {
			t.Fatalf("shift: %02x", k)
		}
		p.m.ted.rows = [8]byte{5: 0x01} // cursor down repeats
		hits := 0
		for i := 0; i < 26; i++ {
			if _, _, k := read(); k == 0x11 {
				hits++
			}
		}
		if hits != 4 {
			t.Fatalf("a held cursor key: %d times in 26 frames", hits)
		}
	})
}

func TestPlus4BoardIRQ(t *testing.T) {
	eachPlus4(t, "test/plus4_board.asm", func(t *testing.T, p *prog, switches bool) {
		p.call("irq_init", 0, 0, 0)
		if v := uint16(p.m.ram[0x314]) | uint16(p.m.ram[0x315])<<8; v != p.addr("irq_bottom") || p.m.ram[0xff0a] != 2 {
			t.Fatal("irq_init")
		}
		p.poke("frame_count", 0, 0xff)
		p.call("irq_bottom", 0, 0, 0)
		if p.peek("frame_count", 0) != 0 || p.peek("frame_count", 1) != 1 || p.peek("frame_flag", 0) != 1 {
			t.Fatal("irq_bottom: the frame tick")
		}
	})
}

func TestPlus4BoardSound(t *testing.T) {
	eachPlus4(t, "test/plus4_board.asm", func(t *testing.T, p *prog, switches bool) {
		start := "music_toggle"
		if switches {
			start = "music_start"
		}
		tick := func(n int) {
			for ; n > 0; n-- {
				p.call("sound_tick", 0, 0, 0)
			}
		}
		r := &p.m.ram
		r[0xff12] = 0xc4 // the display's bits
		p.call("sound_init", 0, 0, 0)
		tick(1)
		if r[0xff11] != 0 {
			t.Fatal("silent at first")
		}
		p.call(start, 0, 0, 0)
		tick(4)
		if r[0xff11] != 0x36 || r[0xff12] != 0xc7 || r[0xff0e] == 0 {
			t.Fatalf("the first notes: %02x %02x", r[0xff11], r[0xff12])
		}
		p.call("sfx", 1, 0, 0)
		tick(1)
		if r[0xff11] != 0x78 || r[0xff0f] != 0xf0 || r[0xff10] != 2 {
			t.Fatalf("an effect over the lead: %02x %02x %02x", r[0xff11], r[0xff0f], r[0xff10])
		}
		tick(1)
		if r[0xff0f] != 0xee || r[0xff11] != 0x77 {
			t.Fatalf("the slide and the fade: %02x %02x", r[0xff0f], r[0xff11])
		}
		tick(8)
		if r[0xff11]&0x70 != 0 {
			t.Fatalf("rests are silent: %02x", r[0xff11])
		}
		if switches {
			p.call("music_stop", 0, 0, 0)
		} else {
			p.call(start, 0, 0, 0)
		}
		tick(20)
		if r[0xff11] != 0 {
			t.Fatal("music off")
		}
	})
}

func TestPlus4Tracker(t *testing.T) {
	p := loadFile(t, "test/plus4.asm", "-DSWITCHES=1")
	r := &p.m.ram
	frame := func() {
		p.call("sfx_update", 0, 0, 0)
		p.call("music_update", 0, 0, 0)
	}
	p.call("sfx_init", 0, 0, 0)
	p.call("music_init", 0, 0, 0)
	r[0xff12] = 0xc0
	p.call("music_play", 0, 0, 0)
	frame()
	if r[0xff11] != 0x36 || r[0xff0e] != 0x02 || r[0xff12] != 0xc3 || r[0xff0f] != 0x07 || r[0xff10] != 0 {
		t.Fatalf("a-4 over a-2: %02x, %02x%02x, %02x%02x", r[0xff11], r[0xff12], r[0xff0e], r[0xff10], r[0xff0f])
	}
	p.call("sfx_play", 1, 0, 0)
	p.call("music_update", 0, 0, 0)
	if r[0xff11] != 0x78 {
		t.Fatalf("an effect mixed in: %02x", r[0xff11])
	}
	p.poke("sfx_timer", 0, 1)
	seen := map[byte]bool{}
	waver := map[byte]bool{}
	for i := 0; i < 17; i++ {
		frame()
		seen[r[0xff11]&0x70] = true
		waver[r[0xff0e]] = true
	}
	if !seen[0x30] || !seen[0x50] || !seen[0x00] || len(waver) < 5 {
		t.Fatalf("notes, drum, rest: %v, vibrato: %v", seen, waver)
	}
	p.call("music_stop", 0, 0, 0)
	frame()
	if r[0xff11] != 0 {
		t.Fatal("music_stop")
	}
}

func TestPlus4Keys(t *testing.T) {
	eachPlus4(t, "test/plus4.asm", func(t *testing.T, p *prog, switches bool) {
		p.m.ted.joy2, p.m.ted.joy1 = 0x84, 0x42
		p.call("read_joy", 0, 0, 0)
		a := p.c.Reg.A
		p.call("read_joy2", 0, 0, 0)
		if a != 0x14 || p.c.Reg.A != 0x12 {
			t.Fatalf("the joysticks: %02x %02x", a, p.c.Reg.A)
		}
		p.m.ted.joy2, p.m.ted.joy1 = 0, 0
		p.m.ted.rows = [8]byte{0: 0x02, 1: 0x02, 5: 0x04} // return, W, L
		p.call("read_joy", 0, 0, 0)
		a = p.c.Reg.A
		p.call("read_joy2", 0, 0, 0)
		if a != 0x01 || p.c.Reg.A != 0x18 {
			t.Fatalf("the keys: %02x %02x", a, p.c.Reg.A)
		}
	})
}

func TestPlus4SoftSprites(t *testing.T) {
	eachPlus4(t, "test/plus4.asm", func(t *testing.T, p *prog, switches bool) {
		r := &p.m.ram
		for i := 0; i < 1000; i++ {
			r[0xc00+i], r[0x800+i] = 1, 0x71
		}
		for i := 0; i < 8; i++ {
			r[0x5008+i] = 0x10 // the glyph underneath
		}
		before := append([]byte{}, r[0x800:0x1000]...)
		p.call("spr_init", 0, 0, 0)
		p.poke("tgc", 0, 35)
		p.poke("tgr", 0, 10)
		p.call("set_target", 0, 0, 0)
		p.call("spr_jump", 0, 0, 0)
		p.poke("tgc", 0, 36)
		p.call("set_target", 0, 0, 0)
		p.poke("gspd", 0, 3)
		p.call("spr_glide", 0, 0, 0)
		if x := int(p.peek("sprxh", 0))<<8 | int(p.peek("sprxl", 0)); x != 283 || p.peek("spry", 0) != 80 {
			t.Fatalf("spr_glide: x %d", x)
		}
		p.poke("spren", 0, 1)
		p.poke("sprcol", 0, 0x32)
		p.call("spr_draw", 0, 0, 0)
		at := 0xc00 + 10*40 + 35
		if r[at] != 0x60 || r[at+1] != 0x61 || r[at-0x400] != 0x32 || p.peek("ncells", 0) != 2 {
			t.Fatalf("spr_draw: %x", r[at:at+2])
		}
		if r[0x5300] != 0x1f || r[0x5308] != 0xf0 || r[0x5301] != 0x10 || r[0x5309] != 0x30 {
			t.Fatalf("the composed glyphs: %x %x", r[0x5300:0x5308], r[0x5308:0x5310])
		}
		p.call("spr_restore", 0, 0, 0)
		if !bytes.Equal(before, r[0x800:0x1000]) {
			t.Fatal("spr_restore leaves something on the screen")
		}
		p.call("fade_start", 0, 0, 0)
		for i := 0; i < 16; i++ {
			p.call("fade_update", 0, 0, 0)
		}
		if p.peek("fade_hit", 0) != 1 || r[0x800] != 0 || p.peek("spren", 0) != 0 {
			t.Fatal("fade: black after sixteen frames, then on")
		}
	})
}
