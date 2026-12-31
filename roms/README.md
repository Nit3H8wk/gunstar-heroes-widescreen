# Put your ROM here

Save your own legally dumped copy of **Gunstar Heroes (USA)** for the Sega
Genesis / Mega Drive in this folder with exactly this name:

```text
Gunstar Heroes (USA).md
```

The full path is then:

```text
<repository folder>/roms/Gunstar Heroes (USA).md
```

## Check your file

The image must be the USA release with this SHA-256:

```text
f177810ce614be21c1a9214c0ca4d8f8d357b04a497c02fae185e4b2f97b6b87
```

From the repository folder, run:

```sh
sha256sum "roms/Gunstar Heroes (USA).md"
```

The printed value must match the line above. Any other region or revision will
not work, and `../build.sh` will refuse it.

With RecompLauncher Easy Setup you do not copy the ROM here: Easy Setup asks
for it and checks it when you set the game up (see the main `README.md`).

## Other file names and places

The name above is only the default. You can keep your image anywhere and pass
its path to the build script:

```sh
ROM="/path/to/my image.md" ./build.sh
```

## No ROM in this repository

ROM files are not part of this repository and are not distributed with it
(`.gitignore` excludes everything in this folder except this README). Do not
commit a ROM file. Get the game from a legal source and dump it yourself.
