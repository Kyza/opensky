#!/usr/bin/env bash
# Sync the hyprland-wayland fix branch with upstream OpenSky and report
# whether upstream has absorbed the local fix.
#   0  rebased onto upstream/main - patch still needed, run repatch-release.sh
#   10 upstream includes the fix - drop the branch and use the stock app
#   1  upstream changed the patched code - inspect before deciding
set -euo pipefail
cd "$(dirname "$0")/.."

[ "$(git branch --show-current)" = hyprland-wayland ] || {
  echo "run me on hyprland-wayland" >&2
  exit 2
}

# In a fork, origin is your fork and upstream is saadkamal/opensky.
up=origin
if git remote get-url upstream >/dev/null 2>&1; then up=upstream; fi

git fetch "$up" --quiet

mainjs() { git show "$up/main:app/main.js"; }

echo "upstream ozone-platform lines:"
mainjs | grep -n 'ozone-platform' || true

verdict=needed
if ! mainjs | grep 'ozone-platform' >/dev/null; then
  verdict=absorbed            # no X11/Wayland switching left at all
else
  # The if(...) guarding the X11 switch, following one level of variable
  # indirection (e.g. compositor), then: does it still depend on Hyprland?
  # An unparsed shape stays "needed"; the rebase or repatch-release.sh then
  # catches it instead of silently dropping a fix that is still required.
  # (No grep -q / head: with pipefail their early exit can fail the pipeline.)
  guard=$(mainjs | sed -n 's/.*if (\(.*\)) app\.commandLine\.appendSwitch("ozone-platform", "x11");.*/\1/p')
  guard=${guard%%$'\n'*}
  expr=$guard
  if [[ $guard =~ ^[A-Za-z_$][A-Za-z0-9_$]*$ ]]; then
    def=$(mainjs | grep -E "^(const|let|var) $guard =")
    expr=${def%%$'\n'*}
  fi
  if [ -n "$guard" ] && [[ $expr != *driver.hypr* ]]; then
    verdict=absorbed          # X11 forced only for GNOME now
  fi
fi
if git cherry "$up/main" HEAD | grep '^-' >/dev/null; then
  verdict=absorbed            # upstream has an identical commit
fi

if [ "$verdict" = absorbed ]; then
  cat <<'EOF'
Upstream includes your fix. Do not rebase; switch to the stock app:
  git checkout main && git pull
  reinstall the official release (and drop the patched install/wrapper)
EOF
  exit 10
fi

if ! git rebase "$up/main"; then
  git rebase --abort 2>/dev/null || true
  echo "upstream touched the patched code - inspect it, and drop the patch if it is fixed upstream" >&2
  exit 1
fi

git log --oneline -3
echo "rebased - next: build or repatch"
