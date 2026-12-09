$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$envFile = Join-Path $root '.env'
if (-not (Test-Path $envFile)) {
  throw "缺少 .env 文件，请从 .env.example 复制并填写 Cookie 和 UA"
}

Get-Content -LiteralPath $envFile -Encoding UTF8 | ForEach-Object {
  $line = $_
  if ($line -match '^\s*$' -or $line -match '^\s*#') { return }
  if ($line -match '^\s*([^#=]+)=(.*)$') {
    $key = $matches[1].Trim()
    $val = $matches[2].Trim().Trim('"').Trim("'")
    Set-Item -Path "env:$key" -Value $val
  }
}

Set-Location $root
. (Join-Path $root 'ensure-proxy.ps1')
node --import ./proxy-bootstrap.mjs main.js --watchdog
exit $LASTEXITCODE
