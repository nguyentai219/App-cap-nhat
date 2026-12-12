# App-cap-nhat — kênh tự cập nhật cho các app Android của nguyentai219

Repo này **chỉ chứa file APK đã ký và thông tin phiên bản** để các app tự cập nhật.
**Không có mã nguồn, không có khoá ký** (mã nguồn + khoá nằm trong file bàn giao riêng của từng app).

| App | Thông tin bản mới nhất | Tải về |
|---|---|---|
| Tube (xem video, phát nền, tải offline) | [`tube/latest.json`](tube/latest.json) | nhánh [`apk` → `tube/`](https://github.com/nguyentai219/App-cap-nhat/tree/apk/tube) |
| Hát Karaoke (tivi box Android) | [`karaoke/latest.json`](karaoke/latest.json) | nhánh [`apk` → `karaoke/`](https://github.com/nguyentai219/App-cap-nhat/tree/apk/karaoke) |
| Chọn bài Karaoke (app con chọn bài trên điện thoại) | [`chon-bai-karaoke/latest.json`](chon-bai-karaoke/latest.json) | nhánh [`apk` → `chon-bai-karaoke/`](https://github.com/nguyentai219/App-cap-nhat/tree/apk/chon-bai-karaoke) |
| Tải Nhạc Video | [`tai-video/`](tai-video/) (chưa tích hợp) | — |

## Cách hoạt động
- Mỗi app đọc `https://raw.githubusercontent.com/nguyentai219/App-cap-nhat/main/<app>/latest.json` **mỗi 6 giờ** (nút
  **"Kiểm tra cập nhật"** trong Cài đặt của app kiểm tra ngay).
- Có bản mới → app **tự tải APK** (link trong latest.json, nhánh `apk`), kiểm tra **SHA-256** + **khoá ký trùng app đang cài**, rồi hỏi
  **"Cập nhật ngay / Để sau"** lúc rảnh (không hỏi khi đang phát video / đang hát) → màn hình cài của Android (bấm "Cập nhật" 1 lần —
  Android không cho app tự cài im lặng). Không tự tải được → vẫn **thông báo có bản mới** kèm nút mở trang tải.
- `"mandatory": true` = **bắt buộc cập nhật** (không có "Để sau") — chỉ dùng khi người dùng yêu cầu.
- Mỗi app chỉ **giữ 2 bản**: bản mới nhất + bản vừa bị thay thế (để quay lại khi cần); bản cũ hơn tự xoá khi phát hành bản mới.
  Nhánh `apk` bị **ghi đè bằng 1 commit duy nhất** mỗi lần phát hành → lịch sử không tích luỹ, repo không phình.

## Phát hành (Claude làm sau mỗi lần cập nhật app)
```
cong-cu/phat-hanh.sh <tube|karaoke|chon-bai-karaoke|tai-video> <file.apk> <versionName> <versionCode> "<ghi chú>" [--bat-buoc]
```
Tích hợp tự cập nhật vào app mới: xem [`cong-cu/HUONG-DAN-TICH-HOP.md`](cong-cu/HUONG-DAN-TICH-HOP.md).
