# ============================================================================
#  Программа «Лут-фильтр PoE2»: маленький сервер на этом компьютере.
#  Открывает окно с иконками, сохраняет выбор и собирает фильтр.
#  Запускать двойным кликом по «OPEN APP.bat». Закрыть — закрой чёрное окно.
# ============================================================================
param([switch]$NoBrowser)
$ErrorActionPreference = 'Stop'
$engine = Split-Path -Parent $MyInvocation.MyCommand.Path
$root   = Split-Path -Parent $engine
$data   = Join-Path $root 'data'
$sounds = Join-Path $root 'sounds'
$app    = Join-Path $engine 'app'
$utf8   = New-Object System.Text.UTF8Encoding($false)
$utf8bom = New-Object System.Text.UTF8Encoding($true)
$audioExt = '.mp3', '.wav', '.ogg', '.m4a', '.flac', '.aac', '.wma', '.opus'
$slots = 'SSS', 'S', 'A', 'B', 'UNIQUE', 'BASE', 'BASE81'
New-Item -ItemType Directory -Force $sounds, (Join-Path $sounds 'items') | Out-Null

$mime = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'; '.css' = 'text/css; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'; '.webp' = 'image/webp'; '.png' = 'image/png'; '.jpg' = 'image/jpeg'
    '.mp3' = 'audio/mpeg'; '.wav' = 'audio/wav'; '.ogg' = 'audio/ogg'; '.m4a' = 'audio/mp4'; '.flac' = 'audio/flac'; '.aac' = 'audio/aac'; '.opus' = 'audio/ogg'; '.wma' = 'audio/x-ms-wma' }

function Q([string]$s) { "'" + ($s -replace "'", "''") + "'" }

