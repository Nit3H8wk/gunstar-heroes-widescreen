# Gunstar Heroes widescreen — progress

Date: 2026-12-31
Project: native Linux Gunstar Heroes (USA) with the widescreen mod (segarecomp + segarecomp-patches), portable folder `GunstarHeroes-Linux-x86_64/`.

## Result

- Done: sprites in the wide side margins (up to 96 pixels beside the picture) are now kept and drawn.
- Done: the "missing right arm" report was traced to the viewer mode "Extended Backgrounds" (Level 2), which never draws sprites beside the native 320-pixel picture. The portable folder now always starts in "Enhanced Widescreen" (Level 3).
- Done: the portable folder starts in Enhanced Widescreen no matter which of its two launcher files is used.
- Not done: no human play-through from title to credits. Verification was scripted (see "How it was checked").

## Files and identities

| Item | Path | Identity / SHA-256 |
|---|---|---|
| Mod source edits (63 committed + 26 new = 89 ROM edits; the 26 new ones are the 13 handler cull checks) | `work/segarecomp-patches/patches/genesis/gunstar-heroes/widescreen/edits/widescreen.edits` | uncommitted change |
| Mod source README | `work/segarecomp-patches/patches/genesis/gunstar-heroes/widescreen/README.md` | uncommitted change ("Things beside the picture" paragraph) |
| Mod source provider | `work/segarecomp-patches/patches/genesis/gunstar-heroes/widescreen/src/{provider.c,kit.h,raster.asm}` | unchanged this round |
| Patched package with the cull fix | `work/out/gunstar-heroes-widescreen-cull.segapatch` | package identity `491aaca475625ccec508b0a1b91864936f8db98a4a7277688e7ddd7fee53a344`, file sha256 `9b65a377f7cb4677c6f03bfb992c6df3d0e3769ee7f91633ea1ad752657b3001` |
| Patched game program | `work/out/gunstar-build-cull/game` | sha256 `8de13db48cb1670121a4f99d6909fda3268134aa98f0b7e787ac7388a5afe62a` |
| Portable game program | `GunstarHeroes-Linux-x86_64/GunstarHeroes.bin` | same sha256 `8de13db4…` |
| Portable launchers | `GunstarHeroes-Linux-x86_64/GunstarHeroes`, `GunstarHeroes-Linux-x86_64/GunstarHeroes.sh` | same script (set env, start `GunstarHeroes.bin`) |
| Portable settings | `GunstarHeroes-Linux-x86_64/config/viewer-settings.cfg` | 16:9, Enhanced Widescreen, Raw, checkerboard dither, fullscreen |
| Machine-wide viewer settings | `~/.local/share/Segarecomp/library/viewer-settings.cfg` | changed to Enhanced Widescreen + Raw (outside the project folder) |
| Old package (before the cull fix) | `work/out/gunstar-heroes-widescreen.segapatch` | identity `455a49bfd739879905cf43b44b621c15f0e880cdf01d1ff5e1b46fde2d6662b4` |
| Seam test build (real package + frame capture flag) | `work/out/gunstar-build-seam/game` | used with `/tmp/gs/go.sh` |
| Build logs | `work/out/build.log`, `build-cull.log`, `build-seam.log`, `build-dev.log` | — |

Note: `mod.toml` and `package.json` still say version `0.1.1`. The `0.1.1` entry in `package.json` and the README status line now record the cull package (`package_sha256` `9b65a377…`, size 81428, identity `491aaca…`); the version string was not bumped. Bump it and repack before sending the package upstream.

## What was done

### 1. Cull fix in the mod (rom edits)

Problem: objects that leave the original 320-pixel picture are removed by the game. The base package (`0.1.1`, committed) already widened the loose-object window (shots, sparks, pieces) to 96 pixels beside the picture (`x - 0x20 <= 0x200` at `0x18c2a/2e`, `0x1ac40/44`, `0x1ac9e/a2`), moved the stage spawn check from `0x140` to `0x198` (`0x1ad10`), and moved the side-entry constants 88 pixels further out (`0x33bc0` and others).

