# Vu SOCKS5 qua Pinggy — bản Termux (chạy trên điện thoại)

Điện thoại làm máy chủ SOCKS5, Pinggy đẩy ra Internet. Không cần tài khoản, không cần thẻ, không cần authtoken — khác hẳn ngrok (ngrok Free muốn chạy TCP phải thêm thẻ, bạn đã nói không thêm thẻ nên đường ngrok dừng ở đó).

```
Tool / máy khác
-> tcp://xxx.a.free.pinggy.online:xxxxx (địa chỉ public Pinggy cấp)
-> Pinggy TCP tunnel (SSH, cổng 443)
-> gost / socks5.py ở 127.0.0.1:1080 trên điện thoại
-> Internet bằng IP mạng của điện thoại (WiFi / 4G của máy đó)
```

## Điều kiện — đọc trước khi cài

1. **Termux phải là bản F-Droid**, không phải bản Play Store (bản Play đã cũ, lỗi `pkg`). Tải ở f-droid.org, gói `com.termux`.
2. Không cần đăng ký Pinggy, không cần thẻ, không cần token.
3. Pinggy Free: **1 tunnel tối đa 60 phút**, hết 60 phút tự ngắt. Gói này tự nối lại tunnel mới (địa chỉ mới) — chạy `bash status.sh` để lấy địa chỉ mới mỗi lần nó đổi.
4. Địa chỉ đổi mỗi lần nối lại tunnel. Muốn cố định phải trả phí Pinggy.
5. Chỉ chở TCP. SOCKS5 UDP qua tunnel này không đảm bảo.
6. Không cần mở port router, không cần forward port.

## Cài 1 lần

Chép cả thư mục này vào điện thoại, mở Termux, chạy:

```bash
cd ~/vu-socks5-pinggy-termux
bash install.sh
```

`install.sh` làm: `pkg update`, cài `wget curl tar unzip python openssh tmux`, tự nhận CPU (`aarch64` → arm64, `armv7l` → arm), tải `gost` về thư mục `bin/`. Không cần root.

- Tải `gost` dùng `$TMPDIR` (`$PREFIX/tmp`) chứ không ghi `/tmp` hệ thống — lỗi `/tmp/...: Permission denied` ở bản ngrok Termux cũ đã sửa ở đây rồi.
- Nếu tải `gost` thất bại, `start.sh` tự dùng `socks5.py` (Python, có sẵn trong gói, chỉ cần Python).

## Điền mật khẩu lần đầu

```bash
cp config.env.example config.env
nano config.env
```

Chỉ cần đổi 1 dòng:

```
SOCKS_PASS=<đặt mật khẩu dài 12 ký tự trở lên, tự đặt>
```

Không có token gì để điền. **Không gửi mật khẩu này qua chat cho ai.** `config.env` chỉ nằm trên điện thoại của bạn.

## Chạy

```bash
bash start.sh
```

Script sẽ:
- Giữ máy không ngủ: `termux-wake-lock`.
- Chạy SOCKS5 ở `127.0.0.1:1080` (ưu tiên `gost`, không có thì dùng `socks5.py`), test nhanh local trước.
- Mở tunnel Pinggy `ssh -p 443 -R0:localhost:1080 tcp@free.pinggy.io`, chờ tối đa 30 giây rồi in địa chỉ public, ví dụ:

```
SOCKS5:  xxx.a.free.pinggy.online:12345
User:    vu
Pass:    <mật khẩu bạn đặt>
Test:    curl --socks5-hostname vu:<pass>@xxx.a.free.pinggy.online:12345 https://ifconfig.me
```

Điền vào tool: **Host/Port** = địa chỉ nó in ra, **Type** = SOCKS5, **User/Pass** = trong `config.env`.

## Tự đổi link mới cứ 5 phút

Mặc định `start.sh` tự đổi link: cứ 5 phút nó cắt tunnel cũ, mở tunnel mới, Pinggy cấp địa chỉ mới. Bạn không cần làm gì thêm, chỉ cần lấy link mới khi cần:

