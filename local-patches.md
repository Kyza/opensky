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

    git fetch origin && git log --oneline origin/main -5
    scripts/repatch-release.sh          # downloads the latest release, re-applies the patch

The script refuses to install if the upstream line changed.