Remaining problem: 13 object handlers still removed their own object when its x left the original 320-pixel picture (`x - 0x80 > 0x140`, i.e. raw x outside 128..448).

Change in `edits/widescreen.edits` (26 new edits: 13 pairs; 63 before, 89 in total, uncommitted):

- Each of the 13 handlers now tests `x - 0x20 > 0x200`, the same 32..544 window as a loose object (96 pixels beside the picture). The y test is unchanged.
- Sites: `0x18cae/b2`, `0x18d80/84`, `0x18e30/34`, `0x18e78/7c`, `0x18f26/2a`, `0x18ffc/19000`, `0x191e8/ec`, `0x19274/78`, `0x19592/96`, `0x195f8/fc`, `0x19948/4c`, `0x199fa/fe`, `0x19bce/d2` (each pair = `subi.w #$80 -> #$20` then `cmpi.w #$140 -> #$200`).
- This holds at 4:3 too, as with the base package's loose-object window.

The SAT builder in the game (`0x1c32`, `0x1ee2`, `0x1f50`, `0x2010`, `0x20d6`, `0x226a`, helper `0x1fe0`) already has no 320-pixel cull; it only hides a piece when its raw X is 512 or more (native x >= 384). It was not changed. The host `vdp_render.c` already draws Level 3 margin sprites (sprite row select, row build with 398 columns, compose at the side columns); it was not changed.

README paragraph "Things beside the picture" updated to mention the 13 handlers.

### 2. Diagnosis of "culling is still an issue"

User screenshots showed the gray tree-top soldier (object type `0xc4`, handler `0x2a3c4`, state `0xc`, sprite list `0xdfa3e`, h-flip, four pieces k0..k3) with its right arm cut exactly at native x = 320.

Findings:

- In real stage-1 play at the same camera (camera 87, soldier at native x ≈ 311), the cull build draws all four pieces, including the right arm in the right margin.
- Rendered with the machine-wide viewer settings (which had `video.widescreen=extended_backgrounds`, side style `comfort`, fullscreen), the same frame cuts the right arm at native x = 320, exactly like the user's screenshots. Extended Backgrounds extends the planes only; sprites stay inside the native picture.
- Cause: the user's game was started in a way that used the machine-wide viewer settings, not the portable `GunstarHeroes.sh`. The second screenshot was taken 2 minutes after the launcher change, from the game session that was already running with the old settings.
- User confirmed: "i needed to change it to enhanced mode 3".

### 3. Portable folder and settings changes

- Renamed the game program to `GunstarHeroes.bin`.
- `GunstarHeroes` is now a launcher script (same as `GunstarHeroes.sh`): sets `LD_LIBRARY_PATH`, `SEGARECOMP_VIEWER_SETTINGS` to the portable config, `SEGARECOMP_SAVE_DIR`, the patch identity `491aaca…`, `SEGARECOMP_PATCH_WIDESCREEN=enhanced_gameplay`, `SEGARECOMP_PATCH_SIDE_STYLE=raw`, `SEGARECOMP_PATCH_OPTIONS=dither_blending=checkerboard`, and starts `GunstarHeroes.bin`.
- `README.txt`: run instruction and file list updated; says not to run `GunstarHeroes.bin` directly.
- `config/viewer-settings.cfg`: `video.fullscreen` set to 1 (the user plays fullscreen), still Enhanced Widescreen / Raw / 16:9 / checkerboard.
- `~/.local/share/Segarecomp/library/viewer-settings.cfg` (machine-wide, used when the binary is started without the launcher): `video.widescreen=extended_backgrounds -> enhanced_gameplay`, `video.widescreen_side_style=comfort -> raw`. Fullscreen setting kept.
- No ROM edits were needed for this part.

## How it was checked

