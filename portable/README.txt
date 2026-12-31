Gunstar Heroes (USA) - portable folder for the widescreen mod (Linux x86-64)
===========================================================================

This folder contains the launchers and the viewer settings. It does NOT contain
the game program or the game image: the game program includes the game image,
which is not distributed here. You need your own legally dumped copy of
Gunstar Heroes (USA) for the Sega Genesis / Mega Drive.

1. Put your ROM at the repository folder, in "roms":
       <repository folder>/roms/Gunstar Heroes (USA).md
   Its SHA-256 must be
       f177810ce614be21c1a9214c0ca4d8f8d357b04a497c02fae185e4b2f97b6b87
   (or use another path:  ROM="/path/to/image" ../build.sh)

2. From the repository folder run:
       ./build.sh
   It checks the ROM, builds the game program and writes it here as
   GunstarHeroes.bin (and puts libSDL3.so.0 in lib/).

3. Run the game:
       ./GunstarHeroes.sh        (or: ./GunstarHeroes)

Both launchers set the bundled SDL3 library and the portable viewer settings
(16:9, Enhanced Widescreen, Raw side style, checkerboard dither blending) and
start GunstarHeroes.bin. Do not start GunstarHeroes.bin directly: without the
launcher it uses the machine-wide viewer settings, which may be "Extended
Backgrounds". In that mode the background is wide but sprites stop at the
original picture edge.

Files:
    GunstarHeroes.sh            Launcher script
    GunstarHeroes               The same launcher (for file managers)
    GunstarHeroes.bin           The game program, made by ../build.sh (not in git)
    lib/libSDL3.so.0            SDL3 runtime, copied by ../build.sh (not in git)
    config/viewer-settings.cfg  Widescreen configuration (16:9, Enhanced Widescreen)
    licenses/                   License notices of included third-party parts
    saves/                      Game saves and save states

Controls (keyboard, player 1):
    Arrow keys  D-pad
    Z / X / C   A / B / C
    Return      Start
    Esc         Pause menu (Widescreen, Save State, Rewind, Video, Controls, Audio)
    F11         Fullscreen
    F12         Save screenshot (PNG)
    F5 / F8     Quick save / quick load
    F7          Rewind

Widescreen:
    The mod starts in Enhanced Widescreen, 16:9, Raw side presentation with
    checkerboard dither blending. Change it in the pause menu under
    Video & Display. The mod supports up to 2:1.

    If sprites beside the picture look cut, check that the pause menu shows
    "Enhanced Widescreen". "Extended Backgrounds" does not draw sprites beside
    the original picture.

    The mod also adds a pause menu (over the game's own pause) with stage
    select, weapons, status bar style and rumble, and title-screen stage
    choice (C on title).
