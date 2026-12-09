$ErrorActionPreference = 'Stop'

$port = 7890
if ($env:PROXY_PORT) {
  $parsed = 0
  if ([int]::TryParse($env:PROXY_PORT, [ref]$parsed)) {
    $port = $parsed
  }
}

$ready = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue
if ($ready) {
  Write-Host "[network] proxy port $port is ready"
  return
}

Write-Host "[network] proxy port $port is not listening, starting mihomo-party"
$task = Get-ScheduledTask -TaskName 'mihomo-party' -ErrorAction SilentlyContinue
if ($task) {
  Start-ScheduledTask -TaskName 'mihomo-party'
}

$deadline = (Get-Date).AddSeconds(45)
do {
  Start-Sleep -Seconds 2
  $ready = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue
} while (-not $ready -and (Get-Date) -lt $deadline)

if (-not $ready) {
  throw "proxy port $port not ready within 45 seconds"
}
Write-Host "[network] proxy port $port is ready"
