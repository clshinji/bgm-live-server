#!/usr/bin/env bash
set -euo pipefail

# BGM Live Streaming System - Installer Script
# Ubuntu 24.04 LTS対応

USER_NAME="${1:-$USER}"
if [[ -z "$USER_NAME" ]]; then
    echo "Usage: $0 [username]"
    echo "Example: $0 tunenest"
    exit 1
fi

BGM_DIR="/home/$USER_NAME/bgm-live"

echo "=== BGM Live Streaming System Installer ==="
echo "Installing for user: $USER_NAME"
echo "Installation directory: $BGM_DIR"

# ユーザー存在確認
if ! id "$USER_NAME" >/dev/null 2>&1; then
    echo "Error: User $USER_NAME does not exist"
    exit 1
fi

# 1. システムパッケージのインストール
echo "Installing system packages..."
sudo apt update
sudo apt install -y \
    obs-studio \
    mpv \
    pulseaudio \
    pulseaudio-utils \
    pipewire \
    pipewire-pulse \
    socat \
    ubuntu-desktop-minimal \
    gnome-shell \
    gdm3

# 2. BGMディレクトリ作成
echo "Creating BGM directory structure..."
sudo -u "$USER_NAME" mkdir -p "$BGM_DIR"/{music,logs,assets,record}

# 3. スクリプトファイルの作成
echo "Creating playlist build script..."
sudo -u "$USER_NAME" cat > "$BGM_DIR/build_playlist.sh" << EOF
#!/usr/bin/env bash
set -euo pipefail
BASE="/home/$USER_NAME/bgm-live"
MUSIC="\$BASE/music"
OUT="\$BASE/playlist.m3u"
LOGS="\$BASE/logs"

tmp="\$(mktemp)"
# サブフォルダも含めて音声ファイル列挙
find "\$MUSIC" -type f \( -iname '*.mp3' -o -iname '*.flac' -o -iname '*.wav' -o -iname '*.m4a' -o -iname '*.aac' -o -iname '*.ogg' \) \\
  -print0 | sort -z | xargs -0 -I{} printf '%s\\n' "{}" > "\$tmp"
mv "\$tmp" "\$OUT"

mkdir -p "\$LOGS"
echo "\$(date -Is) built \$(wc -l < "\$OUT") items" >> "\$LOGS/playlist_build.log"
EOF

echo "Creating mpv notification script..."
sudo -u "$USER_NAME" cat > "$BGM_DIR/notify_mpv.sh" << EOF
#!/usr/bin/env bash
set -euo pipefail
USER_ID=\$(id -u $USER_NAME)
SOCK="/run/user/\$USER_ID/mpv-bgm.sock"
if [[ -S "\$SOCK" ]]; then
  printf '{ "command": ["loadlist", "/home/$USER_NAME/bgm-live/playlist.m3u", "replace"] }\\n' \\
  | socat - "UNIX-CONNECT:\$SOCK",ignoreeof
fi
EOF

# 4. スクリプトに実行権限付与
chmod +x "$BGM_DIR/build_playlist.sh" "$BGM_DIR/notify_mpv.sh"

# 5. systemdサービス設定ディレクトリ作成
sudo -u "$USER_NAME" mkdir -p "/home/$USER_NAME/.config/systemd/user"

echo "Installation completed successfully!"
echo "Next steps:"
echo "1. Run: sudo ./setup_systemd_services.sh $USER_NAME"
echo "2. Add music files to: $BGM_DIR/music/"
echo "3. Configure OBS Studio with the provided scene configuration"
echo "4. Start services: sudo -u $USER_NAME systemctl --user enable --now bgm-sink.service bgm-player.service bgm-playlist.path"