# Melepas penghubung otomatis di Windows. Folder plugin tidak dihapus.
$app = Join-Path $env:LOCALAPPDATA 'claude-rewrite-chat'
$server = Join-Path $app 'server.py'
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'ClaudeRewriteChat' -ErrorAction SilentlyContinue
Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" |
  Where-Object { $_.CommandLine -and $_.CommandLine.Contains($server) } |
  ForEach-Object {
    Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
    Wait-Process -Id $_.ProcessId -Timeout 10 -ErrorAction SilentlyContinue
  }
Remove-Item -LiteralPath $server -Force -ErrorAction SilentlyContinue
# Folder hanya dihapus jika sudah kosong.
if ((Test-Path -LiteralPath $app) -and -not (Get-ChildItem -LiteralPath $app -Force)) { Remove-Item -LiteralPath $app }
Write-Host 'Penghubung otomatis sudah dilepas.'
