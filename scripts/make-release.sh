#!/usr/bin/env bash
# Make the RecompLauncher-ready release file:
#
#     dist/GunstarHeroes-Widescreen-v<version>-Linux-x64.tar.gz
#
# The tar.gz holds everything Easy Setup needs: recomplauncher.json, the
# GunstarHeroes program (setup + start), the widescreen mod package and map,
# the segarecomp command-line program with the runtime sources it compiles,
# SDL3 headers and runtime, the viewer settings and the license notices.
# It holds NO ROM and NO built game program: the player brings the ROM, and
# Easy Setup builds the game on their computer.
#
# Needs (on this machine):
#   - the segarecomp CLI: set SEGARECOMP_BIN and SEGARECOMP_SRC, or let this
#     script clone and build segarecomp in .cache/ (same as build.sh)
#   - SDL3: pkg-config sdl3, or SDL3_INCLUDE / SDL3_LIB
#
# Usage: ./scripts/make-release.sh [version]      (default version: 0.1.2)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${1:-0.1.2}"
NAME="GunstarHeroes-Widescreen-v$VERSION-Linux-x64"
CACHE="$ROOT/.cache"
JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)}"
# The segarecomp version this release was made and tested with.
SEG_COMMIT="183288cdfecd25a32648fbe2096af69279d975d1"

say() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# ---- 1. segarecomp CLI and source tree --------------------------------------
SEG="${SEGARECOMP_BIN:-}"
SRC="${SEGARECOMP_SRC:-}"
if [ -z "$SEG" ] || [ -z "$SRC" ]; then
  SRC="${SRC:-$CACHE/segarecomp}"
  if [ ! -d "$SRC/.git" ] && [ ! -d "$SRC/platforms" ]; then
    say "cloning segarecomp (https://github.com/marinocg/segarecomp)"
    git clone https://github.com/marinocg/segarecomp "$SRC"
  fi
  if [ -z "$SEG" ]; then
    SEG="$CACHE/segarecomp-build/apps/segarecomp/segarecomp"
    if [ ! -x "$SEG" ]; then
      git -C "$SRC" checkout --quiet "$SEG_COMMIT" 2>/dev/null || say "note: commit $SEG_COMMIT not found, using the current segarecomp source"
      say "building segarecomp (first time only, takes a few minutes)"
      cmake -S "$SRC" -B "$CACHE/segarecomp-build" -G Ninja -DCMAKE_BUILD_TYPE=Release
      cmake --build "$CACHE/segarecomp-build" --target segarecomp --parallel "$JOBS"
    fi
  fi
fi
[ -x "$SEG" ] || die "segarecomp program not found at: $SEG"
for d in platforms/genesis platforms/sdk libs third_party; do
  [ -d "$SRC/$d" ] || die "segarecomp source tree is missing $d (set SEGARECOMP_SRC)"
done

# ---- 2. SDL3 headers, library and license -----------------------------------
SDL3_INC="${SDL3_INCLUDE:-}"
SDL3_LIB="${SDL3_LIB:-}"
if [ -z "$SDL3_INC" ] || [ -z "$SDL3_LIB" ]; then
  if command -v pkg-config >/dev/null 2>&1 && pkg-config --exists sdl3 2>/dev/null; then
    SDL3_INC="${SDL3_INC:-$(pkg-config --variable=includedir sdl3)}"
    SDL3_LIB="${SDL3_LIB:-$(pkg-config --variable=libdir sdl3)}"
  fi
fi
if [ -z "$SDL3_INC" ]; then
  for d in /usr/local/include /usr/include; do
    if [ -f "$d/SDL3/SDL.h" ]; then SDL3_INC="$d"; break; fi
  done
fi
if [ -z "$SDL3_LIB" ]; then
  for d in /usr/local/lib /usr/lib /usr/lib/x86_64-linux-gnu; do
    if [ -f "$d/libSDL3.so.0" ] || [ -f "$d/libSDL3.so" ]; then SDL3_LIB="$d"; break; fi
  done
fi
[ -n "$SDL3_INC" ] && [ -f "$SDL3_INC/SDL3/SDL.h" ] || die "SDL3 headers not found (need SDL3/SDL.h)"
[ -n "$SDL3_LIB" ] && { [ -f "$SDL3_LIB/libSDL3.so.0" ] || [ -f "$SDL3_LIB/libSDL3.so" ]; } || die "SDL3 library not found (need libSDL3.so.0)"
SDL3_REAL="$SDL3_LIB/libSDL3.so.0"
[ -f "$SDL3_REAL" ] || SDL3_REAL="$SDL3_LIB/libSDL3.so"

# ---- 3. Stage the release folder --------------------------------------------
STAGE_ROOT="$ROOT/build/release"
STAGE="$STAGE_ROOT/$NAME"
rm -rf "$STAGE"
mkdir -p "$STAGE" "$ROOT/dist"

say "staging $NAME"
cp "$ROOT/portable/GunstarHeroes" "$STAGE/GunstarHeroes"
chmod +x "$STAGE/GunstarHeroes"
cp "$ROOT/recomplauncher.json" "$STAGE/recomplauncher.json"
cp -R "$ROOT/portable/config" "$STAGE/config"
cp -R "$ROOT/portable/licenses" "$STAGE/licenses"
cp -R "$ROOT/packages" "$STAGE/packages"
cp -R "$ROOT/maps" "$STAGE/maps"
cp "$ROOT/README.md" "$ROOT/LICENSE" "$STAGE/"

mkdir -p "$STAGE/tools/segarecomp-src/platforms" "$STAGE/tools/sdl3/include" "$STAGE/tools/sdl3/lib"
cp "$SEG" "$STAGE/tools/segarecomp"
chmod +x "$STAGE/tools/segarecomp"
cp -R "$SRC/platforms/genesis" "$SRC/platforms/sdk" "$STAGE/tools/segarecomp-src/platforms/"
cp -R "$SRC/libs" "$SRC/third_party" "$STAGE/tools/segarecomp-src/"
[ -f "$SRC/LICENSE" ] && cp "$SRC/LICENSE" "$STAGE/tools/segarecomp-src/LICENSE"
[ -f "$SRC/README.md" ] && cp "$SRC/README.md" "$STAGE/tools/segarecomp-src/README.md"
# Keep the source tree free of any build leftovers.
find "$STAGE/tools/segarecomp-src" -name 'CMakeFiles' -prune -exec rm -rf {} + 2>/dev/null || true

cp -R "$SDL3_INC/SDL3" "$STAGE/tools/sdl3/include/SDL3"
cp -L "$SDL3_REAL" "$STAGE/tools/sdl3/lib/$(basename "$SDL3_REAL")"
[ "$(basename "$SDL3_REAL")" = "libSDL3.so.0" ] || ln -sf "$(basename "$SDL3_REAL")" "$STAGE/tools/sdl3/lib/libSDL3.so.0"
ln -sf libSDL3.so.0 "$STAGE/tools/sdl3/lib/libSDL3.so"

# ---- 4. Pack -----------------------------------------------------------------
OUT="$ROOT/dist/$NAME.tar.gz"
tar -czf "$OUT" -C "$STAGE_ROOT" "$NAME"
say "done"
printf '  %s\n' "$OUT"
printf '  size:    %s bytes\n' "$(stat -c %s "$OUT")"
printf '  SHA-256: %s\n' "$(sha256sum -- "$OUT" | cut -d' ' -f1)"
