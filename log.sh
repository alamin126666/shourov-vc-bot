#!/usr/bin/env bash
# Bot-er sesh 100 line log + tunnel log
set -u
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.npm-global/bin:$HOME/.local/bin:$PATH"

echo "===== BOT LOG (sesh 100 line) ====="
pm2 logs shourov-vc-bot --lines 100 --nostream 2>/dev/null || echo "Bot PM2-te nai (cholche na?)"
echo ""
echo "===== TUNNEL LOG (sesh 20 line) ====="
tail -20 logs/tunnel.log 2>/dev/null || echo "Tunnel log nai"
