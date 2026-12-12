# Tải Nhạc Video — tự cập nhật

Đã tích hợp tự cập nhật từ bản **1.0.8** (mã app trong Updater: `"tai-video"`, gói `com.taivideo.app`).
App đọc `tai-video/latest.json` mỗi 6 giờ; APK nằm ở nhánh `apk`, thư mục `tai-video/` (giữ 2 bản mới nhất):
https://github.com/nguyentai219/App-cap-nhat/tree/apk/tai-video

Phát hành bản mới (ở phiên làm việc của app, sau khi build + ký đúng khoá + chạy bài thử):
`TEN_APP="Tải Nhạc Video" cong-cu/phat-hanh.sh tai-video <TaiVideo.apk> <versionName> <versionCode> "<ghi chú>"`
