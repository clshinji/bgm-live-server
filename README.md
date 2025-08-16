# BGM Live Streaming System

Ubuntu VPS上でOBS Studio + mpvを使用した24時間BGM配信システム

## 📁 プロジェクト構成

```
bgm-live/
├── scripts/              # セットアップスクリプト
│   ├── install.sh        # システムインストール
│   ├── setup_systemd_services.sh  # systemdサービス設定
│   ├── setup_audio.sh    # 音声ルーティング設定
│   └── setup_obs_config.sh  # OBS基本設定
├── docs/                 # ドキュメント
│   ├── memo.md          # システム構成メモ
│   └── SETUP_GUIDE.md   # 詳細セットアップガイド
├── assets/               # 配信用アセット
│   ├── banner.jpg       # バナー画像
│   ├── wall-paper.mp4   # 背景動画
│   ├── wall-paper.png   # 背景画像
│   └── clock.md         # 時計表示設定
├── music/                # 音楽ファイル（Bossa Nova系楽曲）
│   ├── Bossa-Nova-v0-0/ # ボサノバ楽曲コレクション
│   ├── Bossa-Nova-v3-1/ # ボサノバ楽曲コレクション v3.1
│   └── ...              # その他バージョン
└── logs/                 # システムログ
    └── playlist_build.log  # プレイリスト構築ログ
```

## 🎵 音楽コレクション

このプロジェクトでは、主にボサノバ楽曲を使用したBGMライブストリーミングを行います。

- **Bossa Nova Collection**: 複数のバージョンに分かれた豊富なボサノバ楽曲
- **高品質音源**: MP3形式での配信用音楽ファイル
- **連続再生**: 途切れることのないBGM配信

## 🚀 クイックスタート

### 新しいVPS環境での構築

```bash
# 1. リポジトリクローン
git clone <repository-url>
cd bgm-live

# 2. スクリプトに実行権限付与
chmod +x scripts/*.sh

# 3. システム構築（ユーザー名指定）
sudo ./scripts/install.sh tunenest
sudo ./scripts/setup_systemd_services.sh tunenest
sudo ./scripts/setup_audio.sh tunenest
sudo ./scripts/setup_obs_config.sh tunenest

# 4. サービス開始
sudo -u tunenest systemctl --user enable --now bgm-sink.service
sudo -u tunenest systemctl --user enable --now bgm-player.service
sudo -u tunenest systemctl --user enable --now bgm-playlist.path
```

詳細な手順は [`docs/SETUP_GUIDE.md`](docs/SETUP_GUIDE.md) を参照してください。

### 前提条件

- Ubuntu 24.04 LTS
- sudo権限を持つユーザー
- Gnome Desktop環境

## 🎯 システム概要

### アーキテクチャ
```
音楽ファイル → mpv → PulseAudio仮想シンク "BGM" → BGM.monitor → OBS Studio → 配信
```

### 主要機能
- **イベント駆動プレイリスト更新**: musicディレクトリ監視で自動更新
- **systemd管理**: ユーザーサービスによる自動起動・再起動
- **音声分離**: 仮想シンクによるBGM専用音声ルーティング
- **24時間配信**: 安定した連続配信システム

## 📖 ドキュメント

- [`docs/SETUP_GUIDE.md`](docs/SETUP_GUIDE.md) - 詳細なセットアップガイド
- [`docs/memo.md`](docs/memo.md) - システム構成メモ

## 🛠️ スクリプト

- [`scripts/install.sh`](scripts/install.sh) - 基本パッケージインストール
- [`scripts/setup_systemd_services.sh`](scripts/setup_systemd_services.sh) - systemdサービス設定
- [`scripts/setup_audio.sh`](scripts/setup_audio.sh) - 音声ルーティング設定
- [`scripts/setup_obs_config.sh`](scripts/setup_obs_config.sh) - OBS Studio基本設定

## 🔧 運用管理

### サービス制御
```bash
# サービス状態確認
sudo -u tunenest systemctl --user status bgm-player.service bgm-sink.service bgm-playlist.path

# サービス再起動
sudo -u tunenest systemctl --user restart bgm-player.service

# systemd設定編集
sudo -u tunenest vim ~/.config/systemd/user/bgm-player.service

# 設定変更後のリロード
sudo -u tunenest systemctl --user daemon-reload

# ログ確認
sudo -u tunenest tail -f /home/tunenest/bgm-live/logs/playlist_build.log
```

### 音声デバイス確認
```bash
# PulseAudioシンク一覧
sudo -u tunenest pactl list sinks short

# 音声ソース一覧
sudo -u tunenest pactl list sources short
```

## 🎵 音楽ライブラリ

### 楽曲管理
- **自動プレイリスト生成**: musicディレクトリ監視による自動更新
- **対応フォーマット**: MP3, FLAC, WAV, M4A, AAC, OGG
- **現在の楽曲数**: 280曲（Bossa Nova系）

### 楽曲追加方法
```bash
# 新しい楽曲をmusicディレクトリに追加
cp new_songs/*.mp3 /home/tunenest/bgm-live/music/

# プレイリストが自動更新されることを確認
tail -f /home/tunenest/bgm-live/logs/playlist_build.log
```

## 🔒 セキュリティ

- SSH鍵認証（カスタムポート使用）
- PulseAudio仮想シンクによる音声分離
- systemdユーザーサービスによる権限分離
- ログローテーション設定

## 📝 ライセンス

音楽ファイルの使用については、各楽曲の著作権に従ってください。

## 📞 サポート

質問や問題がある場合は、Issueを作成してください。

---

## 📞 サポート

質問や問題がある場合は、Issueを作成してください。

---

### 更新履歴

* 2025-08-14: OBS+mpv+仮想Sinkによる24/7配信手順を追加（プレイリスト自動化、ログ記録、SYS分離、運用/監視/集計を含む）

---

**注意**: このプロジェクトは教育・個人利用目的です。商用利用の際は、使用する楽曲の著作権を確認してください。
