# Video test (experiment)

Branch `video-test`, not part of any release. It answers one question: can the RetroStone2 play video with the A20's
video engine, well enough for a media player (mpv) and later game streaming (Moonlight)?

## What it adds

* **Kernel**: the Cedrus driver (`sunxi-cedrus`, H.264 / MPEG-2 / VP8) as modules that nothing loads at boot
  (`board/retrostone2/video-test/linux.fragment`). Its memory (the 96 MiB pool of `sun7i-a20.dtsi`) was already
  reserved.
* **FFmpeg 6.1** with the V4L2 request decoders of LibreELEC, ported from 6.0 and without udev
  (`board/retrostone2/patches/ffmpeg/`), and **mpv**. The video engine writes tiled NV12, which goes straight to a
  display plane (mpv's `drmprime-overlay`), scaled by the display frontend: the GPU does not touch it.
* **Video Test** in Ports (`package/rsos-video-test`), with generated clips.

## Build

In WSL, in its own output folder (`~/rsos/output-video`; the release build is not touched):

    bash buildroot-external/board/retrostone2/video-test/build.sh

## Run

1. Write the image to a **spare** SD card and start the console with it. HDMI must be unplugged.
2. Start **Ports > Video Test**. It plays each clip with the video engine, two of them in software, then measures
   the decoder alone (black screen). Select + Start stops it.
3. The results are in `roms/native/Video Test results.txt` on the card.

Your own files can be added to `roms/native/video-test/` (the first 20 s of each are played).

## Reading the results

* `decoder=drm`: the video engine was used. `decoder=no`: it fell back to software.
* `cpu`: both cores together (50 % = one core busy).
* `drops`: frames that came too late.
* A line without numbers is a clip that did not play; the messages under it say why.

## Not in the test

The memory bus (MBUS) stays at 300 MHz, whatever the Memory speed setting: U-Boot sets it apart from the DRAM clock.
On a Cubieboard2 with 480 MHz DRAM, going from 300 to 400 MHz raised memory fill from 2.0 to 2.7 GB/s, but 480 MHz
caused stability problems with the SD card (linux-sunxi list, "DRAM controller performance in Allwinner A20", 2013). The results file lists
the clocks.
