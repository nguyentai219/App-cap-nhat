# HƯỚNG DẪN TÍCH HỢP TỰ CẬP NHẬT — cho Tải Nhạc Video và mọi app Android mới

> Dành cho **Claude ở phiên làm việc của từng app** (và người dùng đọc để nắm cách làm).
> Đã làm xong và chạy ổn ở **Tube 1.7.5** và **Hát Karaoke 1.0.1** — làm y hệt, chỉ đổi tên gói và mã app.
> Kênh cập nhật: repo GitHub công khai **`nguyentai219/App-cap-nhat`**.

---

## 0. Tóm tắt cách hoạt động

- Repo `App-cap-nhat` chỉ chứa **APK + thông tin phiên bản**, **KHÔNG BAO GIỜ có mã nguồn, khoá ký (.keystore), mật khẩu**.
  - Nhánh `main`: `<mã-app>/latest.json` (bản mới nhất: số phiên bản, link tải, SHA-256, ghi chú, bắt buộc?, bản trước) + thư mục `cong-cu/`.
  - Nhánh `apk`: file APK. Mỗi lần phát hành, nhánh này bị **ghi đè bằng 1 commit duy nhất**, chỉ giữ **2 bản mới nhất của mỗi app**
    (bản mới + bản vừa bị thay thế) → bản cũ hơn tự xoá, repo không phình.
  - Phiên Claude Code **không tạo được GitHub Releases** (lỗi 403) → vì vậy dùng nhánh `apk`.
- Trong app (`Updater.java`):
  1. Tự kiểm tra `https://raw.githubusercontent.com/nguyentai219/App-cap-nhat/main/<mã-app>/latest.json` **mỗi lần mở app** (sau ~30 giây,
     lúc app đã chạy ổn định) và 6 giờ / lần nếu app mở lâu. Nút **"Kiểm tra cập nhật"** trong Cài đặt → kiểm tra ngay; tải xong bản mới
     thì nút đổi thành **"Cập nhật ngay"** (bấm là mở màn hình cài). (Từ mẫu Tube 1.7.8 — bản mẫu cũ chỉ kiểm tra 6 giờ / lần và hộp hỏi
     hiện ở màn chính PHÍA SAU màn Cài đặt nên người dùng không thấy: app nào đã tích hợp bản cũ hãy chép lại Updater.java.mau + làm Bước 4 mới.)
  2. `versionCode` trên mạng lớn hơn bản đang cài → **tự tải APK** ở chế độ nền → kiểm tra **SHA-256**, **đúng tên gói**, **số phiên bản
     lớn hơn**, **ký đúng khoá của app đang cài** (sai bất kỳ → xoá, không cài).
  3. Lúc app **rảnh** (không đang phát / đang hát / đang làm việc quan trọng) → hộp **"Cập nhật ngay / Để sau"** → màn hình cài của Android
     (người dùng bấm "Cập nhật" 1 lần — Android không cho app thường tự cài im lặng).
  4. **Để sau** → lần mở app sau nhắc lại (APK đã tải sẵn được nhớ, không chờ đủ 6 giờ).
  5. **Bắt buộc** (`"mandatory": true` — CHỈ khi người dùng yêu cầu): hộp hỏi không có "Để sau", không tắt được, hỏi lại mỗi lần quay lại app.
  6. Android 8+ chưa cho phép "cài ứng dụng không rõ nguồn gốc" → mở đúng màn hình cho phép; quay lại app thì tự mở màn hình cài.
  7. Không tự tải / tự cài được → vẫn **thông báo có bản mới** kèm nút **"Mở trang tải"** (trình duyệt).
  8. Mọi bước ghi vào nhật ký lỗi của app (dòng bắt đầu `[Cập nhật]`).

---

## 1. Chuẩn bị trong phiên làm việc của app

1. Thêm repo vào phiên với quyền ghi: công cụ `add_repo` (owner `nguyentai219`, repo `App-cap-nhat`, access `push`), rồi clone:
   ```
   git clone --depth 1 https://github.com/nguyentai219/app-cap-nhat /home/user/app-cap-nhat
   ```
   (Nếu người dùng gửi file nén có thư mục `cong-cu-cap-nhat/` thì trong đó cũng có đủ các file mẫu + công cụ.)
2. Chọn **mã app** = tên thư mục trên repo: chữ thường không dấu, số, gạch ngang. Đã dùng: `tube`, `karaoke`. **Tải Nhạc Video: `tai-video`.**
   App mới: đặt mã mới, KHÔNG trùng mã đã có. Mã này phải **giống hệt** ở code app và ở lệnh phát hành.
