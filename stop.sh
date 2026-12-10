#!/usr/bin/env bash
# Vu SOCKS5 qua Pinggy - Termux, dung
cd "$(dirname "$0")" || exit 0
mkdir -p logs
touch logs/stop
for f in logs/gost.pid logs/pinggy.pid logs/socks5.pid logs/ssh.pid; do
  [ -f "$f" ] && kill "$(cat "$f")" 2>/dev/null || true
  rm -f "$f"
done
pkill -f "bin/gost" 2>/dev/null || true
pkill -f "pinggy.sh" 2>/dev/null || true
pkill -f "free.pinggy.io" 2>/dev/null || true
pkill -f "socks5.py" 2>/dev/null || true
sleep 1
rm -f logs/stop
echo "Da dung gost + socks5.py + tunnel Pinggy (khong doi link nua)"
echo "Muon tha wake-lock: chay  termux-wake-unlock"
