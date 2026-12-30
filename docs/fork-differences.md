# Official RetroStoneOS 0.1.7 and this fork 0.1.6.36: every difference

[FORK.md](../FORK.md) is the short version. This page is the exact one: what is in one system and not in the other, down
to packages, kernel options and patches.

- **Official**: [0.1.7](https://github.com/PaddleStroke/RetroStoneOS/releases/tag/v0.1.7) of 2026-12-28, the newest
  official release on 2026-12-30.
- **Fork**: [0.1.6.36](https://github.com/KurdtNervanna/RetroStoneOS/releases/tag/v0.1.6.36) of 2026-12-30, the newest fork
  release.
- **What was compared**: the source code of both release tags, with a look at the files offered for download. The
  finished card images were not unpacked side by side.

Both come from the same point, the official 0.1.6. From there the official project went on to 0.1.7, and the fork added
its own work. So there are two lists: what the fork has on top, and **what 0.1.7 has and the fork is still missing**.

- [In short](#in-short)
- [The same in both](#the-same-in-both)
- [Only in the fork](#only-in-the-fork)
- [Only in the official 0.1.7](#only-in-the-official-017)
- [In both, but different](#in-both-but-different)
- [Switching between the two](#switching-between-the-two)
- [How to repeat the comparison](#how-to-repeat-the-comparison)

## In short

| | Official 0.1.7 | Fork 0.1.6.36 |
|---|---|---|
| Boards with a ready image | RetroStone1, RetroStone2, Orange Pi and Raspberry Pi boards (9 images) | **RetroStone2 and RetroStone2 Pro only** |
| Built-in RetroStone games | **63** | 38 |
| Amiga | **yes** (experimental) | no |
| Ports list, native N64 ports, game store | no | **yes** |
| Movies | no | **yes** |
| Steam (Remote Play) | no | **yes** |
| CPU speed setting | no | **yes** |
| Emulators for NES, SNES (2010), N64, GBA, Gearsystem, CPC, MSX, MAME | as in 0.1.6 | **newer versions**, most of them also built for more speed |
| Graphics driver change for the N64 | yes | yes |
| The repairs of 0.1.7 (saves, updates, controllers, WiFi, game lists) | **yes** | not yet, see [the list](#only-in-the-official-017) |
| Card image, packed | 81,945,268 bytes | 89,745,116 bytes |
| Update package | 99,916,800 bytes | 109,640,704 bytes |
| Archive with the source code of all packages, at the release | yes | no (this repository's build downloads them) |

**A fault to know about:** in 0.1.6.36 the **D-pad does nothing in Master System games** with the emulators *Gearsystem* and
*SMS Plus GX* when the console has an analog stick (RetroStone2 Pro), or with a USB pad that has sticks
([official issue 60](https://github.com/PaddleStroke/RetroStoneOS/issues/60)). It is repaired in the official 0.1.7. The standard
emulator for these games, *PicoDrive*, is not affected: until the fork has the repair, stay with it.

## The same in both

Buildroot 2026.02.3, Linux 6.18.54, U-Boot 2026.07, the size of the system partitions (512 MB), the A/B updates with the
way back, the menu and its themes (the fork adds its own sections), all other emulators, RetroStone2 Pro storage (eMMC, M.2), Bluetooth with headphones,
save states, HDMI switching for emulated games, network shares.

## Only in the fork

### What you see

| Where | What | More |
|---|---|---|
| Main menu > **Ports** | Doom, Cave Story and native games in one list | [native-games.md](native-games.md) |
| Main menu > **Movies** | film player with the A20's video engine, subtitles, posters, going on where you stopped | [movies.md](movies.md) |
| Main menu > **Steam** | the games of a PC through Steam's own Remote Play | [streaming.md](streaming.md) |
| Settings > **Game store** | installs ports made from your own ROM, from a [signed list](https://github.com/KurdtNervanna/RetroStoneOS-Store) | [store-ports.md](store-ports.md) |
| Settings > Power > **CPU speed** | 1008 or 1056 MHz; a start that fails goes back by itself | [pro-storage.md](pro-storage.md) |
| Settings > Network > **WiFi networks** | networks around to choose from, the address next to the switches | offered in [#66](https://github.com/PaddleStroke/RetroStoneOS/pull/66) |
| **Covers** | title screens or box art, better matching, *Choose cover*, list of games without a picture | offered in [#14](https://github.com/PaddleStroke/RetroStoneOS/pull/14) |
| **Controllers** | kinds of pads (N64, GameCube, others), Nintendo's N64, NES and Mega Drive pads for the Switch by their own layout, buttons can be skipped in the set-up | [input-design.md](input-design.md) |
| **Move games between drives** | takes ports along with settings and saves | |

### Programs and libraries

| | What for |
|---|---|
| `rsos-gamepad` | the built-in controls as one standard gamepad for native games |
| `rsos-store` | the game store |
| `rsos-video`, mpv, FFmpeg (libraries and `ffprobe`) | Movies |
| `rsos-stream`, `rsos-steam`, [ihslib](https://github.com/kxn/ihslib) `b831ca14` | Steam |
| `rsos-cpuspeed`, `cputest` | the CPU speed setting and its check |
| SDL2, SDL2_net, libogg, libvorbis, Opus, opusfile, libzip, tinyxml2, spdlog, JSON for Modern C++ | native ports |

### Patches

| For | Patches | What they do |
|---|---|---|
| FFmpeg | 4 | the video engine of the A20 decodes H.264, MPEG-2 and VP8; repairs for jumping in a film and for its memory |
| mpv | 1 | the picture goes to the screen the menu uses |
| SDL2 | 1 | native games follow HDMI and the built-in screen |
| parallel_n64 | 3 more than the official one | no picture drawn twice, sprite textures reused, far things no longer black |

### Kernel

| Option | Fork | Why |
|---|---|---|
| `INPUT_UINPUT` | on | `rsos-gamepad` |
| `MEDIA_SUPPORT`, `VIDEO_SUNXI_CEDRUS` and what they need | modules, loaded at the first film | Movies |
| `THUMB2_KERNEL`, `JUMP_LABEL` | on | less memory, less work per system call |
| `NR_CPUS` | 2 | the A20 has two cores |
| `CACHE_L2X0`, `SMP_ON_UP` | off | for other chips |

Measurements: [efficiency.md](efficiency.md#kernel).

### System scripts

| File | Change |
|---|---|
| `etc/init.d/rcS` | at most 64 MB wait to be written (instead of about 140 MB), so a save does not wait behind a big copy |
| `etc/init.d/rcK`, `boot.cmd`, `rsos-boot-ok` | the trial of a CPU speed: started, checked, ended |
| `rsos-net` | searches for WiFi networks; takes a newly chosen network without a restart |
| `rsos-storage` | no sorting of requests on the M.2 drive, it has no head to move |
| `etc/alsa/conf.d/21-rsos-bluealsa.conf` | headphones stay at 48 kHz: some lost the connection when a game asked for another rate |
| the menu | gives unused memory back before a game starts |

## Only in the official 0.1.7

The fork gets these with the next sync. Grouped from the 83 official changes since 0.1.6 (the graphics driver change is one
of them and already in the fork):

| Area | What 0.1.7 has |
|---|---|
| **Games and systems** | 25 more built-in RetroStone games; Amiga (PUAE 2021, experimental); upright arcade games in FinalBurn Neo turned the right way up |
| **Master System** | the D-pad works on consoles and pads with a stick ([above](#in-short)) |
| **Controllers** | two USB pads are players 1 and 2; a Bluetooth pad that drops out comes back as the same player; pads plugged in while the in-game menu is open reach the game; the set-up knows double triggers and pads that look alike; a hotkey does not count as playing |
| **Saves** | *Rename* and *Delete this game* keep saves apart in many rare cases; saves of games with very long names; *Back up saves* and *Export games* say "done" only when it is true; the newest save wins when a starter card becomes a full system |
| **Drives** | *Move games* deletes nothing when the last write failed; four rare cases where a save could get lost or hidden |
| **System update** | a message when an update did not start; repairs for a full or failing card, a package cut short, a check that was stopped; a menu that keeps crashing is never confirmed as good |
| **First start** | repairs for the preparation of a new card (unreadable files, no space for the backup, power cut) |
| **Network** | hidden WiFi networks; the upload page goes on after a new login; very long file names keep their end |
| **Game lists** | more than 256 folders (and more than 4096); a small list opens while a big one is still being read |
| **Other boards** | HDMI sound on RetroStone1 and Orange Pi H3 boards; the side buttons of the PiGRRL 2 |

## In both, but different

### Emulator versions

| Emulator | Systems | Official 0.1.7 | Fork 0.1.6.36 | Built differently in the fork |
|---|---|---|---|---|
| fceumm | NES | `236ccdfc` | `fb919fb6` | yes |
| snes9x2005 | SNES | same | same | yes |
| snes9x2010 | SNES (per game) | `fe690dd3` | `7ed57361` | yes, and the picture is drawn on the second CPU core |
| gambatte | Game Boy, Color | same | same | yes |
| gpsp | Game Boy Advance | `5819380c` | `6d362f60` | no |
| parallel_n64 | Nintendo 64 | `6e4c44c5` | `2eb53a5a` | yes, arranged by what real games use |
| gearsystem | Master System, Game Gear | `0e35ec68` | `090621cc` | no |
| bluemsx | MSX | `e3086eb5` | `75de53a3` | yes |
| cap32 | Amstrad CPC | `1abeaac1` | `53ad3c37` | yes |
| mame2003-plus | arcade | `546424f3` | `32775973` | no |
| beetle-supergrafx, vice | SuperGrafx, Commodore 64 | same | same | yes |

What each one brings, with measurements and compatibility: [efficiency.md](efficiency.md).

### Updates

| | Official 0.1.7 | Fork 0.1.6.36 |
|---|---|---|
| Asks for updates at | PaddleStroke/RetroStoneOS | KurdtNervanna/RetroStoneOS |
| Accepts packages signed with | the official key | the fork's key |

### Settings > Network

Both changed it since 0.1.6. The fork added the list of networks; the official project repaired hidden networks and the
moment a new name or password is used. The fork does not have those repairs yet.

## Switching between the two

- An installed system only takes updates of its own project. To switch, write the other project's card image.
- Normal in-game saves work in both.
- **Save states:** Nintendo 64 states of the fork do not load in the official system, and those of some arcade games
  may not either ([FORK.md](../FORK.md#save-states-and-the-forks-emulators)).
- Native ports and films stay on the drive when you go to the official system, but its menu has no entries for them.

## How to repeat the comparison

```sh
git remote add official https://github.com/PaddleStroke/RetroStoneOS.git
git fetch official tag v0.1.7
B=$(git merge-base v0.1.7 v0.1.6.36)               # the common starting point
git diff --stat $B v0.1.6.36                       # what the fork changed
git diff --stat $B v0.1.7                          # what the official project changed
git log --no-merges --oneline $B..v0.1.7           # the official changes one by one
git diff v0.1.7 v0.1.6.36 -- buildroot-external    # packages, kernel, patches, scripts
```

In numbers: since the common point the fork changed 259 files (215 of them only there), the official project 156 (112
only there), and 44 files were changed by both.