3. Xác định: tên gói Android (VD `com.taivideo.app`), lúc nào app **bận** (không được hiện hộp hỏi), hàm ghi nhật ký lỗi của app,
   chỗ đặt nút "Kiểm tra cập nhật" trong Cài đặt.

---

## 2. Thêm mã vào app (4 bước)

### Bước 1 — chép 2 file Java
```
cp /home/user/app-cap-nhat/cong-cu/Updater.java.mau         ma-nguon/src/<đường/dẫn/gói>/Updater.java
cp /home/user/app-cap-nhat/cong-cu/UpdateProvider.java.mau  ma-nguon/src/<đường/dẫn/gói>/UpdateProvider.java
sed -i 's/__PKG__/<tên.gói>/' ma-nguon/src/<đường/dẫn/gói>/Updater.java ma-nguon/src/<đường/dẫn/gói>/UpdateProvider.java
```
VD Tải Nhạc Video: `<đường/dẫn/gói>` = `com/taivideo/app`, `<tên.gói>` = `com.taivideo.app`.
Hai file chỉ dùng Java + Android API 23 (không lambda, không thư viện ngoài) → build được bằng `build.sh` sẵn có (android.jar API 23, dx).
**Không sửa logic** trong 2 file này (giữ giống hệt mọi app để dễ bảo trì); muốn sửa thì sửa bản mẫu trong repo rồi chép lại cho mọi app.

### Bước 2 — `AndroidManifest.xml`
```xml
<!-- tự cập nhật: mở màn hình cài bản mới (Android 8+) -->
<uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />
...
<application ...>
    ...
    <!-- đưa APK bản cập nhật cho trình cài đặt của Android (Android 7+) -->
    <provider android:name=".UpdateProvider" android:authorities="<tên.gói>.update"
        android:exported="false" android:grantUriPermissions="true" />
</application>
```
Đã có quyền `INTERNET`. `authorities` PHẢI đúng `<tên.gói>.update` (Updater dùng chuỗi này).

### Bước 3 — Activity chính
```java
Updater updater;

// CUỐI onCreate (sau khi dựng xong giao diện):
updater = new Updater(this, "<mã-app>", new Updater.Host() {
    public boolean busy() { return /* true khi đang phát video / đang hát / đang làm việc không nên cắt ngang */ false; }
    public void log(String m) { /* ghi vào nhật ký lỗi của app, VD Diag.log(Diag.P, m) hoặc KLog.log(m) */ }
});
updater.start();

// TRONG onResume():
if (updater != null) updater.onResume();
```
Đã dùng:

| App | mã app | busy() | log() |
|---|---|---|---|
| Tube | `tube` | `isPlayingNow() \|\| customView != null` | `Diag.log(Diag.P, m)` |
| Hát Karaoke | `karaoke` | `wantVid != null` (đang hát) | `KLog.log(m)` |
| **Tải Nhạc Video (đề xuất)** | `tai-video` | `isPlayingNow() \|\| customView != null` (đang phát video ở tab YouTube / tab Phát, đang toàn màn hình). Việc TẢI chạy nền KHÔNG tính là bận — cài bản mới thì Android tắt app, lần mở sau các mục đang tải tự tải tiếp | `Diag.log(Diag.P, m)` |

### Bước 4 — Nút "Kiểm tra cập nhật" / "Cập nhật ngay" trong Cài đặt
- Bấm → nếu `updater.isReady()` (đã tải xong bản mới) thì `updater.install()` (mở màn hình cài), ngược lại `updater.check(true)`
  (kiểm tra ngay, báo kết quả kể cả khi đang là bản mới nhất, hỏi cài ngay kể cả đã bấm "Để sau").
- Dòng trạng thái: `updater.status()`; tên bản đã tải: `updater.readyName()`.
- **BẮT BUỘC nếu Cài đặt là Activity RIÊNG**: `onResume` gọi `updater.attach(this, listener)` + `updater.onResume()`, `onPause` gọi
  `updater.detach(this)` — để hộp hỏi / màn hình cài hiện trên màn Cài đặt (không bị che sau màn chính), và `listener` được gọi mỗi khi
  trạng thái đổi (đổi chữ trên nút ngay khi tải xong).
