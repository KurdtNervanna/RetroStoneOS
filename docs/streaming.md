# Steam streaming (experiment)

Branch `streaming`, not part of any release. It answers one question: can the RetroStone2 play games that run on a PC,
through Steam's own Remote Play, with nothing installed on the PC but Steam?

**Status (2026-12-24): written and built, not tried with a real PC yet.** There is no menu entry; it is a program for
the command line.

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

* the first real stream: does it connect, how late is the picture, does the sound hold;
* a menu entry with the list of PCs;
* ihslib and Opus as packages of the image.
