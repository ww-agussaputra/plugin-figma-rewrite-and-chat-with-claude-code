#!/bin/bash
# Pasang atau perbarui plugin langsung dari GitHub:
#   curl -fsSL https://raw.githubusercontent.com/ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code/main/mac/setup.sh | bash
# Folder tujuan bisa diganti lewat REWRITE_CHAT_DIR.
set -euo pipefail

REPO="ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code"
URL="${REWRITE_CHAT_URL:-https://codeload.github.com/$REPO/tar.gz/refs/heads/main}"
DEST="${REWRITE_CHAT_DIR:-$HOME/claude-rewrite-chat}"
PLUGIN_ID='"localization-claude-code-local"'
TMP=""

gagal() { echo "GAGAL: $1" >&2; exit 1; }

# Dibungkus fungsi agar unduhan yang terputus tidak menjalankan skrip setengah jadi.
main() {
  [[ "$(uname)" == Darwin ]] || gagal "Skrip ini untuk Mac. Di Windows, pakai windows/setup.ps1 (lihat README)."
  [[ "$DEST" == /* ]] || gagal "REWRITE_CHAT_DIR harus berupa alamat lengkap yang diawali /."
  local update=""
  if [[ -e "$DEST" ]]; then
    [[ ! -e "$DEST/.git" ]] || gagal "$DEST adalah repo Git. Perbarui dengan git pull, lalu jalankan mac/install.command."
    grep -qs "$PLUGIN_ID" "$DEST/plugin/manifest.json" \
      || gagal "$DEST sudah ada dan bukan folder plugin ini. Pindahkan dulu, atau pilih folder lain lewat REWRITE_CHAT_DIR."
    update=1
  fi

  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  echo "Mengunduh plugin..."
  curl -fsSL "$URL" -o "$TMP/plugin.tar.gz" || gagal "Tidak bisa mengunduh dari GitHub. Periksa koneksi internet."
  mkdir "$TMP/baru"
  tar -xzf "$TMP/plugin.tar.gz" -C "$TMP/baru" --strip-components 1 || gagal "File unduhan rusak. Coba lagi."
  grep -qs "$PLUGIN_ID" "$TMP/baru/mac/plugin/manifest.json" || gagal "Isi unduhan tidak lengkap. Coba lagi."

  mkdir -p "$(dirname "$DEST")"
  [[ -z "$update" ]] || mv "$DEST" "$TMP/lama"
  if ! mv "$TMP/baru/mac" "$DEST"; then
    [[ -z "$update" ]] || mv "$TMP/lama" "$DEST"
    gagal "Tidak bisa menulis ke $DEST."
  fi

  if ! /bin/zsh "$DEST/install.command" </dev/null; then
    echo
    echo "Setelah dibereskan, jalankan perintah pemasangan yang sama sekali lagi."
    exit 1
  fi

  echo
  if [[ -n "$update" ]]; then
    echo "Plugin diperbarui. Tutup lalu buka lagi plugin di Figma."
    echo "Jika belum pernah diimpor ke Figma, file-nya: $DEST/plugin/manifest.json"
  else
    echo "Satu langkah lagi di aplikasi desktop Figma (cukup sekali):"
    echo "  Plugins > Development > Import plugin from manifest..."
    echo "  Pilih file: $DEST/plugin/manifest.json"
    open -R "$DEST/plugin/manifest.json" 2>/dev/null || true
  fi
}

main
