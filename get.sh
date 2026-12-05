#!/bin/sh
# Installs the Voiced macOS app in one command: downloads the release zip and
# puts Voiced.app in Applications, where dragging it out of the dmg would have
# put it.
#
# Written for POSIX sh so it can be piped straight into whatever /bin/sh is:
#
#   curl -fsSL https://raw.githubusercontent.com/lhypds/voiced/master/get.sh | sh
#
# Anything after `-s --` reaches the install:
#
#   curl -fsSL .../get.sh | sh -s -- --version 1.0.0
#   curl -fsSL .../get.sh | sh -s -- --prefix ~/Applications
#   curl -fsSL .../get.sh | sh -s -- --uninstall
#
# Run it again to upgrade. The voiced service and the `voiced` command are not
# in the release: they are built from a clone of the repo (see the README).
#
# Env:
#   VOICED_VERSION=1.0.0   install this version instead of the latest release

set -eu

REPO="lhypds/voiced"
VERSION="${VOICED_VERSION:-}"
PREFIX=""
UNINSTALL=0

usage() {
    cat <<EOF
Installs Voiced.app (macOS 14 or later, Apple Silicon).

Usage:
  curl -fsSL https://raw.githubusercontent.com/$REPO/master/get.sh | sh

Voiced.app goes to /Applications when that is writable (on an admin account it
is, without a password) and to ~/Applications otherwise.

Options (after \`sh -s --\`):
  --version VER  install a specific version   (default: the latest release)
  --prefix DIR   the folder Voiced.app goes in
  --uninstall    remove an install this script made
EOF
}

# ── options ──────────────────────────────────────────────────────────────────

while [ $# -gt 0 ]; do
    case "$1" in
        --version) [ $# -ge 2 ] || { echo "❌ --version needs a version"; exit 1; }; VERSION="$2"; shift 2 ;;
        --prefix)  [ $# -ge 2 ] || { echo "❌ --prefix needs a directory"; exit 1; }; PREFIX="$2"; shift 2 ;;
        --uninstall) UNINSTALL=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "❌ Unknown option: $1 (try --help)"; exit 1 ;;
    esac
done

# A tag typed as v1.0.0 and a version typed as 1.0.0 mean the same release.
VERSION="${VERSION#v}"

# ── is this machine one of ours? ─────────────────────────────────────────────

if [ "$(uname -s)" != "Darwin" ]; then
    echo "❌ The Voiced app is for macOS — this is $(uname -s)."
    echo "   On Windows only the voiced service runs: clone the repo and follow the README."
    echo "   https://github.com/$REPO"
    exit 1
fi

# `uname -m` says x86_64 under Rosetta as well, so it cannot tell an Intel Mac
# from a translated shell on Apple Silicon; this sysctl is about the machine
# rather than the process, and is absent on Intel.
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" != "1" ]; then
    echo "❌ The macOS release is built for Apple Silicon — this Mac is Intel."
    echo "   You can build it from source: https://github.com/$REPO"
    exit 1
fi

MACOS_MAJOR="$(sw_vers -productVersion 2>/dev/null | cut -d. -f1)"
if [ -n "$MACOS_MAJOR" ] && [ "$MACOS_MAJOR" -lt 14 ] 2>/dev/null; then
    echo "❌ Voiced needs macOS 14 or later — this is $(sw_vers -productVersion)."
    exit 1
fi

# ── where things go ──────────────────────────────────────────────────────────

# An admin account can write /Applications without a password, so what matters
# is not who you are but what you can write: a plain `| sh` still lands the app
# where a drag would have put it.
if [ -z "$PREFIX" ]; then
    if [ "$(id -u)" -eq 0 ] || [ -w "/Applications" ]; then
        PREFIX="/Applications"
    else
        PREFIX="$HOME/Applications"
    fi
fi
APP="$PREFIX/Voiced.app"

# ── uninstall ────────────────────────────────────────────────────────────────

if [ "$UNINSTALL" -eq 1 ]; then
    if pgrep -x Voiced > /dev/null 2>&1; then
        echo "⚠️  Voiced is running — quit it first."
        exit 1
    fi
    if [ ! -d "$APP" ]; then
        echo "❌ No install found at $APP."
        echo "   If Voiced is somewhere else, pass --prefix DIR."
        exit 1
    fi
    rm -rf "$APP"
    echo "✅ Removed $APP"
    echo ""
    echo "Settings and downloaded models are untouched. A \`voiced\` command installed"
    echo "from the app's menu or ./install.sh is removed with ./uninstall.sh."
    exit 0
fi

# ── which version ────────────────────────────────────────────────────────────

if ! command -v curl > /dev/null 2>&1; then
    echo "❌ curl not found."
    exit 1
fi

# GitHub redirects /releases/latest to the tag page, so where it lands is the
# version — no API call, and nothing to parse out of JSON.
if [ -z "$VERSION" ]; then
    echo "🔎 Looking up the latest release…"
    LATEST_URL="$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
        "https://github.com/$REPO/releases/latest" 2>/dev/null || true)"
    case "$LATEST_URL" in
        */releases/tag/*) VERSION="${LATEST_URL##*/tag/}"; VERSION="${VERSION#v}" ;;
        *) VERSION="" ;;
    esac
    if [ -z "$VERSION" ]; then
        echo "❌ Could not work out the latest version."
        echo "   Check the network, or pick one yourself:"
        echo "   curl -fsSL https://raw.githubusercontent.com/$REPO/master/get.sh | sh -s -- --version 1.0.0"
        exit 1
    fi
fi

ZIP_NAME="Voiced-${VERSION}-macos.zip"
ZIP_URL="https://github.com/$REPO/releases/download/v${VERSION}/${ZIP_NAME}"

# ── download ─────────────────────────────────────────────────────────────────

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/voiced-install.XXXXXX")"
# The new bundle is staged beside the old one before swapping, so a copy that
# dies halfway leaves the working app where it was rather than nothing at all;
# STAGE names that half-built copy while it exists.
STAGE=""
cleanup() {
    rm -rf "$TMP_DIR"
    [ -n "$STAGE" ] && rm -rf "$STAGE"
    return 0
}
trap cleanup EXIT INT TERM HUP

echo "⬇️  Downloading Voiced ${VERSION}…"
# --fail so a 404 page never lands on disk looking like a zip.
if ! curl -fL --progress-bar -o "$TMP_DIR/$ZIP_NAME" "$ZIP_URL" || [ ! -s "$TMP_DIR/$ZIP_NAME" ]; then
    echo "❌ Could not download $ZIP_NAME"
    echo "   $ZIP_URL"
    echo "   Check that version $VERSION exists: https://github.com/$REPO/releases"
    exit 1
fi

echo "📂 Unpacking…"
# ditto, not unzip: the zip was written with ditto, and ditto puts an app bundle
# back the way it went in — modes, symlinks and the signature's attributes.
ditto -x -k "$TMP_DIR/$ZIP_NAME" "$TMP_DIR"

SRC="$TMP_DIR/Voiced/Voiced.app"
if [ ! -x "$SRC/Contents/MacOS/Voiced" ]; then
    echo "❌ $ZIP_NAME did not contain what was expected — nothing installed."
    exit 1
fi

# ── install ──────────────────────────────────────────────────────────────────

# A running Voiced holds the app it was launched from; replacing it underneath
# leaves a half-live process.
if pgrep -x Voiced > /dev/null 2>&1; then
    echo "⚠️  Voiced is running — quit it first so the app can be replaced."
    exit 1
fi

UPGRADE=0
[ -d "$APP" ] && UPGRADE=1

mkdir -p "$PREFIX"

echo "📦 Installing to ${PREFIX}…"
# Copy in under a dotted name first: Launchpad and Spotlight skip it, so a copy
# that fails halfway is never a second Voiced in the launcher.
STAGE="$PREFIX/.Voiced.app.incoming"
rm -rf "$STAGE"
ditto "$SRC" "$STAGE"

# Nothing curl downloads is quarantined, but a zip that arrived through a proxy
# can be — and macOS refuses a quarantined app that is not notarized, as this
# one is not, as "damaged".
xattr -dr com.apple.quarantine "$STAGE" 2>/dev/null || true

rm -rf "$APP"
mv "$STAGE" "$APP"
STAGE=""

if [ "$UPGRADE" -eq 1 ]; then
    echo "✅ Upgraded $APP to $VERSION"
else
    echo "✅ Installed $APP"
fi

echo ""
echo "The first launch asks for the microphone. The first time a Whisper model is"
echo "loaded, macOS compiles it for the Neural Engine, which can take a few"
echo "minutes; after that it loads in seconds."
echo ""
echo "Open it with:  open -a Voiced"
echo "Guide: https://github.com/$REPO#readme"
