#!/usr/bin/env bash
set -euo pipefail

# Installs a Wine build produced by ./build.sh. Run this *after* build.sh.
#
# Installing into /usr/local needs root, but `make install` still has to run
# winebuild (which shells out to llvm-dlltool/lld) to generate import libs.
# Those tools are keg-only Homebrew formulae not on root's PATH, so a plain
# `sudo make install` fails with "winebuild: cannot find the 'dlltool' tool".
# We therefore build the toolchain PATH here and hand it to make via
# `sudo env PATH=...`, which preserves it instead of resetting to root's default.

# Must match the version that build.sh built. Override with:
#   WINE_VERSION=11.0 ./install.sh
WINE_VERSION="${WINE_VERSION:-11.0}"
SRC_DIR="wine-${WINE_VERSION}"

# Run from the directory this script lives in, so it works when invoked
# from anywhere.
cd "$(dirname "$0")"

if [ ! -d "$SRC_DIR" ]; then
  echo "Source directory $SRC_DIR not found. Run ./build.sh first." >&2
  exit 1
fi

# Prepend the same keg-only Homebrew tools that build.sh relies on, so the
# import-lib generation done during `make install` can find them.
if command -v brew >/dev/null 2>&1; then
  for formula in bison llvm lld; do
    prefix="$(brew --prefix "$formula" 2>/dev/null || true)"
    if [ -n "$prefix" ] && [ -d "$prefix/bin" ]; then
      export PATH="$prefix/bin:$PATH"
    fi
  done
fi

cd "$SRC_DIR"

echo "Installing wine-${WINE_VERSION} (you may be prompted for your password)..."
sudo env PATH="$PATH" make install

echo "Done. Try: wine --version"
