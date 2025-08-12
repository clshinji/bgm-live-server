#!/bin/bash
set -e

echo "Setting up development environment..."

echo "Updating package lists..."
sudo apt-get update

echo "Installing FFmpeg..."
sudo apt-get install -y ffmpeg

echo "Installing software-properties-common..."
sudo apt-get install -y software-properties-common

echo "Adding OBS Studio PPA..."
sudo add-apt-repository -y ppa:obsproject/obs-studio
sudo apt-get update

echo "Installing OBS Studio..."
sudo apt-get install -y obs-studio

# Development tools
echo "Installing vim..."
sudo apt-get install -y vim

# 必要なツールのインストール
sudo apt-get install -y curl unzip

# Amazon Q Developer CLI のダウンロードとインストール
curl --proto '=https' --tlsv1.2 -sSf "https://desktop-release.q.us-east-1.amazonaws.com/latest/q-aarch64-linux.zip" -o q.zip
unzip q.zip
bash q/install.sh
# rm -rf q.zip q

# SSH設定ファイルの作成
echo "Setting up SSH configuration..."
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# SSH設定ファイルに bgm-live ホストを追加
cat >> ~/.ssh/config << 'EOF'

# BGM Live VPS Connection
Host bgm-live
    HostName 163.44.103.112
    Port 10022
    User tunenest
    IdentityFile ~/.ssh/bgm-live-key
EOF

chmod 600 ~/.ssh/config

echo "SSH configuration added for bgm-live host"
echo "To connect: ssh bgm-live"
echo "Note: Place bgm-live-key in ~/.ssh/ directory first"

echo "Environment setup complete!"