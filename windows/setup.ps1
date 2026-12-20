# Pasang atau perbarui plugin di Windows langsung dari GitHub, lewat PowerShell:
#   irm https://raw.githubusercontent.com/ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code/main/windows/setup.ps1 | iex
# Folder tujuan bisa diganti lewat $env:REWRITE_CHAT_DIR.
& {
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue'
  $repo = 'ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code'
  $url = if ($env:REWRITE_CHAT_URL) { $env:REWRITE_CHAT_URL } else { "https://codeload.github.com/$repo/zip/refs/heads/main" }
  $dest = if ($env:REWRITE_CHAT_DIR) { $env:REWRITE_CHAT_DIR } else { Join-Path $HOME 'claude-rewrite-chat' }
  $tmp = Join-Path ([IO.Path]::GetTempPath()) ('rewrite-chat-' + [guid]::NewGuid())

  function Test-Plugin($folder) {
    $manifest = Join-Path $folder 'plugin\manifest.json'
    (Test-Path -LiteralPath $manifest) -and
      ((Get-Content -LiteralPath $manifest -Raw) -match '"localization-claude-code-local"')
  }

  try {
    if (-not [IO.Path]::IsPathRooted($dest)) { throw 'REWRITE_CHAT_DIR harus berupa alamat lengkap.' }
    $update = Test-Path -LiteralPath $dest
    if ($update) {
      if (Test-Path -LiteralPath (Join-Path $dest '.git')) {
        throw "$dest adalah repo Git. Perbarui dengan git pull, lalu jalankan windows\install.ps1."
      }
      if (-not (Test-Plugin $dest)) {
        throw "$dest sudah ada dan bukan folder plugin ini. Pindahkan dulu, atau pilih folder lain lewat REWRITE_CHAT_DIR."
      }
    }

    New-Item -ItemType Directory -Path $tmp | Out-Null
    Write-Host 'Mengunduh plugin...'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile "$tmp\plugin.zip" }
    catch { throw 'Tidak bisa mengunduh dari GitHub. Periksa koneksi internet.' }
    Expand-Archive -LiteralPath "$tmp\plugin.zip" -DestinationPath "$tmp\isi"
    $new = Join-Path @(Get-ChildItem -LiteralPath "$tmp\isi" -Directory)[0].FullName 'windows'
    if (-not (Test-Plugin $new)) { throw 'Isi unduhan tidak lengkap. Coba lagi.' }

    if ($update) {
      try { Move-Item -LiteralPath $dest -Destination "$tmp\lama" }
      catch { throw "Folder $dest sedang dipakai. Tutup plugin di Figma dan jendela lain yang membukanya, lalu coba lagi." }
    }
    try {
      New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force | Out-Null
      Move-Item -LiteralPath $new -Destination $dest
    } catch {
      if ($update) { Move-Item -LiteralPath "$tmp\lama" -Destination $dest }
      throw "Tidak bisa menulis ke $dest."
    }

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dest 'install.ps1')
    if ($LASTEXITCODE -ne 0) { throw 'Setelah dibereskan, jalankan perintah pemasangan yang sama sekali lagi.' }

    $manifest = Join-Path $dest 'plugin\manifest.json'
    Write-Host ''
    if ($update) {
      Write-Host 'Plugin diperbarui. Tutup lalu buka lagi plugin di Figma.'
      Write-Host "Jika belum pernah diimpor ke Figma, file-nya: $manifest"
    } else {
      Write-Host 'Satu langkah lagi di aplikasi desktop Figma (cukup sekali):'
      Write-Host '  Plugins > Development > Import plugin from manifest...'
      Write-Host "  Pilih file: $manifest"
      if (-not $env:CI) { Start-Process explorer.exe "/select,`"$manifest`"" }
    }
  } catch {
    Write-Host "GAGAL: $($_.Exception.Message)" -ForegroundColor Red
  } finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
  }
}
