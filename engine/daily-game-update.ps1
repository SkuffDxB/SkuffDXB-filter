# ============================================================================
#  Каждый день на этом компьютере (задача Windows «SkuffDXB filter daily»):
#  берёт сегодняшние цены с GitHub (их там в 04:00 UTC обновляет Action «Daily prices»),
#  пересобирает фильтр с твоими тирами и звуками и кладёт его в игру.
#  Не вышло забрать с GitHub — берёт цены прямо с poe.ninja.
#  Поставить задачу:  .\daily-game-update.ps1 -Register      Убрать:  .\daily-game-update.ps1 -Remove
#  Отчёт последнего запуска: daily-log.txt в корне папки.
# ============================================================================
param([switch]$Register, [switch]$Remove, [string]$At = '09:30')
$ErrorActionPreference = 'Stop'
$engine = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $engine
$task = 'SkuffDXB filter daily'

if ($Remove) { Unregister-ScheduledTask -TaskName $task -Confirm:$false; Write-Host "Задача «$task» убрана."; return }
if ($Register) {
    $log = Join-Path $root 'daily-log.txt'
    $arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"& '$($MyInvocation.MyCommand.Path)' *> '$log'`""
    $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arg -WorkingDirectory $root
    $triggers = @((New-ScheduledTaskTrigger -Daily -At $At), (New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"))
    $set = New-ScheduledTaskSettingsSet -StartWhenAvailable -RunOnlyIfNetworkAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 20) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    Register-ScheduledTask -TaskName $task -Action $action -Trigger $triggers -Settings $set -Description 'SkuffDXB filter: fresh poe.ninja prices from GitHub, rebuild, put into the game' -Force | Out-Null
    Write-Host "Готово: каждый день в $At (и при входе в Windows) фильтр в игре обновится сам. Отчёт: $log" -ForegroundColor Green
    return
}

Set-Location -LiteralPath $root
Write-Host "SkuffDXB filter daily — $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
$pulled = $false
if ((Get-Command git -ErrorAction SilentlyContinue) -and (Test-Path -LiteralPath (Join-Path $root '.git'))) {
    # это всё собирается заново ниже — старые копии не должны мешать git pull (твои тиры и настройки не трогаем)
    git restore -- 'READY FILTER' 'data/items.json' 'SkuffDXB filter builder.html' 2>$null
    git pull -q --ff-only origin main
    if ($LASTEXITCODE -eq 0) { $pulled = $true; Write-Host 'Цены взяты с GitHub.' }
    else { Write-Host 'С GitHub забрать не получилось (нет сети или свои правки в тех же файлах) — беру цены прямо с poe.ninja.' }
}
if ($pulled) { & (Join-Path $engine 'build.ps1') }
else { & (Join-Path $engine 'update-prices.ps1') }   # цены с poe.ninja + сборка + в игру
Write-Host 'Готово. Если игра запущена — нажми перезагрузку фильтра (Options -> UI -> Item Filter).'
