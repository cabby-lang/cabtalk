#!/bin/sh
# What Cabtalk's tests need, on Arch: Cabby's build (with SDL 3 for gui),
# a font, Python (a pretend Gemini).
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 ttf-dejavu procps-ng python