```bash
bash status.sh       # xem link mới nhất + lịch sử 3 link gần nhất
bash lay-dia-chi.sh  # chỉ in link mới nhất, 1 dòng
cat logs/link-moi.log  # xem hết lịch sử link đã đổi
```

Link mới nhất luôn ghi sẵn trong file `logs/dia-chi-hien-tai.txt` trên điện thoại.

Muốn đổi chu kỳ khác, sửa trong `config.env`:

```
ROTATE_MINUTES=10   # cứ 10 phút đổi 1 lần
ROTATE_MINUTES=0    # tắt tự đổi, chỉ đổi khi Pinggy ngắt (tối đa 60 phút/tunnel)
```

Lưu ý: link cũ chết ngay khi đổi sang link mới, nên tool đang chạy phải điền lại link mới. User/pass thì giữ nguyên, không đổi.

Để nguyên Termux mở khi đang dùng. Tắt màn hình vẫn chạy nếu đã wake-lock + đã tắt tối ưu pin cho Termux (xem bên dưới).

Lưu ý về link khi test: `bash test.sh` tự lấy link mới nhất lúc nó chạy, nên địa chỉ nó in ra có thể khác địa chỉ `bash status.sh` in ra trước đó vài phút — đó là đúng, vì link xoay cứ 5 phút. Tin vào địa chỉ `test.sh` in ra ở dòng `Dang test qua ...`.

IP qua proxy bằng đúng IP thật của điện thoại cũng là đúng: proxy chạy trên chính điện thoại này, IP ra ngoài chính là IP 4G/WiFi của máy này. Muốn IP khác thì phải đổi mạng của điện thoại (bật/tắt 4G) hoặc dùng VPN Gate/V2Ray như bản Docker.

## Test nhanh 5 phút rồi tự tắt

```bash
bash test-5-phut.sh
```

Chạy đủ 5 phút, test IP ra ngoài, đếm ngược rồi tự tắt hết — giống bản Docker test 5 phút bạn vừa xin. Bản này **không** tự đổi link trong lúc test, hết 5 phút là tắt hẳn. Muốn chạy lâu + tự đổi link thì dùng `bash start.sh` ở trên.

## Xem lại địa chỉ / kiểm tra / dừng

```bash
bash status.sh   # xem địa chỉ public hiện tại + gost/pinggy còn chạy không
bash test.sh     # test qua proxy public xem IP ra ngoài là gì
bash stop.sh     # dừng hết gost + socks5.py + tunnel Pinggy
```

## Thông báo Telegram khi đổi link + IP thật (v1.4)

Mỗi lần đổi link mới (cứ 5 phút), bot Telegram sẽ nhắn 1 tin: địa chỉ SOCKS5 mới, user, và **IP thật** của điện thoại lúc đó. Không điền token thì tính năng này tắt, proxy vẫn chạy bình thường.

1. Mở Telegram, chat với **@BotFather**, gửi `/newbot`, đặt tên bot, copy token nó trả về.
2. Chat với **@userinfobot**, nó trả về `Id` của bạn — đó là `CHAT_ID`.
3. Trong Termux, sửa `config.env`:

```
BOT_TOKEN=<token BotFather tra ve>
CHAT_ID=<Id userinfobot tra ve>
```

4. Chạy thử:

```bash
bash test-telegram.sh
```

Nếu Telegram nhận được tin test thì xong. Từ giờ mỗi lần đổi link, bot nhắn tin mới cho bạn — lấy link trong tin nhắn đó điền vào VMOS là luôn đúng link mới nhất, khỏi cần chạy `bash status.sh`.

Lưu ý: **không gửi BOT_TOKEN qua chat cho ai.** Token nằm trong `config.env` trên điện thoại của bạn thôi.

## v1.2 / v1.3: bỏ gost, chỉ dùng socks5.py

Nguyên nhân gost chết đã tìm ra bằng `bash chan-doan.sh`: binary gost release là ET_EXEC, Android/Termux chỉ chạy file PIE nên báo lỗi `has unexpected e_type: 2` và chết ngay khi chạy. Gost không bao giờ chạy được trên điện thoại, không phải do mật khẩu hay do mạng.

