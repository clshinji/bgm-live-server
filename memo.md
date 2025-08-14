あなたはリポジトリ内のドキュメント整備に長けたテクニカルライター兼エディタです。以下を厳密に実行してください。

# ゴール
既存の README.md を、Ubuntu VPS 上で「OBS Studio + mpv + 仮想オーディオ（PulseAudio/PipeWire）」を用いた **24時間BGM配信**の手順で最新化します。すでに他の章が存在する場合は上書きせず、**新規セクションとして追加**または既存の類似章を**差し替え**ます。最終的に、**この章だけを読めば構築〜運用まで完結**する状態にしてください。

# 編集方針
- 文章は **日本語**、CLI手順は **bash** コードブロックで記載。
- **絶対パス**は `/home/tunenest/bgm-live` を既定とし、先頭に「環境に合わせて USERNAME/BASE を変更可」と注記。
- 手順は **検証済みの実コマンド**のみ掲載し、曖昧表現や「例です」は避ける。
- **差分に強い構成**：章・見出し・コードブロックに明確なアンカー（見出し名）を付ける。
- 既存 README のトーンやフォーマットに大きく反しないよう配慮しつつ、**表記ゆれ**（mpv/Mpv等）は統一。
- 「なぜ」を1行で補い、**運用の意図**（なぜ仮想Sinkが必要か、なぜユーザーsystemdか）を明記。
- 最後に **Start/Stop/Restart/Uninstall**、**トラブルシューティング**、**ログ集計** を簡潔に添える。
- 既存のコンテンツは可能な限り保持。重複する古い手順があれば本章に統合し、古い箇所へは参照リンクを追記。

# 作業手順
1) リポジトリの `README.md` を開く。
2) 目次（Table of Contents）がある場合は、本章の見出しを追加。なければ章内に簡易ToCを入れる。
3) 次の「追記対象セクション」を **そのまま** 挿入（または同趣旨の既存章を本内容で置換）。Markdown整形と内部リンクを有効化。
4) 「既存の似た章」が残る場合は、本章へ誘導する注釈を追加し、重複を避ける。
5) コマンド・ファイル内容は**コピペで動く**こと。全コードブロックに言語指定（```bash 等）。
6) 末尾に「更新履歴」を追加し、この差分の要約を記載。
7) 変更を保存し、コミットメッセージ案を提示。

# 追記対象セクション（そのまま使う）
## Ubuntu VPSでOBS+mpvを使った 24時間BGM配信（完全手順）
> 既定のベースパス: `/home/tunenest/bgm-live`  
> ※必要なら `USERNAME` と `BASE` を各自の環境に合わせて変更してください。

### 構成とポイント
- **再生**: `mpv` が `music/` 配下（サブフォルダ含む）をシャッフル無限ループ  
- **ミキシング**: 仮想Sink **BGM** に出力 → OBSは **Monitor of BGM** のみを取り込み（システム音は除外可能）  
- **ログ**: 1曲開始ごとに `logs/plays.tsv` へ `日時/ファイルパス/タイトル/長さ` を追記  
- **常駐**: `systemd --user` で自動再起動、`loginctl linger` でログアウト後も継続  
- **自動更新**: 10分ごとにプレイリストを再生成

### 前提パッケージ（PipeWire/PulseAudio）
```bash
sudo apt update
sudo apt install -y mpv pulseaudio-utils pipewire pipewire-audio-client-libraries wireplumber
systemctl --user enable --now pipewire pipewire-pulse wireplumber
````

### ディレクトリ

```bash
BASE="/home/tunenest/bgm-live"
MUSIC="$BASE/music"
LOGS="$BASE/logs"
mkdir -p "$MUSIC" "$LOGS"
```

### プレイリスト生成スクリプト（サブフォルダ対応）

```bash
cat <<'SH' > /home/tunenest/build_playlist.sh
#!/usr/bin/env bash
set -euo pipefail
BASE="/home/tunenest/bgm-live"
MUSIC="$BASE/music"
OUT="$BASE/playlist.m3u"
LOGS="$BASE/logs"

tmp="$(mktemp)"
find "$MUSIC" -type f \( -iname '*.mp3' -o -iname '*.flac' -o -iname '*.wav' -o -iname '*.m4a' -o -iname '*.aac' -o -iname '*.ogg' \) \
  -print0 | sort -z | xargs -0 -I{} printf '%s\n' "{}" > "$tmp"
mv "$tmp" "$OUT"
mkdir -p "$LOGS"
echo "$(date -Is) built $(wc -l < "$OUT") items" >> "$LOGS/playlist_build.log"
SH
chmod +x /home/tunenest/build_playlist.sh
/home/tunenest/build_playlist.sh
```

### 仮想オーディオSink（BGM）— systemd（ユーザー）

```bash
mkdir -p /home/tunenest/.config/systemd/user
cat <<'UNIT' > /home/tunenest/.config/systemd/user/bgm-sink.service
[Unit]
Description=Create PulseAudio null sink 'BGM'
[Service]
Type=oneshot
ExecStart=/usr/bin/pactl load-module module-null-sink sink_name=BGM sink_properties=device.description=BGM
RemainAfterExit=yes
[Install]
WantedBy=default.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now bgm-sink.service
```

> なぜ必要？: `mpv` の出力先をOS既定出力と分離し、OBSが**BGMだけ**を安全に拾うため。

### mpv ラッパースクリプト（ログ追記付き）

