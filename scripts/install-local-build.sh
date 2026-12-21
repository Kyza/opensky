#!/usr/bin/env bash
# Install the locally built app (dist/linux-unpacked) as the active Opensky.
# Build first: npx electron-builder --linux dir --x64
set -euo pipefail
cd "$(dirname "$0")/.."
[ -x dist/linux-unpacked/opensky ] || {
  echo "no build in dist/linux-unpacked - run: npx electron-builder --linux dir --x64" >&2
  exit 2
}
ver=$(node -p "require('./package.json').version")
opt=${OPENSKY_OPT:-$HOME/.local/opt}
dest=$opt/Opensky-$ver-linux-x64
rm -rf "$dest"
cp -a dist/linux-unpacked "$dest"
ln -sfn "$dest" "$opt/opensky-current"
echo "installed $dest"
echo "opensky-current -> $(readlink "$opt/opensky-current")"