# settings.psd1 всегда пишется целиком из этого шаблона — комментарии сохраняются
function Render-Settings($s) {
    $u = $s.Uniques
    $tl = foreach ($t in 'SSS', 'S', 'A', 'B') {
        $x = $s.Tiers.$t
        "        {0,-3} = @{{ Text = {1}; Border = {2}; Background = {3}; FontSize = {4}; Beam = {5}; Icon = {6}; Volume = {7}; FallbackSound = {8} }}" -f $t, (Q $x.Text), (Q $x.Border), (Q $x.Background), [int]$x.FontSize, (Q $x.Beam), (Q $x.Icon), [int]$x.Volume, [int]$x.FallbackSound
    }
    $keep  = (@($s.KeepFromBase) | ForEach-Object { "        $(Q $_)" }) -join "`r`n"
    $craft = (@($s.CraftBases)   | ForEach-Object { "        $(Q $_)" }) -join "`r`n"
    $chance = (@($s.ChanceBases) | Where-Object { $_ } | ForEach-Object { "        $(Q $_)" }) -join "`r`n"
    $always = (@($s.AlwaysShowClasses) | Where-Object { $_ } | ForEach-Object { "        $(Q $_)" }) -join "`r`n"
    $c = $s.Craft; $cd = $s.CraftDark
    $b = { param($v) if ($v) { '$true' } else { '$false' } }
@"
# ============================================================================
#  НАСТРОЙКИ ФИЛЬТРА. Проще всего менять их в программе («OPEN APP.bat»).
#  Можно и руками: меняй значения справа от "=", кавычки не трогай,
#  потом дважды кликни «REBUILD FILTER.bat».
# ============================================================================
@{
    # Как фильтр будет называться в игре (Options -> UI -> Item Filter)
    FilterName = $(Q $s.FilterName)

    # Папка со звуками в папке игры (латиницей — так игра надёжнее их находит)
    SoundFolder = $(Q $s.SoundFolder)

    # ПРЕСЕТ СТРОГОСТИ (как переключатель в шапке конструктора): soft, regular, semi-strict, strict, very-strict,
    # uber-strict, uber-plus-strict — см. data\presets.json. Выбирает основу NeverSink и дописывает тип в имя файла:
    # «SkuffDXB filter v1.0 Very-strict.filter». '' — без пресета, основа из BaseFilter, имя без типа.
    Preset = $(Q $s.Preset)

    # АВТОНАСТРОЙКА ДЛЯ КАМПАНИИ (конструктор: «Предметы» → «Автонастройка»): класс и типы предметов из data\campaign.json.
    # Показывает оружие, броню и вещи на продажу, пока не начались карты. Class = '' — выключено.
    Campaign = @{ Class = $(Q $s.Campaign.Class); Types = @($((@($s.Campaign.Types) | Where-Object { $_ } | ForEach-Object { Q $_ }) -join ', ')) }

    # Фильтр-основа, если пресета нет (Preset = ''). Ищется в папке data, потом в папке игры.
    BaseFilter = $(Q $s.BaseFilter)

    # Лига — для цен с poe.ninja. Новая лига — впиши её название как на poe.ninja.
    League = $(Q $s.League)

    # СТРОГИЙ РЕЖИМ. `$true — видно только выбранное (тиры, дорогие уники, базы для крафта), остальное спрятано.
    # `$false — всё невыбранное решает фильтр-основа.
    Strict = $(& $b $s.Strict)

    # Что в строгом режиме всё-таки берём из основы как есть:
    #   gold/* — золото, waystones/* — вейстоуны (карты), questlikeexception/* — квестовые предметы и ключи.
    KeepFromBase = @(
$keep
    )

    # БАЗЫ ДЛЯ КРАФТА — берутся из основы (FilterBlade считает их по ценам трейда) и красятся стилем Craft (зелёный), звук — sounds\BASE.mp3.
    # Уровень предмета для баз: белые (Normal) — от CraftNormalLevel, синие (Magic) — от CraftMagicLevel, ниже — спрятаны. 0 — как в основе.
    CraftNormalLevel = $([int]$s.CraftNormalLevel)
    CraftMagicLevel = $([int]$s.CraftMagicLevel)
    # С этого уровня базы ярко-зелёные (стиль Craft), ниже — тёмно-зелёные (стиль CraftDark)
    CraftBrightLevel = $([int]$s.CraftBrightLevel)
    # Белые базы под шанс (Orb of Chance) — любого уровня, тоже зелёным: Heavy Belt -> Headhunter, Utility Belt -> Mageblood
    ChanceBases = @(
$chance
    )
    # Эти классы показывать всегда, любые (таблички и фрагменты)
    AlwaysShowClasses = @(
$always
    )
    CraftBases = @(
$craft
    )

    # УНИКАЛЬНЫЕ ПРЕДМЕТЫ. Звук — файл sounds\UNIQUE.mp3.
    # Фильтр не видит название уника, только базу. Если на базе бывает уник дороже MinPrice — показываем со звуком,
    # если все уники на базе дешевле — прячем (HideCheaper).
    # RuneVersions — базы, где дорогая только Runemastered/Runeforged-версия:
    #   'show' — показать тихо, 'sound' — со звуком, 'ignore' — считать по обычным версиям (можно потерять дорогое).
    Uniques = @{
        MinPrice = $([double]$u.MinPrice)
        SSSMinPrice = $([double]$u.SSSMinPrice)   # базы с уником от стольких div — оформлением и звуком тира SSS (Headhunter, Mageblood…)
        ShowMinChaos = $([double]$u.ShowMinChaos)   # уники от стольких хаосов показываем тихо (без звука), дешевле — прячем; 0 — выкл
        PopularMinPercent = $([double]$u.PopularMinPercent)   # уники, которые носят от стольких % игроков (poe.ninja builds), тоже со звуком; 0 — выкл
        HideCheaper = $(& $b $u.HideCheaper)
        RuneVersions = $(Q $u.RuneVersions)
        Text = $(Q $u.Text); Border = $(Q $u.Border); Background = $(Q $u.Background); FontSize = $([int]$u.FontSize)
        Beam = $(Q $u.Beam); Icon = $(Q $u.Icon); Volume = $([int]$u.Volume); FallbackSound = $([int]$u.FallbackSound)
    }

    # Валюта без тира: 'plain' — мелким текстом без звука, 'hide' — спрятать, 'base' — решает основа
    Untiered = $(Q $s.Untiered)

    # Золото: показывать только кучки от стольких монет (мелкие прячутся). 0 — как в основе.
    GoldMinStack = $([int]$s.GoldMinStack)

    # Автообновление (каждые 6 часов): если игра запущена и тиры поменялись — сказать «нажми перезагрузку фильтра».
    #   'sound' — уведомление Windows + короткий системный звук (его слышно и в полноэкранной игре), 'toast' — только уведомление, 'off' — молча
    AutoUpdateNotify = $(Q $(if ($s.AutoUpdateNotify) { [string]$s.AutoUpdateNotify } else { 'sound' }))

    # Оформление тиров.
    #   Text / Border / Background — цвет RGB ("красный зелёный синий", 0-255); FontSize — до 45
    #   Beam — луч: Red, Orange, Yellow, Green, Cyan, Blue, Purple, Pink, Brown, White, Grey (+ " Temp" — гаснет после подбора); '' — без луча
    #   Icon — значок на миникарте "размер цвет форма" (размер 0/1/2); '' — без значка
    #   Volume — громкость своего звука 0-300; FallbackSound — встроенный звук игры 1-16, если своего файла нет
    # Оформление баз для крафта от CraftBrightLevel — ярко-зелёное
    Craft = @{ Text = $(Q $c.Text); Border = $(Q $c.Border); Background = $(Q $c.Background); FontSize = $([int]$c.FontSize); Beam = $(Q $c.Beam); Icon = $(Q $c.Icon); Volume = $([int]$c.Volume); FallbackSound = $([int]$c.FallbackSound) }
    # Оформление баз ровно на уровне ниже яркого (81) — тёмно-зелёное
    CraftDark = @{ Text = $(Q $cd.Text); Border = $(Q $cd.Border); Background = $(Q $cd.Background); FontSize = $([int]$cd.FontSize); Beam = $(Q $cd.Beam); Icon = $(Q $cd.Icon); Volume = $([int]$cd.Volume); FallbackSound = $([int]$cd.FallbackSound) }

    Tiers = @{
$($tl -join "`r`n")
    }
}
"@
}

