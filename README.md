# RetroStoneOS

**A fast, minimal retro-gaming OS for the RetroStone2 handheld, and for Raspberry Pi and Orange Pi boards.**

RetroStoneOS boots straight into an EmulationStation-style menu **in about two seconds**, plays games from 40
systems, and switches between the built-in screen and a TV **live, just by plugging HDMI in**. It replaces the old
RetrOrangePi stack (Armbian + RetroPie + RetroArch + EmulationStation) with one small, purpose-built system: mainline
Linux, a single menu/emulation program written in C, and libretro emulator cores. There's no desktop, no X11 and no
layer cake, and every setting lives in one menu.

> **This fork** ([KurdtNervanna/RetroStoneOS](https://github.com/KurdtNervanna/RetroStoneOS), branch `pro-storage`) is
> the official system with new features for the **RetroStone2**, tried here first. It adds **Ports**: Doom, Cave Story
> and native N64 PC ports (**Super Mario 64**, **Ocarina of Time**, **Majora's Mask**, **Star Fox 64**, **Mario Kart
> 64**, **GoldenEye 007**, **Perfect Dark**, **Smash 64**), **Rush 2** and **Wave Race 64**, all running on the
> RetroStone2's GPU, in one menu list, a **[game store](docs/store-ports.md)** that installs them from your own ROM,
> **[Movies](docs/movies.md)**, your PC's **[Steam](docs/streaming.md)** games and faster emulators. More in
> [What this fork adds](#what-this-fork-adds).
> Its [Releases](https://github.com/KurdtNervanna/RetroStoneOS/releases) update over the air (Settings > System
> update). The official RetroStoneOS is [PaddleStroke/RetroStoneOS](https://github.com/PaddleStroke/RetroStoneOS).
> **What is different from the official image, and what has been sent upstream: [FORK.md](FORK.md)
> (every difference in detail: [docs/fork-differences.md](docs/fork-differences.md)).**

<p align="center">
  <img src="docs/ui-previews/rsos-dark-v2-system-snes.png" width="32%" alt="System carousel">
  <img src="docs/ui-previews/rsos-dark-gamelist.png" width="32%" alt="Game list">
  <img src="docs/ui-previews/rsos-light-v2-system-gb.png" width="32%" alt="Light theme">
</p>

## Features

**Fast**
- About 2 s from power-on to the logo, and the menu about 0.3 s later. The menu is drawn from a snapshot while game lists load in the background.
- Theme art is prefetched in the background, so a system's first visit in the carousel does not stutter.
- Shutdown in about a second. Powering off during a game saves it; at the next boot the game resumes **Always**, **Ask** or **Never** (your choice).

**Plays well**
- Hardware-scaled video (pixel-perfect 2x on the RetroStone2 LCD) with audio/video sync and dynamic rate control.
- 60 Hz LCD mode, per-game core options, **per-game scaling and CPU profile**, save states with thumbnails, auto-save on exit.
- Each game runs in its own process: a crashing emulator can't take the menu down.
- N64 with GPU rendering and a shader cache, plus an in-game **benchmark** that finds the fastest settings for each game. Light games run close to full speed, many 3D games are slower ([what to expect](docs/cores.md#n64-performance)).
- **Bluetooth headphones** (experimental, tried with one pair): pair them in Settings > Network > Bluetooth devices ([docs/bluetooth-audio.md](docs/bluetooth-audio.md)).
- **Rumble** on pads that have motors.

**Laptop-style display switching**
- Plug HDMI in and the picture moves to the TV (720p, or 640x480 for the retro look). Unplug it and it's back on the LCD, even mid-game.
  The native **Ports** do the same: they render at 640x480 and the display engine scales them to the screen in use ([docs/native-games.md](docs/native-games.md)).
- In docked mode, the controller that starts a game becomes player 1.

**Controls**
- Built-in buttons and the analog stick are handled by the kernel. USB/Bluetooth pads are recognised automatically (SDL GameControllerDB).
- RetroPie hotkeys: **Select+Start** exit, **Select+R/L** save/load state, **Select+Left/Right** state slot, **Select+X** in-game menu, **Select+B** reset.
- **Select+R2** fast-forward, **Select+L2** screenshot, **Select+Y** game switcher (jump between your recent games, each resumed where you left it).
- Remaps per system and per game, including the RetroStone2's optional 6-button Mega Drive layout.
- **Keyboard** (menus): arrows move, **Enter** = A (open, confirm), **Esc** or **Backspace** = B (back), **Tab** = Select, **Space** = Start, X / Y, **Page Up / Page Down** = L / R, **Home / End** = L2 / R2. A keyboard is not a game controller (games need a pad or the built-in buttons), but in a game **Esc** opens the in-game menu (with Exit) and **Tab** is the hotkey button (**Tab+Space** exits). A Bluetooth keyboard works the same once paired (Settings > Network > Bluetooth devices); mice are not used yet.

**Finding games**
- **Letter jump** and **search** (in one list or across all games).
- **Play time** per game and a **"Most played"** list, next to favourites and recently played.
- **Hide** or **delete** a game from the menu.

**Getting games on it**
- **SD card in a PC:** the `RETROSTONE` drive, ready right after flashing.
- **USB stick:** plug it in, then *Import games*, *Export games* or *Back up saves*. Copies are incremental, with duplicate handling.
- **RetroStone2 Pro:** install the system to the internal eMMC, keep games on an M.2 drive, and move them between drives in the menu ([docs/pro-storage.md](docs/pro-storage.md)).
- **WiFi/Ethernet:** a drag-and-drop web page (PIN-protected, with a QR code), or the **Windows share** `\\RETROSTONE`.

**Updates**
- **Signed over-the-air updates** from Settings > System update (WiFi), or offline from a USB drive or the SD card.
- The new system goes to the other A/B slot and is checked before the switch; if it doesn't start, the console goes back to the previous one by itself. Games, saves and settings are never touched. See [docs/updates.md](docs/updates.md).

**Handheld care**
- Battery gauge and warnings, a clean save and shutdown at critical battery, a charge-only mode, and idle dimming.
- **Idle power-off**: after 5 minutes without input (Settings > Power > "Power off after", or Never) the console saves the game and powers off, after a 10 s notice that any button cancels.
- Panel care on the RetroStone2: the LCD keeps receiving a picture whenever it is powered (its "screen off" is backlight off plus a black frame), which protects the panel.
- The SD card is checked after an unexpected power loss, and a hardware watchdog guards against hangs.
- The first boot can't hang on its "Preparing the SD card" screen, and it leaves a step-by-step trace (`rsos/logs/firstboot.txt` on the card) for bug reports.
- WiFi, Bluetooth and Ethernet are **off by default**, so they cost no boot time or battery.

**Looks**
- EmulationStation theme support (drop any ES theme in `themes/`).
- Built-in **rsos-dark** and **rsos-light** themes with console art, plus the **gbz35** themes.
- **22 languages**, chosen at the first boot (English, French, German, Spanish, Italian, Portuguese, Japanese, Chinese, Korean, Russian and more).

<p align="center">
  <img src="docs/ui-previews/rsos-dark-usb-dialog.png" width="32%" alt="USB drive dialog">
  <img src="docs/ui-previews/rsos-dark-resume-boot.png" width="32%" alt="Resume after power-off">
  <img src="docs/ui-previews/rsos-dark-update-notes.png" width="32%" alt="System update">
</p>

## What this fork adds

- **Ports**: Doom, Cave Story and native games in one menu list. The native ones follow HDMI live like every emulator,
  and work with a real N64 pad ([docs/native-games.md](docs/native-games.md)).
- **Game store** (Settings > Game store): installs N64 ports built for this console and makes the game's data on the
  console from **your own ROM** ([docs/store-ports.md](docs/store-ports.md)). Or build a port on your PC:
  **[how to get native ports](ports/README.md)**.
- **Movies**: films and videos in a section of their own, played by the console's video chip up to 1080p, on its screen
  or a TV, with subtitles, posters and descriptions, going on where you stopped ([docs/movies.md](docs/movies.md)).
- **Steam**: the games of your PC, played on the console through Steam's own Remote Play. Nothing extra is installed on
  the PC. Hold Select and the stick moves the camera ([docs/streaming.md](docs/streaming.md)).
- **CPU speed** (Settings > Power): 1008 or 1056 MHz, with a safe trial that falls back by itself
  ([docs/pro-storage.md](docs/pro-storage.md#cpu-speed-settings--power--cpu-speed-and-speed)).
- **Game covers**: title screens or box art, better matching, and *Choose cover* for a single game.
- **WiFi** network chosen from a list, and the console's address shown next to the switches.
- **Controllers**: known pads, pad types (N64, GameCube) and a set-up wizard that can skip buttons.
- **Faster and lighter**: see below.

## Faster and lighter

New in version **0.1.6.34** (December 2026). The emulators in the table were tested on a console with real games. The
kernel, storage and menu changes were only checked on a PC before the release: reports are welcome in the
[issues](https://github.com/KurdtNervanna/RetroStoneOS/issues).

Speed on a RetroStone2 Pro against version 0.1.5.33, real games, as fast as the emulator can go:

| System | Speed | How |
|---|---|---|
| NES | **+29 to +41 %** | newer emulator, better compiler settings |
| SNES with "Snes9x 2010" (per game) | **+26 %** in Star Fox, **+31 %** in F-Zero, +4 to +5 % in four others | the picture is drawn on the second CPU core |
| SNES (default) | **+4 to +12 %** | compiler settings |
| Game Boy, Game Boy Color | **+7 to +9 %** | compiler settings |
| Nintendo 64 | about the same, a few games slower | newer emulator with four fixes of our own: *1080 Snowboarding*, *Conker's Bad Fur Day* and *Cruis'n World* run now, several games look or sound right for the first time |

- **Less work for the processor** also on Amstrad CPC, MSX, SuperGrafx and Commodore 64 (7 to 11 %) and in Gearsystem
  for Master System and Game Gear (29 %). Measured in a simulator only.
- **The system**: a more compact kernel (2 MB more free memory, up to 27 % less work per system call in the simulator),
  saves that do not wait behind a big copy, less overhead on the M.2 drive, and a menu that gives its unused memory back
  before a game starts.
- **Repairs**: a hang in the Game Boy Advance emulator and 13 faults in the arcade emulator's save states. Neither was
  tried with a real game.
- **No game was lost**: 2,124 NES, SNES, Game Boy and Game Boy Color games and 223 N64 games were compared with version
  0.1.5.33. Some NES games show slightly different colours. N64 save states made with the new version do not load in 0.1.5.33.
- The newest PlayStation emulator was tried and **taken back**: it crashed now and then.

**New in 0.1.6.35:** Nintendo 64 games run faster, through a new build of the emulator and a change to the graphics
driver. Ten of ten games measured gained: *Star Fox 64* 68 to 96 % of full speed, *GoldenEye 007* 77 to
90 %, *Mario Kart 64* 82 to 89 %, *Super Mario 64* 74 to 81 % ([all results](docs/efficiency.md#nintendo-64-more-speed)).
The driver change is in the official code too since 2026-12-28, and the emulator build has been offered there.

**New in 0.1.6.36:** **Steam** in the main menu plays the games of your PC on the console, through Steam's own Remote Play,
with nothing extra on the PC ([docs/streaming.md](docs/streaming.md)). *Choose cover* works for games in the Ports list,
and films use less video memory and give it back.

**New in 0.1.7.38:**

- **Everything of the official 0.1.7**: 25 more built-in RetroStone games (63 in all), the Amiga (experimental), the D-pad
  in Master System games with every emulator, and many repairs of saves, updates, controllers and WiFi.
- **PlayStation discs in a wrong format** that were refused so far play now, as they are, with no converting
  ([which ones](docs/cores.md#playstation-disc-images)). A copy that has lost its music and films says so at the start.
- **A rare crash of PlayStation games** is repaired. It came from the emulator itself and could hit any game
  ([what it was](docs/efficiency.md#playstation-the-rare-crash-found-and-repaired)).
- Left and Right in a game list no longer stop at an empty Steam list.

**New in 0.1.7.39** (a test version: in the code, not released yet), the points that the official project's review of
these features found:

- **WiFi:** looking for networks leaves WiFi off when it was off. An open and a secured network with the same name are two
  rows, networks that cannot be joined say so, and choosing the saved one leaves its file alone.
- **Game covers:** games with "&" in the name get their picture. The same title counts before a guess. Another picture
  style replaces only the pictures the download picked by itself, not your own nor a chosen one. (Covers chosen before this
  version have no mark yet and are replaced.) A full drive is reported.
- **Multi-disc games** are grouped only when the numbers start at 1 and none is missing.
- **Controllers:** X and Y of USB Xbox pads that the list of known pads lacks are no longer swapped, L1 and R1 of the first
  Xbox's pads work, and so does a single right Joy-Con held sideways. Home / Guide / PS held no longer ends an emulated
  game.
- **Ports:** a game whose start script does not end with `exec` gets up to 8 seconds to save. The list shows only the
  scripts directly in `roms/native` ([native-games.md](docs/native-games.md)).

Every change, how it was measured and how to undo it: **[docs/efficiency.md](docs/efficiency.md)**.

## Systems

| Family | Systems |
|---|---|
| RetroStone | 63 games by 8BCraft, built in: Bomber Mole, Leady Squid, Beaver Rush, Tapir Trail, Wingcase and more (RetroStone VC, [the list](docs/vc-games.md)) |
| Nintendo | NES, Famicom Disk System, SNES, Nintendo 64, Game Boy, Game Boy Color, Game Boy Advance, Pokémon mini |
| Sega | Master System, Mega Drive/Genesis, Game Gear, SG-1000, 32X, Mega-CD, Pico |
| Sony | PlayStation |
| NEC | PC Engine/TurboGrafx-16, PC Engine CD, SuperGrafx |
| SNK | Neo Geo, Neo Geo CD, Neo Geo Pocket (Color) |
| Arcade | MAME 2003-Plus, FinalBurn Neo |
| Computers | MS-DOS (DOSBox Pure), Commodore 64, ZX Spectrum, Amstrad CPC, MSX, Atari 400/800/XL/XE, Amiga (experimental) |
| Game engines and ports | ScummVM, Doom (Freedoom included), Cave Story, PICO-8 (fake-08) |
| Others | Atari 2600/5200/7800/Lynx, WonderSwan (Color), ColecoVision |

Pre-installed games, so the console is fun out of the box: the **RetroStone** system (63 games by 8BCraft),
**µCity** (Game Boy Color, GPL-3.0+ / CC BY-SA 4.0) and **Freedoom** (Doom, BSD-3-Clause); see
[docs/homebrew.md](docs/homebrew.md) and [docs/vc-games.md](docs/vc-games.md).
BIOS files go in `RETROSTONE/bios/` (see [docs/cores.md](docs/cores.md)). No commercial games or BIOS files are included.

## Supported hardware

| Board | Defconfig | Status |
|---|---|---|
| **RetroStone2** (8BCraft, Allwinner A20) | `retrostone2` | Primary target, tested |
| RetroStone1 (8BCraft, Allwinner H3) | `retrostone1` | Untested, built by CI; built-in screen (composite) compile-tested only |
| Raspberry Pi 2 (and Pi 3 / Zero 2 W in 32-bit mode) | `rpi2` | Built by CI; reported working on a Pi 3 after a `config.txt` change, fixed in 0.1.4 (issue #6) |
| Raspberry Pi 3 / Zero 2 W (64-bit) | `rpi3_64` | Untested, built by CI |
| Adafruit PiGRRL 2 (Pi 2 or 3, 2.8" PiTFT) | `rpi2`, `rpi3_64` + a `config.txt` block | Untested ([docs/boards/pigrrl2.md](docs/boards/pigrrl2.md)) |
| Raspberry Pi 4 / 400 / CM4 | `rpi4_64` | Untested, built by CI |
| Raspberry Pi 5 / 500 | `rpi5_64` | Untested, built by CI |
| Orange Pi PC / PC Plus (H3) | `orangepi_h3_pc` | Untested, built by CI |
| Orange Pi One / Lite (H3) | `orangepi_h3_one` | Untested, built by CI |
| Orange Pi 5 (RK3588S) | `orangepi5` | Untested, built by CI |

The single-board computer images are built automatically by CI, and are mostly untested on the boards: they
are HDMI boxes for USB/Bluetooth pads. Please open an issue with your results! Details in [docs/boards.md](docs/boards.md);
adding a board takes one folder and a `board.ini` profile ([docs/porting.md](docs/porting.md)).

## Install

1. Download the image for your board from the official [**Releases**](https://github.com/PaddleStroke/RetroStoneOS/releases), or, for a RetroStone2 with this fork's features, from [**this fork's Releases**](https://github.com/KurdtNervanna/RetroStoneOS/releases).
2. Flash it to a microSD card of 2 GB or more (4 GB for the Orange Pi 5) with [balenaEtcher](https://etcher.balena.io/) or [Rufus](https://rufus.ie/).
3. Copy your games into `RETROSTONE/roms/<system>/`, from the PC (the drive appears right after flashing), from a USB stick, or over WiFi later.
4. Boot. The first start prepares the SD card and asks for your language, then the menu appears.

Later versions install from the console itself (Settings > System update); no reflashing needed.

## Build from source

RetroStoneOS is a [Buildroot](https://buildroot.org/) external tree. On Linux (or WSL2):

```sh
wget https://buildroot.org/downloads/buildroot-2026.02.3.tar.xz && tar xf buildroot-2026.02.3.tar.xz
cd buildroot-2026.02.3
make BR2_EXTERNAL=/path/to/RetroStoneOS/buildroot-external retrostone2_defconfig   # or rpi4_64_defconfig, ...
make
# -> output/images/sdcard.img
```

The RetroStone games build from a [RetroStone VC](https://github.com/PaddleStroke/RetroStoneVC) checkout next to
this one (`../RetroStoneVC`; or set `BR2_PACKAGE_RSOS_VC_GAMES=n`, docs/vc-games.md). The menu
program also builds and tests on a PC: `cd frontend && make check`. Details: [docs/build.md](docs/build.md).

## Documentation

| | |
|---|---|
| [build.md](docs/build.md) | Building, the SD layout, A/B slots, boot time, the release build |
| [boards.md](docs/boards.md) · [porting.md](docs/porting.md) | Supported boards; adding a board |
| [cores.md](docs/cores.md) | Emulators and their versions, BIOS files, ROM folders, performance |
| [efficiency.md](docs/efficiency.md) | What was made faster or lighter, how it was measured, how to undo it |
| [ui-design.md](docs/ui-design.md) | The menu, themes, settings |
| [host-design.md](docs/host-design.md) | The libretro game host (hotkeys, fast-forward, screenshots, game switcher) |
| [input-design.md](docs/input-design.md) | Controls, remaps, rumble |
| [display-design.md](docs/display-design.md) | LCD/HDMI switching and scaling |
| [rom-transfer.md](docs/rom-transfer.md) | USB, web page and Windows share |
| [updates.md](docs/updates.md) | Signed system updates (`.rsu` packages, keys) |
| [power.md](docs/power.md) | Battery, charging, shutdown |
| [FORK.md](FORK.md) | What this fork changes, what the official project has taken over, what comes next |
| [native-games.md](docs/native-games.md) · [ports/README.md](ports/README.md) | Ports: native games, HDMI switching, N64 pad layouts; building a port |
| [store-ports.md](docs/store-ports.md) · [store-design.md](docs/store-design.md) | The game store: ports made from your own ROM |
| [movies.md](docs/movies.md) | Movies: which videos play, the buttons, a HandBrake preset |
| [streaming.md](docs/streaming.md) | Steam streaming: games from a PC, the buttons, what has been tried |
| [bluetooth-audio.md](docs/bluetooth-audio.md) | Bluetooth headphones (A2DP): routing, pairing, what to measure |
| [pro-storage.md](docs/pro-storage.md) | RetroStone2 Pro: eMMC and M.2 storage, starter card; game covers, multi-disc games, memory speed |
| [translating.md](docs/translating.md) | Adding or fixing a translation |
| [homebrew.md](docs/homebrew.md) | The bundled games and their licences |
| [vc-games.md](docs/vc-games.md) | The RetroStone system: 8BCraft's own games (RetroStone VC) |
| [ci.md](docs/ci.md) | CI, releases and the repository secrets |
| [hardware-pinmap.md](docs/hardware-pinmap.md) · [kernel-patches.md](docs/kernel-patches.md) · [graphics-driver.md](docs/graphics-driver.md) | RetroStone2 hardware, kernel and graphics driver patches |
| [bringup.md](docs/bringup.md) | Hardware test script ([bring-up logs](docs/bringup-logs/)) |
| [hardware/](hardware/) | RetroStone2 schematic, PCB and Gerber files; RetroStone1 schematic and PCB |
| [CONVENTIONS.md](docs/CONVENTIONS.md) · [requirements.md](docs/requirements.md) · [review/](docs/review/) | Project conventions, requirements and reviews |

## License

The RetroStoneOS code is under the [MIT License](LICENSE). Bundled third-party components keep their own licences (the
Linux kernel and U-Boot under GPL-2.0, the emulator cores under various licences including some non-commercial ones,
the Carbon/gbz35 theme art under CC BY-NC-SA, and the RetroStone games under MIT (code) and CC BY-NC-SA 4.0 (art,
music, levels)). See [LICENSE](LICENSE) for the details, and each release's
`legal-info` archive for the full sources and licence texts. The hardware files in `hardware/` (RetroStone2 and
RetroStone1) are open hardware under the [CERN-OHL-P-2.0](hardware/LICENSE.txt) (see [hardware/README.md](hardware/README.md)).

**The images are free, for non-commercial use.** RetroStoneOS is a free download and is not sold with any hardware.
Its images include non-commercial emulator cores (snes9x2005/2010, PicoDrive, MAME 2003-Plus, FBNeo) and CC BY-NC-SA
theme art, so an image must not be sold, and must not be preloaded on hardware that is sold (a console, an SD card
or a kit). Sharing the images for free is fine.

## Credits

- The RetroStone2 handheld: **Pierre-Louis Boyer / 8BCraft**.
- The [libretro](https://www.libretro.com/) core authors, [Buildroot](https://buildroot.org/), the
  [linux-sunxi](https://linux-sunxi.org/) community and the mainline kernel developers.
- Olimex, for the original A20 HDMI audio driver work.
- Themes: rxbrad (gbz35) and Rookervik (Carbon, RetroPie).
- Antonio Niño Díaz for µCity, and the Freedoom project (see [docs/homebrew.md](docs/homebrew.md)).
