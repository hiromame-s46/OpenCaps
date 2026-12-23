# Changelog

All notable changes to OpenCaps are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/ja/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/lang/ja/).

## [Unreleased]

## [1.1.0] - 2026-12-23

### Added

- 初回案内、設定、メニューバーで選べる「メニューバーのみ」モード。
- GitHub Releases の自動・手動確認と、アプリ内からの更新・再起動。

## [1.0.0] - 2026-12-18

### Added

- Caps Lock をオンにしている間だけ Mac のスリープを防ぐスイッチ機能。
- Caps Lock の大文字固定を防ぐイベントフィルター（Caps Lock オンでも小文字のまま、Shift で大文字）。
- 蓋を閉じてもスリープしないための特権ヘルパー（`com.opencaps.helper`）と、リースファイルによる自動復帰機構。
- 画面もオンのままにするオプション。
- 自動オフタイマー（オフ / 15分 / 30分 / 1時間 / 2時間 / 4時間 / 8時間）。アプリ再起動後も残り時間を引き継ぎます。
- メニューバー常駐アイコンとポップオーバー（オン／オフ、自動オフ、画面、ヘルパー状態、設定、終了）。
- 4 ステップの日本語オンボーディング（仕組み、タイピングとアクセシビリティ許可、ヘルパー設定、ログイン時自動起動）。
- 淡いブルーの UI、M PLUS Rounded 1c フォント、キーキャップ型マスコット、アプリアイコン。
- ログイン時の自動起動（`SMAppService.mainApp`）。
- DMG / ZIP / SHA256SUMS を生成するリリーススクリプト、インストール／アンインストールスクリプト。
- GitHub Actions による CI とタグ push 時のリリースワークフロー。
- ネットワーク通信・テレメトリ・入力内容の保存／送信なし。
