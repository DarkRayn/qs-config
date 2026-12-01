#!/usr/bin/env bash
# Pull the latest config, re-check dependencies and links, restart the shell.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO"

if git remote | grep -q .; then
  git pull --ff-only
else
  echo ":: No git remote configured; skipping pull"
fi

"$REPO/install.sh" --no-autostart

echo ":: Restarting Quickshell"
qs kill 2>/dev/null || true
sleep 1
qs -d
