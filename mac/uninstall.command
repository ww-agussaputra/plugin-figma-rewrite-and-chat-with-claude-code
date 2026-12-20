#!/bin/zsh
# Melepas penghubung otomatis. Folder plugin tidak dihapus.
LABEL=local.figma-localization
launchctl bootout "gui/$UID/$LABEL" 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist" "$HOME/Library/Application Support/$LABEL/server.py"
rmdir "$HOME/Library/Application Support/$LABEL" 2>/dev/null
echo "Penghubung otomatis sudah dilepas."
