# BGM Live Streaming Project

BGM（Background Music）のライブストリーミング配信を行うためのプロジェクトです。

## 📁 プロジェクト構成

```
bgm-live/
├── assets/                 # 配信用アセット
│   ├── banner.png         # バナー画像
│   ├── wall-paper.png     # 背景画像
│   ├── wall-paper.mp4     # 背景動画
│   └── clock.md           # 時計表示設定
├── music/                 # 音楽ファイル（サブディレクトリは除外）
│   ├── Bossa-Nova-v0-0/   # ボサノバ楽曲コレクション
│   ├── Bossa-Nova-v3-1/   # ボサノバ楽曲コレクション v3.1
│   ├── Bossa-Nova-v3-2/   # ボサノバ楽曲コレクション v3.2
│   ├── Bossa-Nova-v3-3/   # ボサノバ楽曲コレクション v3.3
│   ├── Bossa-Nova-v3-4/   # ボサノバ楽曲コレクション v3.4
│   ├── Bossa-Nova-v3-5/   # ボサノバ楽曲コレクション v3.5
│   └── Bossa-Nova-v3-6/   # ボサノバ楽曲コレクション v3.6
├── .devcontainer/         # 開発環境設定
├── .ssh/                  # SSH接続用キー（Git管理外）
└── banner.jpg             # メインバナー
```

## 🎵 音楽コレクション

このプロジェクトでは、主にボサノバ楽曲を使用したBGMライブストリーミングを行います。

- **Bossa Nova Collection**: 複数のバージョンに分かれた豊富なボサノバ楽曲
- **高品質音源**: MP3形式での配信用音楽ファイル
- **連続再生**: 途切れることのないBGM配信

## 🚀 セットアップ

### 前提条件

- Docker（Dev Container使用時）
- FFmpeg（ストリーミング配信用）
- Node.js（配信制御スクリプト用）
- ConoHa VPS（Ubuntu）

### VPS接続

#### SSH接続の設定手順

1. **VPSサーバー側でのSSHキーペア生成**
```bash
# サーバーにログイン後、.sshディレクトリを作成
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# SSH鍵ペアを生成
cd ~/.ssh
ssh-keygen -t rsa -b 2048 -f bgm-live-key

# 公開鍵をauthorized_keysに追加
cat ~/.ssh/bgm-live-key.pub >> ~/.ssh/authorized_keys

# パーミッション設定
chmod 600 ~/.ssh/authorized_keys
chmod 600 ~/.ssh/bgm-live-key
```

2. **秘密鍵をローカルに安全に転送**
```bash
# AWS S3などの安全な方法で秘密鍵をローカルに転送
# サーバー側：秘密鍵の内容を確認
cat ~/.ssh/bgm-live-key

# ローカル側：転送後、適切な場所に配置
chmod 600 ~/.ssh/bgm-live-key
```

3. **SSH接続**
```bash
# VPSに接続（カスタムポート10022）
ssh -i ~/.ssh/bgm-live-key -p 10022 tunenest@163.44.103.112
```

4. **SSH設定ファイルの作成**（オプション）
```bash
# ~/.ssh/config に設定を追加
cat >> ~/.ssh/config << EOF
Host bgm-live
    HostName 163.44.103.112
    Port 10022
    User tunenest
    IdentityFile /workspaces/bgm-live/.ssh/bgm-live-key
EOF

# 設定後は簡単に接続可能
ssh bgm-live
```

#### セキュリティ上の注意事項

- 秘密鍵は必ずパーミッション600に設定
- 公開鍵のみをサーバーに配置
- 秘密鍵の転送には安全な方法（AWS S3等）を使用
- SSH接続には標準ポート以外（10022等）を使用

#### ConoHa VPS初期設定

1. **システムアップデート**
```bash
sudo apt update && sudo apt upgrade -y
```

2. **必要なパッケージのインストール**
```bash
# FFmpeg（ストリーミング用）
sudo apt install ffmpeg -y

# Node.js（配信制御用）
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt install nodejs -y

# その他必要なツール
sudo apt install git curl wget htop -y
```

3. **ファイアウォール設定**
```bash
# UFWの有効化
sudo ufw enable

# SSH接続を許可
sudo ufw allow ssh

# ストリーミング用ポート（必要に応じて）
sudo ufw allow 1935/tcp  # RTMP
sudo ufw allow 8080/tcp  # HTTP配信用

# 設定確認
sudo ufw status
```

### 環境構築

1. リポジトリをクローン
```bash
git clone <repository-url>
cd bgm-live
```

2. Dev Containerを使用する場合
```bash
# VS Codeでプロジェクトを開き、Dev Containerで再オープン
```

3. 環境変数の設定
```bash
# .devcontainer/ytlive.sample.envを参考に環境変数を設定
cp .devcontainer/ytlive.sample.env .env
# 必要な設定値を編集
```

## 📡 ライブストリーミング

### YouTube Live配信

1. YouTube APIの認証情報を設定
2. ストリーミングキーを環境変数に設定
3. 配信スクリプトを実行

### 配信設定

- **解像度**: 1920x1080 (Full HD)
- **フレームレート**: 30fps
- **音声品質**: 128kbps AAC
- **配信プロトコル**: RTMP

## 🎨 アセット管理

### 背景素材

- `assets/wall-paper.mp4`: 動画背景（Git管理対象）
- `assets/wall-paper.png`: 静止画背景
- `assets/banner.png`: 配信バナー

### 表示要素

- リアルタイム時計表示
- 楽曲情報表示
- チャンネル情報

## 🔧 開発

### ディレクトリ構造の管理

- `music/`ディレクトリ自体はGit管理対象
- 音楽ファイル（`.mp3`, `.wav`等）はGit管理外
- `assets/`内の`.mp4`ファイルはGit管理対象

### セキュリティ

- SSH接続用の秘密鍵は`.ssh/`ディレクトリに配置
- 認証情報は環境変数で管理
- 機密情報は`.gitignore`で除外

## 📝 ライセンス

音楽ファイルの使用については、各楽曲の著作権に従ってください。

## 🤝 コントリビューション

1. このリポジトリをフォーク
2. フィーチャーブランチを作成 (`git checkout -b feature/amazing-feature`)
3. 変更をコミット (`git commit -m 'Add some amazing feature'`)
4. ブランチにプッシュ (`git push origin feature/amazing-feature`)
5. プルリクエストを作成

### ファイル転送（SCP）

SSH設定を使用してローカルファイルをサーバーにコピー：

```bash
# ファイルをコピー
scp file.txt bgm-live:/home/tunenest/

# ディレクトリをコピー
scp -r /local/dir bgm-live:/home/tunenest/

# 現在のディレクトリ全体をコピー
scp -r . bgm-live:/home/tunenest/bgm-live/
```

SSH設定により、ホスト名、ポート、ユーザー、秘密鍵が自動的に使用されます。

## 📞 サポート

質問や問題がある場合は、Issueを作成してください。

---

**注意**: このプロジェクトは教育・個人利用目的です。商用利用の際は、使用する楽曲の著作権を確認してください。