- Cài đặt dựng bằng Java (như Tube 1.7.8 `SettingsActivity`):
  ```java
  header("Cập nhật app");
  upInfo = text("", 14, 0xFFBBBBBB);
  upBtn = button("Kiểm tra cập nhật", "App tự kiểm tra bản mới mỗi lần mở (sau ~30 giây), tự tải sẵn rồi hỏi cài.", new Runnable() { public void run() {
      MainActivity a = MainActivity.inst; if (a == null || a.updater == null) return;
      if (a.updater.isReady()) a.updater.install(); else a.updater.check(true);
  }}, false);   // button() trả về Button
  refreshUpdate();

  void refreshUpdate() {   // gọi trong onResume và trong listener
      MainActivity a = MainActivity.inst; if (upInfo == null || upBtn == null || a == null || a.updater == null) return;
      upInfo.setText(a.updater.status());
      upBtn.setText(a.updater.isReady() ? "⬇ Cập nhật ngay (bản " + a.updater.readyName() + ")" : "Kiểm tra cập nhật");
  }
  protected void onResume() { super.onResume(); MainActivity m = MainActivity.inst;
      if (m != null && m.updater != null) { m.updater.attach(this, upListener); m.updater.onResume(); } refreshUpdate(); }
  protected void onPause() { super.onPause(); MainActivity m = MainActivity.inst; if (m != null && m.updater != null) m.updater.detach(this); }
  ```
- Cài đặt dựng bằng HTML trong WebView (như Hát Karaoke `ui.html`): thêm 2 hàm cầu nối
  ```java
  @JavascriptInterface public void checkUpdate() { runOnUiThread(new Runnable() { public void run() { if (updater != null) { if (updater.isReady()) updater.install(); else updater.check(true); } } }); }
  @JavascriptInterface public String updateStatus() { return updater != null ? updater.status() : ""; }
  @JavascriptInterface public String updateReady() { return updater != null && updater.isReady() ? updater.readyName() : ""; }   // khác "" → chữ nút "Cập nhật ngay"
  ```
  và 1 mục trong trang Cài đặt gọi `checkUpdate()`, hiện `updateStatus()` (đọc lại sau 4 giây và 12 giây).

### Ghi chú riêng cho Tải Nhạc Video
- App có **hạn sử dụng** (1.0.6, `License.java`): vẫn phải **kiểm tra + cài được cập nhật cả khi đã hết hạn** (bản mới có thể sửa lỗi hạn
  dùng) → gọi `updater.start()` độc lập với việc khoá app; nếu màn khoá là Activity riêng thì gọi `updater.onResume()` ở đó hoặc thêm nút
  "Kiểm tra cập nhật" trên màn khoá.
- Các tab TikTok / Facebook / X / Telegram: không ảnh hưởng; chỉ cần `busy()` đúng lúc đang phát video.

---

## 3. Build + phát hành mỗi bản mới

1. Tăng `versionCode` (+1) và `versionName` như quy tắc của app, build, **ký đúng khoá cũ**, chạy bài thử.
2. Lần đầu tích hợp: phát hành cả **bản ngay trước đó** (để có "bản vừa bị thay thế" cho người dùng quay lại khi cần), rồi tới bản mới:
   ```
   cd /home/user/app-cap-nhat
   cong-cu/phat-hanh.sh <mã-app> <file-bản-trước.apk> <versionName-trước> <versionCode-trước> "<ghi chú>"
   cong-cu/phat-hanh.sh <mã-app> <file-bản-mới.apk>   <versionName>       <versionCode>       "Thêm tự cập nhật: …"
   ```
   VD Tải Nhạc Video (thay số cho đúng): `TEN_APP="Tải Nhạc Video" cong-cu/phat-hanh.sh tai-video ma-nguon/build/TaiVideo.apk 1.0.8 9 "Thêm tự cập nhật…"`
   - `TEN_APP` = tên hiển thị trong ghi chú commit; `TEN_FILE` = tiền tố tên file APK (mặc định: tube → Tube, karaoke → HatKaraoke,
     tai-video → TaiNhacVideo, app khác → mã app).
   - `--bat-buoc` ở cuối = BẮT BUỘC cập nhật — **chỉ khi người dùng yêu cầu rõ**.
3. Công cụ tự: ghi đè nhánh `apk` (giữ 2 bản mới nhất, xoá bản cũ hơn) → ghi `latest.json` → push `main` → **tải lại APK từ link trong
   latest.json và so SHA-256** (in "Kiểm tra tải lại: SHA-256 khớp"). Công cụ **từ chối** versionCode nhỏ hơn bản đang có.
4. Sau đó vẫn **bàn giao như cũ**: gửi `.zip` đầy đủ + `.apk` riêng; báo kèm link `https://github.com/nguyentai219/App-cap-nhat/tree/apk/<mã-app>`.
   Kiểm tra APK gửi người dùng trùng với bản trên GitHub: `cmp <apk> <(curl -s <link apk trong latest.json>)`.
