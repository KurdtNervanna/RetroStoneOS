# Efficiency: speed, memory, stability

What was changed to make RetroStoneOS do the same with less work, how each change was measured, how to undo it, and
what was tried and left out. Starting point: version 0.1.5.33 (`8ce2290`); released in 0.1.6.34, the faster
Nintendo 64 in 0.1.6.35.

Each change was measured on a PC that runs the console's own program files in a simulated Cortex-A7. The emulators were
then timed on the console itself ([Results on the console](#results-on-the-console));
[Test on the console](#test-on-the-console) lists what is left.

- [Summary](#summary)
- [Every change in one list](#every-change-in-one-list)
- [How it was measured](#how-it-was-measured)
- [Results on the console](#results-on-the-console)
- [Compatibility](#compatibility)
- [Nintendo 64](#nintendo-64)
- [Nintendo 64: more speed](#nintendo-64-more-speed) (since 0.1.6.35)
- [Emulators: versions](#emulators-versions)
- [Emulators: compiler settings](#emulators-compiler-settings)
- [SNES: the second CPU core](#snes-the-second-cpu-core)
- [Kernel](#kernel)
- [Storage](#storage)
- [The menu and the game host](#the-menu-and-the-game-host)
- [Memory](#memory)
- [Looked at and left alone](#looked-at-and-left-alone)
- [Checks](#checks)
- [Test on the console](#test-on-the-console)

## Summary

Work per frame against version 33 (less is better), same picture and same sound of the test program in every row (real
NES games: slightly other colours, [Compatibility](#compatibility)). These are the simulated numbers of one small test
program per system. **Real games gain less**: about two thirds of it for NES, about half for
Game Boy and SNES ([Results on the console](#results-on-the-console)).

| System | Emulator | Work per frame | Why |
|---|---|---|---|
| NES, Famicom, FDS | fceumm | **-38 %** | new version (-35 %), compact code |
| SNES, "Snes9x 2010" (per game) | snes9x2010 | **-41 %** on the busiest core; real games: a lot or little | picture drawn on the second core, compiler settings |
| Master System, Game Gear, "Gearsystem" (per game) | gearsystem | **-29 %** | new version |
| SNES (default) | snes9x2005 | **-13 %** | compiler settings |
| Game Boy, Game Boy Color | gambatte | **-12 %** | compiler settings |
| Amstrad CPC | cap32 | **-11 %** | new version (-4 %), compiler settings |
| MSX | bluemsx | **-10 %** | compiler settings |
| SuperGrafx | beetle-supergrafx | **-7 %** | compiler settings |
| Commodore 64 | vice | **-7 %** | compiler settings |
| Kernel: system calls, card reads, new processes | | **-12 to -27 %** | compact code, unused parts off |

Fixes without a speed change: Game Boy Advance and arcade (MAME) emulators
([Emulators: versions](#emulators-versions)). Nintendo 64: three more games run and several draw correctly, at about the
same speed ([Nintendo 64](#nintendo-64)). Also: 2 MB more free memory (kernel), steadier saving during big copies
([Storage](#storage)).

"Less work" is not "more frames": a game that already runs at full speed stays at 60 frames per second. It leaves the
CPU idle for longer (battery, heat, no sound drop-outs), and helps where a game was just too slow.

## Every change in one list

All changes against version 33 and how far each one was tried. **Console**: real games on a RetroStone2 Pro, the new
emulator started from memory next to version 33. **Simulator**: the finished files on a PC, with a small test program.
**The finished image itself had not run on a console when 0.1.6.34 was published**, so the rows from "Kernel" on still
need a look on real hardware ([Test on the console](#test-on-the-console)).

| Change | Where | Tried | Details, undo |
|---|---|---|---|
| NES: new fceumm, compiler settings | `libretro-fceumm` | console, 751 games | [versions](#emulators-versions), [compiler](#emulators-compiler-settings) |
| Game Boy, Game Boy Color: compiler settings | `libretro-gambatte` | console, 952 games | [compiler](#emulators-compiler-settings) |
| SNES (default): compiler settings | `libretro-snes9x2005` | console, 421 games | [compiler](#emulators-compiler-settings) |
| SNES (Snes9x 2010): new version, compiler settings, second CPU core | `libretro-snes9x2010`, `coreopts/snes9x2010.ini` | console, 157 games | [second core](#snes-the-second-cpu-core) |
| Nintendo 64: new parallel_n64 with four patches | `libretro-parallel-n64` | console, 223 games | [Nintendo 64](#nintendo-64) |
| Master System, Game Gear (Gearsystem): new version | `libretro-gearsystem` | simulator | [versions](#emulators-versions) |
| Amstrad CPC, MSX: new versions, compiler settings | `libretro-cap32`, `libretro-bluemsx` | simulator | [versions](#emulators-versions), [compiler](#emulators-compiler-settings) |
| SuperGrafx, Commodore 64: compiler settings | `libretro-beetle-supergrafx`, `libretro-vice` | simulator | [compiler](#emulators-compiler-settings) |
| Game Boy Advance: new version (a hang repaired) | `libretro-gpsp` | simulator | [versions](#emulators-versions) |
| Arcade: MAME version with repaired save states | `libretro-mame2003-plus` | not run | [versions](#emulators-versions) |
| Kernel: unused parts off, two cores, compact code | `linux.fragment` | simulator | [Kernel](#kernel) |
| At most 64 MB waiting to be written | `rcS` | not measured | [Storage](#storage) |
| M.2 drive without request sorting | `rsos-storage` | not measured | [Storage](#storage) |
| The menu gives memory back before a game | `frontend/src/ui/ui.c` | not measured | [The menu](#the-menu-and-the-game-host) |

New in 0.1.6.35: a faster build of the Nintendo 64 emulator and a change to the graphics driver. Together, ten of ten
games ran faster on the console, *Star Fox 64* at 96 instead of 68 % of full speed:
[Nintendo 64: more speed](#nintendo-64-more-speed).

Added for this work: `package/rsos-cc-last.sh` with `package/libretro-common.mk` (compiler options per emulator) and
`board/retrostone2/tools/core-compare.sh` (old against new emulator on the console).

Tried and taken back or left out: the newest PlayStation emulator
([why](#playstation-the-update-was-taken-back)), nine other emulator updates ([list](#emulators-versions)) and the ideas
in [Looked at and left alone](#looked-at-and-left-alone).

## How it was measured

The console was off for this part, so only [Results on the console](#results-on-the-console) has stopwatch times.

- The program files are the ones of the image (same compiler, same options). They run in QEMU as a Cortex-A7 under
  the RetroStone2's kernel version, with a counting plugin that follows every instruction and every memory access
  through a model of the A20's caches (32 KB instructions, 32 KB data, 256 KB shared second level).
- **Work (cost)** = instructions + 10 x first-level cache misses + 130 x second-level cache misses, an estimate of CPU
  cycles. A frame has about 16 million at 960 MHz.
- Each emulator runs a small test program written for this (moving sprites, scrolling, sound, a CPU loop), first some
  frames to warm up, then 60 frames that count. The same input gives the same number to within 0.1 %.
- **Same picture and sound**: a checksum over every frame and every sound sample, old against new. "Same" means
  bit for bit.
- **Save states**: a state saved by version 33's emulator is loaded into the new one, and both continue; the checksum
  of what follows must be the same. (vice takes its random numbers from the clock: its runs are only comparable with
  the clock held still.)
- **The numbers in the summary are from the emulator files inside the finished image**, not from test builds.

What this cannot tell: the real time of a frame, the memory bus shared with the screen, and anything that uses the
graphics chip (N64). Real games also use other parts of an emulator than a test program does. Hence the test on the
console.

## Results on the console

2026-12-23, RetroStone2 Pro with version 33, games from the M.2 drive, CPU held at 960 MHz, no picture or sound output,
as fast as possible. The new emulators ran from memory next to the installed ones. Frames per second over the first 900
to 1,200 frames, start-up included:

| System (emulator) | Game | Version 33 | New | Change |
|---|---|---|---|---|
| NES (fceumm) | Donkey Kong Classics | 147.8 | 208.6 | **+41 %** |
| | Short Order - Eggsplode | 138.4 | 191.3 | **+38 %** |
| | Lethal Weapon | 137.5 | 177.4 | **+29 %** |
| Game Boy (gambatte) | Double Dragon | 477.5 | 514.3 | +8 % |
| | Star Wars - The Empire Strikes Back | 397.4 | 427.6 | +8 % |
| Game Boy Color (gambatte) | E.T. | 465.1 | 497.2 | +7 % |
| | Space Invaders | 318.6 | 347.5 | +9 % |
| SNES (snes9x2005, default) | Star Fox | 53.3 | 59.5 | **+12 %** |
| | Donkey Kong Country 2 | 173.9 | 186.3 | +7 % |
| | F-Zero | 111.0 | 118.3 | +7 % |
| | Street Hockey '95 | 255.0 | 271.1 | +6 % |
| | Super Metroid | 182.1 | 189.6 | +4 % |
| | Dragon's Lair | 169.5 | 175.6 | +4 % |
| SNES (snes9x2010, two threads) | F-Zero | 53.9 | 70.7 | **+31 %** |
| | Star Fox | 53.7 | 67.4 | **+26 %** |
| | Dragon's Lair | 95.4 | 100.1 | +5 % |
| | Donkey Kong Country 2 | 74.8 | 78.4 | +5 % |
| | Super Metroid | 74.7 | 77.6 | +4 % |
| | Street Hockey '95 | 111.0 | 115.5 | +4 % |
| PlayStation (pcsx_rearmed, [taken back](#playstation-the-update-was-taken-back)) | Oddworld: Abe's Oddysee | 335.8 | 334.6 | 0 |

Two runs of the same emulator differed by 0.2 to 1.1 % (PlayStation: 3 %). Star Fox, Donkey Kong
Country 2, F-Zero and Super Metroid were run once per emulator, the others in the order old, new, new, old.

- **Processor time per frame**, the honest measure of "less work": NES -23 to -29 %, Game Boy -6 to -8 %, snes9x2005
  -3 to -11 %.
- **Memory**: NES +0.2 to +0.7 MB, Game Boy -0.4 to -0.6 MB, the others the same within 0.3 MB.
- **Save states**: a state saved by version 33's emulator loaded in the new one in all 12 games tried.
- **Same last picture** after 600 frames, 12 games per system spread over the collection: NES 12 of 12, Game Boy 12 of
  12, Game Boy Color 12 of 12 (one was a blank screen), snes9x2005 12 of 12, snes9x2010 12 of 12.
- **PlayStation**, 30 discs, 400 frames: 19 same. 6 differ from one run to the next: two of them already in version 33
  against itself; the other four were repeated 3 to 8 times per version, and both show the same two pictures. *Alundra
  2* does not start in version 33 and starts in the new one, three times out of three. 4 start in neither: two images
  were converted to "Mode 1" sectors (PlayStation discs are Mode 2), two have 2,448 bytes per sector (with subchannel
  data). Since 0.1.7.38 both kinds are read ([cores.md](cores.md#playstation-disc-images)).
- Temperature after 20 minutes of this: 45 degrees C. No kernel message, no crash.

N64 has [its own section](#nintendo-64). Not covered: the systems without games on this console (Master System, CPC,
MSX, C64, SuperGrafx, GBA, arcade), the new kernel and the storage settings, long play, sound by ear.

## Compatibility

Does any game behave differently? 2026-12-23, on the console, with **every** NES, SNES, Game Boy and Game Boy Color game
on its M.2 drive. Each game ran 600 frames (10 seconds of play) in version 33's emulator and in the new one, with the
same button presses. Every picture and every sound sample was compared. Halfway, the new emulator loaded a state saved
by version 33's and had to continue in the same way.

| System (emulator) | Games | Same | Not the same |
|---|---|---|---|
| NES (fceumm) | 751 | 730 | 20 colours only, 1 a few pixels (below) |
| SNES (snes9x2005) | 421 | 421 | |
| Game Boy (gambatte) | 502 | 502 | |
| Game Boy Color (gambatte) | 450 | 449 | *Kirby's Tilt 'n' Tumble* starts in neither version |
| SNES (snes9x2010, two threads) | 157 | 156 | *Super Noah's Ark 3D* starts in neither version |

26 of the games (9 NES, 7 SNES, 5 Game Boy, 5 Game Boy Color) also ran for 7,200 frames (two minutes): all the same.
Six NES and SNES games showed one still picture the whole time, so they say little.

**NES colours.** The new fceumm rounds each colour to the 16-bit screen format instead of cutting it off (its commit
`1e62abca8`), and repairs a typing error in the table for the console's colour emphasis, 0.101 instead of 0.701
(`6ee83c6a7`). The first round (187 games) used version 33's own fceumm: 166 the same, 21 with another picture, the
sound the same in all 187. Version 33's fceumm with only these two changes added gives the same picture as the new one
in 20 of the 21. The other 564 games were therefore compared with that build, and all are the same. **Against version 33
itself some of those 564 show slightly other colours too**; they were not counted. The one change that is easy to see is
*Dash Galaxy in the Alien Asylum*: its title background is blue as it should be, not nearly black.

***Guerrilla War* (NES)** is the only difference that is not explained by colours: 5 pixels on one line in 2 of 600
pictures. It comes from the new picture unit; which of the two is right is not known.

**The emulators that did not change.** 61 of the 74 emulator and built-in game files are byte for byte those of version
33. pcsx_rearmed differs in its build date only.

**The whole new system in the simulator.** The new image with the new kernel against version 33 with its own, 60 tests
(every emulator with a test program, and the built-in games): 59 the same in picture and sound, no kernel complaint. The
PlayStation picture varies from run to run in every combination, version 33 against itself included. 76 of 77 kernel
drivers load in both kernels, without a complaint; both refuse the same one there (`jitterentropy_rng`).

### PlayStation: the update was taken back

The newest pcsx_rearmed (`e18c574`, 2026-12-14) was in the branch at first. It is as fast as version 33's (`ff81ed1`)
and starts one more disc, *Alundra 2*. But it crashes now and then, so version 33's emulator is back. All runs were on
the console, without picture or sound output, with button presses:

| Test, runs per version | Version 33 (`ff81ed1`) | `e18c574` |
|---|---|---|
| 30 discs once, 900 frames, half with a loaded state | no crash | 1 crash (*SanVein*) |
| *SanVein* again, 220 runs | no crash | no crash |
| Endurance: 26 discs, 15 rounds, 765 runs of 900 frames | no crash | 2 crashes (*MediEvil 2*, *Mega Man Legends*) |

- The crash is a memory error (signal 11) that ends the game. It comes by chance: the same disc with the same input ran
  through in its other runs. It happened with and without a loaded state, and with the emulator's threads on and off.
- In both recorded crashes the bad address looks like an instruction of the generated program code (0xe3a06b40,
  0xe3010114), and the caller was generated code. The reported place in the library (0x8e960, 0x8f6dc, both in
  `SPUwriteRegister`) does not fit such an access. **The cause is known since 2026-12-30**, see
  [below](#playstation-the-rare-crash-found-and-repaired). It was in version 33's emulator too, only rarer or not seen.
- Apart from that, 24 of the 30 discs are the same in both versions in picture and sound (threads off). 4 discs start in
  neither, see the list above.
- **Before a later update**: run the endurance test again. One run per disc is not enough to see this.

### PlayStation: the rare crash, found and repaired

Since 0.1.7.38. *Masters of Monsters*, which starts since that version, crashed 3 times in 384 runs. (With 0.1.7.37's
emulator and a proper copy of the disc it did not in 371 runs, but the fault is in that code too.) A snapshot of the
memory showed why:

- The emulator translates a game into program code piece by piece. The first jump from one piece to another goes to a
  helper (`dyna_linker`), which then changes the jump so that it leads straight there.
- On 32-bit ARM the emulator did not tell the processor about that change, to save a system call. It expected either the
  old jump or the new one.
- The A20's Cortex-A7 also does **a mix of both**: it runs the instructions of the old target with the program counter of
  the new one. The helper then gets two instructions instead of two addresses, and the game ends with signal 11. The
  reported place is wrong for the same reason.

Every register in the snapshot fits this, and so do the two crashes above. A small program shows it without any game
([old-jump-test.c](../buildroot-external/board/retrostone2/tests/old-jump-test.c)), 5 seconds per line on each of
the two cores:

| How the jump is changed | Changes | Mixed jumps |
|---|---|---|
| as the emulator did it | 2,131,800 | **2,553** |
| `isb` after the change and after an old jump | 2,200,600 | 0 |
| cache call after an old jump only | 1,979,000 | 1 |
| cache call at the change (used now, as the emulator always did on 64-bit ARM) | 1,991,400 | 0 |

- **With real games** on the console, without picture or sound output: *Masters of Monsters* 556 times, no crash. All 30
  discs that start still start, with the same picture after 900 frames as before; six discs alternate between two or more
  pictures with either emulator.
- **Speed**: no difference measured (3 discs, 1,500 frames, twice each).
- The newest pcsx_rearmed (looked at on 2026-12-30) still has the fault. With this patch the update that was taken back
  could be tried again.
- The Nintendo 64 emulator, which has the same roots, does it right.

The patch: `package/libretro-pcsx-rearmed/0002-new_dynarec-tell-the-processor-about-every-linked-jump.patch`.

### Updated, but not tried with a real game

There are no games for these on the console, so they were only compared with a small test program each: gpsp (GBA),
bluemsx (MSX), cap32 (CPC), gearsystem (Master System, Game Gear), and the rebuilt vice (C64) and beetle-supergrafx.
mame2003_plus (arcade) could not be run at all. The PlayStation crash would not have shown up in such a test.

## Nintendo 64

The newest parallel_n64 (`2eb53a5`, 2026-12-23) replaces version 33's (`6e4c44c`, 2026-09-19): 670 changes, most of them
in the three renderers. It is **not faster** with the standard renderer (rice). It is in because it runs games that the
old one cannot, draws several correctly, and passed the endurance test. It needed four patches of our own.

All of this was measured on the console on 2026-12-24 with the games on its M.2 drive, without screen and sound output,
with the same button presses in both versions.

**All 223 games, rice, 900 frames (15 seconds of play):**

| | Games |
|---|---|
| Run in both versions | 198 |
| Run only in the new one | 3: *1080 Snowboarding*, *Conker's Bad Fur Day*, *Cruis'n World* |
| Run only in the old one | 0 |
| Far too slow in both | 2: *Cruis'n Exotica*, *Dark Rift* |
| Start in neither | 20 (below) |

- **Repaired**: the colours of *Dr. Mario 64*, the picture of *Namco Museum 64*, the sound of *San Francisco Rush*, the
  menu backgrounds of *Gex 3* and *Worms Armageddon*, small faults in *Automobili Lamborghini*, *Shadowgate 64* and
  *Rat Attack*.
- **Different, and not known which is right**: the explosions of *Blast Corps*. *Command & Conquer* shows a few more
  lines of rubbish around its logo.
- **Start in neither**: Army Men Air Combat, Army Men - Sarge's Heroes 2, Asteroids Hyper 64, Bottom of the 9th,
  Castlevania, Castlevania - Legacy of Darkness, Destruction Derby 64, Diddy Kong Racing, Donkey Kong 64, Harvest Moon
  64, Hybrid Heaven, Jet Force Gemini, Mario Party, NHL Blades of Steel '99, Nightmare Creatures, S.C.A.R.S., Battle for
  Naboo, Rogue Squadron, Taz Express, Vigilante 8.

**Speed** (more is better; order old, new, new, old):

| Game, rice | New against old |
|---|---|
| Magical Tetris Challenge, Banjo-Tooie, Mario Kart 64, Banjo-Kazooie | -2 to -3 % |
| Resident Evil 2 | -6 % |
| Gex 3 | -14 % (it draws the menu background that was missing) |

With **glide64** (per game: Select+X > Core options) the new version is 6 % faster on average over 40 games: 22 are
faster (*Top Gear Rally* +38 %, *San Francisco Rush 2049* +34 %, *Extreme-G* +31 %, *Super Mario 64* +26 %), 9 equal, 9
slower (*Battlezone* -12 %, *A Bug's Life* -7 %). *Wipeout 64* and *Namco Museum 64* were black with it and are not any
more.

**Memory**, highest use old / new: Magical Tetris 152 / 135 MB, Resident Evil 2 201 / 201, Banjo-Kazooie 141 / 138,
Super Mario 64 135 / 130.

**Endurance**: 201 games, 1,500 frames each, two games at a time, each saving and loading a state on the way. No crash,
every state loaded, never less than 447 MB free, no message from the graphics driver.

Patch 0004 came after that test. It changes one number in a drawing program of glide64; the emulator's own code is byte
for byte the tested one. With it, the pictures of 39 of the 40 glide64 games stayed exactly the same, and *San Francisco
Rush 2049* got its sky back. The file from the finished image was then run again: 12 games with rice, each with a saved
and loaded state, and the two repaired games with glide64.

**Saves**: the games' own saves are the same (6 of 6). States saved by the old version load in the new one. **States
saved by the new version do not load in the old one** (format 1.9 against 1.6): going back to version 33 loses them.

**The four patches** (`buildroot-external/package/libretro-parallel-n64/`; what they do: `docs/cores.md`, "What we
ship"):

| Patch | Without it |
|---|---|
| 0001 options | no automatic frameskip; the version for `6e4c44c` crashes the new one at every start |
| 0002 no picture without a new one | *Banjo-Kazooie* -33 %: each picture was copied two or three times |
| 0003 texture cache of rice | *Resident Evil 2* -27 %, *Magical Tetris* -24 % and 283 MB instead of 136 MB |
| 0004 far backgrounds with glide64 | black background in *Super Mario 64*'s file selection, no sky in *San Francisco Rush 2049* |

0003 and 0004 are faults of the emulator itself and are not reported there yet.

**How it was run**: `rsos-run --headless` (graphics chip, no screen or sound); saves, settings and caches in `/run`. The
new version reads all buttons in one request (`RETRO_DEVICE_ID_JOYPAD_MASK`): a test that presses buttons must answer
it, or the two versions show different scenes and the times mean nothing. The emulator's file must keep its name
(`parallel_n64_libretro.so`), because `rsos-run` finds the settings by it.

**Not covered**: the picture on the real screen, sound by ear, play beyond 25 seconds, gln64 beyond six games. `2eb53a5`
was one day old when it was tested, so nobody else has used it for long.

**Undo**: restore the package's folder and the parallel_n64 line in `docs/cores.md` from the commit before.

## Nintendo 64: more speed

Two changes of 2026-12-27, released in 0.1.6.35: a faster build of the emulator and a change to the graphics driver.
Both keep the emulator's version, patches and saves as they are. Both were tried on a RetroStone2 Pro, started from
memory next to 0.1.6.34. **The finished image had not run on a console when 0.1.6.35 was published.**

**Result** on the console's screen: standard renderer rice, first 900 frames, average of 2 runs. Speed in % of a real
N64 (100 is full speed), and pictures a second:

| Game | 0.1.6.34 | New driver | New driver and emulator |
|---|---|---|---|
| Star Fox 64 | 68.5 %, 40.4 | 94.9 %, 56.6 | **96.2 %, 57.3** |
| GoldenEye 007 | 76.7 %, 33.4 | 84.7 %, 44.7 | **89.6 %, 45.5** |
| Mario Kart 64 | 81.6 %, 48.0 | 83.1 %, 49.0 | **89.4 %, 52.4** |
| Super Mario 64 | 74.2 %, 35.6 | 72.2 %, 39.2 | **80.8 %, 40.5** |
| Perfect Dark * | 75.5 %, 39.6 | 83.3 %, 42.8 | **88.3 %, 44.6** |
| Wave Race 64 * | 66.6 %, 38.4 | 75.2 %, 40.9 | **76.7 %, 43.4** |
| F-Zero X * | 71.6 %, 22.9 | 73.4 %, 29.4 | **78.1 %, 45.2** |
| Ocarina of Time * | 66.8 %, 38.1 | 66.8 %, 38.3 | **72.5 %, 41.9** |
| Banjo-Kazooie * | 77.8 %, 27.9 | 81.2 %, 29.1 | **83.2 %, 29.8** |
| Kirby 64 * | 90.4 %, 52.0 | 91.3 %, 49.8 | **92.2 %, 53.7** |

\* not among the games the emulator build was trained on (below).

*Perfect Dark* varies by up to 7 points from run to run with the same files (seen on 2026-12-28), so two runs do not
show what the emulator build adds there. The build made for the official emulator version was measured without the
screen and without frameskip: 10 % less time per frame in that game, 6 to 13 % less in ten games
([official PR 64](https://github.com/PaddleStroke/RetroStoneOS/pull/64)). This one was not measured that way.

**Not covered**: a TV on HDMI, sound by ear, play for longer than a minute.

**Where the time went** in 0.1.6.34 (rice, share of the processor time in the first 15 seconds):

| | Mario Kart 64 | Star Fox 64 | Super Mario 64 | GoldenEye 007 |
|---|---|---|---|---|
| Graphics driver (Mesa) | 33 % | 41 % | 19 % | 32 % |
| System calls and C library, mostly for the driver | 21 % | 27 % | 13 % | 18 % |
| The emulator's own code: renderer, sound, CPU core | 30 % | 17 % | 40 % | 34 % |
| Game code, recompiled | 11 % | 9 % | 25 % | 12 % |

### The emulator, arranged by what real games use

parallel_n64 is compiled as one program, in compact code outside its CPU core, and with records of which functions and
branches real games use most (GCC's profile-guided optimization). Measured as above, still with the old driver,
average of 4 runs (0.1.6.34), 6 runs (options only) and 2 runs (with the records):

| Game | 0.1.6.34 | Compiler options only | With the records | Pictures a second |
|---|---|---|---|---|
| GoldenEye 007 | 76.0 | 80.4 | **83.4** | 34.4 -> 41.0 |
| Mario Kart 64 | 80.9 | 83.2 | **83.3** | 47.6 -> 49.1 |
| Star Fox 64 | 70.8 (68.4 to 72.8) | 70.1 | **73.2** | 40.5 -> 42.8 |
| Super Mario 64 | 73.9 | 74.0 | 73.1 | 35.4 -> 38.4 |

- Super Mario 64 is no faster: it draws more of its pictures instead of skipping them. The differences for it and Star
  Fox 64 are about as large as those between two runs of the same version.
- **Same scenes**: the records come from the same 15 seconds of these four games. Six other games were measured with the
  new driver: the emulator build adds 1 to 6 points there (last two columns of the table above).
- **Same result**: with a test cartridge of our own, all three renderers send the same drawing commands as before, and
  states save and load. On the console, 1,188 pictures of *Star Fox 64* and *Mario Kart 64* are the same with both
  changes as with 0.1.6.34.
- `mupen64plus-core/` must stay normal ARM code (`n64-cc.sh`): the recompiled game code calls it with a plain `bl`.
- **New records** are needed for a new version of the emulator, a changed patch or another GCC than 14.3.0. The build
  stops with a message in these cases instead of using old ones. Other compiler options are not checked.
  Build with `$(RSOS_LIBRETRO_LOCAL) -fprofile-generate -fprofile-update=single` as the only options in `RSOS_CC_LAST`
  and an empty `RSOS_CC_REST`. Run the games with `GCOV_PREFIX=/run/<folder>` and `GCOV_PREFIX_STRIP=<number>`, the
  number of folders in the full path of the source folder on the PC (`/home/me/build/n64` = 4). Let each game end by
  itself (`--frames 900`) and pack the `.gcda` files as `profile.tar.gz`. They hold counters, nothing of a game.
- The other boards with a Cortex-A7 (RetroStone1, H3 boards, Pi 2) get this build too; it was not run on them.
- **Undo**: remove the `ifeq ($(BR2_arm)$(BR2_cortex_a7),yy)` block in `libretro-parallel-n64.mk`.

### The graphics driver: one buffer for many draws

`board/retrostone2/patches/mesa3d/0001-lima-share-one-buffer-for-the-vertex-output-of-a-job.patch`. The driver reserved
a buffer of its own for the corner points of every single draw. For each it asked the kernel whether an old one was
free (60 to 200 times a frame), searched an ever longer list, and gave the kernel all of them to lock. Now the draws of
one job share buffers of 64 KB. This concerns everything on the RetroStone2 that draws with OpenGL ES: both N64
emulators, the native 3D ports, and the text and subtitles of the movie player.

| Test cartridge | Buffers a job | Questions to the kernel |
|---|---|---|
| rice | 24.5 -> 7.6 | 2040 -> 144 |
| gln64 | 28.8 -> 6.8 | 1963 -> 160 |
| glide64 | 10.6 -> 7.5 | 392 -> 123 |

- **Checked on a PC**, with a stand-in for the graphics chip that inspects every job but draws nothing: the emulator with
  three renderers and 55,052 random draws (points, lines, strips, 1 to 20,000 corner points, several pictures in turns,
  2,600 draws in one picture). No fault, and every job the same as with the old driver, apart from unused filler that
  holds leftovers with both. Two threads drawing at once: no fault.
- **Pictures on the console**: not one differs between the two drivers. 5,047 pictures of five games with rice, glide64
  and gln64, 673 of two games with Mupen64Plus-Next, and 24,452 random draws. No message from the kernel's driver.
- **Control**: the old driver, rebuilt and started from memory in the same way, stays at 68 to 72 % in *Star Fox 64*.
- **Native ports**: all nine run and look right. Most are held at a fixed rate and use up to 5 points less of the
  processor; GoldenEye 007 went from 37 to 44 pictures a second (one run of 48 seconds each).
- **Movie player**: subtitles and on-screen text are right with both drivers.
- **Memory**: the same after 247,545 draws in a minute as before.
- **Undo**: delete the patch.

### Found on the way

`rsos-glthread` (the driver on the second CPU core) has no effect on this chip, see
[cores.md](cores.md#n64-performance).

## Emulators: versions

Every emulator of the image was compared with its newest version (state of 2026-12-23). A newer version was taken only
if it is faster or repairs something, gives the same picture and sound, and accepts the save states people have. The
exception is fceumm, whose colours changed a little ([Compatibility](#compatibility)).

| Emulator | Was | Is now | Work | Save states | Why |
|---|---|---|---|---|---|
| fceumm (NES) | `236ccdf` 2026-08-22 | `fb919fb` 2026-11-22 | -35 % | carry over | picture and sound units rewritten to skip work that cannot be seen or heard; colours rounded, colour emphasis repaired |
| gearsystem (Master System) | `0e35ec6` 2026-09-16 | `090621c` 2026-12-21 | -29 % | carry over | background decoding and picture output rewritten (2026-11-27), a Game Gear start-up fix |
| cap32 (CPC) | `1abeaac` 2026-09-27 | `53ad3c3` 2026-12-09 | -4 % | carry over | disk and Plus fixes, exact frame rate |
| snes9x2010 (SNES) | `fe690dd` 2026-09-21 | `7ed5736` 2026-12-13 | 0 | carry over | faster and safer DSP-1/DSP-4 chips (Super Mario Kart, Pilotwings) |
| gpsp (GBA) | `5819380` 2026-09-19 | `6d362f6` 2026-12-14 | 0 | carry over | a division that never ended (a hang), wrong shifts and flags in the recompiler, clock |
| bluemsx (MSX) | `e3086eb` 2026-08-23 | `75de53a` 2026-11-25 | 0 | carry over | a cartridge's own saves are written when the game is closed; disk drive state in save states |
| parallel_n64 (N64) | `6e4c44c` 2026-09-19 | `2eb53a5` 2026-12-23 | 0 to -6 % frames | carry over, not back | three more games run, several draw correctly, four patches ([Nintendo 64](#nintendo-64)) |
| mame2003_plus (arcade) | `546424f` 2026-09-24 | `3277597` 2026-10-12 | not measured | see below | 13 repairs of save states |

MAME: this is not its newest version on purpose. The newest removes 317 games (Neo Geo among them) and needs other ROM
files for 134; `3277597` is the last commit before that with no change to any game's files. It could not be run here (no
arcade ROM of our own to test with). States of the repaired games made with version 33 may be refused; the game then
simply starts from the beginning.

**Not updated**, and why:

| Emulator | Newest | Result |
|---|---|---|
| snes9x2005 (SNES) | `a79dfe9` | same speed, no fix that matters here |
| gambatte (Game Boy) | `c0d68b5` | same speed; its states no longer load in the old version |
| prboom (Doom) | newest | 3 % slower, other sound, old states continue differently |
| dosbox-pure (DOS) | `e39497e` | 4 % slower, other picture in the test |
| vice (C64) | `cd72607` | same speed, same picture and sound; tape fixes, and a new on-screen keyboard only days old: for a later round |
| atari800 | newest | 1 % faster, sound differs in the test |
| gearboy, gearcoleco | newest | within 2 % |
| fbneo (arcade) | newest | 229 games would need other ROM files, 11 are gone |
| pcsx_rearmed (PlayStation) | `e18c574` | same speed, starts *Alundra 2*, but crashes now and then ([taken back](#playstation-the-update-was-taken-back)) |

`docs/cores.md` has the pinned versions. Undo one update: restore the package's three files (`.mk`, `.hash`, `.ini`)
and its line in `docs/cores.md` from the commit before.

## Emulators: compiler settings

The emulators were built with the options of their own Makefiles, mostly `-O2 -marm`. Per emulator, these were tried
(work against version 33, only the ones that matter):

| | Direct access | + `-O3` | + `-O3`, compact | Whole program (LTO) | LTO, compact |
|---|---|---|---|---|---|
| snes9x2005 | -0.3 % | -9.1 % | **-13.2 %** | +1.8 % | -0.9 % |
| fceumm (old / new version) | +1.2 % | -2.8 / -36.7 % | **-38.4 %** | +2.3 % | |
| gambatte | +0.1 % | -0.8 % | | -10.3 % | **-12.5 %** |
| cap32 (old / new) | | -8.7 % | **-10.9 %** | | |
| bluemsx | | -6.6 % | **-10.0 %** | | |
| beetle-supergrafx | | -5.8 % | **-7.1 %** | | |
| vice | | -1.7 % | **-6.6 %** | | |
| snes9x2010 | +0.6 % | -1.0 % | **-4.6 %** | +3.2 % | |
| gearsystem (new: -28.9 % as it is) | | +0.2 % | -23.9 % | | |
| stella2014, smsplus, fuse, beetle-pce-fast | | -3.8 / -3.1 / -2.2 / +2.6 % | -3.7 / -1.8 / -2.5 / -2.3 % | | |
| picodrive, gpsp, pcsx_rearmed, prboom, atari800, gearboy | -1.7 to +1.3 % | -1.4 to +1.5 % | | | |

- **Direct access** (`-fvisibility=hidden -fno-semantic-interposition`): an emulator is a shared library, so by
  default each access to one of its own variables goes through a table. Only the `retro_*` functions are needed from
  outside.
- **`-O3`**: more inlining and unrolling.
- **Compact** (`-mthumb`, Thumb-2): the same instructions in a shorter form. The A7 reads its program from a 32 KB
  cache; a program that is a quarter smaller misses it less often.
- **LTO**: the emulator compiled as one piece.

The bold ones are used, from 4 % on. Smaller gains were not worth a difference from what each emulator's own authors
test. picodrive, gpsp and pcsx_rearmed spend their time in hand-written ARM code or in code they generate, which no
compiler option changes.

How: `package/libretro-common.mk` (`rsos-libretro-last`) and `package/rsos-cc-last.sh` put the options after the ones of
the emulator's Makefile; each package names its own in `LIBRETRO_<NAME>_TUNE`. Compact code is only used on 32-bit ARM.
The protections (stack protector, `_FORTIFY_SOURCE`, full RELRO) stay on: without them the gain was at most 1 %.
Undo: empty that `_TUNE` line.

## SNES: the second CPU core

snes9x2010 can draw the picture on another thread (`snes9x_2010_threaded_ppu`), off by default. On the RetroStone2 it
is now on (`frontend/src/host/coreopts/snes9x2010.ini`). For 60 frames of the test program:

| | First core | Second core |
|---|---|---|
| snes9x2010, one thread (version 33) | 744 M | |
| snes9x2010, one thread, now | 710 M | |
| snes9x2010, two threads, now | **442 M** | 266 M |
| snes9x2005 (default emulator), version 33 / now | 593 M / 515 M | |

Five runs gave the same picture, the same sound and byte-identical save states, also when a state moves between the two
modes.

**On the console the gain depends on the game**, because the test program draws far more per frame than most games do.
Frames per second (processor time of both cores per frame in ms):

| Game | 2010, version 33 | 2010 now, one thread | 2010 now, two threads | 2005 now (default) |
|---|---|---|---|---|
| Star Fox | 53.7 (17.9) | 56.4 (17.1) | **67.4** (19.1) | 59.5 (16.2) |
| F-Zero | 53.9 (17.8) | 53.9 (17.8) | **70.7** (17.8) | 118.3 (8.1) |
| Donkey Kong Country 2 | 74.8 (12.9) | 77.3 (12.5) | 78.4 (12.7) | 186.3 (5.1) |
| Super Metroid | 74.7 (12.9) | 77.5 (12.4) | 77.6 (12.6) | 189.6 (5.1) |

- It helps where it is needed: the two games that missed 60 frames per second no longer do, on average. Elsewhere it
  neither helps nor hurts. So it stays on.
- **snes9x2005 stays the default**: it needs about half the work or less in ordinary games. The simulated numbers above
  suggested otherwise; they were wrong for real games.
- Star Fox is the exception: snes9x2010 with two threads is now the faster one. A good per-game choice there (save
  states do not carry over between the two emulators).

Undo, for one game or all: in-game menu > Core options, or delete the `.ini`.

## Kernel

`board/retrostone2/linux.fragment`, section "Speed". Work per call in a test program that repeats one thing:

| | Version 33 | Unused parts off | + compact code |
|---|---|---|---|
| shortest system call | 334 | -7 % | **-27 %** |
| read 4 KB from the cache | 4285 | -5 % | **-26 %** |
| open and close a file | 12198 | -2 % | **-20 %** |
| 64 KB from a disk | 67782 | -3 % | **-16 %** |
| start a process | 669368 | -5 % | **-15 %** |
| look up a file | 2736 | 0 | **-12 %** |
| sleep 1 ms | 23508 | -5 % | **-10 %** |
| message through a socket | 8135 | -4 % | **-6 %** |
| new memory page | 125093 | 0 | **-5 %** |
| switch between two tasks | 26137 | -5 % | **-4 %** |

(The last column combines two runs. Reading the clock is the exception: 14 % more, 110 to 126 units per call.)

- `CACHE_L2X0` off: a driver for a cache chip the A20 does not have; it added an empty call to every memory barrier.
- `NR_CPUS=2` instead of 8. `SMP_ON_UP` off: start-up patching for single-core chips.
- `JUMP_LABEL` on: switches that are off cost nothing.
- `THUMB2_KERNEL` on: the kernel's program shrinks from 7 to 5 MB, which is also 2 MB more free memory. None of our
  kernel patches contains assembly, and the RetroStone2 has no suspend-to-RAM code that would. In QEMU both cores
  start, switching the second one off and on works, and 76 of the 77 drivers load and unload without a complaint, the
  same 76 as with version 33's kernel (the other one, `jitterentropy_rng`, refuses in both). It is the change with the
  widest reach, so the first suspect if something looks strange: remove `CONFIG_THUMB2_KERNEL=y`, build the kernel
  again.

What it means in a game: little. Even 300 system calls per frame would only be about 1 % of it. It shows in loading,
copying and scanning the game folders.

## Storage

- **At most 64 MB waiting to be written** (`rcS`: `vm.dirty_bytes`, `vm.dirty_background_bytes` 16 MB). The kernel's
  own limits, 20 % and 10 % of the free low memory, are about 140 and 70 MB here. A big copy (USB import, moving games)
  could queue that much, about 10 s of writing on a microSD card, and a game's save made meanwhile waited behind it.
  Undo: remove the two lines.
- **M.2 drive: no request sorting** (`rsos-storage`, scheduler `none` when the drive says it does not rotate). Sorting
  helps a card or a disk with a moving head; on an SSD it only costs CPU time. The cards keep `mq-deadline`.
  Undo: remove the block at the end of `lib_mount()`.
- Not measured: both need the real card and drive ([Test on the console](#test-on-the-console)).
- Checked and right already: read-only root file system without a journal, `noatime` everywhere, 2 s write-back of
  saves, read-ahead of the start-up files, exFAT directory reads (kernel patch 0004).

## The menu and the game host

- **Memory back before a game** (`ui.c`, `malloc_trim()` in `launch_req()`): the menu stays in memory while a game runs.
  What it has freed now goes back to the system. The cover pictures are kept, so coming back is as fast as before. How
  much it is depends on the game list; not measured yet. Undo: remove the `malloc_trim(0)` line.
- **Per frame, the host itself is cheap.** Converting the sound to 48 kHz takes 0.15 M instructions of the 16 M a frame
  has (1 %). The picture goes to the screen buffer once, as it is, or straight from the emulator where that is
  possible; the display hardware scales it. Nothing to gain here.
- Everything is compiled with `-O2`, the menu's drawing also with vector instructions.

## Memory

With a game running, 57 MB of the 1024 MB were in use (console log, version 33). Memory is not scarce on this console,
so nothing that trades speed for memory (compressed swap, smaller caches) was added. What the kernel does not need
it uses to keep game files in memory, which is what makes loading fast.

## Looked at and left alone

| Idea | Result |
|---|---|
| Whole-program optimisation for all emulators | helps only gambatte; +2 to +3 % on NES and SNES; picodrive does not build with it |
| Removing the overflow protections | at most 1 %; they turn a memory error into a clean stop |
| Compressed swap (zram) | costs CPU time; 57 of 1024 MB are used |
| 250 instead of 1000 timer ticks per second | a tick costs 4,200 units, 0.4 % of a busy core at 1000 per second, nothing when it is idle; the start-up relies on the fine steps (`docs/build.md`, "Boot time") |
| Removing test tools from the image (`kmscube`, `htop`) | 2 MB of storage, no memory: they are not loaded |
| Shorter relocation tables (RELR) | the toolchain's linker cannot make them for ARM |
| Large memory pages (LPAE and huge pages) | needs a different kernel memory layout; an experiment for later, on the console |
| The other libraries in compact code | none of them is busy during a game; many packages to test for little |
| Doom drawn on two cores (`prboom-render_threads`) | little at 320x200 |
| Mesa (N64 graphics) | already a release build without debug checks |

## Checks

- `make -C frontend check`: all 15 groups like version 33 (`check-ui`: the same 19 outdated WiFi and store steps fail).
- `board/common/tests`: all five; `scripts/ci/check-defconfigs.sh`: all 11 board configurations.
- The finished image against version 33: the same files plus `coreopts/snes9x2010.ini`, a clean file system, no missing
  library, only the kernel settings above changed, the device tree is the same. After the PlayStation update was taken
  back, the image was built again and the 60 tests of [Compatibility](#compatibility) repeated, with the same result.
  With the Nintendo 64 update it was built once more: besides the N64 emulator and its settings only version, date and
  licence list differ, so those tests were not repeated.
- The release 0.1.6.34 (this work, the movie player and the official 0.1.6 together): all 17 groups again, with the same
  result. Its finished image starts on an emulated board (`board/retrostone2/tests/boot-qemu-test.sh`), from a fresh
  card and from the second slot with the data of version 33: no kernel error, the folders and saves are there, the video
  chip's driver loads, mpv starts, the 38 small games, Doom and a Game Boy game run, and the same games take the same
  time as in version 33 (within 1 %; QEMU with `-icount`, without it a busy PC makes both versions stop for up to a
  minute). Version 33's own updater installs the signed package on card files and switches to the new slot; an
  installation cut off half-way leaves version 33 as it was.
- Not run: the two tests that need administrator rights on the PC (`data-partition-test.sh`, `update-ab-test.sh`) and
  the U-Boot slot test; the partitions, the updater and the boot loader were not changed.

## Test on the console

**1. Speed, memory and save states on your own games.** `board/retrostone2/tools/core-compare.sh` runs two of
the games on the console per system in the old and the new emulator, without picture or sound, as fast as possible. It
writes nothing to the card or the M.2 drive (work files are in memory). It needs a console with version 33, the new
`*_libretro.so` files in a folder, and in that folder `coreopts/` with the new default options (`src/host/coreopts/`;
without it Snes9x 2010 runs on one core):

```
scp -r new root@<console>:/run/new
scp core-compare.sh root@<console>:/run/
ssh root@<console> sh /run/core-compare.sh /run/new
```

Close the running game first and leave the menu alone while it runs; `ONLY="fceumm"` limits it to one emulator. Done
for NES, Game Boy, Game Boy Color, SNES and PlayStation ([Results on the console](#results-on-the-console)); still open
for the systems without games there.

**2. The new image on a spare card.** One look at each:

- the menu starts, sound and picture on the screen and on HDMI;
- WiFi, Bluetooth headphones and a controller;
- a game per system for five minutes; a SNES game with "Snes9x 2010";
- save, exit, start again: the save and the automatic state are there;
- moving a game to the M.2 drive while another one is saved;
- sleep and power-off, start again.
