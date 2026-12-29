# Still Loading (Plus/4)

A retro-business sim for the Commodore Plus/4: buy, restore, trade and show old computers to fund the hobby,
chase a dream collection through 1987, 1994, 2027 or 2038 - and don't miss your kid's school play. The port of the
[C64 original](https://git.teletypegames.org/games/still-loading): same rules, same year, same screens.

Built and published by WarpEngine: every push to the default branch builds it, a version tag releases it.

## How to play

You collect old computers and run a small retro business to pay for it. There are no
turns and no clock: the calendar jumps from one event to the next (a flea market, an auction
closing, a birthday). In the garage you choose what to look at with the joystick (port 2), the
cursor keys or `WASD`, and FIRE / RETURN / space opens it; `[next]` at the bottom
(or `N`) jumps to the next event. Hold FIRE to go back (or press `ESC` or `RUN/STOP`).

- **PC (BidBox)**: bid on auctions, or list your items for a week with a reserve.
- **Car**: the next flea markets; book a stand, and haggle at the stalls.
- **Workbench**: clean & test, recap, retrobrite, swap chips - or solder it yourself.
- **Phone**: collectors call with trades; call around about an item.
- **Poster**: book a booth at the retro expo and put six items on the table.
- **Calendar, shelf**: what comes, what you have, the year's five grails.
- **Photo**: the days with Sunshine and Mirabelle, and how they feel about you.
- **Slate**: what you did, day by day.

Each of these opens in a window over the garage. Only a place you go to takes the whole screen: a flea market, an
expo, a day at home or at work.

Take a machine off the shelf and carry it: with it in your hand the PC sells it, the bench fixes it,
the phone asks around for a buyer, the car puts it on your stand and the poster on the expo's table.
At a stall, left / right sets your offer and FIRE says it.

The top bar shows where you are, your cash (it flashes when it changes) and the date; the bottom bar
the space on your shelves, your reputation and your grails. Under the garage a panel tells what is known
about the spot you stand on, the one the hand points at. Not sure what to do? Where there is something to
do, something is on: the PC's screen, the lamp on the workbench, the car's headlight, the sun of the poster,
the red days of the calendar. Grandpa Karl calls with a word of advice the first time it fits. A stall's ask
and a BidBox listing are marked a good buy, fair or too dear against your estimate. Each year has five small
goals (a sale on BidBox, a bench job, a flea market stand, an expo, a deal with a collector): the first
time, each one is worth a point of reputation.

The game asks for the language first: English or Hungarian (`magyar`). A new year asks which one: 1987, 1994, 2027 or
2038, each with its own machines, prices, news and grails. Each language and year is a file on the disk, loaded when it
is chosen.

A grail you once owned stays in the showcase of the main menu, with its picture and its story: sixteen in all, eight in
each year's pool.

`[menu]` in the garage (or `T`, or holding FIRE there) goes back to the main menu. The year stays open: go on with
it, save it to the disk (`SL.SAV`, one year, a new save takes the old one's place) and load it another day. The disk
has to be writable for it.

When two things fall on the same day, you choose. The family remembers. New Year's Eve opens the
family album, then counts: the score is your cash, the collection's value and the grails; the records are kept on the
disk (`SL.REC`).

## What changed for the Plus/4

- **Memory:** the program, the state and the pictures live in the RAM under the ROMs (`$1001`-`$dfff`), the bitmap
  at `$e000`. The ROMs come in only for the disk (`disk.asm`, below `$8000`).
- **Pictures:** the drawings of the C64 version in the TED's multicolor bitmap, coloured and textured for its
  121 colours. A cell has two colours of its own and two shared ones; the second shared one ($FF16) changes with the picture, in the raster interrupt.
- **Text:** the lower and upper case set of the ROM, with the Hungarian letters of `gfx/accents.asm`.
- **Sound:** the same songs on the TED's two voices; an effect or the drum takes the second one.
- **Rules:** unchanged. The self-test ends in the same state as on the C64, down to the random generator.

## Build

```sh
make build     # ACME makes still-loading-plus4.prg from main.asm, then the .d64 around it
make run       # in VICE (xplus4)
make selftest  # the careful bot plays four years: PASS when every state equals the rule book's (selftest.png)
```

Or open the folder in the dev container (`.devcontainer/`): it has the same toolchain as the pipeline.

- The rules, texts, screens and songs are the common code of the two versions: [still-loading-core](https://git.teletypegames.org/games/still-loading-core)
  in `lib/still-loading-core/`, a git subtree, never edited here. This repo holds the machine: `main.asm` (start, raster
  interrupt), `defs.asm` (memory), `hooks.asm` (what the common code asks of the machine), `keys.asm`, `pointer.asm` (the hand in the garage, drawn into the picture), `disk.asm`,
  `texts/` (a file for each language and year), `pictures/` (the grails, the album and the expo's day), `sound.asm`, `music.asm`, `pic.asm`.
- `gfx/` is generated from `assets_src/` by WarpEngine Paint (`warpengine-paint export`, checked with
  `warpengine-paint check`).
- `lib/acmelib/` is [acmelib](https://git.teletypegames.org/libs/acmelib), a git subtree, never edited here.
- `-DTESTKEYS=1 -I <folder>` presses the keys of `<folder>/testkeys.asm` about a second apart, for screenshots.

## Licence

MIT, see [LICENSE](LICENSE).
