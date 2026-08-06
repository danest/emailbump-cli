#!/bin/sh
# Email Bump CLI installer — downloads the latest release binary for this
# platform and puts it on your PATH.
#
#   curl -fsSL https://raw.githubusercontent.com/danest/emailbump-cli/main/install.sh | sh
#
# Override the install directory with EMAILBUMP_INSTALL_DIR (default ~/.local/bin).
set -eu

REPO="danest/emailbump-cli"
INSTALL_DIR="${EMAILBUMP_INSTALL_DIR:-$HOME/.local/bin}"

OS="$(uname -s)"
ARCH="$(uname -m)"
# Linux builds are static musl, so they run on any distro regardless of its
# glibc — Alpine and Debian get the same binary.
case "$OS-$ARCH" in
  Darwin-arm64)                TARGET="aarch64-apple-darwin" ;;
  Darwin-x86_64)               TARGET="x86_64-apple-darwin" ;;
  Linux-x86_64 | Linux-amd64)  TARGET="x86_64-unknown-linux-musl" ;;
  Linux-aarch64 | Linux-arm64) TARGET="aarch64-unknown-linux-musl" ;;
  MINGW* | MSYS* | CYGWIN*)
    echo "error: this installer is for macOS and Linux." >&2
    echo "On Windows, download emailbump-x86_64-pc-windows-gnu.zip from:" >&2
    echo "  https://github.com/$REPO/releases/latest" >&2
    echo "then unzip it and put emailbump.exe somewhere on your PATH." >&2
    exit 1
    ;;
  *)
    echo "error: no prebuilt binary for $OS/$ARCH." >&2
    echo "Every release ships macOS (arm64, x86_64), Linux (x86_64, aarch64) and Windows (x86_64):" >&2
    echo "  https://github.com/$REPO/releases/latest" >&2
    echo "If yours is missing, the REST API works everywhere:" >&2
    echo "  https://emailbump.com/docs/api-reference" >&2
    exit 1
    ;;
esac

URL="https://github.com/$REPO/releases/latest/download/emailbump-$TARGET.tar.gz"
echo "Downloading $URL"
mkdir -p "$INSTALL_DIR"
curl -fsSL "$URL" | tar -xz -C "$INSTALL_DIR"
chmod +x "$INSTALL_DIR/emailbump"

echo "Installed: $INSTALL_DIR/emailbump"
"$INSTALL_DIR/emailbump" --version

case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    echo ""
    echo "Note: $INSTALL_DIR is not on your PATH. Add it with:"
    echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
    ;;
esac
