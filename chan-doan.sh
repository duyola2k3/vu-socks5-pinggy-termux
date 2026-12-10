#!/usr/bin/env bash
# Chan doan 1 lenh: in het thong tin can biet khi SOCKS5 khong chay.
# Chay: bash chan-doan.sh  roi chup anh gui.
set -u
cd "$(dirname "$0")"
[ -f config.env ] && { set -a; . ./config.env; set +a; }
SOCKS_PORT="${SOCKS_PORT:-1080}"
echo "== 1. File gost =="
ls -l bin/ 2>&1
echo "== 2. Chay thu gost -V (neu loi o day thi file gost hong/sai CPU) =="
./bin/gost -V 2>&1 | head -3 || echo "gost -V LOI"
echo "== 3. Tien trinh dang chay =="
pgrep -af "bin/gost" 2>&1 || echo "khong co gost"
pgrep -af "socks5.py" 2>&1 || echo "khong co socks5.py"
pgrep -af "free.pinggy.io" 2>&1 || echo "khong co tunnel Pinggy"
echo "== 4. Log gost (20 dong cuoi) =="
tail -20 logs/gost.log 2>&1 || echo "khong co logs/gost.log"
echo "== 5. Log socks5.py (20 dong cuoi) =="
tail -20 logs/socks5.log 2>&1 || echo "khong co logs/socks5.log"
echo "== 6. Test SOCKS5 local (khong can Internet) =="
python3 kiem-tra-local.py 127.0.0.1 "$SOCKS_PORT" "${SOCKS_USER:-vu}" "${SOCKS_PASS:-}" 2>&1
echo "== 7. Mat khau co ky tu dac biet khong? (chi dem, khong in mat khau) =="
python3 -c "import sys; p=sys.argv[1]; print('do dai mat khau:', len(p)); print('co @ :', '@' in p, '| co : :', ':' in p, '| co / :', '/' in p)" "${SOCKS_PASS:-}" 2>&1
