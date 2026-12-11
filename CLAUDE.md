# Hướng dẫn cho Claude — repo App-cap-nhat

Kênh tự cập nhật APK cho các app Android của người dùng (Tube, Hát Karaoke, Tải Nhạc Video). Repo CÔNG KHAI.
- **TUYỆT ĐỐI không đưa mã nguồn app, khoá ký (.keystore), mật khẩu** lên repo này. Chỉ APK (nhánh `apk`) + `<app>/latest.json` + công cụ.
- Phát hành mỗi bản mới: `cong-cu/phat-hanh.sh <app> <apk> <versionName> <versionCode> "<ghi chú tiếng Việt ngắn>"` — ghi đè nhánh `apk`
  (1 commit, giữ 2 bản mới nhất mỗi app, xoá bản cũ hơn), ghi latest.json, push `main` (repo chỉ có dữ liệu phát hành), tải lại kiểm SHA-256.
- Phiên Claude Code KHÔNG được tạo GitHub Releases (lỗi 403) → vì vậy dùng nhánh `apk` (push --force được phép cho nhánh này).
- `--bat-buoc` (bắt buộc cập nhật) CHỈ khi người dùng yêu cầu rõ.
- versionCode trong latest.json phải đúng versionCode của APK (app so sánh số này); APK phải ký đúng khoá của app (app từ chối khoá khác).
- Sau khi phát hành: kiểm tra tải lại APK từ link trong latest.json, SHA-256 khớp.
- Người dùng nói tiếng Việt: báo cáo bằng tiếng Việt, kèm link Release.
