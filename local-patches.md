# Local patches for suppercomputer (branch `hyprland-wayland`)

Two workarounds are needed on this machine. Only the first is a source patch.

## 1. Run natively on Wayland on Hyprland (source patch)

`app/main.js` forces Electron onto XWayland on Hyprland
(`if (compositor) app.commandLine.appendSwitch("ozone-platform", "x11")`).
On Hyprland 0.57 + Electron 45 an XWayland Electron window is never mapped
(reproduced with a stock Electron app too), so the app runs with no visible
window. The branch changes that line to `if (driver.gnome)`, keeping the
Hyprland input driver (`hyprctl`, `wtype`, `wlrctl`, `grim`) active.

On every upstream update, check whether this line still exists. If upstream
fixes Hyprland/Wayland handling, drop the patch.

## 2. Force the libsecret backend (launch flag, not a patch)

Electron picks its secret-store backend from `XDG_CURRENT_DESKTOP`, and
Hyprland isn't in its list, so `safeStorage` falls back to `basic_text` and
Opensky refuses to save API keys. `~/.local/bin/opensky` is a wrapper that
passes `--password-store=gnome-libsecret`. Nothing to merge.

## Updating

    cd ~/Projects/opensky
    scripts/sync-upstream.sh            # fetch + rebase the fix commits onto upstream/main

Then install, either from a local build (preferred):

    npx electron-builder --linux dir --x64
    scripts/install-local-build.sh

or by re-patching the official release tarball:

    scripts/repatch-release.sh          # download the latest release, re-apply, reinstall

`sync-upstream.sh` exits 10 when upstream already contains the fix (an
identical commit, or `app/main.js` no longer forces XWayland on Hyprland).
Then this fork is finished - drop it and use the stock app:

    git checkout main && git pull

Exit 1 means upstream touched the same code differently - inspect
`app/main.js` before deciding. `repatch-release.sh` also refuses to install
if the exact upstream line changed.

This fork is fix-only: same name, same desktop entry, nothing rebranded.
`origin` is Kyza/opensky; `upstream` is saadkamal/opensky. The sync rebases,
so push the fix branch with `git push --force-with-lease`.
