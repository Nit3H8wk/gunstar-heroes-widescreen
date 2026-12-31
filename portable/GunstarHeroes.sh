#!/usr/bin/env bash
# Start Gunstar Heroes with the widescreen mod (16:9, Enhanced Widescreen).
# Use this script or GunstarHeroes.sh; both set the bundled SDL3 library and
# the portable viewer settings. Do not run GunstarHeroes.bin directly: without
# these settings it falls back to the machine-wide viewer configuration, which
# may be Extended Backgrounds (sprites beside the picture are then not drawn).
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

export LD_LIBRARY_PATH="$DIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

# Keep viewer settings and saves inside the portable folder.
export SEGARECOMP_VIEWER_SETTINGS="$DIR/config/viewer-settings.cfg"
export SEGARECOMP_SAVE_DIR="$DIR/saves"

# Widescreen mod identity and its presentation defaults.
PATCH_ID="491aaca475625ccec508b0a1b91864936f8db98a4a7277688e7ddd7fee53a344"
BUILD_ID="9b7f1ef51b2a92847592713c6749392ac6db455c63d2343df2cd89de20c52070"
export SEGARECOMP_SAVE_VARIANT="$PATCH_ID"
export SEGARECOMP_PATCH_ID="$PATCH_ID"
export SEGARECOMP_PATCH_WIDESCREEN="enhanced_gameplay"
export SEGARECOMP_PATCH_SIDE_STYLE="raw"
export SEGARECOMP_PATCH_OPTIONS="dither_blending=checkerboard"
export SEGARECOMP_PROFILE_ID="$BUILD_ID"
export SEGARECOMP_ROM_SHA256="$BUILD_ID"
export SEGARECOMP_GENESIS_REGION="usa"

exec "$DIR/GunstarHeroes.bin" "$@"
