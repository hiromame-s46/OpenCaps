# Contributing to OpenCaps

Thank you for taking the time to improve OpenCaps! バグ報告・機能提案・ドキュメント改善・コード変更を歓迎します。

## はじめる前に

- 大きな変更（新しい権限の追加、アーキテクチャの変更、UI の全面変更など）は、実装前に Issue で相談してください。
- セキュリティ上の問題は公開 Issue に書かず、[SECURITY.md](SECURITY.md) の手順で非公開に報告してください。
- このプロジェクトは [Contributor Covenant](CODE_OF_CONDUCT.md) に従います。

## 開発環境

- macOS 14 以降
- Swift 5.9 以降（Command Line Tools のみでビルド可能。Xcode は不要）
- 依存パッケージなし

```sh
# ネイティブビルド（開発用・高速）
swift build

# テスト（Swift Testing）
swift test

# アプリバンドルの作成（ユニバーサル：arm64 + x86_64）
./scripts/build-app.sh

# この Mac のアーキテクチャだけで速く作る
./scripts/build-app.sh release --native

# 画面プレビューの書き出し（previews/ に 2x PNG）
dist/OpenCaps.app/Contents/MacOS/OpenCaps --snapshot "$PWD/previews"

# リリース成果物（DMG / ZIP / SHA256SUMS）を dist/release に作成
./scripts/package-release.sh
```

### 実機での確認

アクセシビリティ許可や管理者パスワードのダイアログは自動テストできません。UI や権限まわりを変更した場合は、以下を手動で確認してください。

1. `open dist/OpenCaps.app` で起動し、オンボーディングが完了できる。
2. 「許可する」からアクセシビリティを許可したあと、テスト欄で `caps lock` + `a` が小文字、`Shift` + `a` が大文字になる。
3. Caps Lock のオン／オフでメニューバーのアイコンと状態が切り替わる。
4. 必要に応じて「セットアップ」からヘルパーを導入し、蓋を閉じてもスリープしないことを確認する（確認後は設定画面から削除するか `scripts/uninstall.sh` で元に戻せます）。
5. 自動オフタイマーを短い時間（例：15分）で試す場合は、待ち時間を短縮できないので、テスト後にオフに戻す。

## コーディング方針

- **Swift 5 言語モード / SwiftUI（macOS 14+）**。新しい依存パッケージは基本的に追加しないでください。
- ロジックは `Sources/OpenCapsCore` に置き、`Tests/OpenCapsTests` にテストを追加してください。
- UI の文言は日本語です。短く、やさしい言い回しにしてください。
- デザインは `Sources/OpenCaps/Design/Theme.swift` の `Palette` / `OpenCapsFont` / 共通コンポーネントを使ってください（淡いブルー `#EBF6FF` 系の背景、白い角丸カード、M PLUS Rounded 1c の太い見出し、ピル型ボタン）。
- SwiftUI の `@State` マクロは Command Line Tools のみの環境で展開できないため、同じ `State` 型を指す `@LocalState` エイリアスを使っています。新しい View でも `@LocalState` を使用してください。
- **プライバシー不変条件**：ネットワーク通信、テレメトリ、キー入力内容の保存・送信を追加しないでください。
- **特権ヘルパーの原則**：ヘルパーにコマンド実行や IPC を追加せず、リースファイル監視という現在の設計を維持してください。`/etc/sudoers` は変更しません。
- 生成物（`.build/`、`dist/`）はコミットしないでください。`previews/` は更新したらコミットして構いません。

## コミットとプルリクエスト

1. リポジトリをフォークし、`main` から作業ブランチを切ります（例：`feat/menu-bar-shortcuts`、`fix/timer-retry`）。
2. 変更を小さく保ち、テストとドキュメントを更新します。
3. `swift test` と `./scripts/build-app.sh release --native` が通ることを確認します。
4. 変更内容、確認したこと、UI 変更の場合は前後のスクリーンショットを Pull Request に書きます。

コミットメッセージは簡潔な英語または日本語で構いません（例：`fix: retry auto-off when Caps Lock toggle fails`）。

## リリース（メンテナー向け）

1. バージョンを更新します。
   - `Sources/OpenCapsCore/AppInfo.swift` の `version` / `build`
   - `resources/Info.plist` の `CFBundleShortVersionString` / `CFBundleVersion`
   - `CHANGELOG.md`
2. 変更をコミットし、`vX.Y.Z` タグを push します。
3. GitHub Actions の **Release** ワークフローがテスト・ユニバーサルビルド・DMG/ZIP 作成を行い、GitHub Release に成果物を添付します。
4. 配布用に Developer ID 署名と公証を行う場合は、ローカルで認証情報を設定して実行します。

```sh
export CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"
xcrun notarytool store-credentials opencaps-notary --apple-id you@example.com --team-id TEAMID --password app-specific-password
export NOTARY_PROFILE=opencaps-notary
./scripts/package-release.sh
```
