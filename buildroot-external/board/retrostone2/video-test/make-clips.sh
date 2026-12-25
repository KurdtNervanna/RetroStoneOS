#!/bin/bash
# Generate the clips of the video test (no third-party footage).
# Usage: make-clips.sh OUTPUT_DIR   (needs ffmpeg with libx264)
set -euo pipefail
out=${1:?output folder}; mkdir -p "$out"
clip() { # name size fps kbit/s video-options...
	local n=$1 s=$2 r=$3 b=$4; shift 4
	ffmpeg -nostdin -v error -y -f lavfi -i "testsrc2=s=$s:r=$r,noise=alls=12:allf=t" -f lavfi -i "sine=f=440:r=48000" \
		-t 15 -pix_fmt yuv420p "$@" -b:v "${b}k" -maxrate "${b}k" -bufsize "${b}k" \
		-c:a aac -b:a 96k "$out/$n.mkv"
}
h=(-c:v libx264 -preset medium -profile:v high)
clip 1-h264-480p30 640x480 30 2000 "${h[@]}"
clip 2-h264-480p60 640x480 60 4000 "${h[@]}"
clip 3-h264-720p30 1280x720 30 5000 "${h[@]}"
clip 4-h264-720p60 1280x720 60 8000 "${h[@]}"
clip 5-h264-1080p30 1920x1080 30 10000 "${h[@]}"
clip 6-mpeg2-480p30 720x480 30 5000 -c:v mpeg2video
ls -la "$out"
