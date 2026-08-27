[CmdletBinding()]
param(
  [string]$WebsiteRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path,
  [string]$LocalOpsRoot = (Join-Path $env:USERPROFILE 'local-ops'),
  [string]$NodePath = '',
  [string]$WslDistro = 'Ubuntu',
  [int]$ConsolePort = 9600
)

$ErrorActionPreference = 'Stop'
$upstream = 'https://github.com/laogou717/local-ops.git'
$upstreamCommit = 'a5c3ada'
$patchPath = Join-Path $PSScriptRoot 'local-ops-windows.patch'

if (-not $NodePath) {
  $nodeCommand = Get-Command node.exe -ErrorAction SilentlyContinue
  if (-not $nodeCommand) { throw '未找到 node.exe，请安装 Node.js 或传入 -NodePath。' }
  $NodePath = $nodeCommand.Source
}
$NodePath = (Resolve-Path $NodePath).Path
$WebsiteRoot = (Resolve-Path $WebsiteRoot).Path

if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) {
  throw '未找到 Git，请先安装 Git for Windows。'
}
if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
  throw '未找到 WSL，请先安装 WSL 和 Ubuntu。'
}

Push-Location $WebsiteRoot
try {
  npm install
  if ($LASTEXITCODE -ne 0) { throw 'npm install 失败。' }
  npm run build
  if ($LASTEXITCODE -ne 0) { throw 'npm run build 失败。' }
} finally {
  Pop-Location
}

$freshLocalOps = -not (Test-Path (Join-Path $LocalOpsRoot '.git'))
if ($freshLocalOps) {
  git clone $upstream $LocalOpsRoot
  if ($LASTEXITCODE -ne 0) { throw '克隆 local-ops 失败。' }
}

git -C $LocalOpsRoot rev-parse --verify $upstreamCommit | Out-Null
if ($LASTEXITCODE -ne 0) {
  git -C $LocalOpsRoot fetch origin
  if ($LASTEXITCODE -ne 0) { throw '获取 local-ops 基础版本失败。' }
}
if ($freshLocalOps) {
  git -C $LocalOpsRoot checkout --detach $upstreamCommit
  if ($LASTEXITCODE -ne 0) { throw '切换到 local-ops 兼容基础版本失败。' }
}

git -C $LocalOpsRoot apply --check $patchPath 2>$null
if ($LASTEXITCODE -eq 0) {
  git -C $LocalOpsRoot apply $patchPath
  if ($LASTEXITCODE -ne 0) { throw '应用 local-ops Windows 补丁失败。' }
} else {
  git -C $LocalOpsRoot apply --reverse --check $patchPath 2>$null
  if ($LASTEXITCODE -ne 0) {
    throw 'local-ops 版本或工作区与补丁不兼容，请使用干净的上游版本。'
  }
}

$websiteWsl = (& wsl.exe -d $WslDistro -- wslpath -u $WebsiteRoot).Trim()
$localOpsWsl = (& wsl.exe -d $WslDistro -- wslpath -u $LocalOpsRoot).Trim()
$configureWsl = (& wsl.exe -d $WslDistro -- wslpath -u (Join-Path $PSScriptRoot 'configure_console.py')).Trim()
if (-not $websiteWsl -or -not $localOpsWsl -or -not $configureWsl) {
  throw 'Windows 路径转换为 WSL 路径失败。'
}

$settings = New-ScheduledTaskSettingsSet `
  -ExecutionTimeLimit ([TimeSpan]::Zero) `
  -MultipleInstances IgnoreNew `
  -AllowStartIfOnBatteries `
  -DontStopIfGoingOnBatteries
$principal = New-ScheduledTaskPrincipal `
  -UserId "$env:USERDOMAIN\$env:USERNAME" `
  -LogonType Interactive `
  -RunLevel Limited

$websiteAction = New-ScheduledTaskAction `
  -Execute $NodePath `
  -Argument ('"{0}" --no-browser' -f (Join-Path $WebsiteRoot 'scripts\local-server.cjs')) `
  -WorkingDirectory $WebsiteRoot
Register-ScheduledTask `
  -TaskName 'LocalOps-IndividualWebsite' `
  -Action $websiteAction -Settings $settings -Principal $principal -Force | Out-Null

$consoleShell = "export CONSOLE_DATA_DIR=~/.local/share/local-ops; " +
  "export CONSOLE_LOG_DIR=~/.local/share/local-ops/logs; " +
  "cd '$localOpsWsl'; exec python3 server.py --no-browser --preferred-port $ConsolePort"
$consoleArgs = "-d `"$WslDistro`" -- bash -lc `"$consoleShell`""
$consoleAction = New-ScheduledTaskAction `
  -Execute (Join-Path $env:SystemRoot 'System32\wsl.exe') `
  -Argument $consoleArgs
Register-ScheduledTask `
  -TaskName 'LocalOps Console' `
  -Action $consoleAction -Settings $settings -Principal $principal -Force | Out-Null

$openScript = Join-Path $PSScriptRoot 'open-console.ps1'
$launcherAction = New-ScheduledTaskAction `
  -Execute (Join-Path $PSHOME 'powershell.exe') `
  -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" -Port {1}' -f $openScript, $ConsolePort)
Register-ScheduledTask `
  -TaskName 'LocalOps Launcher' `
  -Action $launcherAction -Settings $settings -Principal $principal -Force | Out-Null

$configCommand = "python3 '$configureWsl' --config ~/.local/share/local-ops/config.json " +
  "--website-cwd '$websiteWsl'"
& wsl.exe -d $WslDistro -- bash -lc $configCommand
if ($LASTEXITCODE -ne 0) { throw '写入总控台个人网站卡片失败。' }

$shell = New-Object -ComObject WScript.Shell
$shortcutTargets = @(
  (Join-Path ([Environment]::GetFolderPath('Desktop')) '本地网站总控台.lnk'),
  (Join-Path ([Environment]::GetFolderPath('Programs')) '本地网站总控台.lnk')
)
foreach ($shortcutPath in $shortcutTargets) {
  $shortcut = $shell.CreateShortcut($shortcutPath)
  $shortcut.TargetPath = (Join-Path $env:SystemRoot 'System32\schtasks.exe')
  $shortcut.Arguments = '/Run /TN "LocalOps Launcher"'
  $shortcut.WorkingDirectory = $WebsiteRoot
  $shortcut.Description = '按需启动本地网站总控台'
  $shortcut.Save()
}

Write-Host '配置完成：没有创建任何开机触发器。' -ForegroundColor Green
Write-Host '双击“本地网站总控台”，再点击“个人网站”的启动按钮即可。'
