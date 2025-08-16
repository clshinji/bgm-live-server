#!/usr/bin/env bash
set -euo pipefail

# 音声ルーティング設定スクリプト
USER_NAME="${1:-$USER}"
if [[ -z "$USER_NAME" ]]; then
    echo "Usage: $0 [username]"
    echo "Example: $0 tunenest"
    exit 1
fi

echo "=== Audio Routing Setup for user: $USER_NAME ==="

# ユーザー存在確認
if ! id "$USER_NAME" >/dev/null 2>&1; then
    echo "Error: User $USER_NAME does not exist"
    exit 1
fi

# 1. PulseAudio/PipeWireの確認
echo "Checking audio system..."
if ! command -v pactl >/dev/null 2>&1; then
    echo "Error: pactl not found. Please install pulseaudio-utils"
    exit 1
fi

# 2. BGM仮想シンクの作成（手動テスト用）
echo "Creating BGM virtual sink for testing..."
sudo -u "$USER_NAME" pactl load-module module-null-sink sink_name=BGM sink_properties=device.description=BGM || echo "BGM sink may already exist"

# 3. 音声デバイス一覧表示
echo "Available audio sinks:"
sudo -u "$USER_NAME" pactl list sinks short

echo "Available audio sources:"
sudo -u "$USER_NAME" pactl list sources short

# 4. mpvのデフォルト音声出力先をBGMシンクに設定
echo "Setting up mpv audio routing..."
USER_HOME="/home/$USER_NAME"
sudo -u "$USER_NAME" mkdir -p "$USER_HOME/.config/mpv"

sudo -u "$USER_NAME" cat > "$USER_HOME/.config/mpv/mpv.conf" << 'EOF'
# BGM配信用mpv設定
audio-device=pulse/BGM
volume=100
EOF

echo "=== Audio routing setup completed ==="
echo "BGM virtual sink created and mpv configured to output to BGM sink"
echo "BGM.monitor source will be available for OBS Studio audio input"