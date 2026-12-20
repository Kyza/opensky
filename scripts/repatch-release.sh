#!/usr/bin/env bash
# Rebuild the locally installed Opensky from an official release tarball,
# re-applying the Hyprland native-Wayland patch from local-patches.md.
# Usage: scripts/repatch-release.sh [Opensky-<ver>-linux-x64.tar.gz]
# Without an argument it downloads the latest release.
set -euo pipefail
opt=${OPENSKY_OPT:-$HOME/.local/opt}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [ $# -ge 1 ]; then
  tarball=$1
else
  api=https://api.github.com/repos/saadkamal/opensky/releases/latest
  url=$(curl -fsSL "$api" | jq -r '.assets[] | select(.name|endswith("linux-x64.tar.gz")) | .browser_download_url')
  [ -n "$url" ] && [ "$url" != null ] || { echo "no linux-x64.tar.gz in latest release" >&2; exit 2; }
  tarball=$work/$(basename "$url")
  curl -fL -o "$tarball" "$url"
  curl -fsSL -o "$work/SHA256SUMS" "${url%/*}/SHA256SUMS"
fi

if [ -f "$work/SHA256SUMS" ]; then
  ( cd "$work" && sha256sum --check --ignore-missing SHA256SUMS )
fi

tar -xzf "$tarball" -C "$work"
root=$(find "$work" -maxdepth 1 -type d -name 'Opensky-*-linux-x64' | head -1)
[ -n "$root" ] || { echo "unexpected tarball layout" >&2; exit 2; }
ver=$(basename "$root" | sed 's/^Opensky-\(.*\)-linux-x64$/\1/')

npx --yes @electron/asar extract "$root/resources/app.asar" "$work/app"
main=$work/app/app/main.js
if grep -qF 'if (compositor) app.commandLine.appendSwitch("ozone-platform", "x11");' "$main"; then
  sed -i 's|if (compositor) app.commandLine.appendSwitch("ozone-platform", "x11");|if (driver.gnome) app.commandLine.appendSwitch("ozone-platform", "x11");|' "$main"
else
  echo "WARNING: upstream ozone line changed - check if the Hyprland fix is still needed:" >&2
  grep -n 'ozone-platform' "$main" >&2 || true
  exit 3
fi
npx --yes @electron/asar pack "$work/app" "$root/resources/app.asar"

dest=$opt/Opensky-$ver-linux-x64
rm -rf "$dest"
cp -a "$root" "$dest"
ln -sfn "$dest" "$opt/opensky-current"
echo "installed $dest"
echo "opensky-current -> $(readlink "$opt/opensky-current")"
