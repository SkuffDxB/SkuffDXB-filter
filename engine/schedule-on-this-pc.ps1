# ============================================================================
#  ЗАПАСНОЙ ВАРИАНТ (только для Oryx), если GitHub не может качать с poe.ninja:
#  ставит в планировщик Windows задачу «SkuffDXB daily prices» — каждый день в 09:00
#  обновить все цены, пересобрать фильтр и выложить на GitHub.
#  Компьютер должен быть включён (пропущенный запуск выполнится при включении).
#  Убрать задачу:  .\schedule-on-this-pc.ps1 -Remove
# ============================================================================
param([switch]$Remove, [string]$At = '09:00')
$ErrorActionPreference = 'Stop'
$engine = Split-Path -Parent $MyInvocation.MyCommand.Path
$name = 'SkuffDXB daily prices'
if ($Remove) { Unregister-ScheduledTask -TaskName $name -Confirm:$false; Write-Host "Задача «$name» убрана."; return }
$script = Join-Path $engine 'update-prices.ps1'
$log = Join-Path (Split-Path -Parent $engine) 'prices-log.txt'
$arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"& '$script' -Publish *> '$log'`""
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arg
$trigger = New-ScheduledTaskTrigger -Daily -At $At
$set = New-ScheduledTaskSettingsSet -StartWhenAvailable -RunOnlyIfNetworkAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 30)
Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Settings $set -Description 'SkuffDXB filter: prices from poe.ninja, rebuild, publish' -Force | Out-Null
Write-Host "Готово: каждый день в $At цены обновятся сами и уйдут на GitHub. Отчёт: $log" -ForegroundColor Green
