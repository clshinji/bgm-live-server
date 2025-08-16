#!/usr/bin/env bash
set -euo pipefail

# systemdサービス設定スクリプト
USER_NAME="${1:-$USER}"
if [[ -z "$USER_NAME" ]]; then
    echo "Usage: $0 [username]"
    echo "Example: $0 tunenest"
    exit 1
fi

USER_HOME="/home/$USER_NAME"
SYSTEMD_DIR="$USER_HOME/.config/systemd/user"
BGM_DIR="$USER_HOME/bgm-live"

echo "=== Setting up systemd services for user: $USER_NAME ==="

# ユーザー存在確認
if ! id "$USER_NAME" >/dev/null 2>&1; then
    echo "Error: User $USER_NAME does not exist"
    exit 1
fi

# systemdディレクトリ作成
sudo -u "$USER_NAME" mkdir -p "$SYSTEMD_DIR"

# 1. BGM sink service
echo "Creating bgm-sink.service..."
sudo -u "$USER_NAME" cat > "$SYSTEMD_DIR/bgm-sink.service" << 'EOF'
[Unit]
Description=Create PulseAudio null sink 'BGM'

[Service]
Type=oneshot
ExecStart=/usr/bin/pactl load-module module-null-sink sink_name=BGM sink_properties=device.description=BGM
RemainAfterExit=yes

[Install]
WantedBy=default.target
EOF

# 2. BGM player service
echo "Creating bgm-player.service..."
sudo -u "$USER_NAME" cat > "$SYSTEMD_DIR/bgm-player.service" << EOF
[Unit]
Description=BGM playlist player (mpv -> PulseAudio sink BGM)
After=default.target

[Service]
Type=simple
# %t は /run/user/UID に展開。--idle=yes で常駐させ、playlist の差し替えに対応
ExecStart=/usr/bin/mpv --no-video --idle=yes --input-ipc-server=%t/mpv-bgm.sock --loop-playlist=inf --shuffle $BGM_DIR/playlist.m3u
Restart=always
RestartSec=2

[Install]
WantedBy=default.target
EOF

# 3. BGM playlist path watcher
echo "Creating bgm-playlist.path..."
sudo -u "$USER_NAME" cat > "$SYSTEMD_DIR/bgm-playlist.path" << EOF
[Unit]
Description=Rebuild playlist on music dir change

[Path]
# ディレクトリの内容変化で発火（作成/削除/rename/属性変更等）
PathModified=$BGM_DIR/music
PathModified=$BGM_DIR/music/*
PathModified=$BGM_DIR/music/*/*
Unit=bgm-playlist.service

[Install]
WantedBy=default.target
EOF

# 4. BGM playlist service
echo "Creating bgm-playlist.service..."
sudo -u "$USER_NAME" cat > "$SYSTEMD_DIR/bgm-playlist.service" << EOF
[Unit]
Description=Rebuild BGM playlist.m3u

[Service]
Type=oneshot
# 同時実行防止ロック
ExecStart=/usr/bin/env flock -n %t/bgm-playlist.lock /bin/bash $BGM_DIR/build_playlist.sh
# 通知は外部スクリプト（失敗してもユニットは成功扱い）
ExecStartPost=-/bin/bash $BGM_DIR/notify_mpv.sh
EOF

# 5. BGM playlist timer (オプション - 定期実行用)
echo "Creating bgm-playlist.timer..."
sudo -u "$USER_NAME" cat > "$SYSTEMD_DIR/bgm-playlist.timer" << 'EOF'
[Unit]
Description=Rebuild BGM playlist periodically
[Timer]
OnCalendar=*:0/10
AccuracySec=1m
Persistent=true
[Install]
WantedBy=timers.target
EOF

# 6. systemdデーモンリロード
echo "Reloading systemd user daemon..."
sudo -u "$USER_NAME" systemctl --user daemon-reload

echo "=== systemd services setup completed ==="
echo "Services created:"
echo "- bgm-sink.service (PulseAudio virtual sink)"
echo "- bgm-player.service (mpv playlist player)"
echo "- bgm-playlist.path (music directory watcher)"
echo "- bgm-playlist.service (playlist rebuilder)"
echo "- bgm-playlist.timer (periodic rebuild - optional)"
echo ""
echo "To start the BGM system:"
echo "sudo -u $USER_NAME systemctl --user enable --now bgm-sink.service"
echo "sudo -u $USER_NAME systemctl --user enable --now bgm-player.service"
echo "sudo -u $USER_NAME systemctl --user enable --now bgm-playlist.path"