#!/bin/bash
# Installs Kick Bass Phase (VST3 + AU) for the current macOS user. No admin rights needed.
set -euo pipefail

VERSION="v10"
URL="https://github.com/idoyan-spec/kick-bass-phase/releases/download/${VERSION}/KickBassPhase-mac.zip"
SHA256="63831d1c9712d5aba94a9ed1620c351e4f365763f34c96f18cb4641ce1ddd45c"
NAME="Kick Bass Phase"

if [ "$(uname)" != "Darwin" ]; then
  echo "This installer is for macOS only."
  exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading ${NAME} ${VERSION}..."
curl -fsSL "$URL" -o "$TMP/plugin.zip"
echo "${SHA256}  $TMP/plugin.zip" | shasum -a 256 -c - >/dev/null
ditto -x -k "$TMP/plugin.zip" "$TMP/x"

VST3_DIR="$HOME/Library/Audio/Plug-Ins/VST3"
AU_DIR="$HOME/Library/Audio/Plug-Ins/Components"
mkdir -p "$VST3_DIR" "$AU_DIR"

rm -rf "$VST3_DIR/${NAME}.vst3" "$AU_DIR/${NAME}.component"
cp -R "$TMP/x/dist/${NAME}.vst3" "$VST3_DIR/"
cp -R "$TMP/x/dist/${NAME}.component" "$AU_DIR/"

for p in "$VST3_DIR/${NAME}.vst3" "$AU_DIR/${NAME}.component"; do
  xattr -dr com.apple.quarantine "$p" 2>/dev/null || true
  codesign --force --deep -s - "$p" >/dev/null 2>&1 || true
done
killall -9 AudioComponentRegistrar 2>/dev/null || true

echo "Installed: ${NAME}, BUILD $(cat "$TMP/x/dist/BUILD.txt")"
echo "  $VST3_DIR/${NAME}.vst3"
echo "  $AU_DIR/${NAME}.component"
echo "Restart Ableton Live, then rescan plug-ins if it does not appear."
