# Development tools
echo "Installing vim..."
sudo apt-get install -y vim

# Amazon Q Developer CLI のダウンロードとインストール
mkdir -p ~/.aws
if [ ! -f ~/.aws/q.zip ]; then
    echo "Downloading Amazon Q CLI..."
    curl --proto '=https' --tlsv1.2 -sSf "https://desktop-release.q.us-east-1.amazonaws.com/latest/q-aarch64-linux.zip" -o ~/.aws/q.zip
else
    echo "Amazon Q CLI zip file already exists, skipping download..."
fi
cd ~/.aws
rm -rf q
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