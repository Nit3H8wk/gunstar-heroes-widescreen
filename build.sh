#!/usr/bin/env bash
# Build the patched Gunstar Heroes program for this portable folder.
#
# You must give your own legally dumped copy of Gunstar Heroes (USA) for the
# Sega Genesis / Mega Drive. Put it at:
#
#     roms/Gunstar Heroes (USA).md
#
# (or pass another path with ROM=/path/to/image ./build.sh).
#
# The script checks the SHA-256 of the image, gets a segarecomp command-line
# program (clones and builds it on first use), builds the game program with the
# widescreen mod package in packages/ and copies it to portable/GunstarHeroes.bin.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM="${ROM:-$ROOT/roms/Gunstar Heroes (USA).md}"
ROM_SHA="f177810ce614be21c1a9214c0ca4d8f8d357b04a497c02fae185e4b2f97b6b87"
PATCH="$ROOT/packages/gunstar-heroes-widescreen-cull.segapatch"
PATCH_ID="491aaca475625ccec508b0a1b91864936f8db98a4a7277688e7ddd7fee53a344"
MAP="$ROOT/maps/usa.map.json"
CACHE="$ROOT/.cache"
JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)}"
# The segarecomp version this build was made and tested with.
SEG_COMMIT="183288cdfecd25a32648fbe2096af69279d975d1"

say() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# ---- 1. The cartridge image -------------------------------------------------
[ -f "$ROM" ] || die "no cartridge image at: $ROM

Put your own legally dumped Gunstar Heroes (USA) image at:
    $ROOT/roms/Gunstar Heroes (USA).md
or run:  ROM=/path/to/your/image ./build.sh
The image must be the USA Genesis/Mega Drive release with SHA-256:
    $ROM_SHA"

got="$(sha256sum -- "$ROM" | cut -d' ' -f1)"
[ "$got" = "$ROM_SHA" ] || die "wrong cartridge image: $ROM
  SHA-256: $got
  wanted:  $ROM_SHA
This mod works only with the USA Genesis/Mega Drive release named above."

# ---- 2. segarecomp CLI -------------------------------------------------------
SEG="${SEGARECOMP_BIN:-}"
SRC="${SEGARECOMP_SRC:-}"
if [ -z "$SEG" ] || [ -z "$SRC" ]; then
  SRC="$CACHE/segarecomp"
  if [ ! -d "$SRC/.git" ]; then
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
[ -d "$SRC/platforms" ] || die "segarecomp source tree not found at: $SRC (set SEGARECOMP_SRC)"

# ---- 3. SDL3 headers and library --------------------------------------------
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
    if [ -f "$d/libSDL3.so" ]; then SDL3_LIB="$d"; break; fi
  done
fi
[ -n "$SDL3_INC" ] && [ -f "$SDL3_INC/SDL3/SDL.h" ] || die "SDL3 headers not found (need SDL3/SDL.h).
Install SDL3 development files, or set SDL3_INCLUDE=<dir that contains SDL3/>."
[ -n "$SDL3_LIB" ] && { [ -f "$SDL3_LIB/libSDL3.so" ] || [ -f "$SDL3_LIB/libSDL3.so.0" ]; } || die "SDL3 library not found (need libSDL3.so).
Install SDL3, or set SDL3_LIB=<dir that contains libSDL3.so>."

# ---- 4. Build the patched program -------------------------------------------
say "building the game program (takes a few minutes)"
OUT="$ROOT/build/program"
rm -rf "$OUT"
"$SEG" build \
  --rom "$ROM" \
  --output "$OUT" \
  --cc "${CC:-cc}" \
  --runtime-dir "$SRC/platforms/genesis" \
  --recompilation-map "$MAP" \
  --native-package "$PATCH" \
  --native-identity "$PATCH_ID" \
  --sdl3-include "$SDL3_INC" \
  --sdl3-lib "$SDL3_LIB" \
  --jobs "$JOBS"

[ -x "$OUT/game" ] || die "build did not produce $OUT/game"
cp "$OUT/game" "$ROOT/portable/GunstarHeroes.bin"
chmod +x "$ROOT/portable/GunstarHeroes.bin"

# ---- 5. SDL3 runtime beside the program -------------------------------------
mkdir -p "$ROOT/portable/lib"
if [ -f "$SDL3_LIB/libSDL3.so.0" ]; then
  cp "$SDL3_LIB/libSDL3.so.0" "$ROOT/portable/lib/libSDL3.so.0"
elif command -v ldconfig >/dev/null 2>&1; then
  p="$(ldconfig -p 2>/dev/null | awk '/libSDL3\.so\.0 .*x86-64/ {print $NF; exit}')"
  [ -n "$p" ] && cp "$p" "$ROOT/portable/lib/libSDL3.so.0" || true
fi

say "done"
printf '  game program: %s\n' "$ROOT/portable/GunstarHeroes.bin"
printf '  SHA-256:      %s\n' "$(sha256sum -- "$ROOT/portable/GunstarHeroes.bin" | cut -d' ' -f1)"
printf 'Run it with:    %s\n' "$ROOT/portable/GunstarHeroes.sh"