Từ v1.3, `install.sh` không tải gost nữa, `start.sh` kiểm tra `gost -V` trước — chạy không được thì xóa `bin/gost` và dùng thẳng `socks5.py` (Python, có sẵn, đủ cho SOCKS5 có user/pass). v1.2 đã có tự chuyển sang `socks5.py` khi gost chết. Test SOCKS5 local cũng không cần Internet nữa (gửi greeting SOCKS5, không curl https).

Nếu vẫn không chạy, chỉ cần 1 lệnh chẩn đoán rồi chụp ảnh gửi:

```bash
bash chan-doan.sh
```

Nó in 1 màn hình: file `bin/gost` có chạy được không, tiến trình nào đang chạy, 20 dòng cuối `logs/gost.log` và `logs/socks5.log`, test SOCKS5 local, và mật khẩu có chứa `@` `:` `/` không (chỉ báo có/không, không in mật khẩu).

Mật khẩu nên chỉ gồm chữ + số, tránh `@` `:` `/` `?` `#` — các ký tự này làm hỏng URL proxy ở một số tool.

Xem log khi lỗi:

```bash
cat logs/pinggy.log
cat logs/gost.log
cat logs/socks5.log
```

## Giữ cho chạy nền (quan trọng trên Android 12+)

Android sẽ giết tiến trình nền sau vài phút tắt màn hình nếu không làm bước này. Làm đủ 3 bước:

1. Trong Termux chạy `termux-wake-lock` trước khi `start.sh` (`start.sh` đã tự gọi, nhưng chạy tay 1 lần cho chắc).
2. Cài đặt → Ứng dụng → Termux → Pin → **Không giới hạn / Unrestricted** (Samsung: cho phép hoạt động nền; Xiaomi: Không hạn chế).
3. Khóa Termux ở màn hình đa nhiệm (bấm giữ icon Termux → Khóa / Lock) để hệ thống không vuốt tắt nó.

Muốn tự chạy lại sau khi khởi động lại máy: cài thêm Termux:Boot (F-Droid), tạo file `~/.termux/boot/start-socks5.sh`:

```bash
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
cd ~/vu-socks5-pinggy-termux
bash start.sh >> logs/boot.log 2>&1 &
```

## Lỗi thường gặp

- Chưa thấy địa chỉ, log Pinggy báo `Connection timed out` / `Network is unreachable` → mạng chặn SSH cổng 443, hoặc Pinggy đang bận. Chờ 10 giây, chạy lại `bash status.sh`, không được thì `bash stop.sh` rồi `bash start.sh` lại.
- Tool báo sai mật khẩu SOCKS5 → user/pass trong tool phải khớp `config.env` lúc chạy.
- Địa chỉ hôm qua dùng được hôm nay không → Pinggy Free đổi địa chỉ mỗi lần nối lại (tối đa 60 phút/tunnel), lấy địa chỉ mới bằng `bash status.sh`.
- Proxy tự tắt sau khi tắt màn hình → chưa wake-lock / chưa tắt tối ưu pin cho Termux (xem mục trên).
- `curl: (7) Failed to connect` khi test → tunnel chưa kịp cấp địa chỉ, chờ thêm 10 giây rồi chạy `bash status.sh` lại.

## An toàn

- SOCKS5 này lộ ra Internet qua Pinggy nên **user/pass là lớp khóa duy nhất**. Đặt mật khẩu dài, chỉ đưa cho tool/máy của bạn, đổi ngay nếu lộ.
- Ai có đúng user/pass + địa chỉ Pinggy là dùng được IP mạng của điện thoại bạn.
- Muốn tắt ngay: `bash stop.sh` — địa chỉ cũ chết ngay.

## Khác gì bản ngrok Termux trước

- Cùng luồng gost 3.3.3 + `socks5.py` dự phòng, cùng `config.env`, cùng `start/status/test/stop.sh`.
- Bản này: **không có ngrok, không cần authtoken, không cần thêm thẻ**. Tunnel là Pinggy SSH `tcp@free.pinggy.io:443`, tự nối lại khi hết 60 phút.
- Bản ngrok: cần authtoken + thẻ mới chạy được `ngrok tcp`, địa chỉ `x.tcp.ngrok.io:xxxxx`.
