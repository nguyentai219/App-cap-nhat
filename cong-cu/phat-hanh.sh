#!/bin/bash
# Phát hành 1 phiên bản APK lên repo nguyentai219/App-cap-nhat để app TỰ CẬP NHẬT.
#   cong-cu/phat-hanh.sh <app> <file.apk> <versionName> <versionCode> "<ghi chú thay đổi>" [--bat-buoc]
#   <app>: mã app = tên thư mục, chữ thường không dấu, nối bằng gạch ngang (tube, karaoke, tai-video, app-moi…) — PHẢI trùng chuỗi
#          truyền vào new Updater(this, "<app>", …) trong app. App đọc <app>/latest.json trên nhánh main mỗi 6 giờ.
#   Biến tuỳ chọn: TEN_APP="Tên hiển thị" (mặc định theo mã app), TEN_FILE="TienTo" (tên file APK = TienTo-<versionName>.apk).
#   --bat-buoc: bản cập nhật BẮT BUỘC (hộp hỏi không có "Để sau") — CHỈ khi người dùng yêu cầu.
# Cách lưu (phiên Claude Code không được tạo Releases): APK nằm ở NHÁNH `apk`, mỗi lần phát hành nhánh này được GHI ĐÈ bằng 1 commit
# duy nhất chỉ chứa 2 bản mới nhất của mỗi app (bản mới + bản vừa bị thay thế) → bản cũ hơn tự xoá, lịch sử không tích luỹ, repo không phình.
# Làm: lấy APK đang có ở nhánh apk → thêm bản mới, giữ bản trước, xoá bản cũ hơn → push --force nhánh apk
#      → ghi <app>/latest.json (link tải raw, SHA-256, kích thước, ghi chú, bắt buộc?, bản trước) → commit + push main → tải lại kiểm tra SHA-256.
set -euo pipefail
R=nguyentai219/App-cap-nhat
APP=${1:?app}; APK=${2:?apk}; VN=${3:?versionName}; VC=${4:?versionCode}; NOTES=${5:-}; MUST=false
[ "${6:-}" = "--bat-buoc" ] && MUST=true
[[ "$APP" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "mã app chỉ gồm chữ thường không dấu, số, gạch ngang (VD tai-video)"; exit 1; }
[[ "$VC" =~ ^[0-9]+$ ]] || { echo "versionCode phải là số"; exit 1; }
[ -f "$APK" ] || { echo "không thấy $APK"; exit 1; }
APK=$(readlink -f "$APK")
cd "$(dirname "$0")/.."
PREFIX=${TEN_FILE:-$(case "$APP" in tube) echo Tube;; karaoke) echo HatKaraoke;; tai-video) echo TaiNhacVideo;; *) echo "$APP";; esac)}
NAME_FILE="$PREFIX-$VN.apk"
TITLE=${TEN_APP:-$(case "$APP" in tube) echo "Tube";; karaoke) echo "Hát Karaoke";; tai-video) echo "Tải Nhạc Video";; *) echo "$APP";; esac)}
# chặn phát hành nhầm: versionCode phải LỚN HƠN bản đang mới nhất (trừ khi phát hành lại đúng bản đó)
if [ -f "$APP/latest.json" ]; then CUR=$(jq -r .versionCode "$APP/latest.json"); [ "$VC" -ge "$CUR" ] || { echo "versionCode $VC nhỏ hơn bản đang có $CUR — dừng"; exit 1; }; fi
SHA=$(sha256sum "$APK" | cut -d' ' -f1); SIZE=$(stat -c %s "$APK")
URL="https://raw.githubusercontent.com/$R/apk/$APP/$NAME_FILE"
PAGE="https://github.com/$R/tree/apk/$APP"
ORIGIN=$(git remote get-url origin)
git pull -q --rebase origin main 2>/dev/null || true
# bản đang là "mới nhất" trước lần phát hành này → thành "bản vừa bị thay thế"
PREVFILE=""; PREV=null
if [ -f "$APP/latest.json" ] && [ "$(jq -r .versionCode "$APP/latest.json")" != "$VC" ]; then
  PREVFILE=$(basename "$(jq -r .apk "$APP/latest.json")")
  PREV=$(jq -c '{versionName, versionCode, apk, sha256}' "$APP/latest.json")
