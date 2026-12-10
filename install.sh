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

echo "== 2. Tai gost (SOCKS5 server) =="
if [ ! -x bin/gost ]; then
  GOST_URL="$(curl -fsSL https://api.github.com/repos/go-gost/gost/releases/latest 2>/dev/null \
    | grep -o "https://[^\"]*linux_${A}\.tar\.gz" | head -1)"
  if [ -z "$GOST_URL" ]; then
    GOST_URL="https://github.com/go-gost/gost/releases/download/v3.3.3/gost_3.3.3_linux_${A}.tar.gz"
    echo "Khong doc duoc API GitHub, dung ban co dinh: $GOST_URL"
  else
    echo "Gost moi nhat: $GOST_URL"
  fi
  if curl -fsSL "$GOST_URL" -o "$TMPDIR/gost.tar.gz"; then
    tar -xzf "$TMPDIR/gost.tar.gz" -C bin gost 2>/dev/null || tar -xzf "$TMPDIR/gost.tar.gz" -C bin
    chmod +x bin/gost 2>/dev/null || true
  else
    echo "CANH BAO: khong tai duoc gost. start.sh se tu dung socks5.py (Python) thay the."
  fi
fi
if [ -x bin/gost ]; then
  if ./bin/gost -V 2>&1 | head -1; then
    echo "gost: OK"
  else
    echo "CANH BAO: file bin/gost chay khong duoc (sai CPU hoac file hong) - xoa de start.sh dung socks5.py"
    rm -f bin/gost
  fi
else echo "gost: chua co, se dung socks5.py"; fi

echo "== 3. Kiem tra ssh (Pinggy dung SSH) =="
ssh -V 2>&1 | head -1 || echo "CANH BAO: chua co ssh, chay: pkg install openssh"

[ -f config.env ] || cp config.env.example config.env
echo ""
echo "== Xong =="
echo "1. Sua config.env:  nano config.env   (chi can doi SOCKS_PASS, khong can token)"
echo "2. Chay:            bash start.sh"
echo "3. Xem dia chi:     bash status.sh"
