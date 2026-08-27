[CmdletBinding()]
param(
  [int]$Port = 9600,
  [string]$ConsoleTask = 'LocalOps Console'
)

$ErrorActionPreference = 'Stop'

try {
  Invoke-RestMethod -Uri "http://127.0.0.1:$Port/api/health" -TimeoutSec 2 | Out-Null
} catch {
  Start-ScheduledTask -TaskName $ConsoleTask
}

$deadline = (Get-Date).AddSeconds(30)
do {
  Start-Sleep -Milliseconds 250
  try {
    $health = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/api/health" -TimeoutSec 2
  } catch {
    $health = $null
  }
} while (-not $health -and (Get-Date) -lt $deadline)

if (-not $health) {
  Add-Type -AssemblyName PresentationFramework
  [System.Windows.MessageBox]::Show("总控台未能在端口 $Port 启动。", '本地网站总控台') | Out-Null
  exit 1
}

Start-Process "http://127.0.0.1:$Port/"
