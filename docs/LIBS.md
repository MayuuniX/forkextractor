# FORKEXTRACTOR — Libraries / Dependencies

Binary:
  /usr/local/bin/forkextractor    ELF 64-bit x86-64 PIE, not stripped

Runtime:
  /lib64/ld-linux-x86-64.so.2

Direct dynamic libraries:
  libSDL2-2.0.so.0
  libSDL2_ttf-2.0.so.0
  libc.so.6

Indirect (via SDL2):
  libX11, libXext, libwayland-client, libwayland-cursor, libwayland-egl,
  libxkbcommon, libpthread, libm, libdl

Build (source not available):
  gcc -O2 -o forkextractor forkextractor.c $(pkg-config --cflags --libs sdl2 SDL2_ttf)
