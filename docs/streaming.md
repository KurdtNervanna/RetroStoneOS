# Steam streaming (experiment)

Branch `streaming`, not part of any release. It answers one question: can the RetroStone2 play games that run on a PC,
through Steam's own Remote Play, with nothing installed on the PC but Steam?

**Status (2026-12-29): it works.** First streams on the RetroStone2 Pro from a PC with nothing but Steam. There is no menu
entry yet; it is a program for the command line.

## First test

RetroStoneOS 0.1.6.35 on the console, network cable (100 Mbit), Big Picture at 640x400 (the PC's screen is 16:10), H.264 made
by the PC's graphics card, decoded by the A20's video engine:

| | |
|---|---|
| finding the PC, pairing with a 4-digit code | at the first try |
| first picture | 1.2 s after the start |
| pictures | 60 a second; of 1,409 received 1,401 shown, 7 skipped (at the start), 0 lost |
| from the network to the screen | 22 ms on average (decoding 5, waiting for the screen 17) |
| network | 2.6 ms, 4.5 Mbit/s |
| sound | 36 to 39 ms buffered, no packet lost |
| buttons | the built-in ones arrive as an Xbox controller |
| processor | 75 % idle; 13 % of the memory |

`modprobe sunxi-cedrus` is needed before the start (the movie player does it too). A screenshot of the console does not show the
video engine's picture; `--dump` keeps what was received.

## What is here

| File | Task |
|---|---|
| `frontend/src/stream/steam.c` | finds PCs with Steam, pairs with one (the console shows a code, you type it into Steam), asks for a stream |
| `frontend/src/stream/picture.c` | the picture: H.264, decoded by the A20's video engine; a late picture is skipped, never queued |
| `frontend/src/stream/sound.c` | the sound: Opus or plain samples, to the speaker, HDMI or headphones |
| `frontend/src/stream/pads.c` | the console's controllers, as Xbox pads by position |
| `frontend/src/stream/stream.c` | the program: screen, buttons, numbers |
| `frontend/stream.mk` | how it is built (`make rsos-stream IHSLIB=...`; not part of `make all`) |

It speaks Steam's protocol through [ihslib](https://github.com/mariotaku/ihslib) (LGPLv3), as a shared library of its
own that can be replaced. The video engine needs the kernel part and the FFmpeg patch of the movie player.

## Use

    rsos-stream find            which PCs run Steam
    rsos-stream pair PC         shows a code to type into Steam
    rsos-stream play PC         Big Picture ("desktop" or a game's number after it: that)

Select + Start leaves, Select + X is the Steam button, Select + Y shows the numbers.

## Still to do

* a real game, by hand: how it feels, how it sounds; Wi-Fi; Bluetooth headphones; HDMI;
* the program should load the video engine's module itself;
* leaving: Steam stays in Big Picture on the PC;
* a menu entry with the list of PCs;
* ihslib and Opus as packages of the image.
