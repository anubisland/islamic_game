#!/usr/bin/env bash
# Build for the root path and deploy to https://islamic-games.elwazir.org
set -euo pipefail
cd "$(dirname "$0")/.."

SLUG="islamic-games"
HOST="ssh.elwazir.org"
DEST="/mnt/ZFS/elwazir-apps/www/${SLUG}/"

npm ci
BASE_PATH=/ npm run build

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
rsync -a --exclude='.*' --exclude='*.map' --exclude='*.env' --exclude='*.pem' --exclude='*.key' dist/ "$OUT/"

if [[ ! -f "$OUT/index.html" ]]; then
  echo "error: index.html missing from build output; refusing to deploy" >&2
  exit 1
fi

# mktemp is 0700 and macOS rsync has no --chmod: make everything world-readable for Caddy.
chmod -R u=rwX,go=rX "$OUT"
# Refuse symlinks: they could point outside the staged tree once on the server.
links=$(find "$OUT" -type l)
[ -z "$links" ] || { echo "symlinks in staged output; refusing to deploy:" >&2; echo "$links" >&2; exit 1; }

ssh "$HOST" "mkdir -p '$DEST'"
rsync -az --safe-links --delete-excluded --delete -e ssh "$OUT/" "$HOST:$DEST"
echo "Deployed to https://${SLUG}.elwazir.org/"
