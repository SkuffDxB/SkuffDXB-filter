# ============================================================================
#  Ставит готовый фильтр со звуками в Path of Exile 2 так, чтобы всё работало сразу.
#  Запускать двойным кликом по «INSTALL.bat».
#   0) показывает отказ от ответственности: Y — ставим, N — выходим, ничего не меняя;
#   1) находит папку игры (по её файлу настроек; «Документы» в OneDrive тоже находит);
#   2) кладёт туда фильтр и папку со звуками рядом — как нужно игре;
#   3) в настройках игры выбирает этот фильтр и включает громкость звуков фильтра,
#      если она выключена (копия настроек сохраняется рядом: ...Config.ini.before-4sons);
#   4) проигрывает звук для проверки и пишет отчёт в «install-log.txt».
#  Сообщения — на языке Windows (русский или английский).
#  Другие фильтры не трогает.
# ============================================================================
param([string]$GameDir, [switch]$NoSound, [switch]$AssumeGameClosed, [string]$Lang, [switch]$AcceptTerms, [switch]$NoAutoUpdate)
#   -NoAutoUpdate — не включать автообновление (задача Windows каждые 6 часов); с -GameDir оно тоже не включается
#   для проверки: -GameDir своя папка, -NoSound без звука, -AssumeGameClosed не смотреть, запущена ли игра, -Lang ru|en;
#   -AcceptTerms — условия уже приняты (update.ps1 спрашивает сам до скачивания), не спрашивать ещё раз
$ErrorActionPreference = 'Stop'
$engine = Split-Path -Parent $MyInvocation.MyCommand.Path
$root   = Split-Path -Parent $engine
$ready  = Join-Path $root 'READY FILTER'
$log    = Join-Path $root 'install-log.txt'
# язык сообщений — как у Windows (русский для ru/uk/be/kk, иначе английский)
$ru = if ($Lang) { $Lang -eq 'ru' } else { @('ru', 'uk', 'be', 'kk') -contains (Get-UICulture).TwoLetterISOLanguageName }
function T([string]$r, [string]$e) { if ($ru) { $r } else { $e } }

# ---------- отказ от ответственности: без «Y» ничего не делаем ----------
if (-not $AcceptTerms) {
    . (Join-Path $engine 'disclaimer.ps1')
    if (-not (Confirm-Terms)) {
        Write-Host ''
        Write-Host (T '  Установка отменена. Ничего не изменено.' '  Installation cancelled. Nothing was changed.') -ForegroundColor Yellow
        exit 2
    }
}
try { Start-Transcript -Path $log -Force | Out-Null } catch {}
Write-Host "  $(T 'Условия приняты' 'Terms accepted') ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))."

function Fail([string]$msg) { Write-Host ''; Write-Host "  $(T 'ОШИБКА' 'ERROR'): $msg" -ForegroundColor Red; try { Stop-Transcript | Out-Null } catch {}; exit 1 }

if (-not (Test-Path -LiteralPath $ready)) { Fail (T 'Нет папки «READY FILTER» рядом с этим файлом. Распакуй архив целиком (не запускай из архива) и запусти снова.' 'No «READY FILTER» folder next to this file. Extract the whole archive (do not run it from inside the zip) and try again.') }
$filters = @(Get-ChildItem -LiteralPath $ready -Filter *.filter -File)
if (-not $filters.Count) { Fail (T 'В папке «READY FILTER» нет файла .filter.' 'There is no .filter file in «READY FILTER».') }
$soundDirs = @(Get-ChildItem -LiteralPath $ready -Directory)
# Имя файла: «SkuffDXB filter v1.0 Very-strict.filter» — версия и тип (строгость).
# Старое наше = другая версия, или та же версия, но имя без типа (так было до пресетов), или «4 Сына Доставка».
# Та же версия с другим типом (другой пресет из конструктора) — не трогаем. Ставимый сейчас файл — никогда.
$ourRx = '^SkuffDXB filter v(\d+(?:\.\d+)*)(?: (.+))?\.filter$'
$curVer = @($filters | ForEach-Object { $m = [regex]::Match($_.Name, $ourRx); if ($m.Success) { $m.Groups[1].Value } }) | Select-Object -First 1
function Test-OldOurs([string]$name) {
    if ($filters.Name -contains $name) { return $false }
    if ($name -eq '4 Сына Доставка.filter') { return $true }
    $m = [regex]::Match($name, $ourRx)
    if (-not $m.Success) { return $false }
    return ($m.Groups[1].Value -ne $curVer) -or (-not $m.Groups[2].Success)
}
$cfgName = 'poe2_production_Config.ini'

