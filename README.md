# Vu SOCKS5 qua Pinggy — bản Termux

SOCKS5 chạy trên điện thoại Android bằng Termux, đẩy ra Internet qua tunnel Pinggy miễn phí. Không cần tài khoản, không cần thẻ, không cần authtoken, không cần mở port router, không cần Docker.

```
Tool / máy khác
-> tcp://xxx.a.free.pinggy.online:xxxxx
-> Pinggy TCP tunnel (SSH, cổng 443)
-> gost / socks5.py ở 127.0.0.1:1080 trên điện thoại
-> Internet bằng IP mạng của điện thoại (WiFi / 4G)
```

## Tự đổi link mới cứ 5 phút

Mặc định cứ 5 phút tự cắt tunnel cũ, mở tunnel mới, Pinggy cấp địa chỉ mới. Lấy link mới nhất bằng `bash status.sh` hoặc `bash lay-dia-chi.sh`. Đổi chu kỳ trong `config.env`: `ROTATE_MINUTES=10`, hoặc `0` để tắt tự đổi.

## Chạy

Termux bản F-Droid, không cần root:

```bash
bash install.sh
cp config.env.example config.env
nano config.env  # chỉ đổi SOCKS_PASS
bash start.sh
bash status.sh   # lấy địa chỉ Pinggy
bash test.sh     # test IP ra ngoài
```

Test nhanh 5 phút rồi tự tắt: `bash test-5-phut.sh`. Dừng hẳn: `bash stop.sh`.

Chi tiết đầy đủ trong [HUONG-DAN.md](HUONG-DAN.md).
