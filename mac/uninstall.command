#!/bin/zsh
# Melepas penghubung otomatis. Folder plugin tidak dihapus.
LABEL=local.figma-localization
if launchctl bootout "gui/$UID/$LABEL" 2>/dev/null; then
  # macOS butuh sesaat untuk melepas port setelah layanan dihentikan.
  for i in {1..10}; do launchctl print "gui/$UID/$LABEL" >/dev/null 2>&1 || break; sleep 0.5; done
  sleep 1
fi
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist" "$HOME/Library/Application Support/$LABEL/server.py"
rmdir "$HOME/Library/Application Support/$LABEL" 2>/dev/null
echo "Penghubung otomatis sudah dilepas."
