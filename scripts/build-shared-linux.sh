#!/usr/bin/env bash
# Build shared-library FFmpeg using the dependency workspace prepared by
# markus-perl/ffmpeg-build-script for the static build.
#
# The helper builds all external codec libraries as PIC static archives. The
# hybrid shared build links those archives into FFmpeg's own libav*.so files,
# so only the libav/libsw libraries are shipped as shared objects.
#
# Usage: build-shared-linux.sh <ffmpeg-build-script-dir> <output-dir>
set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <ffmpeg-build-script-dir> <output-dir>" >&2
    exit 1
fi

HELPER_DIR=$(cd "$1" && pwd)
mkdir -p "$2"
OUT_DIR=$(cd "$2" && pwd)
WORKSPACE="$HELPER_DIR/workspace"

if [ ! -d "$WORKSPACE/lib/pkgconfig" ]; then
    echo "missing helper workspace: $WORKSPACE" >&2
    exit 1
fi
if ! command -v patchelf >/dev/null 2>&1; then
    echo "patchelf is required" >&2
    exit 1
fi

CONFIG_LOG=$(find "$HELPER_DIR/packages" -maxdepth 4 -type f -path '*/ffbuild/config.log' -print -quit)
if [ -z "$CONFIG_LOG" ]; then
    echo "could not find the static build's ffbuild/config.log under $HELPER_DIR/packages" >&2
    exit 1
fi

FFMPEG_ARCHIVE="${FFMPEG_ARCHIVE:-$HELPER_DIR/packages/FFmpeg-snapshot.tar.bz2}"
if [ ! -f "$FFMPEG_ARCHIVE" ]; then
    FFMPEG_ARCHIVE=$(find "$HELPER_DIR/packages" -maxdepth 1 -type f -name 'FFmpeg-*.tar.*' -print -quit)
fi
if [ -z "$FFMPEG_ARCHIVE" ] || [ ! -f "$FFMPEG_ARCHIVE" ]; then
    echo "could not find the cached FFmpeg source archive under $HELPER_DIR/packages" >&2
    exit 1
fi

# Recover the exact configure flags used by the static build from the first
# line of config.log, then adapt them for a hybrid shared build.
mapfile -d '' -t STATIC_ARGS < <(python3 - "$CONFIG_LOG" <<'PY'
import shlex
import sys

with open(sys.argv[1], encoding="utf-8", errors="replace") as f:
    line = f.readline().rstrip("\n")

prefix = "# ./configure "
if not line.startswith(prefix):
    sys.exit(f"unexpected config.log first line: {line[:120]!r}")

for arg in shlex.split(line[len(prefix):]):
    sys.stdout.write(arg + "\0")
PY
)

CONFIGURE_ARGS=()
for arg in "${STATIC_ARGS[@]}"; do
    case "$arg" in
        --prefix=*)
            CONFIGURE_ARGS+=("--prefix=/opt/ffmpeg")
            ;;
        --disable-shared|--enable-static|--extra-ldexeflags=*)
            ;;
        *)
            CONFIGURE_ARGS+=("$arg")
            ;;
    esac
done
CONFIGURE_ARGS+=(--enable-shared --disable-static --enable-pic --disable-doc)

export PATH="$WORKSPACE/bin:$PATH"
MULTIARCH=$(cc -print-multiarch 2>/dev/null || true)
export PKG_CONFIG_PATH="$WORKSPACE/lib/pkgconfig"
if [ -n "$MULTIARCH" ]; then
    export PKG_CONFIG_PATH="$PKG_CONFIG_PATH:/usr/local/lib/$MULTIARCH/pkgconfig:/usr/lib/$MULTIARCH/pkgconfig"
fi
export PKG_CONFIG_PATH="$PKG_CONFIG_PATH:/usr/local/lib/pkgconfig:/usr/local/share/pkgconfig:/usr/lib/pkgconfig:/usr/share/pkgconfig:/usr/lib64/pkgconfig"

BUILD_ROOT="${SHARED_BUILD_DIR:-$HELPER_DIR/shared-build}"
STAGE_ROOT="$BUILD_ROOT/destdir"
rm -rf "$BUILD_ROOT"
mkdir -p "$BUILD_ROOT/src"
tar -xf "$FFMPEG_ARCHIVE" -C "$BUILD_ROOT/src" --strip-components=1

cd "$BUILD_ROOT/src"
echo "Configuring shared FFmpeg ($FFMPEG_ARCHIVE)"
printf '  %q\n' "${CONFIGURE_ARGS[@]}"
./configure "${CONFIGURE_ARGS[@]}"
make -j "${JOBS:-$(nproc)}"
make install DESTDIR="$STAGE_ROOT"

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"
cp -a "$STAGE_ROOT/opt/ffmpeg/bin" "$OUT_DIR/bin"
cp -a "$STAGE_ROOT/opt/ffmpeg/lib" "$OUT_DIR/lib"
rm -rf "$OUT_DIR/lib/pkgconfig"
find "$OUT_DIR/lib" -maxdepth 1 -type f -name '*.a' -delete

# Make the installed tree relocatable: executables find ../lib and shared
# libraries find their siblings in the same directory.
for binary in ffmpeg ffprobe ffplay; do
    if [ -f "$OUT_DIR/bin/$binary" ]; then
        patchelf --set-rpath '$ORIGIN/../lib' "$OUT_DIR/bin/$binary"
    fi
done
for library in "$OUT_DIR"/lib/*.so*; do
    [ -e "$library" ] || continue
    [ -L "$library" ] && continue
    patchelf --set-rpath '$ORIGIN' "$library"
done

if [ "${KEEP_SHARED_BUILD:-0}" != "1" ]; then
    rm -rf "$BUILD_ROOT"
fi
