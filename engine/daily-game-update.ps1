# ============================================================================
#  АВТООБНОВЛЕНИЕ фильтра в игре — каждые 6 часов (задача Windows «SkuffDXB filter daily»).
#  Цены на GitHub обновляет Action «Daily prices» каждые 6 часов (00/06/12/18 UTC);
#  эта задача через час после него (01/07/13/19 UTC, у тебя — по местному времени) и при входе в Windows:
#   1) берёт свежие цены с GitHub: git pull, если папка — git-репозиторий (у Oryx),
#      иначе просто скачивает data\items.json и data\uniques.json (у игроков: ни git, ни Python не нужны);
#   2) пересобирает фильтр с ТВОИМИ тирами, настройками и звуками и кладёт его в игру.
#  Фильтр, который ты собрал сам в конструкторе (браузер) и записал в игру, не трогает.
#  Окно не появляется (из полноэкранной игры не выкидывает). INSTALL.bat ставит задачу сам.
#  Игра запущена и тиры поменялись -> уведомление Windows «нажми перезагрузку фильтра» + короткий системный звук
#  (сама игра файл не перечитывает, а нажимать за игрока нельзя — правила GGG). settings.psd1: AutoUpdateNotify.
#  Включить:  .\daily-game-update.ps1 -Register  («AUTO UPDATE ON.bat»)
#  Выключить: .\daily-game-update.ps1 -Remove    («AUTO UPDATE OFF.bat»)
#  Отчёт последнего запуска: auto-update-log.txt в корне папки.
# ============================================================================
param([switch]$Register, [switch]$Remove)
$ErrorActionPreference = 'Stop'
$engine = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $engine
$task = 'SkuffDXB filter daily'   # старое имя: задача из прошлых версий заменяется этой
$hours = 6
$ru = @('ru', 'uk', 'be', 'kk') -contains (Get-UICulture).TwoLetterISOLanguageName
function T([string]$r, [string]$e) { if ($ru) { $r } else { $e } }

