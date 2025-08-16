#!/usr/bin/env bash
set -euo pipefail

# OBS Studio設定セットアップスクリプト
USER_NAME="${1:-$USER}"
if [[ -z "$USER_NAME" ]]; then
    echo "Usage: $0 [username]"
    echo "Example: $0 tunenest"
    exit 1
fi

USER_HOME="/home/$USER_NAME"
BGM_DIR="$USER_HOME/bgm-live"
OBS_CONFIG_DIR="$USER_HOME/.config/obs-studio"

echo "=== OBS Studio Configuration Setup for user: $USER_NAME ==="

# ユーザー存在確認
if ! id "$USER_NAME" >/dev/null 2>&1; then
    echo "Error: User $USER_NAME does not exist"
    exit 1
fi

# OBS設定ディレクトリ作成
sudo -u "$USER_NAME" mkdir -p "$OBS_CONFIG_DIR"/{basic,plugin_config,logs,profiler_data,updates}

# 1. OBSグローバル設定
echo "Creating OBS global configuration..."
sudo -u "$USER_NAME" cat > "$OBS_CONFIG_DIR/global.ini" << 'EOF'
[General]
MaxLogs=10
InfoIncrement=-1
ProcessPriority=Normal
EnableAutoUpdates=true
BrowserHWAccel=false

[Video]
Renderer=OpenGL

[Locations]
Configuration=/home/tunenest/.config
SceneCollections=/home/tunenest/.config
Profiles=/home/tunenest/.config

[PropertiesWindow]
cx=720
cy=580
EOF

# 2. デフォルトアセットファイルのダウンロード/準備
echo "Setting up default assets..."

# サンプル背景画像（1x1ピクセルの透明PNG）
sudo -u "$USER_NAME" cat > "$BGM_DIR/assets/default-background.png" << 'EOF'
iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==
EOF

# 3. HTMLクロック用のシンプルテンプレート作成
sudo -u "$USER_NAME" mkdir -p "$BGM_DIR/assets/clock"
sudo -u "$USER_NAME" cat > "$BGM_DIR/assets/clock/simple-clock.html" << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <style>
        body {
            margin: 0;
            padding: 20px;
            background: transparent;
            font-family: 'Courier New', monospace;
            color: white;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.8);
        }
        .clock {
            font-size: 48px;
            font-weight: bold;
            text-align: center;
        }
        .date {
            font-size: 24px;
            text-align: center;
            margin-top: 10px;
        }
    </style>
</head>
<body>
    <div class="clock" id="clock"></div>
    <div class="date" id="date"></div>
    
    <script>
        function updateTime() {
            const now = new Date();
            const time = now.toLocaleTimeString('ja-JP', {hour12: false});
            const date = now.toLocaleDateString('ja-JP');
            
            document.getElementById('clock').textContent = time;
            document.getElementById('date').textContent = date;
        }
        
        updateTime();
        setInterval(updateTime, 1000);
    </script>
</body>
</html>
EOF

echo "=== OBS configuration setup completed ==="
echo "Configuration files created in: $OBS_CONFIG_DIR"
echo "Default assets created in: $BGM_DIR/assets/"
echo ""
echo "Manual OBS configuration required:"
echo "1. Launch OBS Studio as user $USER_NAME"
echo "2. Create new scene 'bgm-live'"
echo "3. Add audio source: BGM.monitor (from PulseAudio)"
echo "4. Add browser source: $BGM_DIR/assets/clock/simple-clock.html"
echo "5. Add image/video source: background assets"
echo "6. Configure streaming settings (RTMP URL and key)"