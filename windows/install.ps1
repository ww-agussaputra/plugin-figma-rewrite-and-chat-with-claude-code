# Pasang sekali: Windows menyalakan penghubung di latar belakang setiap kali pengguna login.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$name = 'ClaudeRewriteChat'
$port = 4747
$app = Join-Path $env:LOCALAPPDATA 'claude-rewrite-chat'
$server = Join-Path $app 'server.py'

function Stop-Install($message) {
  Write-Host "BELUM TERPASANG: $message" -ForegroundColor Yellow
  exit 1
}

# Jalankan program lain tanpa menganggap keluaran stderr sebagai kegagalan.
function Invoke-Quiet($file, $arguments) {
  $ErrorActionPreference = 'Continue'
  try { (& $file @arguments 2>$null | Out-String).Trim() } catch { $global:LASTEXITCODE = 1; '' }
}

Write-Host 'Memeriksa kebutuhan...'
$pythonw = $null
foreach ($try in @(@('py', '-3'), @('python'), @('python3'))) {
  if (-not (Get-Command $try[0] -CommandType Application -ErrorAction SilentlyContinue)) { continue }
  $exe = Invoke-Quiet $try[0] (@($try | Select-Object -Skip 1) + @('-c', 'import sys; print(sys.executable)'))
  if ($LASTEXITCODE -ne 0 -or -not $exe) { continue }
  $candidate = Join-Path (Split-Path -Parent $exe) 'pythonw.exe'
  if (Test-Path -LiteralPath $candidate) { $pythonw = $candidate; break }
}
if (-not $pythonw) {
  Stop-Install 'Python belum ada. Pasang dengan perintah: winget install --id Python.Python.3.13 -e   Lalu buka jendela PowerShell baru.'
}

# Harus claude.exe: versi .cmd dari npm merusak teks perintah yang panjang.
$claude = @(
  (Get-Command claude.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source),
  (Join-Path $HOME '.local\bin\claude.exe'),
  (Join-Path $env:APPDATA 'npm\node_modules\@anthropic-ai\claude-code\bin\claude.exe')
) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
if (-not $claude) {
  Stop-Install 'Claude Code belum ada. Pasang dengan perintah: irm https://claude.ai/install.ps1 | iex'
}

$help = Invoke-Quiet $claude @('--help')
if ($help -notmatch '--system-prompt-snapshot' -or $help -notmatch '--safe-mode') {
  Stop-Install "Versi Claude Code terlalu lama. Perbarui dengan perintah: & '$claude' update"
}
Remove-Item Env:ANTHROPIC_API_KEY, Env:ANTHROPIC_AUTH_TOKEN -ErrorAction SilentlyContinue
Invoke-Quiet $claude @('auth', 'status') | Out-Null
if ($LASTEXITCODE -ne 0) {
  Stop-Install "Claude Code belum login. Jalankan: & '$claude' auth login"
}

# Hentikan penghubung lama milik plugin ini saja.
Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" |
  Where-Object { $_.CommandLine -and $_.CommandLine.Contains($server) } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
for ($i = 0; $i -lt 10; $i++) {
  $busy = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
  if (-not $busy) { break }
  Start-Sleep -Milliseconds 500
}
if ($busy) { Stop-Install "Port $port masih dipakai program lain. Tutup program itu, lalu jalankan ini lagi." }

New-Item -ItemType Directory -Path $app -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'penghubung\server.py') -Destination $server -Force
$arguments = "`"$server`" --claude `"$claude`""
$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
if (-not (Test-Path $runKey)) { New-Item -Path $runKey | Out-Null }
New-ItemProperty -Path $runKey -Name $name `
  -Value "`"$pythonw`" $arguments" -PropertyType String -Force | Out-Null
Start-Process -FilePath $pythonw -ArgumentList $arguments -WorkingDirectory $app

for ($i = 0; $i -lt 20; $i++) {
  try {
    $reply = Invoke-WebRequest -UseBasicParsing -Method Options -TimeoutSec 5 `
      -Uri "http://localhost:$port/rewrite" -Headers @{ Origin = 'null' }
    if ($reply.StatusCode -eq 204) {
      $version = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'VERSION') -Raw).Trim()
      Write-Host "Terpasang (Windows versi $version). Penghubung menyala otomatis di latar belakang setiap kali Anda login ke Windows."
      exit 0
    }
  } catch { }
  Start-Sleep -Milliseconds 500
}
Write-Host 'Terpasang, tetapi penghubung belum menjawab. Coba jalankan ini lagi.' -ForegroundColor Yellow
exit 1
