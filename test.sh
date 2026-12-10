#!/usr/bin/env bash
# Test proxy public: IP ra ngoai qua SOCKS5 Pinggy la gi
# Dung --proxy-user thay vi user:pass@host trong URL, de mat khau co @ van chay duoc.
cd "$(dirname "$0")" || exit 0
[ -f config.env ] && { set -a; . ./config.env; set +a; }

ADDR="$(bash status.sh 2>/dev/null | grep -E '^SOCKS5:' | awk '{print $2}')"
if [ -z "$ADDR" ]; then echo "Chua co dia chi public - chay bash start.sh truoc, roi bash status.sh"; exit 1; fi

echo "Dang test qua $ADDR ..."
echo "IP that (khong qua proxy): $(curl -fsSL --max-time 10 https://ifconfig.me 2>/dev/null || echo 'khong lay duoc')"
echo "IP qua proxy:             $(curl -fsSL --max-time 15 --socks5-hostname "$ADDR" --proxy-user "${SOCKS_USER}:${SOCKS_PASS}" https://ifconfig.me 2>/dev/null || echo 'LOI - xem logs/pinggy.log va logs/gost.log / logs/socks5.log')"
