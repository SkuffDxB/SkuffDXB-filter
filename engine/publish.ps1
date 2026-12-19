# ============================================================================
#  Для Oryx: выложить текущую версию на GitHub (друзья получат её по ссылке
#  и через «UPDATE FROM GITHUB.bat»).
# ============================================================================
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location -LiteralPath $root
git add -A
$changes = git status --porcelain
if (-not $changes) { Write-Host '  Нечего выкладывать — на GitHub уже последняя версия.' -ForegroundColor Green; exit 0 }
git commit -q -m ("Обновление фильтра " + (Get-Date -Format 'yyyy-MM-dd HH:mm'))
git push -q origin main
if ($LASTEXITCODE -ne 0) { Write-Host '  Не получилось отправить на GitHub. Проверь интернет и вход: gh auth status' -ForegroundColor Red; exit 1 }
$repo = (Get-Content -LiteralPath (Join-Path $root 'engine\repo.txt') -Encoding UTF8 | Select-Object -First 1).Trim()
Write-Host "  Выложено: https://github.com/$repo" -ForegroundColor Green
Write-Host '  Конструктор на сайте обновится через 1-2 минуты.'
