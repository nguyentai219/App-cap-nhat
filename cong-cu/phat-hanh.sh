#!/bin/bash
# Phát hành 1 phiên bản APK lên repo nguyentai219/App-cap-nhat để app TỰ CẬP NHẬT.
#   cong-cu/phat-hanh.sh <app> <file.apk> <versionName> <versionCode> "<ghi chú thay đổi>" [--bat-buoc]
#   <app>: tube | karaoke | tai-video   (thư mục <app>/latest.json — app đọc file này mỗi 6 giờ)
#   --bat-buoc: bản cập nhật BẮT BUỘC (hộp hỏi không có "Để sau") — CHỈ khi người dùng yêu cầu.
# Làm: tạo Release "<app>-v<versionName>" + tải APK lên → ghi <app>/latest.json (link tải, SHA-256, ghi chú) → commit + push main
#      → GIỮ 2 bản mới nhất của app (bản mới + bản vừa bị thay thế), XOÁ các bản cũ hơn (Release + tag) để tiết kiệm dung lượng.
# Cần: gh (đã đăng nhập / qua proxy phiên), jq, git; chạy trong thư mục repo App-cap-nhat.
set -euo pipefail
R=nguyentai219/App-cap-nhat
APP=${1:?app}; APK=${2:?apk}; VN=${3:?versionName}; VC=${4:?versionCode}; NOTES=${5:-}; MUST=false
[ "${6:-}" = "--bat-buoc" ] && MUST=true
case "$APP" in tube|karaoke|tai-video) ;; *) echo "app phải là tube | karaoke | tai-video"; exit 1;; esac
[ -f "$APK" ] || { echo "không thấy $APK"; exit 1; }
cd "$(dirname "$0")/.."
TAG="$APP-v$VN"
NAME_FILE=$(case "$APP" in tube) echo "Tube-$VN.apk";; karaoke) echo "HatKaraoke-$VN.apk";; tai-video) echo "TaiNhacVideo-$VN.apk";; esac)
SHA=$(sha256sum "$APK" | cut -d' ' -f1); SIZE=$(stat -c %s "$APK")
TITLE=$(case "$APP" in tube) echo "Tube";; karaoke) echo "Hát Karaoke";; tai-video) echo "Tải Nhạc Video";; esac)
git pull -q --rebase origin main 2>/dev/null || true
# 1. Release (đã có thì dùng lại, xoá file APK cũ trùng tên)
ID=$(gh api "repos/$R/releases/tags/$TAG" --jq .id 2>/dev/null || true)
if [ -z "$ID" ]; then
  ID=$(gh api -X POST "repos/$R/releases" -f tag_name="$TAG" -f target_commitish=main -f name="$TITLE $VN" \
       -f body="$NOTES"$'\n\n'"versionCode $VC · SHA-256 $SHA"$([ $MUST = true ] && echo $'\n\n**BẮT BUỘC cập nhật**') --jq .id)
fi
for a in $(gh api "repos/$R/releases/$ID/assets" --jq ".[] | select(.name==\"$NAME_FILE\") | .id"); do gh api -X DELETE "repos/$R/releases/assets/$a"; done
URL=$(gh api -X POST "https://uploads.github.com/repos/$R/releases/$ID/assets?name=$NAME_FILE" \
      -H "Content-Type: application/vnd.android.package-archive" --input "$APK" --jq .browser_download_url)
PAGE="https://github.com/$R/releases/tag/$TAG"
# 2. latest.json (giữ thông tin bản trước để quay lại khi cần)
PREV=$( [ -f "$APP/latest.json" ] && jq -c 'if .versionCode != '"$VC"' then {versionName, versionCode, apk, page} else .previous end' "$APP/latest.json" || echo null)
jq -n --arg app "$APP" --arg vn "$VN" --argjson vc "$VC" --arg apk "$URL" --arg page "$PAGE" --arg sha "$SHA" --argjson size "$SIZE" \
  --arg notes "$NOTES" --argjson must "$MUST" --arg date "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --argjson prev "$PREV" \
  '{app:$app, versionName:$vn, versionCode:$vc, apk:$apk, page:$page, sha256:$sha, size:$size, notes:$notes, mandatory:$must, date:$date, previous:$prev}' \
  > "$APP/latest.json"
git add "$APP/latest.json"
git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "$TITLE $VN: phát hành bản cập nhật" -m "versionCode $VC, SHA-256 $SHA" || true
for i in 1 2 3 4; do git push -q origin HEAD:main && break || sleep $((i*2)); done
# 3. Chỉ giữ 2 bản mới nhất của app này (theo thời gian phát hành), xoá bản cũ hơn
gh api "repos/$R/releases" --paginate --jq ".[] | select(.tag_name|startswith(\"$APP-v\")) | [.created_at,.id,.tag_name] | @tsv" \
 | sort -r | tail -n +3 | while IFS=$'\t' read -r _ rid rtag; do
     echo "Xoá bản cũ $rtag"; gh api -X DELETE "repos/$R/releases/$rid"; gh api -X DELETE "repos/$R/git/refs/tags/$rtag" 2>/dev/null || true
   done
echo "XONG: $TAG  $URL  sha256=$SHA  bắt buộc=$MUST"