- Built the cull package and the game (`work/out/build-cull.log`, result ok) and copied the binary into the portable folder (sha256 matches).
- Test-frame harness in `/tmp/gs`: `go.sh` (seam build, real package) and `go2.sh` / `direct.sh` (used an earlier dev package with a forced-play hack; that dev package and build are deleted).
- Forced-play frame at camera 87, soldier at native x ≈ 311: all 4 SAT pieces present (k0 at x=340 in the right margin), full soldier visible.
- Same frame with `extended_backgrounds` settings: right arm cut at native 320, matching the user's screenshots.
- Real play through the game's own front end on the real seam build (Start pressed every 40 frames): reached state `0x38`, stage 0 "PINK'S STAGE", HUD with portrait and VITALITY 100, camera moves; a margin sprite (enemy at native x ≈ 346..355) is drawn at the right edge of a play frame.
- `./GunstarHeroes` started with dummy video/audio drivers: the game runs, the mod loads with package identity `491aaca…`, no mod faults, and the machine-wide settings file is not touched.

## Not verified

- No hand play-through from title to credits with the final build.
- No check of the physical display, gamepad, or other game modes (2-player).
- The user has not yet reported back after restarting with the new settings.

## Cleanup

- Deleted: `/tmp/devpkg`, `work/out/gunstar-dev`, `work/out/dev.segapatch`.
- `/tmp/gs/go2.sh` and `/tmp/gs/direct.sh` point to the deleted dev build; only `go.sh` (seam build) is usable now.
- Kept: `/tmp/gs` frames, RAM dumps and scripts (`go.sh`, pad scripts, `settings.cfg`, `lib.cfg`, `cmp.png`, `u2.png`).

## GitHub publication

Public repository: <https://github.com/Nit3H8wk/gunstar-heroes-widescreen> (staging copy in `github/`).

- No game data: no ROM and no game program (the program embeds the ROM).
- Contents: `mod/` (mod source with the cull fix), `packages/gunstar-heroes-widescreen-cull.segapatch`, `maps/` (byte-free recompilation map), `portable/` (launchers, settings, license notices; program built by the user), `build.sh`, `README.md`, `roms/README.md`, `PROGRESS.md`, `LICENSE` (MPL-2.0).
- ROM instructions: the user puts a legally dumped USA image at `roms/Gunstar Heroes (USA).md` (SHA-256 `f177810c…`), or sets `ROM=<path>`. `build.sh` checks the digest, clones and builds segarecomp (pinned commit `183288c…`), builds the program with the package and the map, and copies it to `portable/GunstarHeroes.bin`.
- Credits in `README.md`: marinocg/segarecomp, marinocg/segarecomp-patches (mod and map), SDL3, ymfm, Silkscreen font; Gunstar Heroes is a trademark of SEGA.
- `build.sh` builds with `segarecomp build --rom ... --runtime-dir <segarecomp>/platforms/genesis --recompilation-map maps/usa.map.json --native-package packages/...segapatch --native-identity 491aaca... --sdl3-include ... --sdl3-lib ...`.
- Tested locally with the existing segarecomp build and the local ROM: the script produced `portable/GunstarHeroes.bin` (25731176 bytes, SHA-256 `47764c75659ebfb62e7bb7c7446c00c1452ecbea4dd4d777d5c7c836d9ffcd10`; different hash from the local build `8de13db4…`, same size, likely from build paths in the generated code). A 6-second headless start of that program loaded the mod with identity `491aaca…` and no faults. Not tested: the first-run `git clone` and CMake build of segarecomp inside `build.sh` (the test used the existing build through `SEGARECOMP_BIN`/`SEGARECOMP_SRC`).

## Open items

- Bump the mod version (0.1.2) and repack the package, then update `package.json`, `mod/README.md`, the package file name and the identity in `build.sh`, the portable launchers and `README.md` if the package goes upstream.
- Commit the modified files in `work/segarecomp-patches` when ready.
- Ask the user to confirm the arm shows after a fresh start with `./GunstarHeroes.sh`.

## RecompLauncher Easy Setup release

Goal: a GitHub release that hooks into RecompLauncher's Easy Setup, so a player picks their own ROM there and the launcher builds and starts the game.

