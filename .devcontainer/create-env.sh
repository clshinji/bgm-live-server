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

# Audio system setup
echo "Installing PulseAudio..."
sudo apt-get install -y pulseaudio pulseaudio-utils

# Development tools
echo "Installing vim..."
sudo apt-get install -y vim

# 必要なツールのインストール
sudo apt-get install -y curl unzip

# PulseAudio Virtual Sink setup
echo "Setting up PulseAudio Virtual Sink..."

# Create PulseAudio configuration directory
mkdir -p ~/.config/pulse

# Create persistent configuration for virtual audio devices
echo "Creating persistent PulseAudio configuration..."
cat > ~/.config/pulse/default.pa << 'EOF'
.include /etc/pulse/default.pa

# Load virtual sink for BGM streaming
load-module module-null-sink sink_name=virtual_bgm_sink sink_properties=device.description="Virtual_BGM_Sink"

# Load virtual source (monitor) for capturing
load-module module-remap-source source_name=virtual_bgm_source master=virtual_bgm_sink.monitor source_properties=device.description="Virtual_BGM_Source"

# Set virtual sink as default
set-default-sink virtual_bgm_sink
EOF

# Start PulseAudio if not running
pulseaudio --start --log-target=syslog

# Wait for PulseAudio to initialize
sleep 2

echo "Virtual audio devices created:"
echo "  - Sink: Virtual_BGM_Sink (for audio output)"
echo "  - Source: Virtual_BGM_Source (for OBS input)"

echo ""
echo "=== Audio Device Verification ==="
echo "Available sinks:"
pactl list sinks short
echo ""
echo "Available sources:"
pactl list sources short
echo ""
echo "Current default sink:"
pactl get-default-sink
echo ""

echo "Environment setup complete!"