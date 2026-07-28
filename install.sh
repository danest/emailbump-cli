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
case "$OS-$ARCH" in
  Darwin-arm64)  TARGET="aarch64-apple-darwin" ;;
  Darwin-x86_64) TARGET="x86_64-apple-darwin" ;;
  *)
    echo "error: no prebuilt binary for $OS/$ARCH yet (Linux and Windows builds are coming)." >&2
    echo "In the meantime, contact support@emailbump.com or use the REST API directly:" >&2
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
