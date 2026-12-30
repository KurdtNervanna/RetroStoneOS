#!/bin/sh
# Starts the finished image on a PC: the real zImage and the real sdcard.img, on QEMU's Allwinner R40 board, a close
# relative of the A20 (boot-qemu.dts). It shows that the kernel starts on two Cortex-A7 cores, finds the SD card, mounts
# the system and does the first start (the data partition is made and grown). It cannot show the screen, sound, WiFi,
# buttons, clocks or the boot loader: QEMU has none of the A20's.
#   sh buildroot-external/board/retrostone2/tests/boot-qemu-test.sh [seconds] [images folder]
# Needs qemu-system-arm, qemu-img and a finished build. Nothing is written to the image. The log is kept for comparing
# two versions (diff): $RSOS_QEMU_BOOT_DIR/log, default ~/rsos/qemu-boot.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
T=${1:-90}
I=${2:-$HOME/rsos/output/images}
W=${RSOS_QEMU_BOOT_DIR:-$HOME/rsos/qemu-boot}
DTC=$I/../host/bin/dtc
[ -x "$DTC" ] || DTC=dtc
qemu-system-arm -M help | grep -q '^bpim2u ' || { echo "boot-qemu-test: needs qemu-system-arm 8.1 or later (board bpim2u)"; exit 1; }
mkdir -p "$W" || exit 1
rm -f "$W/sd.qcow2"
"$DTC" -q -I dts -O dtb -o "$W/board.dtb" "$HERE/boot-qemu.dts" || exit 1
qemu-img create -q -f qcow2 -b "$(readlink -f "$I/sdcard.img")" -F raw "$W/sd.qcow2" 2G || exit 1
# nowatchdog: unloading a kernel module clears 200,000 TLB entries one by one: a moment on the A20, 40 s in QEMU
timeout "$T" qemu-system-arm -M bpim2u -nographic -no-reboot -nic none -kernel "$I/zImage" -dtb "$W/board.dtb" \
	-drive "if=sd,file=$W/sd.qcow2,format=qcow2" -append "console=ttyS0,115200 earlycon root=/dev/mmcblk0p2 \
rootfstype=ext4 rootwait ro panic=10 consoleblank=0 nowatchdog rcupdate.rcu_cpu_stall_suppress=1 rsos.slot=a" \
	< /dev/null 2>&1 | tr -d '\r' > "$W/log"
bad=0
seen() {
	if grep -q "$2" "$W/log"; then echo "ok: $1"; else echo "FAILED: $1"; bad=1; fi
}
seen "two processor cores" "Brought up 1 node, 2 CPUs"
seen "the SD card and its partitions" "mmcblk0: p1 p2 p3"
seen "the system is mounted" "Mounted root (ext4 filesystem)"
seen "init runs" "Run /sbin/init as init process"
seen "first start: the data partition is made" "exFAT created"
seen "first start: the folders are written (more seconds on a slow PC)" "folder layout written"
if grep -E "Kernel panic|Internal error|Oops|BUG:|Unable to handle" "$W/log"; then bad=1; fi
[ $bad = 0 ] && echo "boot-qemu-test: OK"
exit $bad