if ($Remove) {
    if (Get-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue) { Unregister-ScheduledTask -TaskName $task -Confirm:$false; Write-Host (T "Автообновление выключено (задача «$task» убрана)." "Auto update is off (task «$task» removed).") -ForegroundColor Yellow }
    else { Write-Host (T 'Автообновление и так выключено.' 'Auto update is already off.') }
    return
}
if ($Register) {
    $log = Join-Path $root 'auto-update-log.txt'
    $q = { param($s) $s.Replace("'", "''") }
    $ps = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $psArgs = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"& '$(& $q $MyInvocation.MyCommand.Path)' *> '$(& $q $log)'`""
    # conhost --headless: никакого окна вообще (просто -WindowStyle Hidden на Windows 11 мигает окном и может свернуть игру)
    $conhost = Join-Path $env:WINDIR 'System32\conhost.exe'
    $action = if (Test-Path -LiteralPath $conhost) { New-ScheduledTaskAction -Execute $conhost -Argument "--headless `"$ps`" $psArgs" -WorkingDirectory $root }
              else { New-ScheduledTaskAction -Execute $ps -Argument $psArgs -WorkingDirectory $root }
    # первый запуск — ближайший час «через час после GitHub» (01/07/13/19 UTC), дальше каждые 6 часов
    $now = [DateTime]::UtcNow; $start = $now.Date.AddHours(1); while ($start -lt $now) { $start = $start.AddHours($hours) }
    $every = New-ScheduledTaskTrigger -Once -At $start.ToLocalTime() -RepetitionInterval (New-TimeSpan -Hours $hours)
    $set = New-ScheduledTaskSettingsSet -StartWhenAvailable -RunOnlyIfNetworkAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 20) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew
    $desc = 'SkuffDXB filter: every 6 hours fresh poe.ninja prices from GitHub, rebuild with your tiers, put into the game'
    $logon = $true
    try { Register-ScheduledTask -TaskName $task -Action $action -Trigger @($every, (New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME")) -Settings $set -Description $desc -Force -ErrorAction Stop | Out-Null }
    catch { $logon = $false; Register-ScheduledTask -TaskName $task -Action $action -Trigger $every -Settings $set -Description $desc -Force | Out-Null }   # без прав на «при входе» — только по времени
    $when = if ($logon) { T ' (и при входе в Windows)' ' (and when you sign in to Windows)' } else { '' }
    Write-Host ((T 'Автообновление включено: каждые {0} часа{1} фильтр в игре сам берёт свежие цены. Ближайшее — {2}. Выключить — «AUTO UPDATE OFF.bat».' 'Auto update is on: every {0} hours{1} the filter in game gets fresh prices by itself. Next: {2}. To turn it off — «AUTO UPDATE OFF.bat».') -f $hours, $when, $start.ToLocalTime().ToString('HH:mm')) -ForegroundColor Green
    return
}

# ------------------------------ сам запуск ------------------------------
Set-Location -LiteralPath $root
Write-Host "SkuffDXB filter auto update — $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
$data = Join-Path $root 'data'
$priceFiles = @('items.json', 'uniques.json')
$state = Join-Path $root 'auto-update-state.txt'   # хэш фильтра, который положили в игру мы
function Get-Hash([string]$p) { if ($p -and (Test-Path -LiteralPath $p)) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash } else { '' } }
function Get-PriceHash { ($priceFiles | ForEach-Object { Get-Hash (Join-Path $data $_) }) -join '' }
function Get-Ours { Get-ChildItem -LiteralPath (Join-Path $root 'READY FILTER') -Filter *.filter -File -ErrorAction SilentlyContinue | Select-Object -First 1 }
$game = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2'   # туда же пишет build.ps1

# какой предмет в каком тире (слой тиров вверху фильтра, первое совпадение) — чтобы сказать, что поменялось
function Get-TierMap([string]$path) {
    $m = @{}; $tier = $null
    if (-not $path -or -not (Test-Path -LiteralPath $path)) { return $m }
    foreach ($l in [IO.File]::ReadLines($path)) {
        if ($l -match '^(Show|Hide)\b') {
            $tier = if ($l -match '^Show # (?:auto )?tier (SSS|S|A|B)\b') { $Matches[1] } elseif ($l -match '^Show # (SSS|S|A|B) personal sound') { $Matches[1] } else { $null }
            continue
        }
        if ($tier -and $l -match '^\s*BaseType == (.*)$') { foreach ($x in [regex]::Matches($Matches[1], '"([^"]+)"')) { if (-not $m.ContainsKey($x.Groups[1].Value)) { $m[$x.Groups[1].Value] = $tier } } }
    }
    $m
}
# игра запущена и тиры поменялись -> уведомление + звук (AutoUpdateNotify: 'sound' — оба, 'toast' — только уведомление, 'off')
function Send-Notice($old, [string]$newPath, [switch]$Force) {
    $mode = 'sound'
    try { $c = Import-PowerShellDataFile (Join-Path $root 'settings.psd1'); if ($c.ContainsKey('AutoUpdateNotify')) { $mode = [string]$c.AutoUpdateNotify } } catch {}
    if ($mode -eq 'off') { return }
    if (-not $Force -and -not @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like 'PathOfExile*' }).Count) { Write-Host 'Игра не запущена — новые цены подхватятся при запуске.'; return }
    $new = Get-TierMap $newPath
    $rank = @{ 'SSS' = 0; 'S' = 1; 'A' = 2; 'B' = 3 }
    $up = @(); $down = @()
    foreach ($n in @(@($old.Keys) + @($new.Keys) | Sort-Object -Unique)) {
        $o = $old[$n]; $w = $new[$n]
        if ($o -eq $w) { continue }
        $ro = if ($o) { $rank[$o] } else { 9 }; $rw = if ($w) { $rank[$w] } else { 9 }
        $txt = "$n ($(if ($o) { $o } else { '-' }) -> $(if ($w) { $w } else { '-' }))"
        if ($rw -lt $ro) { $up += , @($rw, $txt) } else { $down += , @($rw, $txt) }
    }
    if (-not ($up.Count + $down.Count)) { Write-Host 'Тиры не поменялись — уведомлять не о чем.'; return }
    $upTxt = @($up | Sort-Object { $_[0] } | ForEach-Object { $_[1] })
    $title = T 'SkuffDXB filter: новые цены — нажми перезагрузку фильтра' 'SkuffDXB filter: new prices — reload the filter'
    $body = @()
    if ($upTxt.Count) { $body += (T 'Выше: ' 'Up: ') + (($upTxt | Select-Object -First 4) -join ', ') + $(if ($upTxt.Count -gt 4) { " +$($upTxt.Count - 4)" } else { '' }) }
    if ($down.Count) { $body += (T 'Ниже: ' 'Down: ') + $down.Count }
    $body += 'Esc -> Options -> UI -> Item Filter -> reload'
    Write-Host "Уведомление: $title | $($body -join ' | ')"
    try {
        [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
        [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
        $esc = { param($s) [Security.SecurityElement]::Escape($s) }
        $audio = if ($mode -eq 'sound') { '<audio silent="true"/>' } else { '' }   # свой звук ниже — без двойного
        $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
        $xml.LoadXml("<toast duration=`"long`"><visual><binding template=`"ToastGeneric`"><text>$(& $esc $title)</text>" + (($body | ForEach-Object { "<text>$(& $esc $_)</text>" }) -join '') + "</binding></visual>$audio</toast>")
        $app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'   # Windows PowerShell — есть на любом Windows 10/11
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app).Show([Windows.UI.Notifications.ToastNotification]::new($xml))
    } catch { Write-Host "Уведомление показать не вышло: $($_.Exception.Message)" }
    if ($mode -eq 'sound') {   # «Не беспокоить в играх» прячет уведомления — короткий системный звук слышно всегда
        try { $wav = Join-Path $env:WINDIR 'Media\Windows Notify System Generic.wav'; if (Test-Path -LiteralPath $wav) { (New-Object Media.SoundPlayer $wav).PlaySync() } else { [Media.SystemSounds]::Asterisk.Play() } } catch {}
    }
}

