#!/usr/bin/env bash
# Chay proxy Pinggy test 5 phut roi tu tat han (khong doi link, khong noi lai).
# Dung cho test nhanh. Muon chay lau + tu doi link cu 5 phut thi dung bash start.sh.
set -u
cd "$(dirname "$0")"
[ -f config.env ] || { echo "Thieu config.env - chay: cp config.env.example config.env"; exit 1; }
set -a; . ./config.env; set +a
USER="${SOCKS_USER:-vu}"
PORT="${SOCKS_PORT:-1080}"
MINUTES="${TEST_MINUTES:-5}"
SECONDS_TOTAL=$((MINUTES * 60))
# Bao pinggy.sh chi chay 1 tunnel roi dung, de khoi tu doi link trong luc test.
export PINGGY_ONE_SHOT=1

bash start.sh
ADDR="$(bash status.sh 2>/dev/null | grep -E '^SOCKS5:' | awk '{print $2}')"
if [ -z "$ADDR" ]; then echo "Khong lay duoc dia chi Pinggy - xem tail -20 logs/pinggy.log"; bash stop.sh; exit 1; fi

echo ""
echo "SOCKS5: $ADDR  |  User: $USER  |  Pass: (trong config.env)"
echo "== Test qua dia chi Pinggy =="
curl -sS --max-time 15 --socks5-hostname "${USER}:${SOCKS_PASS}@${ADDR}" https://api.ipify.org \
  && echo " <- IP ra ngoai (OK)" || echo "TEST LOI - xem log: tail -20 logs/pinggy.log"

echo "== Dem nguoc ${MINUTES} phut, het gio tu tat =="
for ((i = SECONDS_TOTAL; i > 0; i--)); do
  printf "\rCon lai %02d:%02d - dia chi: %s   " $((i / 60)) $((i % 60)) "$ADDR"
  sleep 1
done
echo
bash stop.sh
echo "Het ${MINUTES} phut, da tat proxy + tunnel."
