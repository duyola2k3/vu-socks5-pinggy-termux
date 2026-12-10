#!/usr/bin/env bash
# Test bot Telegram: gui 1 tin nhan thu xem co toi khong.
cd "$(dirname "$0")" || exit 0
[ -f config.env ] && { set -a; . ./config.env; set +a; }
[ -z "${BOT_TOKEN:-}" ] && { echo "Chua dien BOT_TOKEN trong config.env - xem HUONG-DAN.md muc Telegram."; exit 1; }
[ -z "${CHAT_ID:-}" ] && { echo "Chua dien CHAT_ID trong config.env - xem HUONG-DAN.md muc Telegram."; exit 1; }
IP_THAT="$(curl -fsSL --max-time 10 https://api.ipify.org 2>/dev/null || echo 'khong lay duoc')"
ADDR="$(bash lay-dia-chi.sh 2>/dev/null | head -1)"
MSG="Vu SOCKS5 Pinggy: test bot OK
IP that: ${IP_THAT}
SOCKS5: ${ADDR:-<chua co link, chay bash start.sh>}
User: ${SOCKS_USER:-vu}"
echo "Dang gui tin thu ve Telegram..."
if curl -fsSL --max-time 15 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" -d "chat_id=${CHAT_ID}" -d "text=${MSG}" | grep -q '"ok":true'; then
  echo "Gui duoc - kiem tra Telegram cua ban."
else
  echo "Gui KHONG duoc - kiem tra lai BOT_TOKEN / CHAT_ID (xem HUONG-DAN.md muc Telegram)."
fi
