# OpenCaps

**Caps Lock を、Mac を起こしたままにするスイッチに。**

[![Platform](https://img.shields.io/badge/platform-macOS%2014%2B-4B9BFF)](https://www.apple.com/jp/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9%2B-F05138)](https://www.swift.org/)
[![License](https://img.shields.io/badge/license-MIT-25C486)](LICENSE)

OpenCaps は、Caps Lock のオン／オフで Mac のスリープを防ぐオープンソースの macOS アプリです。
Caps Lock をオンにしても大文字固定にならず、**小文字のまま入力でき、Shift で大文字**になります。キーボードの Caps Lock は「スリープ防止スイッチ」としてそのまま使えます。

淡いブルーのキャンバスに白い角丸カード、丸ゴシックの太い見出し、マスコット、曲線の矢印、ピル型ボタンを取り入れた日本語インターフェースです。

![ホーム画面](previews/home-on.png)

## キーボードと連携せずに使う

1. メニューバーの OpenCaps アイコンをクリックし、「メニューバーのみ（Caps Lock 連携なし）」をオンにします。初回案内では「メニューバーのみ」を選べます。
2. 蓋を閉じて使うには「蓋を閉じても」からヘルパーを一度だけセットアップします（管理者権限が必要）。
3. メニューバーで「スリープ防止をオンにする」を押し、「蓋を閉じても」が「作動中」になってから蓋を閉じます。終了時は「おやすみにする」を押します。自動オフも使えます。

このモードでは Caps Lock の監視・変更と入力フィルターが止まり、アクセシビリティの許可は不要です。モードは保存されますが、切り替え時とアプリの再起動時はスリープ防止がオフになります。連携に戻すと現在の Caps Lock の状態が反映されます。

## アプリの更新

設定の「スリープ」で操作モードをいつでも変更できます。「アップデート」では、初期設定で1日1回、起動中に GitHub Releases の最新版を確認します。「今すぐ確認」は自動確認をオフにしていても使えます。

新しい版があるとメニューバーのポップオーバーに「更新あり」が表示されます。設定の「更新して再起動」を押すと ZIP をダウンロードし、GitHub が提供する SHA-256、コード署名の整合性、アプリの識別子、バージョンを照合して更新します。配布版はアドホック署名で、開発者の本人確認や Apple の公証はありません。更新できない場合は [Releases](https://github.com/hiromame-s46/OpenCaps/releases/latest) の DMG から上書きしてください。

## 特徴

- **Caps Lock オン＝スリープ防止**：Caps Lock がオンの間だけ、Mac がアイドルでスリープしません。
- **大文字固定を防ぐ**：`caps lock` + `a` は `a` のまま、`Shift` + `a` で `A` になります。Caps Lock のランプ／状態は通常どおり切り替わります。
- **蓋を閉じてもスリープしない（オプション）**：MacBook の蓋を閉じたままでも動かせるよう、管理者権限で小さなヘルパーを一度だけセットアップします。
- **画面もオンのまま（オプション）**：スリープ防止中、ディスプレイが自動で暗くなりません。
- **自動オフタイマー**：オフ / 15分 / 30分 / 1時間 / 2時間 / 4時間 / 8時間。スリープ防止をオンにした時点から数え、時間が来たら自動でオフにします。
- **メニューバー常駐**：Caps Lock アイコン（青＝スリープ防止中、赤＝要確認）をクリックするとポップオーバーが開きます。右クリックでネイティブメニュー。
- **ログイン時に自動で開く**：`/Applications` または `~/Applications` に置いたとき有効になります。
- **プライバシー第一**：テレメトリなし、キー入力内容の保存・送信なし。依存パッケージなし。
- **ユニバーサルバイナリ**：Apple Silicon と Intel の両方で動作します（macOS 14 以降）。

## スクリーンショット

| オンボーディング | タイピングとアクセシビリティ |
| --- | --- |
| ![オンボーディング](previews/onboarding-0-welcome.png) | ![タイピング](previews/onboarding-2-typing.png) |
| **ホーム（おやすみ中）** | **設定** |
| ![ホーム（オフ）](previews/home-off.png) | ![設定](previews/settings.png) |

その他のプレビューは [`previews/`](previews/) にあります（ホームのオン状態、ヘルパー設定、メニューバーのポップオーバー、アプリアイコンなど）。

## インストール

### 必要な環境

- macOS 14 Sonoma 以降
- Apple Silicon または Intel Mac（ユニバーサルバイナリ）
- 蓋を閉じたまま使う場合のみ、管理者パスワード（セットアップ時に 1 回）

### 方法 1：リリースの DMG を使う（おすすめ）

1. GitHub の **Releases** ページから最新の `OpenCaps-x.y.z.dmg` をダウンロードします。
2. DMG を開き、`OpenCaps.app` を `Applications` フォルダへドラッグします。
3. `Applications` フォルダの OpenCaps を起動します。

> **初回起動時の注意**
> 現在のリリースビルドは ad-hoc 署名（Apple の Developer ID 署名・公証なし）です。
> 「開発元を確認できないため、OpenCaps を開けません」と表示された場合は、次のいずれかで起動してください。
>
> - **macOS 14**：`OpenCaps.app` を右クリック（control キーを押しながらクリック）→ **「開く」** を選びます。2 回目以降は通常どおりダブルクリックで開けます。
> - **macOS 15 以降**：いったん起動を試みたあと、**システム設定 →「プライバシーとセキュリティ」** を開き、下部の「OpenCaps がブロックされました」の横にある **「このまま開く」**（Open Anyway）を押します。管理者パスワードを求められたら入力します。
>
> ターミナルから許可する場合は次のコマンドでも起動できます。
>
> ```sh
> xattr -dr com.apple.quarantine /Applications/OpenCaps.app
> open /Applications/OpenCaps.app
> ```
>
> ダウンロードしたファイルは `SHA256SUMS.txt` で検証できます。
>
> ```sh
> shasum -a 256 -c SHA256SUMS.txt
> ```

### 方法 2：インストールスクリプトを使う

リポジトリをクローン（またはダウンロード）したあとで：

```sh
./scripts/install.sh
```

アプリをビルドして `/Applications/OpenCaps.app` にコピーし、検疫属性を削除して起動します。管理者権限が必要な場合は `sudo` を求められます。すでにビルド済みの場合は `./scripts/install.sh --skip-build` を使えます。

### 方法 3：ソースからビルドする

必要環境：macOS 14 以降、Swift 5.9 以降のツールチェーン（Command Line Tools のみで OK、Xcode 不要、外部依存なし）。

```sh
git clone https://github.com/hiromame-s46/OpenCaps.git
cd OpenCaps

# アプリをビルド（dist/OpenCaps.app を生成、ad-hoc 署名）
./scripts/build-app.sh

# そのまま起動
open dist/OpenCaps.app
```

便利なオプション：

```sh
./scripts/build-app.sh debug            # デバッグビルド
./scripts/build-app.sh release --native # この Mac のアーキテクチャだけで高速にビルド
./scripts/package-release.sh            # DMG / ZIP / SHA256SUMS を dist/release に生成
```

## 初回セットアップ

1. 起動すると 4 ステップのオンボーディングが始まります。
2. **押すだけ。オンで起きてる、オフでおやすみ。** でオン／オフの動きを確認します。
3. **Caps Lock は、スイッチだけ。** で **アクセシビリティ** の「許可する」を押し、システム設定で OpenCaps をオンにします。
   - 許可されると自動でイベントフィルターが有効になります。画面のテスト欄で `caps lock` → 小文字、`Shift + A` → 大文字を確認できます。
4. **最後に、蓋を閉じる準備。** で、必要なら **「蓋を閉じてもスリープしない」** の「セットアップ」を押します（管理者パスワードが 1 回必要）。ログイン時の自動起動もここで設定できます（既定でオン）。
5. 「OpenCaps をはじめる」でホームへ。あとは Caps Lock をオンにするだけです。

蓋を閉じない使い方なら、ヘルパーのセットアップは不要です（蓋を開けている間のスリープ防止は、権限なしの `IOPMAssertion` だけで動きます）。

## 使い方

### ホーム

- 大きなカードのボタン、またはキーボードの Caps Lock でオン／オフを切り替えます。
- **自動オフ**：オフ / 30分 / 1時間 / 2時間のショートカット。設定画面では 15分・4時間・8時間も選べます。
- **画面もオンのまま**：オンにすると、スリープ防止中に画面が自動で暗くなりません。
- **蓋を閉じても**：ヘルパーの状態表示とセットアップ。
- **タイピングはそのまま**：状態に応じた案内、キーの例、テスト用の入力欄。

### メニューバー

- メニューバーの Caps Lock アイコンをクリックするとポップオーバーが開きます。
- アイコンの色：通常（おやすみ中）／青（スリープ防止中）／赤（状態の確認が必要）。
- ポップオーバーからオン／オフ、自動オフ、画面もオンのまま、ヘルパー状態の確認、設定を開く、終了ができます。
- 右クリック（または control + クリック）で「OpenCaps を開く」「設定…」「OpenCaps を終了」のメニューを表示します。

### 設定

- **スリープ**：蓋を閉じてもスリープしない（セットアップ／再セットアップ／削除）、画面もオンのままにする、自動オフタイマー。
- **タイピング**：大文字固定を防ぐ（オン／オフ）、アクセシビリティの状態と許可ボタン、テスト欄。
- **一般**：ログイン時に自動で開く、はじめの案内をもう一度見る。

ウィンドウを閉じてもアプリは終了せず、メニューバーに常駐します。完全に終了するにはメニューバーまたはポップオーバーの終了ボタンを使ってください（終了時にスリープ防止とリースは解除されます）。

## 仕組み

### 1. Caps Lock をスイッチとして読む／切り替える

- `IOHIDGetModifierLockState(kIOHIDCapsLockState)` で 100ms ごとにハードウェアの Caps Lock 状態を読み取ります。
- アプリ内のボタンや自動オフから切り替えるときは `IOHIDSetModifierLockState` を使い、連続一致を確認して反映を検証します。

### 2. 大文字固定を防ぐ（アクセシビリティ）

- `CGEvent.tapCreate`（`.cgSessionEventTap` / `.headInsertEventTap` / `.defaultTap`）でキーボードイベントを監視し、`keyDown` / `keyUp` / `flagsChanged` から `.maskAlphaShift` だけを取り除きます。
- Caps Lock キー（keyCode 57）の `flagsChanged` は抑止し、`.maskShift` など他の修飾キーはそのまま通します。
- タイムアウトでタップが無効化されたら自動で再有効化します。2 秒ごとに権限状態を確認し、システム設定で許可したあと自動でフィルターが立ち上がります。
- キーコードや入力文字は保存・送信しません。

### 3. 通常のスリープ防止（権限不要）

- スリープ防止中、`IOPMAssertionCreateWithName("PreventUserIdleSystemSleep")` と `ProcessInfo.beginActivity([.userInitiated, .idleSystemSleepDisabled])` を保持します。
- 「画面もオンのまま」がオンのときは `PreventUserIdleDisplaySleep` と `.idleDisplaySleepDisabled` も追加します。

### 4. 蓋を閉じてもスリープしない（特権ヘルパー）

sudoers を編集せず、常駐デーモン＋リースファイル方式で実現しています。

- インストール先：
  - ヘルパー本体：`/Library/PrivilegedHelperTools/com.opencaps.helper`
  - LaunchDaemon：`/Library/LaunchDaemons/com.opencaps.helper.plist`（`com.opencaps.helper`、`RunAtLoad` + `KeepAlive`）
  - リースファイル：`/Library/Application Support/OpenCaps/awake-lease`（ディレクトリは root 所有、ファイルだけインストールユーザーが書き込み可能）
  - ログ：`/Library/Logs/OpenCaps/helper.err.log`
- アプリは スリープ防止中、1 秒ごとにリースファイルへ `1` を上書きします。オフ・終了・自動オフ時は `0` を書きます。
- 特権ヘルパーはコマンドや IPC を受け付けず、250ms ごとにリースファイルだけを監視します。内容が `1` かつ更新から 4 秒以内のときだけ `/usr/bin/pmset -a disablesleep 1` を実行し、`pmset -g` の `SleepDisabled` で反映を検証します。リースが古い・`0`・存在しない場合は `pmset -a disablesleep 0` で通常のスリープに戻します。
- アプリがクラッシュ・強制終了しても 4 秒でリースが期限切れになり、通常のスリープへ自動復帰します。ヘルパーは `SIGTERM` 受信時や起動時にも `disablesleep 0` を適用します。
- インストール／削除はアプリ内の `scripts/install-helper.sh` / `scripts/uninstall-helper.sh` を `/usr/bin/osascript` の `do shell script ... with administrator privileges` で実行します。キャンセル時は何も変更しません。
- アプリは 2 秒ごとに `pmset -g` を読み、スリープ防止の指定と `SleepDisabled` が食い違ったまま 3.5 秒以上経つと「要確認」表示にします。

> 注意：`pmset -a disablesleep 1` は蓋を閉じてもスリープしない代わりに、発熱・バッテリー消費が増えます。スリープ防止をオフにするか、自動オフタイマーを併用してください。スリープ防止がオフのときは必ず通常のスリープ設定に戻ります。

## アンインストール

1. 設定画面の「スリープ」→「ヘルパーを削除」で特権ヘルパーを削除します（蓋を閉じたまま使わない場合は必須ではありません）。
2. 設定画面で「ログイン時に自動で開く」をオフにします（任意）。
3. OpenCaps を終了し、`/Applications/OpenCaps.app` をゴミ箱へ移動します。

スクリプトでまとめて削除する場合：

```sh
./scripts/uninstall.sh
```

このスクリプトはアプリの終了、特権ヘルパーの停止と削除、`pmset -a disablesleep 0` による通常スリープへの復帰、`/Applications` と `~/Applications` の OpenCaps.app の削除、`com.opencaps.app` の設定削除を行います。ヘルパーの削除には管理者パスワードが必要です。

手動でヘルパーだけを削除する場合：

```sh
sudo /bin/zsh /Applications/OpenCaps.app/Contents/Resources/scripts/uninstall-helper.sh
```

（アプリを先に削除した場合は、リポジトリの `resources/scripts/uninstall-helper.sh` を `sudo /bin/zsh` で実行してください。）

## トラブルシューティング

### Caps Lock をオンにしても大文字のままになる

- 設定 →「タイピング」→「大文字固定を防ぐ」がオンになっているか確認してください。
- 「アクセシビリティ」が「許可済み」になっているか確認してください。許可したあと自動で有効にならない場合は、OpenCaps を一度終了して起動し直すか、システム設定 →「プライバシーとセキュリティ」→「アクセシビリティ」で OpenCaps をオンにしてください。
- アクセシビリティの許可を変更したあとは、アプリの再起動が必要な場合があります。

### 蓋を閉じるとスリープしてしまう

- ホームまたは設定の「蓋を閉じても」が「準備OK」または「作動中」になっているか確認してください。
- 「要確認」と表示される場合は「再セットアップ」を試してください。
- 次のコマンドで状態を確認できます。

```sh
pmset -g | grep -i sleepdisabled
cat "/Library/Application Support/OpenCaps/awake-lease"
tail -n 50 /Library/Logs/OpenCaps/helper.err.log
```

- スリープ防止がオンのときは `SleepDisabled 1`、リースが `1` になっているのが正常です。オフのときは `SleepDisabled 0` に戻ります。
- 蓋を閉じた状態で外部ディスプレイや電源なしで使う場合など、macOS のバージョンや機種によっては期待どおりに動かないことがあります。

### 初回起動時に「開発元を確認できないため開けません」と出る

- macOS 14 では `OpenCaps.app` を右クリック →「開く」を選びます。
- macOS 15 以降では、起動を試みたあと **システム設定 →「プライバシーとセキュリティ」** の「このまま開く」を押します。
- 詳しくは「[方法 1：リリースの DMG を使う](#方法-1リリースの-dmg-を使うおすすめ)」を参照してください。

### ログイン時の自動起動をオンにできない

- `OpenCaps.app` が `/Applications` または `~/Applications` にある必要があります。それ以外の場所（例：`dist/` やデスクトップ）ではトグルが無効になります。
- システム設定 →「一般」→「ログイン項目」で OpenCaps がオンになっているか確認してください。

### メニューバーのアイコンが見つからない

- アプリは終了してもメニューバーに常駐します。ノッチのある MacBook では、メニューバーの項目が多くて隠れていないか確認してください。
- メニューバーに表示されない場合は、OpenCaps をいったん終了して起動し直してください。

## プライバシーとセキュリティ

- **更新の確認**：GitHub に公開版の情報を問い合わせます。設定で自動確認をオフにできます。テレメトリはありません。
- **入力内容の保存・送信なし**：イベントタップは `.maskAlphaShift` フラグをメモリ上で外すだけで、キーコードや入力文字を記録しません。
- **最小権限のヘルパー**：特権ヘルパーは外部からコマンドを受け付けず、リースファイルの監視と `pmset` の切り替えだけを行います。`/etc/sudoers` は変更しません。
- **フェイルセーフ**：アプリが落ちてもリースは 4 秒で失効し、通常のスリープに戻ります。
- セキュリティ上の問題は公開 Issue に書かず、[SECURITY.md](SECURITY.md) の手順で非公開に報告してください。

## 開発

```sh
# テスト（Swift Testing、XCTest 不要）
swift test

# 画面プレビューの書き出し（previews/ に 2x PNG）
dist/OpenCaps.app/Contents/MacOS/OpenCaps --snapshot "$PWD/previews"

# アイコンだけ書き出す
dist/OpenCaps.app/Contents/MacOS/OpenCaps --render-icon /tmp/icon-1024.png
```

`--snapshot` は SwiftUI の `ImageRenderer` で各画面を描画します。スクリーンショット権限なしでデザインを確認できるよう、スナップショット時だけ `ScrollView` と `TextField` を静的な表示に置き換えています。

### 構成

```text
Package.swift
Sources/
  OpenCapsCore/        # リース判定・タイマー計算・イベントフラグ規則・pmset 出力解析
  OpenCaps/            # SwiftUI アプリ本体
    AppState.swift     # 状態管理・ポーリング・自動オフ・ヘルパー連携
    AppDelegate.swift  # ウィンドウ・メニューバー常駐・ログイン起動判定
    StatusItemController.swift
    Services/          # IOKit Caps Lock、CGEvent タップ、IOPMAssertion、ヘルパー操作
    Design/            # テーマ、共通コンポーネント、マスコット、キーキャップ
    Views/             # オンボーディング、ホーム、設定、サイドバー、ポップオーバー
    SnapshotRenderer.swift
  OpenCapsHelper/      # 特権デーモン（daemon サブコマンドのみ）
Tests/OpenCapsTests/   # Swift Testing による Core ロジックのテスト
resources/
  Info.plist
  com.opencaps.helper.plist
  fonts/               # M PLUS Rounded 1c（OFL）3 ウェイト + OFL.txt
  scripts/             # ヘルパーのインストール／アンインストール
scripts/
  build-app.sh         # .app のビルド（ユニバーサル、ad-hoc または Developer ID 署名）
  package-release.sh   # DMG / ZIP / SHA256SUMS の生成（任意で公証）
  install.sh           # /Applications へのインストールと起動
  uninstall.sh         # アプリ・ヘルパー・設定の削除
previews/              # 各画面のプレビュー PNG
.github/workflows/     # CI とタグ push 時のリリース
```

### ビルド環境に関する補足

- Xcode なし（Command Line Tools のみ）でもビルドできるよう、SwiftUI の `@State` マクロの代わりに同じ `State` 型を指す `@LocalState` エイリアスを使っています（`Sources/OpenCaps/Design/Theme.swift`）。
- テストは `XCTest` が CommandLineTools に含まれないため Swift Testing で書いています。
- 既定のビルドは ad-hoc 署名です。Developer ID 署名と公証を行う場合は次のように実行します。

```sh
export CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"
xcrun notarytool store-credentials opencaps-notary \
  --apple-id you@example.com --team-id TEAMID --password app-specific-password
export NOTARY_PROFILE=opencaps-notary
./scripts/package-release.sh
```

### リリース手順（メンテナー向け）

1. `Sources/OpenCapsCore/AppInfo.swift` と `resources/Info.plist` のバージョンを更新し、`CHANGELOG.md` に追記します。
2. コミットして `vX.Y.Z` タグを push します。
3. GitHub Actions の **Release** ワークフローがテスト・ユニバーサルビルド・DMG/ZIP 作成を行い、GitHub Release に `OpenCaps-X.Y.Z.dmg`、`OpenCaps-X.Y.Z.zip`、`SHA256SUMS.txt` を添付します。

## コントリビュート

バグ報告・機能提案・Pull Request を歓迎します。参加前に [CONTRIBUTING.md](CONTRIBUTING.md) と [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) をお読みください。セキュリティ上の問題は [SECURITY.md](SECURITY.md) へ。

## ライセンス

- OpenCaps 本体およびアイコン・マスコットなどのアートワーク：[MIT License](LICENSE)
- 同梱フォント **M PLUS Rounded 1c**：SIL Open Font License 1.1（[`resources/fonts/OFL.txt`](resources/fonts/OFL.txt)）
- 詳細は [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) を参照してください。

## クレジット

- Caps Lock の状態読み取り・切り替えとイベントタップの考え方は [Capsomnia](https://github.com/fuji-mak/Capsomnia) を参考にしています。OpenCaps は独自の UI・設定・ヘルパー方式（sudoers を変更しないリース方式）を採用しています。

---

## English

OpenCaps is an open-source macOS menu bar app that turns **Caps Lock into a keep-awake switch** while keeping typing normal: Caps Lock no longer forces uppercase, and Shift still types uppercase. It prevents idle sleep while Caps Lock is on, optionally keeps the display awake, supports an auto-off timer, and can keep a MacBook awake with the lid closed via a small privileged helper that watches a lease file (no sudoers changes, fail-safe after 4 seconds). The UI is in Japanese, with a pale blue canvas, rounded white cards, rounded heavy typography, a keycap mascot, curly arrows, and pill-shaped buttons.

- **Requirements:** macOS 14+, Apple Silicon or Intel Mac.
- **Install:** download `OpenCaps-x.y.z.dmg` from Releases and drag the app to Applications, run `./scripts/install.sh`, or build from source with `./scripts/build-app.sh`.
- **First launch:** release builds are ad-hoc signed; on macOS 14 right-click → Open if Gatekeeper blocks the app, and on macOS 15 or later allow it under System Settings → Privacy & Security → Open Anyway. Grant Accessibility access in the onboarding flow so the app can strip only the Caps Lock modifier flag. Closed-lid mode requires a one-time administrator password.
- **Privacy:** no network access, no telemetry, no key content stored or transmitted.
- **Build & test:** `swift test`, `./scripts/build-app.sh`, `./scripts/package-release.sh`.
- **License:** MIT (code and artwork); bundled M PLUS Rounded 1c font under SIL OFL 1.1.

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md) for details.
