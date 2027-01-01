#!/bin/bash
# Dựng tệp .ipa trên máy Mac có Xcode: bash goi.sh
# Cạnh tệp này phải có: vo/ (phần vỏ), web/ (mã app đã rút gọn), thu/ (bài tự thử), so-ban.txt. tools/goi-ipa.mjs xếp sẵn cả thư mục.
# Bài tự thử trong iPhone giả lập phải đạt thì mới ra .ipa. Tệp ra chưa kí bằng tài khoản Apple: Sideloadly kí khi cài.
set -euo pipefail
cd "$(dirname "$0")"
if [ -f nguyen-lieu.tgz ]; then rm -rf vo web thu; tar -xzf nguyen-lieu.tgz; fi # bản trong kho GitHub nén ba thư mục vào một tệp
read -r TEN SO LAN < so-ban.txt
RA="$PWD/ra"; TAM="$PWD/tam"; rm -rf "$RA" "$TAM"; mkdir -p "$RA" "$TAM"
xcodebuild -version

# dung <iphoneos|iphonesimulator> <đích biên dịch> <thư mục ra>
dung() {
  local sdk=$1 dich=$2 app="$3/PTexMaker.app"; mkdir -p "$app"
  xcrun --sdk "$sdk" clang -target "$dich" -isysroot "$(xcrun --sdk "$sdk" --show-sdk-path)" -fobjc-arc -fmodules -fmodules-cache-path="$TAM/mo-dun" -Os -Wall -Werror -framework UIKit -framework WebKit -o "$app/PTexMaker" vo/PTexMaker.m
  cp -R web "$app/web"; cp vo/cau-noi.js "$app/"
  xcrun actool vo/HinhAnh.xcassets --compile "$app" --platform "$sdk" --minimum-deployment-target 16.4 --target-device iphone --target-device ipad --app-icon AppIcon --output-partial-info-plist "$TAM/hinh-$sdk.plist" --output-format human-readable-text
  sed -e "s/@SO@/$SO/" -e "s/@LAN@/$LAN/" vo/Info.plist > "$app/Info.plist"; /usr/libexec/PlistBuddy -c "Merge $TAM/hinh-$sdk.plist" "$app/Info.plist"
  local nen=iPhoneOS; [ "$sdk" = iphonesimulator ] && nen=iPhoneSimulator
  /usr/libexec/PlistBuddy -c "Add :CFBundleSupportedPlatforms array" -c "Add :CFBundleSupportedPlatforms:0 string $nen" -c "Add :DTPlatformName string $sdk" -c "Add :DTSDKName string $sdk$(xcrun --sdk "$sdk" --show-sdk-version)" "$app/Info.plist"
  printf 'APPL????' > "$app/PkgInfo"; plutil -convert binary1 "$app/Info.plist"; plutil -lint "$app/Info.plist"
  [ -f "$app/Assets.car" ] || { echo "Thiếu biểu tượng app"; exit 1; }
}
ki() { xattr -cr "$1"; codesign --force --sign - --timestamp=none "$1"; codesign --verify --strict "$1"; }

echo "== Tự thử trong iPhone giả lập"
dung iphonesimulator arm64-apple-ios16.4-simulator "$TAM/gia"; GIA="$TAM/gia/PTexMaker.app"; cp -R thu/. "$GIA/web/"; ki "$GIA"
MAY=$(xcrun simctl list devices available -j | /usr/bin/python3 -c '
import json, re, sys
ds = [(tuple(map(int, re.findall(r"\d+", k.split("iOS-")[1]))), d["udid"], d["name"]) for k, v in json.load(sys.stdin)["devices"].items() if "iOS-" in k for d in v if d["name"].startswith("iPhone")]
if not ds: sys.exit("Không có iPhone giả lập nào")
b = max(ds, key=lambda x: x[0]); print(b[2], "iOS", ".".join(map(str, b[0])), file=sys.stderr); print(b[1])')
xcrun simctl boot "$MAY" || true; xcrun simctl bootstatus "$MAY" -b
trap 'xcrun simctl shutdown "$MAY" || true' EXIT
xcrun simctl install "$MAY" "$GIA"
for LUOT in 1 2; do # lượt hai xem dữ liệu của lượt một còn không
  KQ="$(xcrun simctl get_app_container "$MAY" vn.ptex.ptexmaker data)/Documents/ket-qua.json"; rm -f "$KQ"
  xcrun simctl launch "$MAY" vn.ptex.ptexmaker -tuThu YES
  for _ in $(seq 120); do [ -s "$KQ" ] && break; sleep 1; done
  xcrun simctl io "$MAY" screenshot "$RA/tu-thu-$LUOT.png" || true
  [ -s "$KQ" ] || { echo "Lượt $LUOT: app không báo kết quả trong 2 phút"; exit 1; }
  cp "$KQ" "$RA/ket-qua-$LUOT.json"; cat "$KQ"; echo; sleep 3; xcrun simctl terminate "$MAY" vn.ptex.ptexmaker
  /usr/bin/python3 - "$KQ" "$LUOT" <<'XEM'
import json, sys
k = json.load(open(sys.argv[1], encoding='utf-8'))
if not k['dat']: sys.exit('Tự thử KHÔNG ĐẠT')
if sys.argv[2] == '2' and not k['conTuLanTruoc']: sys.exit('Tắt app là mất dữ liệu')
XEM
done
xcrun simctl launch "$MAY" vn.ptex.ptexmaker; sleep 10; xcrun simctl io "$MAY" screenshot "$RA/man-hinh.png"

echo "== Gói .ipa"
dung iphoneos arm64-apple-ios16.4 "$TAM/Payload"; APP="$TAM/Payload/PTexMaker.app"; ki "$APP"
[ "$(lipo -archs "$APP/PTexMaker")" = arm64 ]; [ ! -e "$APP/web/tu-thu.html" ]; [ -f "$APP/web/index.html" ]
(cd "$TAM" && zip -qry -X "$RA/PTexMaker-$TEN.ipa" Payload); unzip -tq "$RA/PTexMaker-$TEN.ipa"; shasum -a 256 "$RA/PTexMaker-$TEN.ipa" | tee "$RA/ma-bam.txt"
echo "XONG PTexMaker-$TEN.ipa"