# ---------- где игра держит фильтры ----------
$targets = @()
if ($GameDir) { $targets = @($GameDir) }
else {
    $cands = @(
        (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2'),
        (Join-Path $env:USERPROFILE 'Documents\My Games\Path of Exile 2'),
        (Join-Path $env:USERPROFILE 'Документы\My Games\Path of Exile 2')
    )
    foreach ($od in @($env:OneDrive, $env:OneDriveConsumer, $env:OneDriveCommercial) | Where-Object { $_ }) {
        foreach ($d in 'Documents', 'Документы') { $cands += (Join-Path $od "$d\My Games\Path of Exile 2") }
    }
    $seen = @{}
    foreach ($c in $cands) {
        $full = [IO.Path]::GetFullPath($c)
        if ($seen[$full.ToLower()]) { continue }; $seen[$full.ToLower()] = 1
        if (Test-Path -LiteralPath $full) { $targets += $full }
    }
    if (-not $targets.Count) {
        $main = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2'
        Write-Host "  $(T 'Папку игры не нашёл. Создаю' 'Game folder not found. Creating'): $main" -ForegroundColor Yellow
        Write-Host (T '  Если фильтр не появится в игре — запусти игру один раз, выйди и запусти установку снова.' '  If the filter does not show up in game, start the game once, quit, and run the installer again.') -ForegroundColor Yellow
        $targets = @($main)
    }
}
$withCfg = @($targets | Where-Object { Test-Path -LiteralPath (Join-Path $_ $cfgName) })
if ($withCfg.Count) { Write-Host "  $(T 'Папка игры (там её настройки)' 'Game folder (with its settings)'): $($withCfg -join '; ')" }

$gameRunning = (-not $AssumeGameClosed) -and @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like 'PathOfExile*' }).Count -gt 0

# ---------- копируем ----------
$allOk = $true
foreach ($t in $targets) {
    New-Item -ItemType Directory -Force $t | Out-Null
    foreach ($f in $filters) { Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $t $f.Name) -Force }
    # старые версии нашего фильтра убираем, чтобы в игре не путаться (чужие фильтры не трогаем)
    foreach ($old in @(Get-ChildItem -LiteralPath $t -File -Filter '*.filter' | Where-Object { Test-OldOurs $_.Name })) {
        Remove-Item -LiteralPath $old.FullName -Force; Write-Host "    $(T 'убрал старую версию' 'removed old version'): $($old.Name)"
    }
    foreach ($d in $soundDirs) {
        $dest = Join-Path $t $d.Name
        if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
        Copy-Item -LiteralPath $d.FullName -Destination $dest -Recurse -Force
    }
    # все звуки, на которые ссылается фильтр, лежат на месте и не пустые
    $missing = @()
    foreach ($f in $filters) {
        $text = [IO.File]::ReadAllText((Join-Path $t $f.Name), [Text.Encoding]::UTF8)
        foreach ($m in [regex]::Matches($text, 'CustomAlertSound\s+"([^"]+)"')) {
            $p = Join-Path $t ($m.Groups[1].Value -replace '/', '\')
            if (-not (Test-Path -LiteralPath $p) -or (Get-Item -LiteralPath $p).Length -lt 1000) { $missing += $m.Groups[1].Value }
        }
    }
    Write-Host ''
    Write-Host "  $(T 'Поставил в' 'Installed to'): $t" -ForegroundColor Green
    foreach ($f in $filters) { Write-Host "    $(T 'фильтр' 'filter'): $($f.Name)" }
    foreach ($d in $soundDirs) { Write-Host "    $(T 'звуки' 'sounds'):  $($d.Name)\ ($(@(Get-ChildItem -LiteralPath (Join-Path $t $d.Name) -File).Count) $(T 'файлов' 'files'))" }
    if ($missing.Count) { $allOk = $false; Write-Host ("    $(T 'НЕ ХВАТАЕТ звуков' 'MISSING sounds'): " + (($missing | Sort-Object -Unique) -join ', ')) -ForegroundColor Red }
    else { Write-Host (T '    все звуки на месте' '    all sounds are in place') -ForegroundColor Green }

    # ---------- настройки игры: выбрать фильтр и включить звуки фильтра ----------
    $cfgPath = Join-Path $t $cfgName
    if (-not (Test-Path -LiteralPath $cfgPath)) { continue }
    $bytes = [IO.File]::ReadAllBytes($cfgPath)
    $hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
    $ini = [Text.Encoding]::UTF8.GetString($bytes).TrimStart([char]0xFEFF)
    function Get-Ini([string]$k) { $m = [regex]::Match($ini, "(?m)^$k=(.*)$"); if ($m.Success) { $m.Groups[1].Value.Trim() } else { $null } }
    $vol = Get-Ini 'item_filter_sound_volume2'; $master = Get-Ini 'master_volume2'; $fx = Get-Ini 'sound_effects_volume2'; $sel = Get-Ini 'item_filter'
    Write-Host ((T '    в игре сейчас: фильтр «{0}», громкость общая {1}, эффекты {2}, звуки фильтра {3}' '    game now: filter «{0}», master volume {1}, effects {2}, item filter sounds {3}') -f $sel, $master, $fx, $vol)
    $want = $filters[0].Name
    $changes = @()
    if ($sel -ne $want) { $changes += 'item_filter' }
    if ($null -eq $vol -or [int]$vol -lt 30) { $changes += 'item_filter_sound_volume2' }
    if (-not $changes.Count) { Write-Host (T '    настройки игры в порядке: фильтр выбран, звуки фильтра включены' '    game settings are fine: filter selected, filter sounds on') -ForegroundColor Green }
    elseif ($gameRunning) {
        $allOk = $false
        Write-Host (T '    Игра сейчас запущена — её настройки менять нельзя (она перезапишет их при выходе).' '    The game is running — its settings cannot be changed now (it overwrites them on exit).') -ForegroundColor Yellow
        Write-Host (T '    Закрой игру и запусти установку ещё раз — или сделай в игре сам:' '    Close the game and run the installer again — or do it in game yourself:') -ForegroundColor Yellow
        if ($changes -contains 'item_filter') { Write-Host "      Esc -> Options -> UI -> Item Filter -> $($filters[0].BaseName)" -ForegroundColor Yellow }
        if ($changes -contains 'item_filter_sound_volume2') { Write-Host (T '      Esc -> Options -> Audio -> громкость звуков фильтра (Item Filter) — поставь 100' '      Esc -> Options -> Audio -> Item Filter volume — set it to 100') -ForegroundColor Yellow }
    } else {
        $bak = "$cfgPath.before-4sons"
        if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $cfgPath -Destination $bak }
        if ($changes -contains 'item_filter') {
            if ($null -ne $sel) { $ini = [regex]::Replace($ini, '(?m)^item_filter=.*$', "item_filter=$want") }
            else { $ini = [regex]::Replace($ini, '(?m)^\[UI\]\s*$', "[UI]`r`nitem_filter=$want", 1) }
            Write-Host "    $(T 'выбрал в игре фильтр' 'selected the filter in game'): $want" -ForegroundColor Green
        }
        if ($changes -contains 'item_filter_sound_volume2') {
            if ($null -ne $vol) { $ini = [regex]::Replace($ini, '(?m)^item_filter_sound_volume2=.*$', 'item_filter_sound_volume2=100') }
            else { $ini = [regex]::Replace($ini, '(?m)^\[SOUND\]\s*$', "[SOUND]`r`nitem_filter_sound_volume2=100", 1) }
            Write-Host "    $(T 'громкость звуков фильтра была' 'item filter volume was') $(if ($null -eq $vol) { T 'не задана' 'not set' } else { $vol }) -> 100" -ForegroundColor Green
        }
        $enc = New-Object Text.UTF8Encoding($hasBom)
        [IO.File]::WriteAllText($cfgPath, $ini, $enc)
        Write-Host "    ($(T 'копия прежних настроек' 'backup of previous settings'): $bak)"
    }
    if ($master -eq '0' -or $fx -eq '0') { Write-Host (T '    Внимание: в игре выключена общая громкость или громкость эффектов — звуков не будет, прибавь в Options -> Audio.' '    Note: master or effects volume is 0 in game — you will hear nothing; turn it up in Options -> Audio.') -ForegroundColor Yellow }
}

