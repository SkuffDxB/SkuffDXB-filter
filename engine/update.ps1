# ============================================================================
#  Скачивает свежую версию «SkuffDXB filter» с GitHub и ставит фильтр в игру.
#  Запускать двойным кликом по «UPDATE FROM GITHUB.bat».
#  Твоё не трогает: settings.psd1, data\tiers.json и папку sounds (если ты что-то менял в программе).
# ============================================================================
param([string]$GameDir, [switch]$NoSound, [switch]$AssumeGameClosed, [string]$Lang, [switch]$AcceptTerms, [switch]$NoAutoUpdate)   # для проверки — передаются установщику
$ErrorActionPreference = 'Stop'
$engine = Split-Path -Parent $MyInvocation.MyCommand.Path
$root   = Split-Path -Parent $engine
$repo   = (Get-Content -LiteralPath (Join-Path $engine 'repo.txt') -Encoding UTF8 | Where-Object { $_ -match '\S' } | Select-Object -First 1).Trim()
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ru = if ($Lang) { $Lang -eq 'ru' } else { @('ru', 'uk', 'be', 'kk') -contains (Get-UICulture).TwoLetterISOLanguageName }
function T([string]$r, [string]$e) { if ($ru) { $r } else { $e } }

# отказ от ответственности — до скачивания: «N» — выходим, ничего не меняя; «Y» — установщик второй раз не спрашивает
if (-not $AcceptTerms) {
    . (Join-Path $engine 'disclaimer.ps1')
    if (-not (Confirm-Terms)) {
        Write-Host ''
        Write-Host (T '  Обновление отменено. Ничего не изменено.' '  Update cancelled. Nothing was changed.') -ForegroundColor Yellow
        exit 2
    }
    $PSBoundParameters['AcceptTerms'] = [switch]$true
}

$tmp = Join-Path $env:TEMP ('skuffdxb-update-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $tmp | Out-Null
try {
    $zip = Join-Path $tmp 'latest.zip'
    Write-Host "  $(T 'Качаю свежую версию' 'Downloading the latest version'): https://github.com/$repo"
    Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/$repo/archive/refs/heads/main.zip" -OutFile $zip
    Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
    $src = Get-ChildItem -LiteralPath $tmp -Directory | Select-Object -First 1
    if (-not $src -or -not (Test-Path -LiteralPath (Join-Path $src.FullName 'READY FILTER'))) { throw (T 'в скачанном архиве нет папки «READY FILTER»' 'the downloaded archive has no «READY FILTER» folder') }

    # обновляем папку, кроме личного
    $keep = @('settings.psd1', 'data\tiers.json', 'sounds')
    $n = 0
    foreach ($f in Get-ChildItem -LiteralPath $src.FullName -Recurse -File) {
        $rel = $f.FullName.Substring($src.FullName.Length + 1)
        if ($keep | Where-Object { $rel -eq $_ -or $rel -like "$_\*" }) { continue }
        $dest = Join-Path $root $rel
        New-Item -ItemType Directory -Force (Split-Path -Parent $dest) | Out-Null
        Copy-Item -LiteralPath $f.FullName -Destination $dest -Force; $n++
    }
    # готовый фильтр — точная копия свежего (старые звуки убираем)
    $ready = Join-Path $root 'READY FILTER'
    Remove-Item -LiteralPath $ready -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $src.FullName 'READY FILTER') -Destination $ready -Recurse -Force
    # старые русские имена файлов из прошлых версий убираем
    foreach ($o in 'УСТАНОВИТЬ.bat', 'ОБНОВИТЬ С GITHUB И УСТАНОВИТЬ.bat', '(для Oryx) ОПУБЛИКОВАТЬ НА GITHUB.bat', 'ЗАПУСТИТЬ ПРОГРАММУ.bat', 'ОБНОВИТЬ ФИЛЬТР.bat', 'ОБНОВИТЬ ЦЕНЫ УНИКОВ.bat', 'КАК ПОЛЬЗОВАТЬСЯ.txt', 'ГОТОВЫЙ ФИЛЬТР', '4 Сына Доставка — конструктор фильтра.html', 'SkuffDXB filter — конструктор.html', 'установка-лог.txt', 'UPDATE UNIQUE PRICES.bat', 'engine\update-uniques.ps1', 'AUTO UPDATE EVERY DAY.bat', 'daily-log.txt') {
        $op = Join-Path $root $o; if (Test-Path -LiteralPath $op) { Remove-Item -LiteralPath $op -Recurse -Force -ErrorAction SilentlyContinue }
    }
    Write-Host "  $(T 'Обновил файлов' 'Files updated'): $n" -ForegroundColor Green
} catch {
    Write-Host ''
    Write-Host "  $(T 'Не получилось скачать обновление' 'Could not download the update'): $($_.Exception.Message)" -ForegroundColor Red
    Write-Host (T '  Проверь интернет. Ставлю ту версию, что уже есть в папке.' '  Check your internet connection. Installing the version already in this folder.') -ForegroundColor Yellow
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host ''
& (Join-Path $root 'engine\install.ps1') @PSBoundParameters
