#!/usr/bin/env bash
# Shourov Dadu VC Bot start (PM2 + ekta matro cloudflared quick tunnel)
set -u
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.npm-global/bin:$HOME/.local/bin:$PATH"
mkdir -p data logs
PORT="${PORT:-10000}"

if [ ! -f .env ]; then
  echo "❌ .env nai. Age setup koro:  bash install.sh"
  exit 1
fi
if [ ! -x .venv/bin/python ]; then
  echo "❌ .venv nai. Age setup koro:  bash install.sh"
  exit 1
fi
if ! command -v pm2 >/dev/null 2>&1; then
  echo "❌ PM2 pawa jacche na. Muse-ke janao."
  exit 1
fi

# .env theke value load (screen-e kichu print hobe na)
set -a
# shellcheck disable=SC1091
. ./.env
set +a
PORT="${PORT:-10000}"

# ---------- Ager tunnel bondho koro (ekbare ekta-i cholbe) ----------
if [ -f .tunnel.pid ]; then
  kill "$(cat .tunnel.pid)" 2>/dev/null
  rm -f .tunnel.pid
  sleep 1
fi
pkill -f "$PWD/cloudflared tunnel" 2>/dev/null
sleep 1

# ---------- cloudflared na thakle download koro ----------
if [ ! -x ./cloudflared ]; then
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64)        CF_ARCH="amd64" ;;
    aarch64|arm64) CF_ARCH="arm64" ;;
    *) echo "❌ Ei CPU ($ARCH) er jonno cloudflared nai. Muse-ke janao."; exit 1 ;;
  esac
  echo "cloudflared download hocche..."
  curl -fL "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${CF_ARCH}" -o cloudflared.tmp \
    && mv cloudflared.tmp cloudflared && chmod +x cloudflared \
    || { echo "❌ cloudflared download fail. Internet check kore abar try koro."; rm -f cloudflared.tmp; exit 1; }
fi

# ---------- Tunnel start (panel-er https link er jonno) ----------
echo "Panel tunnel start hocche..."
: > logs/tunnel.log
GODEBUG=netdns=cgo nohup ./cloudflared tunnel --edge-ip-version 4 --protocol http2 --url "http://localhost:${PORT}" > logs/tunnel.log 2>&1 &
echo $! > .tunnel.pid

WEBAPP_URL=""
for _ in $(seq 1 60); do
  WEBAPP_URL="$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' logs/tunnel.log | grep -v 'api\.trycloudflare\.com' | head -1)"
  [ -n "$WEBAPP_URL" ] && break
  sleep 1
done

if [ -z "$WEBAPP_URL" ]; then
  echo "⚠️  Panel tunnel link pawa gelo na, bot panel charai start hocche."
  tail -5 logs/tunnel.log
  kill "$(cat .tunnel.pid)" 2>/dev/null; rm -f .tunnel.pid
  WEBAPP_URL="http://localhost:${PORT}"
else
  echo "✅ Panel link: ${WEBAPP_URL}/app"
fi

# ---------- Bot PM2 diye start ----------
pm2 delete shourov-vc-bot >/dev/null 2>&1
WEBAPP_URL="$WEBAPP_URL" PORT="$PORT" DATA_DIR="$PWD/data" \
  pm2 start .venv/bin/python --name shourov-vc-bot --cwd "$PWD" --time -- bot.py \
  || { echo "❌ PM2 diye bot start fail. Muse-ke janao."; exit 1; }
pm2 save >/dev/null 2>&1

# ---------- Health check ----------
echo "Bot ready hocche kina check kortesi..."
OK=0
for _ in $(seq 1 30); do
  if curl -fsS "http://localhost:${PORT}/health" >/dev/null 2>&1; then OK=1; break; fi
  sleep 1
done

echo ""
if [ "$OK" = "1" ]; then
  echo "==============================================="
  echo "  ✅ BOT CHOLCHE!"
  echo "  Panel: ${WEBAPP_URL}/app"
  echo "  Telegram-e bot-e /start diye check koro."
  echo "  Termius bondho korleo bot cholte thakbe."
  echo ""
  echo "  Log dekhte:    bash log.sh"
  echo "  Restart:      bash restart.sh"
  echo "  Bondho korte: bash stop.sh"
  echo "==============================================="
else
  echo "⚠️  Bot start hoise kintu health check pass kore nai."
  echo "   Log dekho:  bash log.sh"
  echo "   Log-er screenshot Muse-ke pathao."
fi
