#!/usr/bin/env bash
# In nhanh link SOCKS5 hien tai (sau khi tu doi link 5 phut thi day la link moi nhat).
cd "$(dirname "$0")" || exit 0
if [ -f logs/dia-chi-hien-tai.txt ]; then
  ADDR="$(cat logs/dia-chi-hien-tai.txt)"
  [ -n "$ADDR" ] && { echo "$ADDR"; exit 0; }
fi
bash status.sh
