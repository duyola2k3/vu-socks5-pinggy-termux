#!/usr/bin/env bash
# Vu SOCKS5 qua Pinggy - Termux, xem dia chi public (link moi nhat sau khi tu doi)
cd "$(dirname "$0")" || exit 0
[ -f config.env ] && { set -a; . ./config.env; set +a; }
SOCKS_PORT="${SOCKS_PORT:-1080}"
ROTATE_MINUTES="${ROTATE_MINUTES:-5}"

echo "SOCKS5 local: 127.0.0.1:$SOCKS_PORT"
pgrep -f "bin/gost" >/dev/null 2>&1 && echo "gost:    dang chay" || echo "gost:    khong chay"
pgrep -f "socks5.py" >/dev/null 2>&1 && echo "socks5.py: dang chay" || true
pgrep -f "pinggy.sh" >/dev/null 2>&1 && echo "pinggy:  dang chay (tu doi link cu ${ROTATE_MINUTES} phut)" || echo "pinggy:  khong chay"
pgrep -f "free.pinggy.io" >/dev/null 2>&1 && echo "ssh tunnel: dang noi" || echo "ssh tunnel: chua noi"

ADDR=""
# Cach 1: file link moi nhat do pinggy.sh ghi
[ -f logs/dia-chi-hien-tai.txt ] && ADDR="$(cat logs/dia-chi-hien-tai.txt)"
# Cach 2: doc log Pinggy
if [ -z "$ADDR" ] && [ -f logs/pinggy.log ]; then
  ADDR="$(grep -oE 'tcp://[A-Za-z0-9._-]+:[0-9]+' logs/pinggy.log | tail -1 | sed 's|tcp://||')"
  [ -z "$ADDR" ] && ADDR="$(grep -oE '[A-Za-z0-9._-]+\.a\.free\.pinggy\.online:[0-9]+' logs/pinggy.log | tail -1)"
fi

if [ -n "$ADDR" ]; then
  echo ""
  echo "SOCKS5:  $ADDR"
  echo "User:    ${SOCKS_USER:-vu}"
  echo "Pass:    ${SOCKS_PASS:-<xem trong config.env>}"
  echo "Test:    curl --socks5-hostname $ADDR --proxy-user ${SOCKS_USER:-vu}:<mat-khau> https://ifconfig.me"
  echo "Tu doi:  cu ${ROTATE_MINUTES} phut link tu doi 1 lan - chay lai bash status.sh (hoac bash lay-dia-chi.sh) de lay link moi."
  [ -f logs/link-moi.log ] && { echo "Lich su link:"; tail -3 logs/link-moi.log; }
else
  echo ""
  echo "Chua thay dia chi public. Doi them 10 giay roi chay lai bash status.sh"
  echo "Neu mai khong co: xem log - tail -20 logs/pinggy.log"
  tail -5 logs/pinggy.log 2>/dev/null
fi