elif [ -f "$APP/latest.json" ]; then
  PREV=$(jq -c .previous "$APP/latest.json"); PREVFILE=$( [ "$PREV" != null ] && basename "$(jq -r .previous.apk "$APP/latest.json")" || true)
fi
# 1. nhánh apk: lấy nội dung hiện có, cập nhật thư mục của app này, ghi đè nhánh bằng 1 commit
T=$(mktemp -d)
if git ls-remote --exit-code --heads origin apk >/dev/null 2>&1; then
  git fetch -q --depth 1 origin apk && git archive FETCH_HEAD | tar -x -C "$T"
fi
mkdir -p "$T/$APP"
cp "$APK" "$T/$APP/$NAME_FILE"
for f in "$T/$APP"/*.apk; do b=$(basename "$f"); [ "$b" = "$NAME_FILE" ] || [ "$b" = "$PREVFILE" ] || { echo "Xoá bản cũ $APP/$b"; rm -f "$f"; }; done
cat > "$T/README.md" <<TXT
# Nhánh apk — file APK để các app tự cập nhật
Nhánh này bị GHI ĐÈ mỗi lần phát hành (1 commit duy nhất), chỉ giữ 2 bản mới nhất của mỗi app. Thông tin phiên bản: nhánh main, <app>/latest.json.
TXT
( cd "$T" && git init -q && git checkout -q --orphan apk && git add -A \
  && git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "APK hiện có (ghi đè mỗi lần phát hành): $(cd "$T" && ls */*.apk | tr '\n' ' ')" \
  && for i in 1 2 3 4; do git push -q -f "$ORIGIN" apk:apk && break || sleep $((i*2)); done )
rm -rf "$T"
# 2. latest.json trên main
mkdir -p "$APP"   # app mới phát hành lần đầu: chưa có thư mục trên main
jq -n --arg app "$APP" --arg vn "$VN" --argjson vc "$VC" --arg apk "$URL" --arg page "$PAGE" --arg sha "$SHA" --argjson size "$SIZE" \
  --arg notes "$NOTES" --argjson must "$MUST" --arg date "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --argjson prev "$PREV" \
  '{app:$app, versionName:$vn, versionCode:$vc, apk:$apk, page:$page, sha256:$sha, size:$size, notes:$notes, mandatory:$must, date:$date, previous:$prev}' \
  > "$APP/latest.json"
git add "$APP/latest.json"
git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "$TITLE $VN: phát hành bản cập nhật" -m "versionCode $VC, SHA-256 $SHA, bắt buộc: $MUST" || true
for i in 1 2 3 4; do git push -q origin HEAD:main && break || sleep $((i*2)); done
# 3. kiểm tra: tải lại APK từ link trong latest.json, so SHA-256 (raw có thể trễ vài phút sau khi push)
[ -n "${KHONG_KIEM_TRA:-}" ] || for i in 1 2 3 4 5 6; do
  GOT=$(curl -fsSL "$URL?t=$(date +%s)" 2>/dev/null | sha256sum | cut -d' ' -f1 || true)
  [ "$GOT" = "$SHA" ] && { echo "Kiểm tra tải lại: SHA-256 khớp"; break; }
  [ $i = 6 ] && echo "CẢNH BÁO: chưa tải lại được APK đúng SHA-256 (GitHub có thể còn trễ, thử lại sau)"; sleep 10
done
echo "XONG: $TITLE $VN (versionCode $VC)  $URL  sha256=$SHA  bắt buộc=$MUST"
