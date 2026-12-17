#!/bin/zsh
# Builds a distributable DMG, ZIP and SHA256SUMS.txt in ./dist/release.
#
# Usage: scripts/package-release.sh [--skip-build]
#
# Environment (optional, for Developer ID distribution):
#   CODESIGN_IDENTITY   "Developer ID Application: ..." passed through to build-app.sh.
#   NOTARY_PROFILE      Keychain profile created with `xcrun notarytool store-credentials`.
#                       When set together with CODESIGN_IDENTITY, the app and DMG are
#                       notarized and stapled.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SKIP_BUILD=0
for arg in "$@"; do
  case "$arg" in
    --skip-build) SKIP_BUILD=1 ;;
    -h|--help)
      /usr/bin/sed -n '2,12p' "$0" | /usr/bin/sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "unknown argument: $arg" >&2
      exit 64
      ;;
  esac
done

APP="$ROOT/dist/OpenCaps.app"
if (( SKIP_BUILD )); then
  [[ -d "$APP" ]] || { echo "missing $APP; run scripts/build-app.sh first" >&2; exit 1; }
else
  "$ROOT/scripts/build-app.sh" release
fi

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
[[ -n "$VERSION" ]] || { echo "could not read bundle version" >&2; exit 1; }
IDENTITY="${CODESIGN_IDENTITY:--}"
NOTARIZE=0
if [[ -n "${NOTARY_PROFILE:-}" && -n "$IDENTITY" && "$IDENTITY" != "-" ]]; then
  NOTARIZE=1
fi

OUT="$ROOT/dist/release"
STAGING="$ROOT/dist/dmg-staging"
DMG="$OUT/OpenCaps-$VERSION.dmg"
ZIP="$OUT/OpenCaps-$VERSION.zip"
/bin/rm -rf "$OUT" "$STAGING"
/bin/mkdir -p "$OUT"

notarize() {
  local target="$1"
  echo "==> notarizing $(basename "$target")"
  /usr/bin/xcrun notarytool submit "$target" --keychain-profile "$NOTARY_PROFILE" --wait
}

if (( NOTARIZE )); then
  NOTARY_APP_ZIP="$ROOT/dist/OpenCaps-notarize.zip"
  /usr/bin/ditto -c -k --keepParent "$APP" "$NOTARY_APP_ZIP"
  notarize "$NOTARY_APP_ZIP"
  /bin/rm -f "$NOTARY_APP_ZIP"
  /usr/bin/xcrun stapler staple "$APP"
fi

echo "==> building DMG"
/bin/mkdir -p "$STAGING"
/usr/bin/ditto "$APP" "$STAGING/OpenCaps.app"
/bin/ln -s /Applications "$STAGING/Applications"
cat > "$STAGING/はじめにお読みください.txt" <<'TXT'
OpenCaps へようこそ
====================

OpenCaps は、Caps Lock を「Mac を起こしたままにするスイッチ」に変えるアプリです。
Caps Lock をオンにしても大文字固定にならず、小文字のまま入力できます（大文字は Shift）。

インストール
------------
1. OpenCaps.app を「アプリケーション」フォルダへドラッグします。
2. 「アプリケーション」フォルダの OpenCaps を開きます。

初回起動について
----------------
このアプリは Apple の公証を受けていないオープンソースビルドです。
「開発元を確認できないため OpenCaps を開けません」と表示された場合:

- macOS 14: OpenCaps.app を右クリック（control キーを押しながらクリック）して
  「開く」を選んでください。2 回目以降は通常どおりダブルクリックで開けます。
- macOS 15 以降: いったん起動を試みたあと、システム設定 >
  「プライバシーとセキュリティ」を開き、「OpenCaps がブロックされました」の横にある
  「このまま開く」を押してください。

はじめの設定
------------
- オンボーディングの案内に沿って、アクセシビリティの許可をオンにします。
  （Caps Lock で大文字にならないようにするために使います。入力内容は見ません。）
- MacBook の蓋を閉じたまま動かす場合は、最後のステップで
  「蓋を閉じてもスリープしない」をセットアップします（管理者パスワードが 1 回必要）。

プライバシー
------------
ネットワーク通信・テレメトリ・入力内容の保存や送信は一切ありません。

詳細・ソースコード・ライセンス
------------------------------
リポジトリの README.md と LICENSE をご覧ください。
TXT
/usr/bin/hdiutil create \
  -volname "OpenCaps $VERSION" \
  -srcfolder "$STAGING" \
  -fs HFS+ \
  -format UDZO \
  -ov \
  "$DMG" >/dev/null

if (( NOTARIZE )); then
  notarize "$DMG"
  /usr/bin/xcrun stapler staple "$DMG"
fi

echo "==> building ZIP"
/usr/bin/ditto -c -k --sequesterRsrc --keepParent "$APP" "$ZIP"

echo "==> writing checksums"
(
  cd "$OUT"
  /usr/bin/shasum -a 256 "OpenCaps-$VERSION.dmg" "OpenCaps-$VERSION.zip" > SHA256SUMS.txt
)

/bin/rm -rf "$STAGING"

echo "Release artifacts:"
ls -lh "$OUT"
