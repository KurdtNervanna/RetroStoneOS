#!/bin/sh
# core-compare.sh <folder with new emulators> [games per system] [frames]
#
# Compares new emulator files with the installed ones on the console, on the
# games that are there: speed (frames per second, as fast as possible, no
# picture or sound output), processor time, memory, and whether the new one
# continues from a state the installed one saved. Writes nothing to the card
# or the M.2: work files, saves and states are in /run (memory) and start
# empty. docs/efficiency.md, "Test on the console".
#
#   scp -r new root@<console>:/run/new ; scp core-compare.sh root@<console>:/run/
#   ssh root@<console> sh /run/core-compare.sh /run/new
#
# ONLY="fceumm gambatte" limits it to these emulators. Each game runs once
# unmeasured (so that everything is in memory), then old, new, new, old: a
# console that gets slower or faster on the way does not favour either one.
# "noise" is the larger difference between two runs of the same emulator.
#
# Close the game that is running first. The 3D emulators (N64) need the
# screen: use the menu's own benchmark for them (docs/efficiency.md).
new=${1:?folder with the new *_libretro.so files}
per=${2:-2}
frames=${3:-1200}
: "${CORES:=/usr/lib/libretro}" "${RUN:=/usr/bin/rsos-frontend --run}" "${ROMS:=/data/roms /run/rsos/media/m2/roms}"
: "${BIOS:=/data/bios}" "${W:=/run/core-compare}" "${TIME:=busybox time -v}" "${ONLY:=}"
# the new emulators' default options, when the folder has them (new/coreopts)
ship=
[ -d "$new/coreopts" ] && ship="--coreopts-ship $new/coreopts"
mkdir -p "$W"

governors=
finish() {
	for g in $governors; do echo "${g#*=}" > "${g%%=*}"; done
	rm -rf "$W"
}
trap finish EXIT
trap 'exit 1' INT TERM HUP
for g in /sys/devices/system/cpu/cpufreq/policy*/scaling_governor; do
	[ -w "$g" ] && governors="$governors $g=$(cat "$g")" && echo performance > "$g"
done

systems() { # <core file>: the ROM folders it plays
	case "$1" in
	fceumm*) echo nes fds ;;
	snes9x*) echo snes ;;
	gambatte*) echo gb gbc ;;
	gpsp*) echo gba ;;
	pcsx_rearmed*) echo psx ;;
	picodrive*) echo megadrive segacd sega32x mastersystem gamegear ;;
	mame2003*) echo arcade ;;
	fbneo*) echo fbneo neogeo ;;
	cap32*) echo amstradcpc ;;
	bluemsx*) echo msx ;;
	gearsystem* | smsplus*) echo mastersystem gamegear ;;
	stella*) echo atari2600 ;;
	fuse*) echo zxspectrum ;;
	vice*) echo c64 ;;
	mednafen_pce*) echo pcengine ;;
	mednafen_supergrafx*) echo supergrafx ;;
	esac
}

games() { # <system>: $per games, spread over the whole list
	for r in $ROMS; do
		[ -d "$r/$1" ] && find "$r/$1" -maxdepth 2 -type f \
			! -name '.*' ! -name '*.txt' ! -name '*.xml' ! -name '*.png' ! -name '*.jpg' ! -name '*.srm' \
			! -name '*.sav' ! -name '*.state*' ! -name '*.sub' ! -name '*.ccd' ! -path "$r/$1/media/*" ! -path "$r/$1/images/*"
	done | sort | while IFS= read -r f; do
		# a disc's data file: its .cue stands for it
		case "$f" in *.bin | *.img) [ -f "${f%.*}.cue" ] && continue ;; esac
		echo "$f"
	done | awk -v p="$per" '{ l[NR] = $0 } END { if (p > NR) p = NR; for (i = 0; i < p; i++) print l[int((i + 0.5) * NR / p) + 1] }'
}

run() { # <core> <system> <game> <frames> <options...>: "<seconds> <processor seconds> <peak KB>", or "failed"
	_c=$1 _s=$2 _g=$3 _f=$4
	shift 4
	$TIME $RUN --core "$_c" --rom "$_g" --system "$_s" --headless --frames "$_f" --no-governor --bios "$BIOS" \
		--saves "$W/saves" --states "$W/states" --tmp "$W/tmp" "$@" > "$W/log" 2>&1 < /dev/null || { echo failed; return 1; }
	awk '/Elapsed/ { sub(/.*\): */, ""); gsub(/[hm] */, ":"); n = split($0, t, ":"); s = 0; for (i = 1; i <= n; i++) s = s * 60 + t[i] }
		/User time|System time/ { u += $NF } /Maximum resident/ { m = $NF } END { printf "%.2f %.2f %d\n", s, u, m }' "$W/log"
}

fresh() { rm -rf "$W/saves" "$W/states" "$W/tmp"; mkdir -p "$W/saves" "$W/states" "$W/tmp"; }

printf '%-15s %-30s %7s %7s %7s %6s  %13s  %13s  %s\n' emulator game "old fps" "new fps" change noise "cpu ms/frame" "memory MB" "old state"
for n in "$new"/*_libretro.so; do
	c=${n##*/}
	[ -f "$CORES/$c" ] || continue
	case " ${ONLY:-${c%_libretro.so}} " in *" ${c%_libretro.so} "*) ;; *) continue ;; esac
	for s in $(systems "$c"); do
		games "$s" > "$W/list"
		while IFS= read -r g <&3; do
			fresh; run "$CORES/$c" "$s" "$g" 300 --no-autosave > /dev/null
			fresh; o1=$(run "$CORES/$c" "$s" "$g" "$frames" --no-autosave)
			# shellcheck disable=SC2086 # two words or none
			{ fresh; x1=$(run "$n" "$s" "$g" "$frames" --no-autosave $ship)
			fresh; x2=$(run "$n" "$s" "$g" "$frames" --no-autosave $ship); }
			fresh; o2=$(run "$CORES/$c" "$s" "$g" "$frames" --no-autosave)
			fresh
			st=-
			if run "$CORES/$c" "$s" "$g" 300 --autosave > /dev/null; then
				# shellcheck disable=SC2086
				run "$n" "$s" "$g" 60 --no-autosave --load-state auto $ship > /dev/null
				if grep -q 'load state .*: ok' "$W/log"; then st=loads; elif grep -q 'load state' "$W/log"; then st=REFUSED; fi
			fi
			b=${g##*/}
			echo "$o1 $o2 $x1 $x2" | awk -v c="${c%_libretro.so}" -v g="$(printf %.30s "$b")" -v st="$st" -v f="$frames" '
				function d(a, b) { return (a > b) ? (a / b - 1) * 100 : (b / a - 1) * 100 }
				/failed/ || $1 * $4 * $7 * $10 == 0 { printf "%-15s %-30s %s\n", c, g, "FAILED: " $0; next }
				{ o = 2 * f / ($1 + $4); x = 2 * f / ($7 + $10); z = d($1, $4); if (d($7, $10) > z) z = d($7, $10)
				printf "%-15s %-30s %7.1f %7.1f %+6.1f%% %5.1f%%  %5.2f -> %4.2f  %5.1f -> %4.1f  %s\n", c, g, o, x, (x / o - 1) * 100, z,
					($2 + $5) * 500 / f, ($8 + $11) * 500 / f, $3 / 1024, $9 / 1024, st }'
		done 3< "$W/list"
	done
done
