# Tích hợp TỰ CẬP NHẬT vào 1 app Android (đã làm: Tube 1.7.5, Hát Karaoke 1.0.1)

1. Chép `Updater.java.mau` → `src/<gói>/Updater.java`, `UpdateProvider.java.mau` → `src/<gói>/UpdateProvider.java`, đổi `__PKG__` thành tên gói
   (VD `sed 's/__PKG__/com.taivideo.app/'`). Java thuần + Android API 23, không lambda, không thư viện ngoài.
2. `AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />
   <!-- trong <application> -->
   <provider android:name=".UpdateProvider" android:authorities="<gói>.update"
       android:exported="false" android:grantUriPermissions="true" />
   ```
3. Activity chính:
   ```java
   Updater updater;
   // cuối onCreate:
   updater = new Updater(this, "<tube|karaoke|tai-video>", new Updater.Host() {
       public boolean busy() { return /* đang phát video / đang hát → chưa hỏi cài */ false; }
       public void log(String m) { /* ghi vào nhật ký lỗi của app */ }
   });
   updater.start();
   // onResume: if (updater != null) updater.onResume();
   ```
4. Cài đặt của app: nút **"Kiểm tra cập nhật"** → `updater.check(true)`; dòng trạng thái `updater.status()`.
5. Tăng versionCode / versionName như thường lệ, build, ký đúng khoá, rồi phát hành:
   `cong-cu/phat-hanh.sh <app> <file.apk> <versionName> <versionCode> "<ghi chú>"` (repo App-cap-nhat phải được thêm vào phiên với quyền ghi).
6. Lần đầu: bản có tự cập nhật phải cài tay 1 lần (bản cũ trên máy chưa có chức năng này).

Hành vi: kiểm tra mỗi 6 giờ (nhớ lần trước), nút kiểm tra ngay; có bản mới → tự tải nền, kiểm SHA-256 + khoá ký + đúng gói + số mới hơn →
lúc rảnh hỏi "Cập nhật ngay / Để sau" (bắt buộc: không có "Để sau", hỏi lại mỗi lần quay lại app) → màn hình cài của Android;
chưa cho phép "nguồn không rõ" → mở màn hình cho phép, quay lại thì tự mở màn hình cài; không tự tải được → thông báo + nút mở trang tải.
"Để sau" → lần mở app sau nhắc lại (APK đã tải sẵn được nhớ).
