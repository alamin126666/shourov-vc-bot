#!/usr/bin/env bash
# Bot + tunnel bondho koro
set -u
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.npm-global/bin:$HOME/.local/bin:$PATH"

pm2 delete shourov-vc-bot >/dev/null 2>&1 && echo "✅ Bot bondho hoise" || echo "Bot cholchilo na"

if [ -f .tunnel.pid ]; then
  kill "$(cat .tunnel.pid)" 2>/dev/null
  rm -f .tunnel.pid
fi
pkill -f "$PWD/cloudflared tunnel" 2>/dev/null
echo "✅ Panel tunnel bondho hoise"
