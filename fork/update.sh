#!/usr/bin/env bash
# Updates the T3 Code Dev app: rebases main on pingdotgg/t3code, checks, pushes, builds, installs.
# Safe to run from inside T3 Code Dev: the app swap runs detached after this script exits.
set -euo pipefail
export PATH="$HOME/.cargo/bin:$HOME/.local/share/vite-plus/bin:$PATH"
cd "$(dirname "$0")/.."

APP="/Applications/T3 Code Dev.app"
BUNDLE_ID="com.t3tools.t3code.forkdev"
CERT="T3 Code Dev Local"
STAMP=".git/t3code-dev-built"

[ -z "$(git status --porcelain)" ] || { echo "Working tree not clean; stopping."; exit 1; }
[ "$(git branch --show-current)" = main ] || { echo "Not on main; stopping."; exit 1; }

git fetch -q upstream
if ! git rebase -q upstream/main; then
  git rebase --abort
  echo "Rebase conflict with upstream; nothing changed. Resolve by hand."
  exit 1
fi

if [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "$(git rev-parse HEAD)" ] && [ -d "$APP" ]; then
  echo "Already up to date: $(git log --oneline -1)"
  exit 0
fi

vp install
vp run check:changed
git push -q --force-with-lease origin main

git apply fork/t3code-dev-build.patch
trap 'git checkout -- scripts/build-desktop-artifact.ts apps/desktop' EXIT
rm -rf release
vp run dist:desktop:dmg:arm64
git checkout -- scripts/build-desktop-artifact.ts apps/desktop
trap - EXIT

ZIP="$(ls release/*-arm64.zip)"
git rev-parse HEAD > "$STAMP"
INSTALLER="$(mktemp -t t3code-dev-install)"
cat > "$INSTALLER" <<INSTALL
#!/usr/bin/env bash
set -euo pipefail
osascript -e 'tell application id "$BUNDLE_ID" to quit' || true
for _ in \$(seq 1 60); do pgrep -f "T3 Code Dev.app/Contents/MacOS" >/dev/null || break; sleep 1; done
STAGE="\$(mktemp -d)"
ditto -x -k "$PWD/$ZIP" "\$STAGE"
rm -rf "$APP"
ditto "\$STAGE/T3 Code Dev.app" "$APP"
rm -rf "\$STAGE"
codesign --force --deep --sign "\$(security find-certificate -c "$CERT" -Z | awk '/SHA-1/ {print \$3}')" "$APP"
open -a "$APP"
rm -f "\$0"
INSTALL
LOG="$HOME/Library/Logs/t3code-dev-update.log"
# A new session keeps the swap alive when quitting the app ends the process that started this script.
python3 -c 'import os,sys; os.setsid(); os.execvp("bash", ["bash", sys.argv[1]])' "$INSTALLER" >"$LOG" 2>&1 </dev/null &
disown
echo "Built $(git log --oneline -1). Installing in the background; log: $LOG"