```bash
mkdir -p /home/tunenest/.local/bin
cat <<'SH' > /home/tunenest/.local/bin/bgm-player.sh
#!/usr/bin/env bash
set -euo pipefail
BASE="/home/tunenest/bgm-live"
LOGS="${BASE}/logs"
PLAYLIST="${BASE}/playlist.m3u"
mkdir -p "${LOGS}"

/usr/bin/stdbuf -oL -eL /usr/bin/mpv --no-video \
  --shuffle --loop-playlist=inf --gapless-audio=yes \
  --audio-device=pulse/BGM --replaygain=album --volume=100 \
  --term-playing-msg='START\t${path}\t${media-title}\t${duration}' \
  --playlist="${PLAYLIST}" 2>&1 \
| /usr/bin/awk -v OFS="\t" '/^\s*START\t/ { cmd="date +%FT%T%z"; cmd | getline now; close(cmd); print now,$0; fflush(); }' \
>> "${LOGS}/plays.tsv"
SH
chmod +x /home/tunenest/.local/bin/bgm-player.sh
```

### 再生サービス（bgm-player.service）

```bash
cat <<'UNIT' > /home/tunenest/.config/systemd/user/bgm-player.service
[Unit]
Description=BGM playlist player (mpv -> PulseAudio sink BGM)
After=bgm-sink.service
Wants=bgm-sink.service
[Service]
Type=simple
ExecStart=/home/tunenest/.local/bin/bgm-player.sh
Restart=always
RestartSec=2
[Install]
WantedBy=default.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now bgm-player.service
```

### プレイリスト自動再生成（10分ごと）

```bash
cat <<'UNIT' > /home/tunenest/.config/systemd/user/bgm-playlist.service
[Unit]
Description=Rebuild BGM playlist.m3u
[Service]
Type=oneshot
ExecStart=/home/tunenest/build_playlist.sh
UNIT

cat <<'UNIT' > /home/tunenest/.config/systemd/user/bgm-playlist.timer
[Unit]
Description=Rebuild BGM playlist periodically
[Timer]
OnCalendar=*:0/10
AccuracySec=1m
Persistent=true
[Install]
WantedBy=timers.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now bgm-playlist.timer
```

### ログアウト後も継続（linger）

```bash
sudo loginctl enable-linger tunenest
loginctl show-user tunenest | grep Linger   # Linger=yes を確認
```

### OBS 設定（BGMのみ配信）

* 設定 > オーディオ: **デスクトップ音声 / マイク** を無効化
* シーンに **音声入力キャプチャ（PulseAudio）** を追加 → デバイス: **Monitor of BGM（BGM.monitor）**

### （任意）システム音を完全分離（SYS Sink）

```bash
# SYS仮想Sink & 既定出力をSYSへ
cat <<'UNIT' > /home/tunenest/.config/systemd/user/sys-sink.service
[Unit]
Description=Create PulseAudio null sink 'SYS'
[Service]
Type=oneshot
ExecStart=/usr/bin/pactl load-module module-null-sink sink_name=SYS sink_properties=device.description=SYS
RemainAfterExit=yes
[Install]
WantedBy=default.target
UNIT

cat <<'UNIT' > /home/tunenest/.config/systemd/user/audio-defaults.service
[Unit]
Description=Set default sink to SYS
After=sys-sink.service bgm-sink.service
Wants=sys-sink.service
[Service]
Type=oneshot
ExecStart=/usr/bin/pactl set-default-sink SYS
RemainAfterExit=yes
[Install]
WantedBy=default.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now sys-sink.service audio-defaults.service
```

### 運用（Start/Stop/Restart）

```bash
# 再生開始/再開
systemctl --user enable --now bgm-player.service

# 一時停止（配信停止）
systemctl --user stop bgm-player.service

# 自動起動を無効化
systemctl --user disable bgm-player.service

# プレイリストタイマー停止/無効化
systemctl --user stop bgm-playlist.timer
systemctl --user disable bgm-playlist.timer
```

### 監視・確認

```bash
systemctl --user status bgm-sink.service bgm-player.service bgm-playlist.timer --no-pager
pactl list short sinks | grep -E 'BGM|SYS'
pactl list short sources | grep -i BGM
tail -n 5 /home/tunenest/bgm-live/logs/plays.tsv
```

### 再生回数の集計

```bash
# ファイルパス別
awk -F'\t' '/\tSTART\t/ {cnt[$4]++} END{for (k in cnt) printf "%6d  %s\n", cnt[k], k}' /home/tunenest/bgm-live/logs/plays.tsv | sort -nr | head

# タイトル（タグ）別
awk -F'\t' '/\tSTART\t/ {cnt[$5]++} END{for (k in cnt) printf "%6d  %s\n", cnt[k], k}' /home/tunenest/bgm-live/logs/plays.tsv | sort -nr | head
```

### ログローテーション（任意）

```bash
sudo tee /etc/logrotate.d/bgm-live >/dev/null <<'ROT'
/home/tunenest/bgm-live/logs/plays.tsv {
  weekly
  rotate 4
  missingok
  compress
  notifempty
  copytruncate
}
ROT
```

### トラブルシューティング

* `Failed to enable unit: Unit file ... does not exist`
  → `~/.config/systemd/user/` に配置後、`systemctl --user daemon-reload`
* `Unit ... has a bad unit file setting`
  → 複雑な `ExecStart` を**外部スクリプト化**（上記の `bgm-player.sh` を使用）
* `pactl` が応答しない/ BGMが見えない
  → `systemctl --user enable --now pipewire pipewire-pulse wireplumber`
* BGMが複数見える
  → 余分な `module-null-sink` を `pactl unload-module <ID>` で整理

---

### 更新履歴

* 2025-08-14: OBS+mpv+仮想Sinkによる24/7配信手順を追加（プレイリスト自動化、ログ記録、SYS分離、運用/監視/集計を含む）

# 出力

* 変更済み README.md を保存。
* コミットメッセージ案:
  chore(doc): add Ubuntu OBS+mpv 24/7 BGM streaming guide (virtual sinks, systemd user, playlist timer, logging)