Rules used (read from RecompLauncher 0.95.0-beta.3 strings, its JSON schema at <https://recomplauncher.com/schema/recomplauncher.json>, and `docs/DEVELOPERS.md` + `docs/ADD-SUPPORT.md` in <https://github.com/elripalda/RecompLauncher>):

- The launcher installs straight from GitHub releases and reads `recomplauncher.json` at the top of the release file. For a game input, `sha256` is not checked; `dumps` (`name`, `size`, `crc32`) gives the "Matches the verified ..." badge. A build step is `prepare` (same program as `start`), with `prepare.done`; a wrong picked file is refused with `wrong-input <id> <reason>` and exit code != 0.
- One program does both jobs: `GunstarHeroes` (in `portable/` and at the top of the release) runs `--prepare --game=<ROM>` to build, and runs the built game without arguments. `start.program` and `prepare.program` are both `["GunstarHeroes"]`, `prepare.args` = `["--prepare", "--game={input:game}"]`, `prepare.done` = `["{data}/GunstarHeroes.bin"]`, `start.opens` = `"game"`, `saves` = `["{data}/saves/"]`, input `game` takes `.md`, `.bin`, `.gen` with the USA dump (`size` 1048576, `crc32` `b813cf0d`).
- `scripts/make-release.sh` builds `dist/GunstarHeroes-Widescreen-v<version>-Linux-x64.tar.gz`: `recomplauncher.json`, `GunstarHeroes`, `config/`, `licenses/`, `packages/`, `maps/`, `README.md`, `LICENSE`, `tools/segarecomp` (CLI), `tools/segarecomp-src/` (`platforms/genesis`, `platforms/sdk`, `libs`, `third_party`; needed by the build), `tools/sdl3/include/SDL3` and `tools/sdl3/lib/libSDL3.so.0`. No ROM and no built program.
- The player's only extra need is a C compiler (`cc`). The script prints a clear line if it is missing, and `wrong-input game ...` if the ROM SHA-256 is not `f177810c...`.
- The build uses the segarecomp version pinned in `build.sh` (`183288c...`); SDL3 is the system one (3.4.22).

Tests (local, Linux x86-64):

- `recomplauncher.json` passes the official JSON schema (jsonschema, 0 errors).
- `make-release.sh` made `dist/GunstarHeroes-Widescreen-v0.1.2-Linux-x64.tar.gz` (11264013 bytes, SHA-256 `6a572964b044fef36c1f45443cdf366b4771d27f2f6e34e14db59c0e56196ed3`); archive contains no ROM and no `GunstarHeroes.bin`.
- Extracted with `tar` and ran `RECOMPLAUNCHER_DATA=<dir> ./GunstarHeroes --prepare --game="<USA ROM>"`: progress lines, exit 0 in 60 s, wrote `<dir>/GunstarHeroes.bin` (25731176 bytes, SHA-256 `5c27509f1baccffa5f3e45603c7a9695135f2677d3b26ebb0cc5e45be3c49d7d`; differs from the earlier builds, build paths are in the generated code).
- Started it with `RECOMPLAUNCHER_DATA=<dir> ./GunstarHeroes` and dummy SDL video/audio: mod loaded with package identity `491aaca...`, `faulted` false, viewer presented frames for 8 s; viewer settings and saves went to `<dir>`.
- Wrong file (`/etc/hostname`) gives the `wrong-input game ...` line and exit 1; `CC=/nonexistent/cc` gives the "Missing: a C compiler" lines and exit 1; start before setup gives a message and exit 1.

Not verified:

- Not installed through RecompLauncher itself (no click-through of Easy Setup in the launcher window); the launcher was not run.
- No test on a PC without a compiler, or on Steam Deck, or with a real display.
- The repository is not submitted on recomplauncher.com, so the launcher catalog does not show it yet; the user can add the repo or submit it.

Open items:

- Released: tag `v0.1.2`, asset `GunstarHeroes-Widescreen-v0.1.2-Linux-x64.tar.gz` (size 11264013, SHA-256 `6a572964...`), downloaded back and checked. Still open: submit the repo on recomplauncher.com if wanted.
- Consider a GitHub Actions workflow to build the release file (the guide asks for CI-built releases for listing).
