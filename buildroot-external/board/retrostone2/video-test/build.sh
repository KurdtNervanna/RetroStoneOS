#!/bin/bash
# Build the video test image in its own output folder (docs/video-test.md).
# The release build (~/rsos/output) is not touched. Run in WSL.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
ext=$(cd "$here/../../.." && pwd)
O=$HOME/rsos/output-video
clips=$HOME/rsos/video-work/clips
export PATH=$HOME/hostdeps/gnubin:$HOME/hostdeps/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
[ -s "$clips/6-mpeg2-480p30.mkv" ] || bash "$here/make-clips.sh" "$clips"
cd ~/rsos/buildroot-2026.02.3
m() { make O="$O" BR2_EXTERNAL="$ext" RSOS_VC_GAMES_PYTHON="$HOME/hostdeps/bin/python3" "$@"; }
m retrostone2_release_defconfig
{
	cat "$here/buildroot.fragment"
	echo "BR2_PACKAGE_RSOS_VIDEO_TEST_CLIPS=\"$clips\""
	echo 'BR2_RETROSTONE_VERSION="0.1.5.31-video1"'
} >> "$O/.config"
m olddefconfig
for c in FFMPEG MPV RSOS_VIDEO_TEST; do
	grep -q "^BR2_PACKAGE_$c=y" "$O/.config" || { echo "STOP: $c is off"; exit 1; }
done
[ "${1:-}" = config ] || nice -n 10 make O="$O" RSOS_VC_GAMES_PYTHON="$HOME/hostdeps/bin/python3" -j8
