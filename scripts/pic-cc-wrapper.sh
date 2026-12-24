#!/bin/sh
# Compiler wrapper used while building the helper's dependencies: every static
# archive must be position-independent so it can also be linked into FFmpeg's
# shared libav*/libsw* libraries.
set -eu
name=$(basename "$0")
case "$name" in
    cc|gcc|g++|c++|clang|clang++) ;;
    *) name=gcc ;;
esac
real="/usr/bin/$name"
if [ ! -x "$real" ]; then
    real="/usr/bin/gcc"
fi
exec "$real" -fPIC "$@"
