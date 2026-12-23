# Efficiency: speed, memory, stability

What was changed to make RetroStoneOS do the same with less work, how each change was measured, how to undo it, and
what was tried and left out. Starting point: version 0.1.5.33 (`8ce2290`). Each change was measured on a PC that runs
the console's own program files in a simulated Cortex-A7. The emulators were then timed on the console itself
([Results on the console](#results-on-the-console)); [Test on the console](#test-on-the-console) lists what is left.

- [Summary](#summary)
- [How it was measured](#how-it-was-measured)
- [Results on the console](#results-on-the-console)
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

Work per frame against version 33 (less is better), same picture and same sound in every row. These are the simulated
numbers of one small test program per system. **Real games gain less**: about two thirds of it for NES, about half for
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

Fixes without a speed change: PlayStation, Game Boy Advance and arcade (MAME) emulators
([Emulators: versions](#emulators-versions)). Also: 2 MB more free memory (kernel), steadier saving during big copies
([Storage](#storage)).

"Less work" is not "more frames": a game that already runs at full speed stays at 60 frames per second. It leaves the
CPU idle for longer (battery, heat, no sound drop-outs), and helps where a game was just too slow.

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
| PlayStation (pcsx_rearmed) | Oddworld: Abe's Oddysee | 335.8 | 334.6 | 0 |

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
  data).
- Temperature after 20 minutes of this: 45 degrees C. No kernel message, no crash.

Not covered: the systems without games on this console (Master System, CPC, MSX, C64, SuperGrafx, GBA, arcade), N64, the
new kernel and the storage settings, long play, sound by ear.

## Emulators: versions

Every emulator of the image was compared with its newest version (state of 2026-12-23). A newer version was taken only
if it is faster or repairs something, gives the same picture and sound, and accepts the save states people have.

| Emulator | Was | Is now | Work | Save states | Why |
|---|---|---|---|---|---|
| fceumm (NES) | `236ccdf` 2026-08-22 | `fb919fb` 2026-11-22 | -35 % | carry over | picture and sound units rewritten to skip work that cannot be seen or heard |
| gearsystem (Master System) | `0e35ec6` 2026-09-16 | `090621c` 2026-12-21 | -29 % | carry over | background decoding and picture output rewritten (2026-11-27), a Game Gear start-up fix |
| cap32 (CPC) | `1abeaac` 2026-09-27 | `53ad3c3` 2026-12-09 | -4 % | carry over | disk and Plus fixes, exact frame rate |
| snes9x2010 (SNES) | `fe690dd` 2026-09-21 | `7ed5736` 2026-12-13 | 0 | carry over | faster and safer DSP-1/DSP-4 chips (Super Mario Kart, Pilotwings) |
| gpsp (GBA) | `5819380` 2026-09-19 | `6d362f6` 2026-12-14 | 0 | carry over | a division that never ended (a hang), wrong shifts and flags in the recompiler, clock |
| pcsx_rearmed (PlayStation) | `ff81ed1` 2026-09-24 | `e18c574` 2026-12-14 | 0 | carry over | recompiler and disc fixes (Alundra 2 starts) |
| bluemsx (MSX) | `e3086eb` 2026-08-23 | `75de53a` 2026-11-25 | 0 | carry over | a cartridge's own saves are written when the game is closed; disk drive state in save states |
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
| parallel_n64 (N64) | `2eb53a5` | rewritten; needs the graphics chip, so only the console can tell ([N64](#n64)) |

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
  much it is depends on the game list; not measured yet.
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
  library, only the kernel settings above changed, the device tree is the same.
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

### N64

The newest parallel_n64 replaces most of the 2D/3D translation code and no longer allocates memory in the middle of a
game. Our two options (Count Per Op, automatic frameskip) apply to it unchanged. To compare it on the console:

```
mount --bind /run/new-n64/parallel_n64_libretro.so /usr/lib/libretro/parallel_n64_libretro.so
```

Start a game, wait for the same scene, and choose the benchmark in the in-game menu, once without and once with that
line. The reports are in `rsos/logs/` on the card. A restart removes the line's effect. If it wins, it is updated like
the others.
