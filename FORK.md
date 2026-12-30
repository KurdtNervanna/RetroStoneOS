# This fork vs. the official RetroStoneOS

This is a fork of the official RetroStoneOS ([PaddleStroke/RetroStoneOS](https://github.com/PaddleStroke/RetroStoneOS)).
The base is the same: the same kernel, the same menu, the same systems. The fork adds things on top, mostly for the
**RetroStone2**, and tries them out first. This page says what is different, what comes next, what the official project
has taken over, and how to switch between the two.

State of 2026-12-30: the newest fork release is **0.1.6.36**, based on the official **0.1.6**. The newest official release
is **0.1.7**. It has things the fork is still missing ([below](#what-the-official-017-has-and-the-fork-does-not-yet));
they come with the next sync.

**Every difference, down to packages, kernel options and patches: [docs/fork-differences.md](docs/fork-differences.md).**

**Which one should I use?** If you want the stable, official system, use the official image. If you want the extra
features below (native N64 ports above all), use the fork. Both run on the same RetroStone2.

## What the fork adds

| Feature | Official 0.1.7 | This fork 0.1.6.36 |
|---|---|---|
| Emulated systems, menu, themes, save states, HDMI switching | yes | yes (same menu; several emulators newer or faster, see below) |
| RetroStone2 Pro: eMMC, M.2 drive, starter card, memory speed ([docs/pro-storage.md](docs/pro-storage.md)) | yes (since 0.1.4) | yes (same code) |
| Bluetooth controllers, keyboards in the menus, controller battery level | yes (since 0.1.5) | yes |
| Bluetooth that finds devices on the RetroStone2, headphones ([docs/bluetooth-audio.md](docs/bluetooth-audio.md)) | yes (since 0.1.6) | yes |
| **Ports** list (Doom, Cave Story and native games in one menu list) | no | yes |
| **Native N64 ports**: Super Mario 64, Ocarina of Time, Majora's Mask, Star Fox 64, Mario Kart 64, GoldenEye 007, Perfect Dark, Smash 64, Earth 64, Rush 2, Wave Race 64 (see [ports/README.md](ports/README.md) for the current status of each) | no | yes: [how to get them](ports/README.md) |
| Native ports follow HDMI live with picture and sound, N64 pad layouts per port, sound over Bluetooth headphones | no | yes |
| **Game store**: Settings > Game store installs a port made from *your own ROM* ([docs/store-ports.md](docs/store-ports.md)) | no | yes |
| **Movies**: a film player in the menu that uses the console's video chip, with posters and descriptions ([docs/movies.md](docs/movies.md)) | no | yes (since 0.1.6.34) |
| **Steam**: play the games of your PC on the console, through Steam's own Remote Play, with nothing extra on the PC ([docs/streaming.md](docs/streaming.md)) | no | yes (since 0.1.6.36) |
| **Faster and lighter**: newer or faster emulators (NES, SNES, N64, Game Boy, Master System, CPC, MSX and others), a leaner kernel, steadier saving ([docs/efficiency.md](docs/efficiency.md)) | no | yes (since 0.1.6.34) |
| **Faster Nintendo 64**: a build of the emulator tuned with real games, and a graphics driver change that native ports and films use too ([docs/efficiency.md](docs/efficiency.md#nintendo-64-more-speed)) | the driver change: yes (since 0.1.7); the emulator build: offered | yes (since 0.1.6.35) |
| *Move games between drives* takes ports along whole, with settings and saves | no (it has no ports) | yes |
| CPU speed setting (1008 / 1056 MHz, with a shutdown-confirmed trial) | no | yes |
| Game covers: title screens, smarter matching, *Choose cover* | basic covers | extended |
| WiFi network chosen from a list; addresses shown next to the switches | offered | yes |
| Controller set-up: known pads, pad types, N64 profile, wizard | basic | extended |
| Over-the-air updates | official releases | this fork's releases (own signing key) |

No game is ever included. Native ports are built on a PC from your own ROM, or made on the console from a ROM you
already have, and they stay on your own SD card.

## What the official 0.1.7 has and the fork does not yet

- **25 more built-in RetroStone games** (63 instead of 38) and the **Amiga** (experimental).
- **Master System**: the D-pad works with the emulators *Gearsystem* and *SMS Plus GX* on a console with an analog stick. In
  the fork it does nothing there; the standard emulator, *PicoDrive*, is not affected.
- **Controllers**: two USB pads are players 1 and 2, a Bluetooth pad that comes back stays the same player, pads can be
  plugged in while the in-game menu is open.
- **Safer saves and updates**: many repairs for a full card, a cut connection, a power cut, renamed and deleted games.
- **Network and lists**: hidden WiFi networks, very long file names, more than 256 folders in a list.
- **Ready images for other boards**: the fork offers one for the RetroStone2 only.

The full list: [docs/fork-differences.md](docs/fork-differences.md#only-in-the-official-017).

## Save states and the fork's emulators

Normal in-game saves work in every version. For save states ("quick saves"):

- States made with 0.1.5.33 load in 0.1.6.34, apart from those of some arcade games.
- Nintendo 64 states made with 0.1.6.34 or later do **not** load in 0.1.5.33 or in the official image.
- 0.1.6.35 and 0.1.6.36 have the same emulator versions as 0.1.6.34.

## What comes next

Work on branches of its own, not part of a release:

| Work | Branch | State |
|---|---|---|
| Video test: measures the console's video chip | [`video-test`](https://github.com/KurdtNervanna/RetroStoneOS/tree/video-test) | done, kept for reference: *Movies* was built from its results |

## What has been offered back to the official project

The fork tries to stay close to the official code. Work that fits the official project is sent there as pull requests,
so the fork has less and less to carry.

| Change | Official PR | Status |
|---|---|---|
| RetroStone2 Pro storage (eMMC, M.2, starter card), game covers, multi-disc games, memory speed | [#12](https://github.com/PaddleStroke/RetroStoneOS/pull/12) | **merged** 2026-10-23 |
| Bluetooth: controller battery and code message, keyboards and mice, headphones (first version) | [#19](https://github.com/PaddleStroke/RetroStoneOS/pull/19) | **merged** 2026-11-23, in 0.1.5 |
| RetroStone2 Bluetooth: its own address, an exact clock, headphone pairing | [#22](https://github.com/PaddleStroke/RetroStoneOS/pull/22) | **merged** 2026-12-23, in 0.1.6 |
| One package, as each part uses the one before it: **Ports** (the launcher, `rsos-gamepad`, six N64 ports, one Ports list, N64 and GameCube pads, HDMI for ports, the game store), **extended covers**, **Movies**, **Steam** | [#14](https://github.com/PaddleStroke/RetroStoneOS/pull/14) | open, on official 0.1.7 since 2026-12-30 |
| The WiFi network from a list, addresses next to the switches | [#66](https://github.com/PaddleStroke/RetroStoneOS/pull/66) | open since 2026-12-30 |
| Faster Nintendo 64, part 1: the graphics driver uses one buffer for many draws | [#61](https://github.com/PaddleStroke/RetroStoneOS/pull/61) | **merged** 2026-12-28, in 0.1.7 |
| Faster Nintendo 64, part 2: the emulator arranged by what real games use, made anew for the official emulator version | [#64](https://github.com/PaddleStroke/RetroStoneOS/pull/64) | open |
| CPU speed | not submitted | fork only for now |
| The rest of *Faster and lighter* | not submitted | stays in the fork |

(#15 and #16 were folded into #14, and #20 into #19: one pull request per feature.)

When something is merged upstream, it leaves this page's "fork only" list and comes to the fork with the next sync.

## Installing, updating and switching

- **Fork builds** are on this repository's [Releases](https://github.com/KurdtNervanna/RetroStoneOS/releases), named like
  `0.1.6 pro-storage build 36`. An installed fork updates over the air from these releases (Settings > System update).
- **Official builds** update from the official releases. The two projects sign their updates with different keys, so an
  installed system only accepts updates from the project it came from.
- **To switch** either way, flash the other project's image to the SD card. Games and saves on the `RETROSTONE`
  partition are normal files: copy them somewhere safe first (Settings > *Back up saves*, or from a PC).
- **Boards:** the fork's extra features target the **RetroStone2** and **RetroStone2 Pro**. Other boards are not
  tested with the fork's additions.

## How the fork is kept in sync

- `main` is a plain copy of the official `main`. Nothing is committed to it.
- Each feature lives on its own branch off `main`, so it can be sent upstream as a pull request.
- `pro-storage` is the branch the fork's releases are built from: all the feature branches merged together.
- The official `main` is merged into `pro-storage` after each official change, so the fork stays on the current
  official base. Last merged: official 0.1.6.
- Most fork-only code is in new files (`ports/`, the store scripts, `docs/store-ports.md`) so it does not collide with
  official changes.

## Reporting problems

If you use a fork build, report problems on [this repository's issues](https://github.com/KurdtNervanna/RetroStoneOS/issues),
so the official maintainer is not asked to support code that is not theirs. If the problem also happens on the official
image, say so and it can go upstream.
