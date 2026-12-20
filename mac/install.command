#!/bin/zsh
# Pasang sekali: macOS menyalakan penghubung hanya saat plugin memanggilnya.
set -e
LABEL=local.figma-localization
PORT=4747
SRC="${0:A:h}"
# Disalin ke sini karena layanan latar belakang tidak boleh membaca folder Documents.
APP="$HOME/Library/Application Support/$LABEL"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

gagal() { print -r -- "BELUM TERPASANG: $1"; exit 1; }

echo "Memeriksa kebutuhan..."
if ! xcode-select -p >/dev/null 2>&1 || ! /usr/bin/python3 -c '' >/dev/null 2>&1; then
  xcode-select --install >/dev/null 2>&1 || true
  gagal "Python belum ada. Ikuti jendela pemasangan dari Apple (Command Line Tools), lalu jalankan ini lagi."
fi

CLAUDE=""
for c in "$(whence -p claude || true)" "$HOME/.local/bin/claude" /opt/homebrew/bin/claude /usr/local/bin/claude; do
  if [[ -n $c && -x $c ]]; then CLAUDE="$c"; break; fi
done
[[ -n $CLAUDE ]] || gagal "Claude Code belum ada. Pasang dengan perintah: curl -fsSL https://claude.ai/install.sh | bash"
# Claude Code dari npm membutuhkan node, jadi foldernya ikut dicatat.
NODE="$(whence -p node || true)"
RUN_PATH="${CLAUDE:h}${NODE:+:${NODE:h}}:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

help="$("$CLAUDE" --help 2>&1 || true)"
[[ $help == *--system-prompt-snapshot* && $help == *--safe-mode* ]] \
  || gagal "Versi Claude Code terlalu lama. Perbarui dengan perintah: ${(q)CLAUDE} update"
env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN "$CLAUDE" auth status >/dev/null 2>&1 \
  || gagal "Claude Code belum login. Jalankan: ${(q)CLAUDE} auth login"

xml() { local s="${1//&/&amp;}"; print -r -- "${s//</&lt;}"; }

if launchctl print "gui/$UID/$LABEL" >/dev/null 2>&1; then
  launchctl bootout "gui/$UID/$LABEL"
  sleep 1
fi
if lsof -nP -iTCP:$PORT -sTCP:LISTEN >/dev/null 2>&1; then
  echo "Port $PORT masih dipakai. Tutup jendela start.command, lalu jalankan ini lagi."
  exit 1
fi

mkdir -p "$APP" "$HOME/Library/LaunchAgents"
cp "$SRC/penghubung/server.py" "$APP/server.py"
cat > "$PLIST" <<PLIST_END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array>
    <string>/usr/bin/python3</string><string>$APP/server.py</string><string>--launchd</string>
  </array>
  <key>EnvironmentVariables</key><dict>
    <key>LOCALIZATION_CLAUDE</key><string>$(xml "$CLAUDE")</string>
    <key>PATH</key><string>$(xml "$RUN_PATH")</string>
  </dict>
  <key>ProcessType</key><string>Interactive</string>
  <key>inetdCompatibility</key><dict><key>Wait</key><false/></dict>
  <key>Sockets</key><dict><key>Listener</key><dict>
    <key>SockNodeName</key><string>127.0.0.1</string>
    <key>SockServiceName</key><string>$PORT</string>
    <key>SockFamily</key><string>IPv4</string>
  </dict></dict>
</dict></plist>
PLIST_END
plutil -lint -s "$PLIST"
launchctl bootstrap "gui/$UID" "$PLIST"

code=$(curl -s -m 20 -o /dev/null -w '%{http_code}' -X OPTIONS -H 'Origin: null' "http://localhost:$PORT/rewrite" || true)
if [[ $code == 204 ]]; then
  echo "Terpasang (Mac versi $(<"$SRC/VERSION")). Penghubung sekarang menyala otomatis saat plugin dipakai. Jendela ini boleh ditutup."
else
  echo "Terpasang, tetapi penghubung belum menjawab (kode: $code)."
  exit 1
fi
