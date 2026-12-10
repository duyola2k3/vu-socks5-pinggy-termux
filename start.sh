#!/usr/bin/env bash
# Vu SOCKS5 qua Pinggy - Termux, chay
# Khong can tai khoan, khong can the, khong can authtoken.
# v1.2: tu chuyen sang socks5.py neu gost chet, khong doi Internet de test local.
set -u
cd "$(dirname "$0")"
[ -f config.env ] || { echo "Thieu config.env - chay: cp config.env.example config.env roi dien mat khau."; exit 1; }
set -a; . ./config.env; set +a
: "${SOCKS_USER:?Chua dien SOCKS_USER trong config.env}"
: "${SOCKS_PASS:?Chua dien SOCKS_PASS trong config.env}"
SOCKS_PORT="${SOCKS_PORT:-1080}"
ROTATE_MINUTES="${ROTATE_MINUTES:-5}"
mkdir -p bin logs
rm -f logs/stop

# Giu may khong ngu / khong giet tien trinh nen
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true

# Dung ban cu neu con chay
bash stop.sh >/dev/null 2>&1 || true
rm -f logs/stop
sleep 1

# Ma hoa URL cho user/pass (mat khau co @ : / thi gost URL se hong neu de tho).
url_encode() {
  python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1], safe=''))" "$1" 2>/dev/null || printf '%s' "$1"
}
USER_ENC="$(url_encode "$SOCKS_USER")"
PASS_ENC="$(url_encode "$SOCKS_PASS")"

# Ham test SOCKS5 local: chi can noi duoc + tra loi SOCKS5, khong can Internet.
test_local() {
  python3 kiem-tra-local.py 127.0.0.1 "$SOCKS_PORT" "$SOCKS_USER" "$SOCKS_PASS" 2>&1
}

echo "== SOCKS5 o 127.0.0.1:$SOCKS_PORT =="
SOCKS_OK=0
# Android/Termux chi chay file PIE (ET_DYN). Binary gost release la ET_EXEC
# (loi "has unexpected e_type: 2") nen khong bao gio chay duoc tren dien thoai.
# Kiem tra truoc, chay khong duoc thi bo qua luon, dung socks5.py.
if [ -x bin/gost ] && ! ./bin/gost -V >/dev/null 2>&1; then
  echo "gost khong chay duoc tren Android (binary khong phai PIE) - bo qua, dung socks5.py"
  rm -f bin/gost
fi
if [ -x bin/gost ]; then
  echo "Thu gost truoc..."
  nohup bin/gost -L "socks5://${USER_ENC}:${PASS_ENC}@127.0.0.1:${SOCKS_PORT}" >logs/gost.log 2>&1 &
  echo $! > logs/gost.pid
  sleep 2
  if kill -0 "$(cat logs/gost.pid)" 2>/dev/null && test_local >/dev/null 2>&1; then
    echo "gost: dang chay, SOCKS5 local OK"
    SOCKS_OK=1
  else
    echo "gost CHET hoac khong tra loi - xem log:"
    tail -5 logs/gost.log 2>/dev/null
    echo "Tu chuyen sang socks5.py (Python)..."
    kill "$(cat logs/gost.pid)" 2>/dev/null || true
    rm -f logs/gost.pid
  fi
fi
if [ "$SOCKS_OK" = "0" ]; then
  echo "Dung socks5.py (Python)"
  nohup python3 socks5.py --host 127.0.0.1 --port "$SOCKS_PORT" --user "$SOCKS_USER" --pass "$SOCKS_PASS" >logs/socks5.log 2>&1 &
  echo $! > logs/socks5.pid
  sleep 2
  if test_local; then
    SOCKS_OK=1
  else
    echo "CANH BAO: ca socks5.py cung khong tra loi - xem logs/socks5.log:"
    tail -5 logs/socks5.log 2>/dev/null
    echo "Chay 'bash chan-doan.sh' roi chup anh gui."
  fi
fi

echo "== Pinggy tcp $SOCKS_PORT (khong can tai khoan/the) - tu doi link cu ${ROTATE_MINUTES} phut =="
nohup bash pinggy.sh >logs/pinggy-loop.log 2>&1 &
echo $! > logs/pinggy.pid

echo "Dang doi Pinggy cap dia chi (toi da 30 giay)..."
for i in $(seq 1 30); do
  sleep 1
  bash status.sh 2>/dev/null | grep -q "pinggy" && break
done
bash status.sh
[ "$SOCKS_OK" = "1" ] || echo "CHU Y: SOCKS5 local chua OK - sua xong hay dung VMOS, khong thi VMOS se bao loi mang."