# ---------- проверка звука на компьютере ----------
if (-not $NoSound) {
    $test = Get-ChildItem -LiteralPath $ready -Recurse -File -Filter 'UNIQUE.*' | Select-Object -First 1
    if (-not $test) { $test = Get-ChildItem -LiteralPath $ready -Recurse -File -Include *.mp3, *.wav | Select-Object -First 1 }
    if ($test) {
        try {
            Add-Type -AssemblyName PresentationCore
            $pl = New-Object System.Windows.Media.MediaPlayer
            $pl.Open([uri]$test.FullName); Start-Sleep -Milliseconds 400; $pl.Volume = 1; $pl.Play()
            Write-Host ''
            Write-Host "  $(T 'Сейчас играет звук фильтра' 'Playing a filter sound now') ($($test.Name)). $(T 'Слышишь — звуки на компьютере в порядке.' 'If you hear it, sound on this PC works.')" -ForegroundColor Cyan
            Start-Sleep -Seconds 4; $pl.Stop(); $pl.Close()
        } catch { }
    }
}

# ---------- автообновление: каждые 6 часов свежие цены с GitHub -> пересборка -> в игру ----------
if (-not $NoAutoUpdate -and -not $GameDir) {
    Write-Host ''
    try { & (Join-Path $engine 'daily-game-update.ps1') -Register }
    catch { Write-Host "  $(T 'Автообновление включить не вышло' 'Could not turn on auto update'): $($_.Exception.Message)" -ForegroundColor Yellow; Write-Host (T '  Обновляй вручную: «UPDATE FROM GITHUB.bat».' '  Update by hand: «UPDATE FROM GITHUB.bat».') -ForegroundColor Yellow }
}

Write-Host ''
if ($allOk) { Write-Host (T '  ГОТОВО. Запусти игру — фильтр уже выбран, звуки включены.' '  DONE. Start the game — the filter is selected and its sounds are on.') -ForegroundColor Green }
Write-Host "  $(T 'Если игра была открыта' 'If the game was open'): Esc -> Options -> UI -> Item Filter -> $($filters[0].BaseName) $(T 'и кнопка перезагрузки рядом.' 'and the reload button next to it.')" -ForegroundColor Cyan
Write-Host "  $(T 'Отчёт сохранён' 'Report saved'): $log"
try { Stop-Transcript | Out-Null } catch {}
