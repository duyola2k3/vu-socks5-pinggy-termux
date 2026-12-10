#!/usr/bin/env bash
# Vong lap giu tunnel Pinggy + TU DOI LINK moi cu ROTATE_MINUTES phut.
# Chay ngam boi start.sh, dung boi stop.sh (tao logs/stop).
# - Mac dinh ROTATE_MINUTES=5: cu 5 phut cat tunnel cu, mo tunnel moi, dia chi moi.
# - ROTATE_MINUTES=0: khong tu cat, chi doi khi Pinggy ngat (toi da 60 phut/tunnel).
# - PINGGY_ONE_SHOT=1: chi chay 1 tunnel roi dung (dung cho test-5-phut.sh).
# Link moi nhat luon ghi vao logs/dia-chi-hien-tai.txt va logs/link-moi.log.
set -u
cd "$(dirname "$0")"
[ -f config.env ] && { set -a; . ./config.env; set +a; }
SOCKS_PORT="${SOCKS_PORT:-1080}"
ROTATE_MINUTES="${ROTATE_MINUTES:-5}"
mkdir -p logs
rm -f logs/stop

lay_dia_chi() {
  local a=""
  [ -f logs/pinggy.log ] || return 0
  a="$(grep -oE 'tcp://[A-Za-z0-9._-]+:[0-9]+' logs/pinggy.log 2>/dev/null | tail -1 | sed 's|tcp://||')"
  [ -z "$a" ] && a="$(grep -oE '[A-Za-z0-9._-]+\.a\.free\.pinggy\.online:[0-9]+' logs/pinggy.log 2>/dev/null | tail -1)"
  printf '%s' "$a"
}

while true; do
  [ -f logs/stop ] && break
  ADDR_CU="$(lay_dia_chi)"
  if [ "$ROTATE_MINUTES" = "0" ]; then
    echo "=== $(date '+%H:%M:%S') Mo tunnel Pinggy -> localhost:${SOCKS_PORT} (khong tu doi link) ===" >> logs/pinggy.log
  else
    echo "=== $(date '+%H:%M:%S') Mo tunnel Pinggy -> localhost:${SOCKS_PORT} (doi link sau ${ROTATE_MINUTES} phut) ===" >> logs/pinggy.log
  fi
  # ssh in dia chi tcp://... ra stderr, gom ca stdout+stderr vao log.
  # timeout cat ssh sau ROTATE_MINUTES phut de doi link moi.
  if [ "$ROTATE_MINUTES" = "0" ]; then
    ssh -p 443 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ServerAliveInterval=30 -o ExitOnForwardFailure=yes -R0:localhost:${SOCKS_PORT} tcp@free.pinggy.io >> logs/pinggy.log 2>&1 &
  else
    timeout $((ROTATE_MINUTES * 60)) ssh -p 443 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ServerAliveInterval=30 -o ExitOnForwardFailure=yes -R0:localhost:${SOCKS_PORT} tcp@free.pinggy.io >> logs/pinggy.log 2>&1 &
  fi
  SSH_PID=$!
  echo "$SSH_PID" > logs/ssh.pid

  # Doi link moi toi da 30 giay, chi nhan khi khac link cu.
  ADDR_MOI=""
  for _ in $(seq 1 30); do
    sleep 1
    ADDR_MOI="$(lay_dia_chi)"
    if [ -n "$ADDR_MOI" ] && [ "$ADDR_MOI" != "$ADDR_CU" ]; then break; fi
    kill -0 "$SSH_PID" 2>/dev/null || break
    [ -f logs/stop ] && break
  done
  if [ -n "$ADDR_MOI" ] && [ "$ADDR_MOI" != "$ADDR_CU" ]; then
    echo "$ADDR_MOI" > logs/dia-chi-hien-tai.txt
    echo "$(date '+%Y-%m-%d %H:%M:%S') $ADDR_MOI" >> logs/link-moi.log
    echo "LINK MOI: $ADDR_MOI (doi lai sau ${ROTATE_MINUTES} phut)"
    # Thong bao Telegram (neu da dien BOT_TOKEN + CHAT_ID): link moi + IP that.
    IP_THAT="$(curl -fsSL --max-time 10 https://api.ipify.org 2>/dev/null || echo 'khong lay duoc')"
    bash telegram.sh "Vu SOCKS5 Pinggy: LINK MOI
SOCKS5: ${ADDR_MOI}
User: ${SOCKS_USER:-vu}
IP that: ${IP_THAT}
(doi lai sau ${ROTATE_MINUTES} phut)" &
  elif [ -n "$ADDR_MOI" ]; then
    echo "$ADDR_MOI" > logs/dia-chi-hien-tai.txt
  fi

  # Cho tunnel het gio (timeout cat) hoac tu ngat roi moi lap lai.
  wait "$SSH_PID" 2>/dev/null || true
  rm -f logs/ssh.pid
  [ -f logs/stop ] && break
  [ "${PINGGY_ONE_SHOT:-0}" = "1" ] && break
  [ "${AUTO_RECONNECT:-1}" = "0" ] && break
  echo "=== $(date '+%H:%M:%S') Tunnel ngat / het ${ROTATE_MINUTES} phut, doi link moi sau 3 giay ===" >> logs/pinggy.log
  echo "Tunnel ngat / het ${ROTATE_MINUTES} phut, dang doi link moi..."
  sleep 3
done
echo "=== $(date '+%H:%M:%S') pinggy.sh da dung ===" >> logs/pinggy.log
