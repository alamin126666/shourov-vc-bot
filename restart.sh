#!/usr/bin/env bash
# Bot restart (notun panel link hobe, bot-er button nijei update hobe)
set -u
cd "$(dirname "$0")" || exit 1
bash stop.sh
sleep 2
bash start.sh
