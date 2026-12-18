#!/usr/bin/env bash
# Build for the root path and deploy to https://islamic-games.elwazir.org
set -euo pipefail
cd "$(dirname "$0")/.."

SLUG="islamic-games"
HOST="admin@ssh.elwazir.org"
DEST="/mnt/ZFS/elwazir-apps/www/${SLUG}/"
SSH_CMD='ssh -o ProxyCommand="cloudflared access ssh --hostname %h"'

npm ci
BASE_PATH=/ npm run build

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
rsync -a --exclude='.*' --exclude='*.map' --exclude='*.env' --exclude='*.pem' --exclude='*.key' dist/ "$OUT/"

if [[ ! -f "$OUT/index.html" ]]; then
  echo "error: index.html missing from build output; refusing to deploy" >&2
  exit 1
fi

eval "$SSH_CMD" "$HOST" "mkdir -p '$DEST'"
rsync -az --delete -e "$SSH_CMD" "$OUT/" "$HOST:$DEST"
echo "Deployed to https://${SLUG}.elwazir.org/"