# 0) чей фильтр сейчас в игре? Наш = такой же, как в «READY FILTER», или тот, что мы положили прошлый раз.
#    Другой (собран в конструкторе в браузере и записан в игру) — не трогаем.
$ours = Get-Ours
$gameFile = if ($ours) { Join-Path $game $ours.Name } else { '' }
if ($gameFile -and (Test-Path -LiteralPath $gameFile)) {
    $known = @(Get-Hash $ours.FullName)
    if (Test-Path -LiteralPath $state) { $known += @(Get-Content -LiteralPath $state | Where-Object { $_ }) }
    if ($known -notcontains (Get-Hash $gameFile)) {
        Write-Host "В игре лежит «$($ours.Name)», собранный не здесь (например, в конструкторе в браузере) — не трогаю его."
        Write-Host 'Чтобы снова получать автообновления этим способом — запусти INSTALL.bat.'
        return
    }
    # наш — запоминаем сразу: git pull ниже может вернуть «READY FILTER» к версии с GitHub, а пересборки может не быть
    Set-Content -LiteralPath $state -Value (Get-Hash $gameFile)
}
$oldTiers = Get-TierMap $gameFile   # что было в игре до обновления

# 1) свежие цены
$before = Get-PriceHash
$got = $false
if ((Get-Command git -ErrorAction SilentlyContinue) -and (Test-Path -LiteralPath (Join-Path $root '.git'))) {
    # это всё собирается заново ниже — старые копии не должны мешать git pull (твои тиры и настройки не трогаем)
    git restore -- 'READY FILTER' 'data/items.json' 'data/uniques.json' 'SkuffDXB filter builder.html' 2>$null
    git pull -q --ff-only origin main
    if ($LASTEXITCODE -eq 0) { $got = $true; Write-Host 'Цены взяты с GitHub (git pull).' }
    else { Write-Host 'git pull не вышел (нет сети или свои правки в тех же файлах) — скачиваю цены напрямую.' }
}
if (-not $got) {
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $repo = (Get-Content -LiteralPath (Join-Path $engine 'repo.txt') -Encoding UTF8 | Where-Object { $_ -match '\S' } | Select-Object -First 1).Trim()
        $tmp = Join-Path $env:TEMP ('skuffdxb-prices-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
        New-Item -ItemType Directory -Force $tmp | Out-Null
        try {
            foreach ($f in $priceFiles) {
                $dst = Join-Path $tmp $f
                Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/$repo/main/data/$f" -OutFile $dst
                $j = [IO.File]::ReadAllText($dst, [Text.Encoding]::UTF8) | ConvertFrom-Json   # битый / пустой файл не пускаем
                $okFile = if ($f -eq 'items.json') { $j.date -and @($j.categories).Count -ge 5 -and $j.exPerDiv } else { $j.date -and @($j.items).Count -ge 100 }
                if (-not $okFile) { throw "$f с GitHub выглядит неполным" }
            }
            foreach ($f in $priceFiles) { Copy-Item -LiteralPath (Join-Path $tmp $f) -Destination (Join-Path $data $f) -Force }
            $got = $true; Write-Host "Цены скачаны с GitHub ($repo)."
        } finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
    } catch { Write-Host "С GitHub скачать не вышло: $($_.Exception.Message)" }
}
if (-not $got) {
    if ((Get-Command python -ErrorAction SilentlyContinue) -or (Get-Command py -ErrorAction SilentlyContinue)) {
        Write-Host 'Беру цены прямо с poe.ninja.'
        & (Join-Path $engine 'update-prices.ps1')   # цены + сборка + в игру
        $ours = Get-Ours; if ($ours) { Set-Content -LiteralPath $state -Value (Get-Hash (Join-Path $game $ours.Name)); Send-Notice $oldTiers (Join-Path $game $ours.Name) }
        return
    }
    Write-Host 'Цены не обновились — в игре остаётся прежний фильтр. Попробую в следующий раз.'
    return
}

# 2) пересборка с твоими тирами и звуками -> в игру
if ((Get-PriceHash) -eq $before -and $gameFile -and (Test-Path -LiteralPath $gameFile)) { Write-Host 'Цены не изменились с прошлого раза — фильтр в игре уже свежий.'; return }
& (Join-Path $engine 'build.ps1')
$ours = Get-Ours
if ($ours) { Set-Content -LiteralPath $state -Value (Get-Hash (Join-Path $game $ours.Name)); Send-Notice $oldTiers (Join-Path $game $ours.Name) }
Write-Host 'Готово.'
