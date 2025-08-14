#!/bin/bash
# BGM Live Stream Startup Script
# 再起動後に実行してください

echo "Starting BGM Live Stream Environment..."

# PulseAudioの再起動
echo "Restarting PulseAudio..."
pulseaudio --kill 2>/dev/null || true
sleep 1
pulseaudio --start --log-target=syslog

# 仮想デバイスの確認
echo "Checking virtual audio devices..."
sleep 2

echo ""
echo "=== Audio Device Status ==="
echo "Available sinks:"
pactl list sinks short
echo ""
echo "Available sources:"
pactl list sources short
echo ""
echo "Current default sink:"
pactl get-default-sink
echo ""

echo "BGM Live Stream Environment is ready!"
echo ""
echo "Next steps:"
echo "1. Start OBS Studio: obs-studio"
echo "2. Configure Audio Input Capture to use 'Virtual_BGM_Source'"
echo "3. Start playing BGM through any audio player"
echo "4. Begin streaming!"