5. Ghi quy tắc "mỗi bản mới: chạy `cong-cu/phat-hanh.sh`" vào biên bản bàn giao (BAN-GIAO-PHIEN-MOI.md) + LENH-NHAC-PHIEN-MOI.txt của app,
   chép thư mục `cong-cu/` vào file nén (thư mục `cong-cu-cap-nhat/`).

---

## 4. Kiểm tra

- **Build**: `aapt dump badging` thấy `uses-permission: name='android.permission.REQUEST_INSTALL_PACKAGES'`.
- **Phát hành**: `curl -s https://raw.githubusercontent.com/nguyentai219/App-cap-nhat/main/<mã-app>/latest.json` đúng versionCode / SHA-256;
  `git fetch --depth 1 origin apk && git ls-tree -r --name-only FETCH_HEAD` chỉ 2 APK / app.
- **Xoá bản cũ**: thử trên bản sao cục bộ (bare repo) với `KHONG_KIEM_TRA=1` — phát hành bản thứ 3 → bản cũ nhất bị xoá (đã thử ở Tube).
- **Trên máy thật** (người dùng): cài tay bản có tự cập nhật → phát hành 1 bản thử tăng số → mở app, Cài đặt → "Kiểm tra cập nhật" →
  hộp hỏi → "Cập nhật ngay" → màn hình cài Android → cài xong app mở lại đúng bản mới; thử "Để sau" → mở lại app → được nhắc lại.
  Máy chủ phát triển KHÔNG chạy được Android → luôn nói rõ phần này chưa thử được.

---

## 5. Lỗi hay gặp

| Hiện tượng | Nguyên nhân / cách xử lý |
|---|---|
| App không thấy bản mới | `versionCode` trong latest.json không lớn hơn bản đang cài; mã app trong code ≠ tên thư mục; mới mở app chưa tới 30 giây (bấm "Kiểm tra cập nhật"); GitHub raw trễ vài phút sau khi push |
| "APK ký bằng khoá khác — từ chối" | APK phát hành ký sai khoá — build lại bằng đúng khoá của app (người dùng không cài đè được bản khác khoá) |
| "APK tải về sai mã kiểm tra" | file APK trên nhánh `apk` khác file đã tính SHA-256 — chạy lại `phat-hanh.sh` |
| Bấm Cập nhật mà không có màn hình cài | chưa cho phép nguồn không rõ (app tự mở màn hình cho phép); một số tivi box chặn cài ngoài cửa hàng → bật "Nguồn không xác định" cho app trong cài đặt của tivi; hoặc dùng nút "Mở trang tải" |
| `phat-hanh.sh` báo 403 khi push | repo chưa được thêm vào phiên với quyền `push` (`add_repo`) |
| `phat-hanh.sh` báo "versionCode … nhỏ hơn bản đang có" | quên tăng versionCode, hoặc phiên khác đã phát hành bản cao hơn → lấy file bàn giao mới nhất làm tiếp, không phát hành đè |
| Repo bị GitHub gỡ / báo cáo | app vẫn chạy, chỉ mất kênh tự cập nhật; tiếp tục gửi APK trực tiếp |

App dạng **web** (VD Mủ Cao Su — APK chỉ là vỏ mở trang web): KHÔNG cần cơ chế này, web tự cập nhật khi sửa trang.

---

## 6. Đoạn lệnh mẫu dán vào phiên làm việc của 1 app

```
Hãy tích hợp TỰ CẬP NHẬT cho app này theo hướng dẫn cong-cu/HUONG-DAN-TICH-HOP.md trong repo GitHub nguyentai219/App-cap-nhat
(thêm repo vào phiên với quyền push rồi clone). Mã app: <mã-app>. Kiểm tra mỗi lần mở app (sau ~30 giây) + 6 giờ / lần, có nút "Kiểm tra cập nhật" (tải xong thành "Cập nhật ngay") trong Cài đặt,
cho phép "Để sau" (bắt buộc cập nhật chỉ khi tôi yêu cầu). Tăng phiên bản, build, chạy bài thử, phát hành lên repo bằng
cong-cu/phat-hanh.sh (cả bản trước để giữ 2 bản), ghi quy tắc "mỗi bản mới tự đưa lên GitHub" vào biên bản bàn giao, rồi gửi tôi
file .zip đầy đủ + .apk riêng. Bản đầu có tự cập nhật tôi sẽ cài tay 1 lần.
```
