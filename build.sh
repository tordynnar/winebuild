#!/usr/bin/env bash
set -euo pipefail

# Wine version to build. Override with: WINE_VERSION=11.0 ./build.sh
# This targets stable "X.0" releases, which WineHQ serves from a directory
# named after the version itself (e.g. source/11.0/wine-11.0.tar.xz).
WINE_VERSION="${WINE_VERSION:-11.0}"

SRC_DIR="wine-${WINE_VERSION}"
TARBALL="wine-${WINE_VERSION}.tar.xz"
URL="https://dl.winehq.org/wine/source/${WINE_VERSION}/${TARBALL}"

# Run from the directory this script lives in, so it works when invoked
# from anywhere.
cd "$(dirname "$0")"

# Several build tools that Wine needs are keg-only Homebrew formulae on macOS,
# so they aren't on PATH by default. Prepend them if present:
#   - bison:  macOS ships 2.3, Wine needs 3.0+ to generate its parsers.
#   - llvm:   provides clang + llvm-dlltool for aarch64 PE cross-compilation.
#   - lld:    provides ld.lld, the PE linker used for the cross build.
if command -v brew >/dev/null 2>&1; then
  for formula in bison llvm lld; do
    prefix="$(brew --prefix "$formula" 2>/dev/null || true)"
    if [ -n "$prefix" ] && [ -d "$prefix/bin" ]; then
      export PATH="$prefix/bin:$PATH"
    fi
  done
fi

# Download the source tarball only if we don't already have it.
if [ ! -f "$TARBALL" ]; then
  echo "Downloading $URL"
  curl -LO "$URL"
else
  echo "Tarball $TARBALL already present, skipping download."
fi

# Extract only if the source directory isn't already present.
if [ ! -d "$SRC_DIR" ]; then
  echo "Extracting $TARBALL"
  tar -xf "$TARBALL"
else
  echo "Source directory $SRC_DIR already present, skipping extraction."
fi

cd "$SRC_DIR"

./configure \
  --without-alsa \
  --without-capi \
  --without-coreaudio \
  --without-cups \
  --without-dbus \
  --without-ffmpeg \
  --without-fontconfig \
  --without-freetype \
  --without-gettext \
  --without-gnutls \
  --without-gphoto \
  --without-gssapi \
  --without-gstreamer \
  --without-hwloc \
  --without-inotify \
  --without-krb5 \
  --without-netapi \
  --without-opencl \
  --without-opengl \
  --without-oss \
  --without-pcap \
  --without-pcsclite \
  --without-pulse \
  --without-sane \
  --without-sdl \
  --without-udev \
  --without-unwind \
  --without-usb \
  --without-v4l2 \
  --without-vulkan \
  --without-wayland \
  --without-x \
  --without-xcomposite \
  --without-xcursor \
  --without-xfixes \
  --without-xinerama \
  --without-xinput \
  --without-xinput2 \
  --without-xrandr \
  --without-xrender \
  --without-xshape \
  --without-xshm \
  --without-xxf86vm \
  --disable-win16 \
  --disable-tests

make -j"$(getconf _NPROCESSORS_ONLN)"
