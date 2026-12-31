# Gunstar Heroes Widescreen for Linux

A native Linux x86-64 build of **Gunstar Heroes (USA)** with the widescreen mod
from [segarecomp-patches](https://github.com/marinocg/segarecomp-patches) and a
fix for actors that were cut at the edge of the original picture.

This repository holds **no game data**. It does not include the game image or
the game program. You supply your own legally dumped cartridge image, and the
build script makes the game program on your computer.

![No ROM included](https://img.shields.io/badge/ROM-not%20included-red)

## What you need

- A Linux x86-64 computer.
- Your own legally dumped copy of **Gunstar Heroes (USA)** for the Sega Genesis /
  Mega Drive (`.md`, `.bin` or `.gen`).
- A C/C++ compiler, CMake, Ninja, git and SDL3:
  - Ubuntu / Debian: `sudo apt install build-essential cmake ninja-build git pkg-config libsdl3-dev`
  - If your distribution does not have SDL3 yet, install SDL3 from
    <https://github.com/libsdl-org/SDL> or your distribution's package.
    The build needs the SDL3 headers (`SDL3/SDL.h`) and `libSDL3.so`.

## RecompLauncher Easy Setup (release download)

Each GitHub release has one file for Linux x86-64:

```text
GunstarHeroes-Widescreen-v0.1.2-Linux-x64.tar.gz
```

It holds `recomplauncher.json`, the `GunstarHeroes` program, the mod package,
the recompilation map and the build tools (segarecomp, SDL3). It holds **no
ROM** and **no built game**: the game is built from your own ROM.

1. In RecompLauncher, add the repository as a recomp:
   `https://github.com/Nit3H8wk/gunstar-heroes-widescreen` (or install the
   release file by hand where your launcher looks for it).
2. Press **Set Up** (Easy Setup). Pick your **Gunstar Heroes (USA)** ROM
   (`.md`, `.bin` or `.gen`). The file is checked: the USA ROM is 1 MiB with
   CRC32 `b813cf0d` and SHA-256 `f177810c…`.
3. Easy Setup builds the game with the widescreen mod. This takes about one
   minute on a fast PC, longer on a Steam Deck. It needs a C compiler (`cc`,
   GCC or Clang) on your computer. On Ubuntu / Debian:
   `sudo apt install gcc`.
4. Press **Play**. The game starts in Enhanced Widescreen, 16:9.

Your ROM stays where it is. The built game goes to the game's data folder
(`recompdata/GunstarHeroes.bin`), and saves go to `recompdata/saves/`.

This project is not listed on recomplauncher.com yet. To make it appear in the
launcher's catalog, the repository owner can submit it there.

The release file is made from this repository with
`./scripts/make-release.sh 0.1.2`.

## Where to put the ROM file

Put your ROM in the `roms` folder of this repository with this name:

```text
roms/Gunstar Heroes (USA).md
```

The file must be the **USA** release. Its SHA-256 must be:

```text
f177810ce614be21c1a9214c0ca4d8f8d357b04a497c02fae185e4b2f97b6b87
```

Check it with:

```sh
sha256sum "roms/Gunstar Heroes (USA).md"
```

If your image is in another place, give its path instead:

```sh
ROM="/path/to/my dump.md" ./build.sh
```

No other region or revision works. `build.sh` stops with a message if the file
is missing or its SHA-256 is different.

## Build and run

```sh
git clone https://github.com/Nit3H8wk/gunstar-heroes-widescreen
cd gunstar-heroes-widescreen

# 1. Put your ROM here (see above):
#    roms/Gunstar Heroes (USA).md

# 2. Build the game program (first run also builds segarecomp, takes a few minutes)
./build.sh

# 3. Play
./portable/GunstarHeroes.sh
```

`build.sh` does these steps:

1. Checks the SHA-256 of your ROM image.
2. Clones [segarecomp](https://github.com/marinocg/segarecomp) to `.cache/` and
   builds its command-line program (first run only).
3. Builds the patched game program with the mod package in `packages/`, your
   ROM and the byte-free recompilation map in `maps/`.
4. Copies the program to `portable/GunstarHeroes.bin` and SDL3 to
   `portable/lib/`.

You can also use `./portable/GunstarHeroes` instead of `./portable/GunstarHeroes.sh`.
Both set the portable settings and start the game in Enhanced Widescreen, 16:9.
`portable/GunstarHeroes` is also the program in the release file: with
`--prepare --game=<ROM>` it builds the game for RecompLauncher Easy Setup, and
without arguments it starts the game.

## Widescreen mode

- The mod starts in **Enhanced Widescreen (Level 3)**, 16:9, Raw side style.
  In this mode the game also draws sprites that sit beside the original
  320-pixel picture.
- **Extended Backgrounds (Level 2)** only widens the background. Sprites stop at
  the original picture edge, so parts of enemies can look cut. If you see that,
  open the pause menu (Esc) and set **Video & Display > Widescreen** to
  **Enhanced Widescreen**.

## What this version fixes

The base package (`segarecomp-patches` 0.1.1) widens the area where shots and
loose pieces stay alive to 96 pixels beside the picture. But 13 object handlers
in the game still removed their own object when it left the original 320-pixel
picture. This repository adds 13 ROM edits (26 byte changes) that give those
handlers the same 96-pixel window. Enemies, shots and effects now stay alive in
the wide margin.

- Package identity: `491aaca475625ccec508b0a1b91864936f8db98a4a7277688e7ddd7fee53a344`
- Mod source and the 89 ROM edits: [`mod/`](mod/)
- Built mod package: [`packages/gunstar-heroes-widescreen-cull.segapatch`](packages/)
- Development notes and test details: [`PROGRESS.md`](PROGRESS.md)

## What is in this repository

| Path | What it is |
|---|---|
| `README.md` | This file |
| `build.sh` | Builds the game program from your ROM and the mod package |
| `roms/README.md` | Where the ROM file goes (no ROM is stored here) |
| `mod/` | Widescreen mod source: native provider, guest routine and typed ROM edits |
| `packages/` | Prebuilt mod package (no game data) |
| `maps/` | Byte-free recompilation map for this exact cartridge image |
| `portable/` | Launchers, viewer settings, license notices and the place for the built program |
| `recomplauncher.json` | RecompLauncher Easy Setup manifest (also at the top of each release file) |
| `scripts/make-release.sh` | Makes the release tar.gz for RecompLauncher |
| `PROGRESS.md` | Work log: what was done, how it was checked, open items |
| `LICENSE` | License of the mod source (MPL-2.0) |

## Credits

- [marinocg/segarecomp](https://github.com/marinocg/segarecomp) — the static
  recompiler and Genesis runtime that runs the game on Linux.
- [marinocg/segarecomp-patches](https://github.com/marinocg/segarecomp-patches) —
  the Gunstar Heroes widescreen mod (`mod/`) and the recompilation map (`maps/`).
  The mod package author metadata is "segarecomp-patches contributors".
- SDL3 (<https://github.com/libsdl-org/SDL>) — window, input, audio and rendering.
- ymfm — YM2612 FM sound core (BSD-3-Clause).
- Silkscreen font — (SIL Open Font License), used by the viewer.
- The cull fix in `mod/edits/widescreen.edits` is a change on top of the
  upstream package.

Gunstar Heroes is a trademark and copyright of SEGA. This repository contains no
game code, graphics, sound or ROM data. You must own a legal copy of the game.

## License

The mod source and repository text are under the Mozilla Public License 2.0
(see [`LICENSE`](LICENSE)). License notices for included third-party parts are
in [`portable/licenses/`](portable/licenses/).
