#!/usr/bin/env bash
# Vu SOCKS5 qua Pinggy - Termux, chay
# Khong can tai khoan, khong can the, khong can authtoken.
set -u
cd "$(dirname "$0")"
[ -f config.env ] || { echo "Thieu config.env - chay: cp config.env.example config.env roi dien mat khau."; exit 1; }
set -a; . ./config.env; set +a
: "${SOCKS_USER:?Chua dien SOCKS_USER trong config.env}"
: "${SOCKS_PASS:?Chua dien SOCKS_PASS trong config.env}"
SOCKS_PORT="${SOCKS_PORT:-1080}"
mkdir -p bin logs
rm -f logs/stop

# Giu may khong ngu / khong giet tien trinh nen
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true

# Dung ban cu neu con chay
bash stop.sh >/dev/null 2>&1 || true
rm -f logs/stop
sleep 1

echo "== SOCKS5 o 127.0.0.1:$SOCKS_PORT =="
if [ -x bin/gost ]; then
  echo "Dung gost"
  nohup bin/gost -L "socks5://${SOCKS_USER}:${SOCKS_PASS}@127.0.0.1:${SOCKS_PORT}" >logs/gost.log 2>&1 &
  echo $! > logs/gost.pid
else
  echo "Khong co gost, dung socks5.py (Python)"
  nohup python3 socks5.py --host 127.0.0.1 --port "$SOCKS_PORT" --user "$SOCKS_USER" --pass "$SOCKS_PASS" >logs/socks5.log 2>&1 &
  echo $! > logs/socks5.pid
fi
sleep 2
# Test nhanh SOCKS5 local truoc khi mo tunnel
if curl -fsSL --max-time 10 --socks5-hostname "${SOCKS_USER}:${SOCKS_PASS}@127.0.0.1:${SOCKS_PORT}" https://api.ipify.org >/dev/null 2>&1; then
  echo "SOCKS5 local: OK"
else
  echo "CANH BAO: SOCKS5 local chua tra loi, xem logs/gost.log hoac logs/socks5.log"
fi

echo "== Pinggy tcp $SOCKS_PORT (khong can tai khoan/the) - tu doi link cu ${ROTATE_MINUTES:-5} phut =="
nohup bash pinggy.sh >logs/pinggy-loop.log 2>&1 &
echo $! > logs/pinggy.pid

echo "Dang doi Pinggy cap dia chi (toi da 30 giay)..."
for i in $(seq 1 30); do
  sleep 1
  bash status.sh 2>/dev/null | grep -q "pinggy.online" && break
done
bash status.sh
