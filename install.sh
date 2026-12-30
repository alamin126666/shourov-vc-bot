#!/usr/bin/env bash
# Shourov Dadu VC Bot - DomCloud installer
# Secrets ekhane terminal-e type korte hobe, chat-e na. Screen-e dekha jabe na.
# Python plan: age default Python (3.15) diye try, fail hole pyenv diye 3.12 compile.
set -u
cd "$(dirname "$0")" || exit 1
mkdir -p data logs

echo "==============================================="
echo "  SHOUROV DADU VC BOT - DomCloud Setup"
echo "==============================================="
echo ""

# ---------- 1) .env banano (secret gulo ekta ekta kore) ----------
write_env() {
  umask 077
  {
    printf 'BOT_TOKEN=%q\n'    "$BOT_TOKEN"
    printf 'OWNER_ID=%q\n'     "$OWNER_ID"
    printf 'API_ID=%q\n'       "$API_ID"
    printf 'API_HASH=%q\n'     "$API_HASH"
    printf 'MONGODB_URI=%q\n'  "$MONGODB_URI"
    printf 'DATA_KEY=%q\n'     "$DATA_KEY"
    printf 'PORT=%q\n'         "10000"
  } > .env
  chmod 600 .env
  echo "✅ .env save hoise (chmod 600, onno keu porte parbe na)"
}

if [ "${VC_INSTALL_NONINTERACTIVE:-0}" = "1" ]; then
  # Test mode: value environment theke ashe (fake value diye test korar jonno)
  : "${BOT_TOKEN:?BOT_TOKEN nai}" "${OWNER_ID:?OWNER_ID nai}" "${API_ID:?API_ID nai}"
  : "${API_HASH:?API_HASH nai}" "${MONGODB_URI:?MONGODB_URI nai}" "${DATA_KEY:?DATA_KEY nai}"
  write_env
elif [ -f .env ]; then
  echo "Age thekei .env file ache."
  read -rp "Notun kore secret gulo likhba? (y/N): " ans
  if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    rm -f .env
  else
    echo "Thik ache, ager .env-i thaklo."
  fi
fi

if [ ! -f .env ]; then
  echo "Ekhon ekta ekta kore value dao. Gopon gulo type korle screen-e dekha jabe na, voy nai."
  echo "⚠️  DATA_KEY obosshoi ager tai dite hobe, na hole purono MongoDB account data pora jabe na!"
  echo ""
  while [ -z "${BOT_TOKEN:-}" ]; do read -rsp "1) BOT_TOKEN dao: " BOT_TOKEN; echo ""; done
  while ! printf '%s' "${OWNER_ID:-}" | grep -qE '^[0-9]+$'; do read -rp "2) OWNER_ID dao (sudhu number): " OWNER_ID; done
  while ! printf '%s' "${API_ID:-}" | grep -qE '^[0-9]+$'; do read -rp "3) API_ID dao (sudhu number): " API_ID; done
  while [ -z "${API_HASH:-}" ]; do read -rsp "4) API_HASH dao: " API_HASH; echo ""; done
  while [ -z "${MONGODB_URI:-}" ]; do read -rsp "5) MONGODB_URI dao: " MONGODB_URI; echo ""; done
  while [ -z "${DATA_KEY:-}" ]; do read -rsp "6) DATA_KEY dao (ager tai!): " DATA_KEY; echo ""; done
  write_env
  unset BOT_TOKEN API_HASH MONGODB_URI DATA_KEY
fi
echo ""

# ---------- 2) Library install ----------
import_test() {
  .venv/bin/python - <<'PYEOF'
import telegram, telethon, pytgcalls, aiohttp, pymongo, cryptography
print("✅ telegram / telethon / pytgcalls / aiohttp / pymongo / cryptography - sob OK")
PYEOF
}

# Ekta Python diye venv baniye library install + import test. Fail hole 1 return.
try_python() {
  local py="$1" label="$2"
  echo "--- Try kortesi: $label ($py) ---"
  "$py" --version || return 1
  rm -rf .venv
  "$py" -m venv .venv || { echo "venv banano gelo na"; return 1; }
  .venv/bin/python -m pip install --upgrade pip setuptools wheel || return 1
  .venv/bin/python -m pip install -r requirements.txt || { echo "Library install fail"; return 1; }
  import_test || { echo "Library import fail"; return 1; }
  return 0
}

if [ "${VC_INSTALL_SKIP_PIP:-0}" = "1" ]; then
  echo "(Test mode: pip install skip kora holo)"
elif [ -x .venv/bin/python ] && import_test >/dev/null 2>&1; then
  echo "✅ Age thekei library install ache, sob OK:"
  .venv/bin/python --version
  import_test
else
  INSTALLED=0

  # Plan A: default python3 (DomCloud-e 3.15) diye loosened/latest library
  if command -v python3 >/dev/null 2>&1; then
    if try_python "$(command -v python3)" "default Python"; then
      INSTALLED=1
    else
      echo ""
      echo "⚠️  Default Python-e holo na. Ekhon Python 3.12 diye try kortesi..."
      echo ""
    fi
  fi

  # Plan B: pyenv-e thaka 3.12/3.11/3.10, na thakle compile
  if [ "$INSTALLED" = "0" ]; then
    PY=""
    for v in 3.12 3.11 3.10; do
      for d in "$HOME"/.pyenv/versions/${v}.*/bin/python; do
        if [ -x "$d" ]; then PY="$d"; break 2; fi
      done
      if command -v "python${v}" >/dev/null 2>&1; then
        PY="$(command -v "python${v}")"; break
      fi
    done

    if [ -z "$PY" ] && [ -x "$HOME/.pyenv/bin/pyenv" ] \
       && command -v gcc >/dev/null 2>&1 && command -v make >/dev/null 2>&1; then
      echo "Python 3.12 compile hocche (5-10 minute lagte pare, Termius bondho koro na)..."
      export PYENV_ROOT="$HOME/.pyenv"
      export PATH="$PYENV_ROOT/bin:$PATH"
      VER="$(pyenv install --list 2>/dev/null | grep -E '^[[:space:]]*3\.12\.[0-9]+$' | tail -1 | tr -d ' ')"
      [ -z "$VER" ] && VER="3.12.7"
      echo "Compile hocche Python $VER ..."
      if pyenv install -s "$VER"; then
        PY="$HOME/.pyenv/versions/$VER/bin/python"
      fi
    fi

    if [ -n "$PY" ] && [ -x "$PY" ]; then
      if try_python "$PY" "Python 3.12/3.11/3.10"; then
        INSTALLED=1
      fi
    fi
  fi

  if [ "$INSTALLED" = "0" ]; then
    echo ""
    echo "❌ Library install kora gelo na."
    echo "   👉 Uporer puro output-er screenshot Muse-ke pathao, se bebosta kore dibe."
    exit 1
  fi
fi

# ---------- 3) ffmpeg check ----------
echo ""
if command -v ffmpeg >/dev/null 2>&1; then
  echo "✅ ffmpeg ache: $(command -v ffmpeg)"
else
  echo "⚠️  ffmpeg nai! VC-te audio stream nao hote pare. Muse-ke janao."
fi

echo ""
echo "==============================================="
echo "  ✅ SETUP DONE!"
echo "  Ekhon bot start korte dao:"
echo ""
echo "      bash start.sh"
echo ""
echo "  ⚠️  Mone rekho: bot-er onno sob copy OFF thakte hobe,"
echo "      na hole Telegram conflict error hobe."
echo "==============================================="
