# ============================================================================
#  Обновляет ВСЕ цены с poe.ninja (валюта, руны, ядра, идолы, омены, уники ...)
#  и пересобирает фильтр и конструктор. Тиры (data\tiers.json) не трогает.
#  Без ИИ: только открытое API poe.ninja. Новую лигу находит сам.
#  Запуск: «UPDATE PRICES.bat», кнопка в программе, каждый день на GitHub
#  (.github\workflows\daily-prices.yml) или планировщик Windows.
#   -NoGame  — не класть фильтр в игру (для серверов GitHub)
#   -Publish — после обновления выложить на GitHub (для планировщика у Oryx)
# ============================================================================
param([switch]$NoGame, [switch]$Publish)
$ErrorActionPreference = 'Stop'
$engine = Split-Path -Parent $MyInvocation.MyCommand.Path
$py = (Get-Command python -ErrorAction SilentlyContinue).Source
if (-not $py) { $py = (Get-Command py -ErrorAction SilentlyContinue).Source }
if (-not $py) { throw 'Нужен Python (python.org) — им собирается конструктор.' }

& $py (Join-Path $engine 'update-prices.py')
if ($LASTEXITCODE) { throw 'Цены не обновились (см. выше) — старые цены остались.' }
& (Join-Path $engine 'build.ps1') -NoGame:$NoGame
& $py (Join-Path $engine 'web\make_web.py')
if ($LASTEXITCODE) { throw 'Конструктор не собрался.' }
if ($Publish) { & (Join-Path $engine 'publish.ps1') }
