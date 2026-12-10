#!/usr/bin/env bash
# Vu SOCKS5 qua Pinggy - Termux, cai 1 lan
# Khong can root, khong can tai khoan, khong can the.
# Termux ban F-Droid.
set -u
cd "$(dirname "$0")"
mkdir -p bin logs
# Termux/Android: /tmp cua he thong khong ghi duoc (Permission denied),
# phai dung $TMPDIR ($PREFIX/tmp). Linux thuong thi fallback ve /tmp.
TMPDIR="${TMPDIR:-${PREFIX:+$PREFIX/tmp}}"
TMPDIR="${TMPDIR:-/tmp}"
mkdir -p "$TMPDIR"

echo "== 1. Cap nhat Termux =="
pkg update -y && pkg upgrade -y
pkg install -y wget curl tar unzip python openssh tmux || true
# termux-api la tuy chon (de goi termux-wake-lock), thieu cung khong sao
pkg install -y termux-api 2>/dev/null || true

ARCH="$(uname -m)"
case "$ARCH" in
  aarch64|arm64) A=arm64 ;;
  armv7l|armv6l|arm) A=arm ;;
  x86_64) A=amd64 ;;
  *) echo "CPU chua ho tro: $ARCH"; exit 1 ;;
esac
echo "CPU: $ARCH -> $A"

echo "== 2. SOCKS5 server: dung socks5.py (Python, co san) =="
echo "Khong tai gost nua: binary gost release la ET_EXEC, Android/Termux"
echo "chi chay file PIE nen bao loi 'has unexpected e_type: 2' va chet ngay."
echo "socks5.py chay bang Python, khong can binary ngoai, du cho SOCKS5 co user/pass."
# Neu may cu con sot file bin/gost hong thi xoa di cho sach.
[ -x bin/gost ] && ! ./bin/gost -V >/dev/null 2>&1 && { echo "Xoa bin/gost cu (chay khong duoc tren Android)"; rm -f bin/gost; }
python3 -m py_compile socks5.py kiem-tra-local.py && echo "socks5.py: OK"

echo "== 3. Kiem tra ssh (Pinggy dung SSH) =="
ssh -V 2>&1 | head -1 || echo "CANH BAO: chua co ssh, chay: pkg install openssh"

[ -f config.env ] || cp config.env.example config.env
echo ""
echo "== Xong =="
echo "1. Sua config.env:  nano config.env   (chi can doi SOCKS_PASS, khong can token)"
echo "2. Chay:            bash start.sh"
echo "3. Xem dia chi:     bash status.sh"
