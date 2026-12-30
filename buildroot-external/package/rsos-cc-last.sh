#!/bin/sh
# rsos-cc-last.sh <compiler> <arguments>: runs the compiler with the options
# in $RSOS_CC_LAST after everything else, so they win over the ones an
# emulator's own Makefile sets (GCC uses the last -O it is given).
# package/libretro-common.mk, rsos-libretro-last; docs/efficiency.md.
cc=$1
shift
# shellcheck disable=SC2086 # several options in one variable
case "$cc" in
*++*) exec $cc "$@" $RSOS_CC_LAST $RSOS_CXX_LAST ;;
*) exec $cc "$@" $RSOS_CC_LAST ;;
esac