function Send($ctx, [int]$code, [byte[]]$bytes, [string]$type) {
    $r = $ctx.Response
    $r.StatusCode = $code; $r.ContentType = $type
    $r.Headers['Cache-Control'] = 'no-store'
    $r.ContentLength64 = $bytes.Length
    $r.OutputStream.Write($bytes, 0, $bytes.Length); $r.OutputStream.Close()
}
function Send-Text($ctx, [int]$code, [string]$text, [string]$type = 'text/plain; charset=utf-8') { Send $ctx $code $utf8.GetBytes($text) $type }
function Send-Json($ctx, $obj) { Send-Text $ctx 200 ($obj | ConvertTo-Json -Depth 8 -Compress) 'application/json; charset=utf-8' }
function Send-File($ctx, [string]$path) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Send-Text $ctx 404 'not found'; return }
    $t = $mime[[IO.Path]::GetExtension($path).ToLower()]; if (-not $t) { $t = 'application/octet-stream' }
    Send $ctx 200 ([IO.File]::ReadAllBytes($path)) $t
}
function Read-Body($ctx) {
    $ms = New-Object IO.MemoryStream
    $ctx.Request.InputStream.CopyTo($ms)
    , $ms.ToArray()
}
# путь внутри папки — защита от ../
function Safe-Join([string]$dir, [string]$rel) {
    $p = [IO.Path]::GetFullPath((Join-Path $dir $rel))
    if (-not $p.StartsWith([IO.Path]::GetFullPath($dir) + '\', [StringComparison]::OrdinalIgnoreCase)) { return $null }
    $p
}
function Get-State {
    $cfg = Import-PowerShellDataFile (Join-Path $root 'settings.psd1')
    $tierFile = [IO.File]::ReadAllText((Join-Path $data 'tiers.json'), [Text.Encoding]::UTF8)
    $slotFiles = @{}
    foreach ($f in Get-ChildItem -LiteralPath $sounds -File) {
        if ($audioExt -contains $f.Extension.ToLower() -and $slots -contains $f.BaseName.ToUpper()) { $slotFiles[$f.BaseName.ToUpper()] = $f.Name }
    }
    $itemFiles = @(Get-ChildItem -LiteralPath (Join-Path $sounds 'items') -File | Where-Object { $audioExt -contains $_.Extension.ToLower() } | ForEach-Object { $_.Name })
    $u = $null; $up = Join-Path $data 'uniques.json'
    if (Test-Path -LiteralPath $up) { $uj = [IO.File]::ReadAllText($up, [Text.Encoding]::UTF8) | ConvertFrom-Json; $u = @{ date = $uj.date; count = @($uj.items).Count; league = $uj.league } }
    $game = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2'
    $bases = @()
    if (Test-Path -LiteralPath $data) { $bases += @(Get-ChildItem -LiteralPath $data -Filter *.filter | ForEach-Object { $_.Name }) }
    if (Test-Path -LiteralPath $game) { $bases += @(Get-ChildItem -LiteralPath $game -Filter *.filter | ForEach-Object { $_.Name } | Where-Object { $_ -ne "$($cfg.FilterName).filter" -and $_ -notlike 'SkuffDXB filter v*.filter' }) }
    $pr = [IO.File]::ReadAllText((Join-Path $data 'presets.json'), [Text.Encoding]::UTF8) | ConvertFrom-Json
    if (-not $cfg.ContainsKey('Preset')) { $cfg.Preset = $pr.default }   # старый settings.psd1 без пресета = пресет по умолчанию (как в build.ps1)
    @{ presets = @($pr.presets); presetDefault = $pr.default; settings = $cfg; tiersFile = $tierFile; slotSounds = $slotFiles; itemSounds = $itemFiles; uniques = $u; baseFilters = @($bases | Sort-Object -Unique); gameDir = $game; root = $root }
}
function Run-Script([string]$name) {
    $p = Join-Path $engine $name
    try { $out = & $p *>&1 | Out-String -Width 300 } catch { $out = "$out`r`nОШИБКА: $($_.Exception.Message)" }
    $out
}

# ---------- запуск ----------
$listener = $null; $port = 0
foreach ($p in 8731..8750) {
    $l = New-Object Net.HttpListener
    $l.Prefixes.Add("http://localhost:$p/")
    try { $l.Start(); $listener = $l; $port = $p; break } catch { $l.Close() }
}
if (-not $listener) { throw 'Не нашёл свободный порт 8731-8750' }
$url = "http://localhost:$port/"
Write-Host ''
Write-Host "  Программа запущена: $url" -ForegroundColor Green
Write-Host '  Окно программы откроется само. Если нет — открой этот адрес в браузере.'
Write-Host '  ЧТОБЫ ВЫКЛЮЧИТЬ — закрой это чёрное окно.' -ForegroundColor Yellow
Write-Host ''
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($NoBrowser) { } elseif ($edge) { Start-Process $edge "--app=$url --window-size=1500,950" } else { Start-Process $url }

while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    try {
        $req = $ctx.Request
        $path = [Uri]::UnescapeDataString($req.Url.AbsolutePath)
        $m = $req.HttpMethod
        if ($m -eq 'GET' -and ($path -eq '/' -or $path -eq '/index.html')) { Send-File $ctx (Join-Path $app 'index.html') }
        elseif ($m -eq 'GET' -and $path -like '/app/*') { $f = Safe-Join $app $path.Substring(5); if ($f) { Send-File $ctx $f } else { Send-Text $ctx 403 'no' } }
        elseif ($m -eq 'GET' -and $path -eq '/data/items.json') { Send-File $ctx (Join-Path $data 'items.json') }
        elseif ($m -eq 'GET' -and $path -like '/icons/*') { $f = Safe-Join (Join-Path $data 'icons') $path.Substring(7); if ($f) { Send-File $ctx $f } else { Send-Text $ctx 403 'no' } }
        elseif ($m -eq 'GET' -and $path -like '/sound/*') { $f = Safe-Join $sounds $path.Substring(7); if ($f) { Send-File $ctx $f } else { Send-Text $ctx 403 'no' } }
        elseif ($m -eq 'GET' -and $path -eq '/api/state') { Send-Json $ctx (Get-State) }
        elseif ($m -eq 'POST' -and $path -eq '/api/save') {
            $body = $utf8.GetString((Read-Body $ctx)) | ConvertFrom-Json
            $null = $body.tiersFile | ConvertFrom-Json   # проверка, что это правильный JSON
            [IO.File]::WriteAllText((Join-Path $data 'tiers.json'), $body.tiersFile, $utf8)
            [IO.File]::WriteAllText((Join-Path $root 'settings.psd1'), (Render-Settings $body.settings), $utf8bom)
            $null = Import-PowerShellDataFile (Join-Path $root 'settings.psd1')   # проверка, что файл читается
            Send-Json $ctx @{ ok = $true }
        }
        elseif ($m -eq 'POST' -and $path -like '/api/sound/*') {
            $slot = $path.Substring(11).ToUpper()
            $ext = ('' + $req.Headers['X-Ext']).ToLower()
            if ($slots -notcontains $slot -or $audioExt -notcontains $ext) { Send-Text $ctx 400 'Нужен звуковой файл: mp3, wav, ogg, m4a, flac, aac, wma, opus'; continue }
            Get-ChildItem -LiteralPath $sounds -File | Where-Object { $_.BaseName -ieq $slot } | Remove-Item -Force
            [IO.File]::WriteAllBytes((Join-Path $sounds "$slot$ext"), (Read-Body $ctx))
            Send-Json $ctx @{ ok = $true; file = "$slot$ext" }
        }
        elseif ($m -eq 'DELETE' -and $path -like '/api/sound/*') {
            $slot = $path.Substring(11).ToUpper()
            if ($slots -contains $slot) { Get-ChildItem -LiteralPath $sounds -File | Where-Object { $_.BaseName -ieq $slot } | Remove-Item -Force }
            Send-Json $ctx @{ ok = $true }
        }
        elseif ($m -eq 'POST' -and $path -eq '/api/itemsound') {
            $base = [Uri]::UnescapeDataString('' + $req.Headers['X-Name']) -replace '[\\/:*?"<>|]', ''
            $ext = ('' + $req.Headers['X-Ext']).ToLower()
            if (-not $base -or $audioExt -notcontains $ext) { Send-Text $ctx 400 'Нужен звуковой файл'; continue }
            $old = [Uri]::UnescapeDataString('' + $req.Headers['X-Old'])
            if ($old) { $of = Safe-Join (Join-Path $sounds 'items') $old; if ($of -and (Test-Path -LiteralPath $of)) { Remove-Item -LiteralPath $of -Force } }
            [IO.File]::WriteAllBytes((Join-Path (Join-Path $sounds 'items') "$base$ext"), (Read-Body $ctx))
            Send-Json $ctx @{ ok = $true; file = "$base$ext" }
        }
        elseif ($m -eq 'DELETE' -and $path -like '/api/itemsound/*') {
            $f = Safe-Join (Join-Path $sounds 'items') $path.Substring(15)
            if ($f -and (Test-Path -LiteralPath $f)) { Remove-Item -LiteralPath $f -Force }
            Send-Json $ctx @{ ok = $true }
        }
        elseif ($m -eq 'POST' -and $path -eq '/api/build')  { Send-Json $ctx @{ log = (Run-Script 'build.ps1') } }
        elseif ($m -eq 'POST' -and $path -eq '/api/prices') { Send-Json $ctx @{ log = (Run-Script 'update-prices.ps1') } }
        elseif ($m -eq 'POST' -and $path -eq '/api/open') {
            $what = $utf8.GetString((Read-Body $ctx))
            $target = switch ($what) { 'game' { Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2' } 'sounds' { $sounds } default { $root } }
            Start-Process explorer.exe $target
            Send-Json $ctx @{ ok = $true }
        }
        else { Send-Text $ctx 404 'not found' }
    } catch {
        Write-Host "  ошибка: $($_.Exception.Message)" -ForegroundColor Red
        try { Send-Text $ctx 500 $_.Exception.Message } catch {}
    }
}
