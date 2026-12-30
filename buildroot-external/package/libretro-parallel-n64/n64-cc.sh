#!/bin/sh
# n64-cc.sh <compiler> <arguments>: runs the compiler with the options in
# $RSOS_CC_LAST after everything else, as package/rsos-cc-last.sh does, plus
# $RSOS_CC_REST for every file outside mupen64plus-core/.
#
# $RSOS_CC_REST is the compact (Thumb-2) code. mupen64plus-core/ must stay
# normal ARM code: the game code that the recompiler writes at run time calls
# into it with a plain "bl", which cannot switch between the two.
# libretro-parallel-n64.mk; docs/efficiency.md, "Nintendo 64: more speed".
cc=$1
shift
rest=$RSOS_CC_REST
for a in "$@"; do
	case "$a" in
	mupen64plus-core/*.c | mupen64plus-core/*.cpp | mupen64plus-core/*.S) rest= ;;
	esac
done
# shellcheck disable=SC2086 # several options in one variable
case "$cc" in
*++*) exec $cc "$@" $RSOS_CC_LAST $rest $RSOS_CXX_LAST ;;
*) exec $cc "$@" $RSOS_CC_LAST $rest ;;
esac
