#!/usr/bin/env bash
# Gui thong bao Telegram (neu da dien BOT_TOKEN + CHAT_ID trong config.env).
# Chay: bash telegram.sh "noi dung tin nhan"
# Khong co token/chat_id thi im lang, khong loi.
set -u
cd "$(dirname "$0")"
[ -f config.env ] && { set -a; . ./config.env; set +a; }
MSG="${1:-}"
[ -z "$MSG" ] && exit 0
[ -z "${BOT_TOKEN:-}" ] && exit 0
[ -z "${CHAT_ID:-}" ] && exit 0
curl -fsSL --max-time 15 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -d "chat_id=${CHAT_ID}" -d "text=${MSG}" >/dev/null 2>&1 || true
