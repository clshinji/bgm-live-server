# BGM Live Streaming System - セットアップガイド

新しいVPS Ubuntu環境でBGM配信システムを構築するための手順書です。

## 前提条件

- Ubuntu 24.04 LTS
- sudo権限を持つユーザー
- GUI環境（Gnome Desktop）
- インターネット接続

## インストール手順

### 1. システムの準備

```bash
# ユーザー作成（必要に応じて）
sudo adduser tunenest
sudo usermod -aG sudo tunenest

# システム更新
sudo apt update && sudo apt upgrade -y
```

### 2. BGMシステムのインストール

```bash
# スクリプトに実行権限付与
chmod +x install.sh setup_systemd_services.sh setup_audio.sh setup_obs_config.sh

# 1. 基本システムのインストール
sudo ./install.sh tunenest

# 2. systemdサービスの設定
sudo ./setup_systemd_services.sh tunenest

# 3. 音声ルーティングの設定
sudo ./setup_audio.sh tunenest

# 4. OBS Studio基本設定
sudo ./setup_obs_config.sh tunenest
```

### 3. サービスの起動

```bash
# ユーザーとして実行
sudo -u tunenest systemctl --user enable --now bgm-sink.service
sudo -u tunenest systemctl --user enable --now bgm-player.service
sudo -u tunenest systemctl --user enable --now bgm-playlist.path

# サービス状態確認
sudo -u tunenest systemctl --user status bgm-sink.service
sudo -u tunenest systemctl --user status bgm-player.service
sudo -u tunenest systemctl --user status bgm-playlist.path
```

### 4. 音楽ファイルの追加

```bash
# 音楽ファイルをmusicディレクトリに配置
sudo -u tunenest mkdir -p /home/tunenest/bgm-live/music/
# 音楽ファイルをコピー（例）
sudo -u tunenest cp /path/to/music/*.mp3 /home/tunenest/bgm-live/music/

# プレイリスト自動生成確認
sudo -u tunenest tail -f /home/tunenest/bgm-live/logs/playlist_build.log
```

### 5. OBS Studio設定（GUI操作）

1. **ユーザーセッションでOBS起動:**
   ```bash
   sudo -u tunenest DISPLAY=:0 obs
   ```

2. **シーン設定:**
   - 新しいシーン「bgm-live」作成
   - ソース追加:
     - **音声入力キャプチャ**: "BGM.monitor"を選択
     - **ブラウザソース**: `/home/tunenest/bgm-live/assets/clock/simple-clock.html`
     - **画像ソース**: 背景画像（オプション）

3. **配信設定:**
   - 設定 → 配信
   - サービス: カスタム
   - RTMP URL: 配信先URL
   - ストリームキー: 配信キー

## システム構成

### 音声フロー
```
音楽ファイル → mpv → BGM仮想シンク → BGM.monitor → OBS Studio → 配信
```

### ファイル構成
```
/home/tunenest/bgm-live/
├── music/                 # 音楽ファイル（自動監視）
├── assets/               # 配信用アセット
│   └── clock/           # HTMLクロック
├── logs/                # ログファイル
├── playlist.m3u         # 自動生成プレイリスト
├── build_playlist.sh    # プレイリスト構築スクリプト
└── notify_mpv.sh        # mpv通知スクリプト
```

### systemdサービス
- `bgm-sink.service`: PulseAudio仮想シンク作成
- `bgm-player.service`: mpvプレイリスト再生
- `bgm-playlist.path`: musicディレクトリ監視
- `bgm-playlist.service`: プレイリスト自動更新

## 運用管理

### 基本操作
```bash
# サービス状態確認
sudo -u tunenest systemctl --user status bgm-*

# プレイリスト手動更新
sudo -u tunenest /home/tunenest/bgm-live/build_playlist.sh

# mpvへの新プレイリスト通知
sudo -u tunenest /home/tunenest/bgm-live/notify_mpv.sh

# ログ確認
sudo -u tunenest tail -f /home/tunenest/bgm-live/logs/playlist_build.log
```

### トラブルシューティング
```bash
# 音声デバイス確認
sudo -u tunenest pactl list sinks short
sudo -u tunenest pactl list sources short

# プロセス確認
ps aux | grep -E '(obs|mpv)'

# systemdログ確認
sudo -u tunenest journalctl --user -u bgm-player.service -f
```

## セキュリティ考慮事項

- SSH鍵認証の使用を推奨
- ファイアウォール設定（必要なポートのみ開放）
- OBS配信キーの適切な管理
- 定期的なシステム更新

## パフォーマンス最適化

- CPU使用率監視（OBSは高負荷になる可能性）
- メモリ使用量の監視
- ディスク容量の管理（ログローテーション）
- ネットワーク帯域幅の考慮