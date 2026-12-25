#!/bin/sh
# Video Test (docs/video-test.md): plays every clip of video-test/ with the
# A20 video engine and the small ones in software too, on the built-in screen,
# and writes "Video Test results.txt" next to this script. Your own files can
# be added to video-test/ (the first 20 s of each are played).
OUT="$PWD/Video Test results.txt"
LOG=/tmp/video-test.log
say() { echo "$*" | tee -a "$OUT"; }

: > "$OUT" || exit 1
say "RetroStoneOS video test, $(date)"
sed -n 's/^RSOS_VERSION=/version: /p' /etc/rsos/version.env >> "$OUT"
say "kernel: $(uname -r)"

for s in /sys/class/drm/card*-HDMI*/status; do
	if [ "$(cat "$s" 2>/dev/null)" = connected ]; then
		say "STOPPED: HDMI is plugged in. This test is for the built-in screen: unplug HDMI and start it again."
		sync
		exit 1
	fi
done

modprobe sunxi-cedrus 2>> "$OUT"
n=0
while [ ! -e /dev/media0 ] && [ $n -lt 20 ]; do usleep 100000; n=$((n + 1)); done
if [ -e /dev/media0 ] && [ -e /dev/video0 ]; then
	say "video engine: found"
else
	say "video engine: NOT FOUND (no /dev/media0 or /dev/video0)"
fi
say "memory bus / memory / CPU clocks:"
mount | grep -q debugfs || mount -t debugfs none /sys/kernel/debug 2>/dev/null
grep -E "^ *(mbus|pll-ddr-base|pll-ddr-other|cpu|gpu|ve) " /sys/kernel/debug/clk/clk_summary 2>/dev/null |
	awk '{print "  " $1 " " $5}' >> "$OUT"
say ""
sync

cpu() { awk '/^cpu /{print $2+$3+$4+$7+$8, $2+$3+$4+$5+$6+$7+$8; exit}' /proc/stat; }

# play LABEL HWDEC FILE
play() {
	set -- "$1" "$2" "$3" $(cpu)
	timeout 45 mpv --no-config --fs --vo=gpu --gpu-context=drm --profile=fast \
		--hwdec="$2" --gpu-hwdec-interop=drmprime-overlay \
		--ao=alsa --length=20 --osc=no --msg-level=all=info,vd=v,vo=v \
		--term-status-msg='STAT drops=${frame-drop-count} decoder-drops=${decoder-frame-drop-count} decoder=${hwdec-current} avsync=${avsync}' \
		"$3" > $LOG 2>&1
	rc=$?
	c=$(cpu)
	busy=$(( (${c% *} - $4) * 100 / (${c#* } - $5 + 1) ))
	st=$(tr '\r' '\n' < $LOG | grep -a "STAT drops" | tail -n 1 | sed 's/.*STAT //')
	say "$1 ${3##*/}: exit=$rc cpu=$busy% ${st:-no picture was played}"
	if [ $rc != 0 ] || [ -z "$st" ]; then
		grep -aiE "error|fail|v4l2|hwdec|could not" $LOG | grep -av STAT | tail -n 15 | sed 's/^/    /' >> "$OUT"
	fi
	sync
}

# decode as fast as possible, nothing shown: the limit of the video engine
speed() {
	timeout 60 ffmpeg -nostdin -hide_banner -hwaccel drm -hwaccel_output_format drm_prime \
		-i "$1" -an -f null - > $LOG 2>&1
	rc=$?
	f=$(tr '\r' '\n' < $LOG | grep -a "fps=" | tail -n 1 | sed 's/.*\(fps= *[0-9.]*\).*/\1/')
	say "decode only ${1##*/}: exit=$rc ${f:-no result}"
	sync
}

for f in video-test/*; do
	[ -f "$f" ] || continue
	play "HARDWARE" drm "$f"
done
say ""
for f in video-test/*480p30*.mkv video-test/*720p30*.mkv; do
	[ -f "$f" ] && play "SOFTWARE" no "$f"
done
say ""
for f in video-test/*h264*.mkv; do
	[ -f "$f" ] && speed "$f"
done
say ""
say "kernel messages:"
dmesg | grep -iE "cedrus|video-codec|1c0e000|cma:|sun4i-drm|backend" | tail -n 30 >> "$OUT"
say "finished"
sync
exit 0
