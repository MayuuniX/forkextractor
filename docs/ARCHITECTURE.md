# FORKEXTRACTOR — Architecture

Binary only. Source not available.

## Binary

  /usr/local/bin/forkextractor    ELF 64-bit x86-64, SDL2 + SDL2_ttf

## Dynamic libraries

  libSDL2-2.0.so.0
  libSDL2_ttf-2.0.so.0
  libc.so.6
  plus transitive X11/Wayland

## GUI

SDL2 + SDL2_ttf. Not GTK, not Qt, not raw Xlib.

## Storage layout (working directory)

  forkstore/
    modules/  routes/  plugins/  engines/  libs/  deps/
    databases/  networks/  packages/
    index.txt
  forkrepo/
    dists/stable/Release
    pool/main/*.deb
    pool/libs/*.so*
    pool/wheels/*.whl

## Version

2.0.1

## MayuuniX Portability Status
⚠️ **Native Linux Only**: No .AppImage generated. Source may be lost. Available only as .deb.
