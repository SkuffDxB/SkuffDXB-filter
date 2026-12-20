# ============================================================================
#  Сборка фильтра PoE2.
#  Берёт tiers.json (какой предмет в каком тире), catalog.json (все известные
#  предметы), settings.psd1 (цвета, громкость, основа) и папку sounds,
#  собирает <FilterName>.filter и кладёт его вместе со звуками в папку игры.
#  Запускать двойным кликом по «REBUILD FILTER.bat».
# ============================================================================
param([switch]$NoGame, [string]$Preset)
#   -NoGame: собрать без игры (на серверах GitHub) — только «READY FILTER»
#   -Preset soft|regular|semi-strict|strict|very-strict|uber-strict|uber-plus-strict — собрать с этим пресетом
#           строгости (как кнопка в конструкторе), не меняя settings.psd1
$ErrorActionPreference = 'Stop'
$engine = Split-Path -Parent $MyInvocation.MyCommand.Path
$here  = Split-Path -Parent $engine          # корень папки фильтра
$data  = Join-Path $here 'data'
$utf8  = New-Object System.Text.UTF8Encoding($false)
function Read-Json([string]$path) { [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json }

$cfg     = Import-PowerShellDataFile (Join-Path $here 'settings.psd1')
$tierMap = (Read-Json (Join-Path $data 'tiers.json')).tiers
$catalog = @((Read-Json (Join-Path $data 'catalog.json')).items)
$order   = 'SSS', 'S', 'A', 'B'

# ---------- пресет строгости (data\presets.json): основа NeverSink + несколько правил ----------
$presetInfo = Read-Json (Join-Path $data 'presets.json')
$presetId = if ($Preset) { $Preset } elseif ($cfg.ContainsKey('Preset')) { $cfg.Preset } else { $presetInfo.default }
$pre = $null
if ($presetId) {
    $pre = @($presetInfo.presets) | Where-Object { $_.id -eq $presetId } | Select-Object -First 1
    if (-not $pre) { throw "Нет такого пресета: $presetId (есть: $((@($presetInfo.presets) | ForEach-Object { $_.id }) -join ', '))" }
}
if ($Preset) {   # с -Preset правила пресета накладываются поверх settings.psd1 (как при клике в конструкторе)
    $cfg.Strict = [bool]$pre.Strict; $cfg.Untiered = [string]$pre.Untiered; $cfg.GoldMinStack = [int]$pre.GoldMinStack
    if ($cfg.Uniques) { $cfg.Uniques.HideCheaper = [bool]$pre.HideCheaper }
}
$baseFile = if ($pre) { $pre.file } else { $cfg.BaseFilter }
# имя в игре = название + тип фильтра: «SkuffDXB filter v1.0 Uber-strict»
$fullName = [string]$cfg.FilterName
# у друзей settings.psd1 не обновляется с GitHub — старое стандартное имя («SkuffDXB filter v0.1») меняем на текущую версию
if ($fullName -match '^SkuffDXB filter v[\d.]+$') { $ds = Read-Json (Join-Path $engine 'web\default-settings.json'); if ($ds.FilterName) { $fullName = [string]$ds.FilterName } }
if ($pre -and -not $fullName.ToLower().EndsWith(' ' + $pre.label.ToLower())) { $fullName = "$fullName $($pre.label)" }

$game = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2'
if ($NoGame) { $game = Join-Path ([IO.Path]::GetTempPath()) 'skuffdxb-build'; New-Item -ItemType Directory -Force $game | Out-Null }
if (-not (Test-Path -LiteralPath $game)) { throw "Не нашёл папку игры: $game" }
$soundDirName = if ($cfg.SoundFolder) { $cfg.SoundFolder } else { 'FilterSounds' }   # латиницей: игра так надёжнее находит звуки
$gameSounds   = Join-Path $game $soundDirName

# ---------- предметы по тирам ----------
$tierOf = @{}
foreach ($p in $tierMap.PSObject.Properties) { $tierOf[$p.Name] = $p.Value }
$allNames = New-Object System.Collections.Generic.List[string]
foreach ($n in $catalog) { if (-not $allNames.Contains($n)) { $allNames.Add($n) } }
foreach ($n in $tierOf.Keys) { if (-not $allNames.Contains($n)) { $allNames.Add($n) } }

# Имя предмета -> условие фильтра. Неогранённые камни идут по уровню камня,
# у ключей вида "Zarokh's Reliquary Key: Against the Darkness" базовый тип — часть до двоеточия.
function Get-Match([string]$name) {
    if ($name -match '^(Uncut (?:Skill|Spirit|Support) Gem) \(Level (\d+)\)$') {
        return @{ Base = $Matches[1]; Extra = "GemLevel $($Matches[2])"; Key = $name }
    }
    $base = $name
    if ($name -match '^([^:]+): ') { $base = $Matches[1] }
    return @{ Base = $base; Extra = $null; Key = $null }
}
function Quote-List($names) { ($names | Sort-Object -Unique | ForEach-Object { '"' + $_ + '"' }) -join ' ' }

# ---------- звуки ----------
$audioExt = '.mp3', '.wav', '.ogg', '.m4a', '.flac', '.aac', '.wma', '.opus'
$ffmpeg   = (Get-Command ffmpeg -ErrorAction SilentlyContinue).Source
$soundSrc = Join-Path $here 'sounds'
$itemSrc  = Join-Path $soundSrc 'items'
New-Item -ItemType Directory -Force $soundSrc, $itemSrc | Out-Null
if (Test-Path -LiteralPath $gameSounds) { Remove-Item -LiteralPath $gameSounds -Recurse -Force }
New-Item -ItemType Directory -Force $gameSounds | Out-Null

$warnings = New-Object System.Collections.Generic.List[string]
# Копирует звук в папку игры (mp3/wav как есть, остальное переводит в mp3). Возвращает имя файла в игре.
function Install-Sound($file, [string]$destBase) {
    $ext = $file.Extension.ToLower()
    if ($ext -eq '.mp3' -or $ext -eq '.wav') {
        Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $gameSounds "$destBase$ext") -Force
        return "$destBase$ext"
    }
    if (-not $ffmpeg) { $warnings.Add("Файл $($file.Name): нужен mp3 или wav (ffmpeg не найден, перевести не могу)"); return $null }
    & $ffmpeg -y -loglevel error -i $file.FullName (Join-Path $gameSounds "$destBase.mp3") | Out-Null
    if ($LASTEXITCODE -ne 0) { $warnings.Add("Файл $($file.Name): не получилось перевести в mp3"); return $null }
    return "$destBase.mp3"
}
function Get-Audio($dir) { Get-ChildItem -LiteralPath $dir -File | Where-Object { $audioExt -contains $_.Extension.ToLower() } }

$tierSound = @{}
foreach ($f in Get-Audio $soundSrc) {
    $t = ($order + 'UNIQUE' + 'BASE' + 'BASE81') | Where-Object { $_ -ceq $f.BaseName.ToUpper() } | Select-Object -First 1
    if (-not $t) { $warnings.Add("sounds\$($f.Name): имя должно быть SSS, S, A, B, UNIQUE, BASE или BASE81 — файл пропущен"); continue }
    if ($tierSound[$t]) { $warnings.Add("Для тира $t несколько файлов, беру $($tierSound[$t].Src)"); continue }
    $dest = Install-Sound $f $t
    if ($dest) { $tierSound[$t] = @{ File = $dest; Src = $f.Name } }
}

# Имя файла сравниваем только по буквам и цифрам: апострофы, двоеточия, пробелы и
# ударения не важны («Hinekoras Lock.mp3» = «Hinekora's Lock», «Morrigans Insight» = «Mórrigan's Insight»).
function Clean([string]$s) {
    $d = $s.Normalize([Text.NormalizationForm]::FormD)
    $plain = -join ($d.ToCharArray() | Where-Object { [Globalization.CharUnicodeInfo]::GetUnicodeCategory($_) -ne 'NonSpacingMark' })
    ($plain.ToLower() -replace '[^a-z0-9]', '')
}
$itemSound = @{}; $i = 0
foreach ($f in Get-Audio $itemSrc) {
    $name = $allNames | Where-Object { (Clean $_) -eq (Clean $f.BaseName) } | Select-Object -First 1
    if (-not $name) { $warnings.Add("sounds\items\$($f.Name): нет такого предмета, проверь написание (как на странице currency.html)"); continue }
    if (-not $tierOf[$name]) { $warnings.Add("sounds\items\$($f.Name): у предмета нет тира — сначала дай ему тир"); continue }
    $i++
    $dest = Install-Sound $f ('item{0:D2}' -f $i)
    if ($dest) { $itemSound[$name] = @{ File = $dest; Src = $f.Name } }
}

# ---------- блоки фильтра ----------
function Style-Block([string]$tier, [string]$head, [string]$cond, $sound) {
    $s = if ($tier -eq 'UNIQUE') { $cfg.Uniques } elseif ($tier -eq 'BASE') { $cfg.Craft } elseif ($tier -eq 'BASE81') { $cfg.CraftDark } else { $cfg.Tiers[$tier] }
    $lines = @($head, $cond,
        "`tSetFontSize $($s.FontSize)",
        "`tSetTextColor $($s.Text) 255",
        "`tSetBorderColor $($s.Border) 255",
        "`tSetBackgroundColor $($s.Background) 255")
    if ($sound) { $lines += "`tCustomAlertSound `"$soundDirName/$($sound.File)`" $($s.Volume)" }
    else        { $lines += "`tPlayAlertSound $($s.FallbackSound) $($s.Volume)" }
    if ($s.Beam) { $lines += "`tPlayEffect $($s.Beam)" }
    if ($s.Icon) { $lines += "`tMinimapIcon $($s.Icon)" }
    $lines += ''
    $lines -join "`r`n"
}
function Cond-Lines($names) {
    # Обычные предметы — одним списком, камни — отдельно по уровню.
    $plain = @(); $special = @()
    foreach ($n in $names) { $m = Get-Match $n; if ($m.Extra) { $special += $m } else { $plain += $m.Base } }
    $out = @()
    if ($plain.Count) { $out += , ("`tBaseType == " + (Quote-List $plain)) }
    foreach ($m in $special) { $out += , ("`tBaseType == `"$($m.Base)`"`r`n`t$($m.Extra)") }
    , $out
}

# ---------- фильтр-основа: читаем и режем на блоки ----------
$baseText = ''
if ($baseFile) {
    # основа ищется сначала в папке data, потом в папке игры
    $basePath = Join-Path $data $baseFile
    if (-not (Test-Path -LiteralPath $basePath)) { $basePath = Join-Path $game $baseFile }
    if (Test-Path -LiteralPath $basePath) { $baseText = [IO.File]::ReadAllText($basePath, [Text.Encoding]::UTF8) }
    else { $warnings.Add("Фильтр-основа «$baseFile» не найден ни в data, ни в папке игры — собираю без основы (и без баз для крафта)") }
}
$baseBlocks = New-Object System.Collections.Generic.List[object]
$cur = $null
foreach ($line in ($baseText -split "`r?`n")) {
    if ($line -match '^(Show|Hide)\b') {
        if ($cur) { $baseBlocks.Add($cur) }
        $key = if ($line -match '\$type->(\S+) \$tier->(\S+)') { "$($Matches[1])/$($Matches[2])" } else { '' }
        $cur = @{ Head = $line; Key = $key; Lines = New-Object System.Collections.Generic.List[string] }
        continue
    }
    if ($cur) { if ($line -match '^\s*$' -or $line -match '^#') { $baseBlocks.Add($cur); $cur = $null } else { $cur.Lines.Add($line) } }
}
if ($cur) { $baseBlocks.Add($cur) }
# Названия, которые игра точно знает: всё, что упомянуто в основах NeverSink всех пресетов.
# Незнакомое игре название (BaseType) ломает загрузку всего фильтра, поэтому всё своё сверяем с этим списком.
$knownAll = @{}
$nsFiles = @(Get-ChildItem -LiteralPath $data -Filter 'NeverSink *.filter' -File -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })   # и основы, на которых сейчас не стоит ни один пресет
foreach ($kf in (@(@($presetInfo.presets) | ForEach-Object { $_.file }) + @($baseFile) + $nsFiles | Where-Object { $_ } | Sort-Object -Unique)) {
    $kp = Join-Path $data $kf; if (-not (Test-Path -LiteralPath $kp)) { $kp = Join-Path $game $kf }
    if (Test-Path -LiteralPath $kp) { foreach ($m in [regex]::Matches([IO.File]::ReadAllText($kp, [Text.Encoding]::UTF8), '"([^"]+)"')) { $knownAll[$m.Groups[1].Value] = 1 } }
}
function Test-Key([string]$key, $patterns) { foreach ($p in $patterns) { if ($key -like $p) { return $true } }; $false }

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("#===============================================================================")
[void]$sb.AppendLine("# $fullName - personal tier layer (SSS / S / A / B) built $(Get-Date -Format 'yyyy-MM-dd HH:mm')")
[void]$sb.AppendLine("# Source: data\tiers.json + settings.psd1 + sounds\  ($here)")
[void]$sb.AppendLine("# Base filter below the layer: $(if ($baseFile) { $baseFile } else { 'none' })$(if ($pre) { "  (preset: $($pre.label))" })")
[void]$sb.AppendLine("#===============================================================================")
[void]$sb.AppendLine('')

# 0) цена решает вместе с тобой (presets.json -> AutoTier), каждый день по свежим ценам poe.ninja:
#    • предмет без тира, который стоит от порога, получает оформление и звук этого тира (страховка по цене);
#    • у предмета с тиром тир каждый день ставит цена: подорожал — поднимается, подешевел — опускается.
#      Ниже B не опускается никогда: что ты отметил, всегда видно. Предмет без цены на poe.ninja держит твой тир.
$itemsJson = Read-Json (Join-Path $data 'items.json'); $exPerDiv = [double]$itemsJson.exPerDiv
$priceOf = @{}; foreach ($cat in $itemsJson.categories) { foreach ($i in $cat.items) { if ($null -ne $i.price) { $priceOf[$i.name] = [double]$i.price } } }
$autoTierOf = @{}; $promoted = @(); $demoted = @()
$at = if ($pre) { $pre.AutoTier } else { $null }
$rank = @{ 'SSS' = 0; 'S' = 1; 'A' = 2; 'B' = 3 }
if ($at -and $exPerDiv) {
    # каталог + всё, что poe.ninja знает сверх каталога (items.json -> категория auto: «Ещё с poe.ninja»)
    foreach ($n in (@($allNames) + @($priceOf.Keys) | Sort-Object -Unique)) {
        if (-not $priceOf.ContainsKey($n) -or $n -eq 'Gold') { continue }
        $pd = $priceOf[$n]; $pe = $pd * $exPerDiv
        $t = if ([double]$at.SSSdiv -gt 0 -and $pd -ge [double]$at.SSSdiv) { 'SSS' } elseif ([double]$at.Sdiv -gt 0 -and $pd -ge [double]$at.Sdiv) { 'S' } elseif ([double]$at.Aex -gt 0 -and $pe -ge [double]$at.Aex) { 'A' } elseif ([double]$at.Bex -gt 0 -and $pe -ge [double]$at.Bex) { 'B' } else { $null }
        if ($tierOf.ContainsKey($n)) {   # с тиром: тир по цене, но не ниже B
            $old = [string]$tierOf[$n]; $new = if ($t) { $t } else { 'B' }
            if ($new -ne $old) { if ($rank[$new] -lt $rank[$old]) { $promoted += "$n ($old -> $new)" } else { $demoted += "$n ($old -> $new)" }; $tierOf[$n] = $new }
            continue
        }
        if (-not $t) { continue }
        if ($baseText -and -not $knownAll.ContainsKey((Get-Match $n).Base)) { continue }   # незнакомое игре название ломает весь фильтр
        $autoTierOf[$n] = $t
    }
}
# 1) предметы со своим личным звуком
foreach ($name in $itemSound.Keys | Sort-Object) {
    $t = $tierOf[$name]
    foreach ($c in (Cond-Lines @($name))) {
        [void]$sb.AppendLine((Style-Block $t "Show # $t personal sound: $name" $c $itemSound[$name]))
    }
}
# 2) тиры. На самых строгих уровнях (presets.json -> Plain) младшие тиры без подсветки: мелкий текст, без звука
$plainTiers = @{}; if ($pre -and $pre.Plain) { foreach ($x in @($pre.Plain)) { $plainTiers[[string]$x] = 1 } }
$counts = @{}
foreach ($t in $order) {
    $names = @($tierOf.Keys | Where-Object { $tierOf[$_] -eq $t -and -not $itemSound.ContainsKey($_) })
    $counts[$t] = @($tierOf.Keys | Where-Object { $tierOf[$_] -eq $t }).Count
    if (-not $names.Count) { continue }
    foreach ($c in (Cond-Lines $names)) {
        if ($plainTiers.ContainsKey($t)) { [void]$sb.AppendLine("Show # tier ${t}: plain at $($pre.label)`r`n$c`r`n`tSetFontSize 32`r`n`tDisableDropSound True`r`n") }
        else { [void]$sb.AppendLine((Style-Block $t "Show # tier $t" $c $tierSound[$t])) }
    }
}
# 2а) страховка по цене: без тира, но дорогое сегодня — оформление и звук тира
foreach ($t in $order) {
    $names = @($autoTierOf.Keys | Where-Object { $autoTierOf[$_] -eq $t })
    if (-not $names.Count) { continue }
    $lim = switch ($t) { 'SSS' { "$($at.SSSdiv) div" } 'S' { "$($at.Sdiv) div" } 'A' { "$($at.Aex) ex" } 'B' { "$($at.Bex) ex" } }
    foreach ($c in (Cond-Lines $names)) {
        if ($plainTiers.ContainsKey($t)) { [void]$sb.AppendLine("Show # auto tier ${t} by price (>= $lim): plain at $($pre.label)`r`n$c`r`n`tSetFontSize 32`r`n`tDisableDropSound True`r`n") }
        else { [void]$sb.AppendLine((Style-Block $t "Show # auto tier $t by price (>= $lim, poe.ninja $($itemsJson.date))" $c $tierSound[$t])) }
    }
}
# 2б) базы для крафта: берём экономические списки из основы (их FilterBlade считает по трейду) и красим зелёным (стиль Craft)
$craftCount = 0; $craftBases = @(); $craftSeen = @{}
if ($cfg.CraftBases -and $baseBlocks.Count) {
    $ct = 'BASE'
    foreach ($b in $baseBlocks) {
        if (-not $b.Key -or -not (Test-Key $b.Key $cfg.CraftBases) -or $b.Head -notmatch '^Show') { continue }
        $cond = @($b.Lines | Where-Object { $_ -notmatch '^\s*(Set|Play|Minimap|CustomAlert|DisableDrop|EnableDrop|Continue)' })
        $nl = [int]$cfg.CraftNormalLevel; $ml = [int]$cfg.CraftMagicLevel; $bl = [int]$cfg.CraftBrightLevel
        if (-not $nl -and -not $ml) {
            [void]$sb.AppendLine((Style-Block $ct "Show # craft base ($ct) from base filter: $($b.Key)" ($cond -join "`r`n") $tierSound[$ct])); $craftCount++
        } else {
            # свои уровни: белые от CraftNormalLevel, синие (и редкие) от CraftMagicLevel; от CraftBrightLevel — ярко, ниже — тёмно-зелёным
            $rl = @($cond | Where-Object { $_ -match '^\s*Rarity\b' } | Select-Object -First 1)
            $rars = if ($rl.Count) { @(($rl[0] -replace '^\s*Rarity\s*(==)?', '').Trim() -split '\s+' | Where-Object { $_ }) } else { @('Normal', 'Magic') }
            if ($rars -contains 'Normal' -and $rars -notcontains 'Magic') { $rars = @($rars) + 'Magic' }   # базы — и белые, и синие
            $rest = @($cond | Where-Object { $_ -notmatch '^\s*(ItemLevel|Rarity)\b' })
            $groups = [ordered]@{}
            foreach ($r in $rars) { $lv = if ($r -eq 'Normal') { $nl } else { $ml }; $k = [string]$lv; if (-not $groups.Contains($k)) { $groups[$k] = @() }; $groups[$k] += $r }
            foreach ($k in @($groups.Keys)) {
                $lv = [int]$k; $rs = $groups[$k] -join ' '
                if (-not $lv) {
                    $c2 = @($rest) + "`tRarity $rs" + @($cond | Where-Object { $_ -match '^\s*ItemLevel' })
                    $parts = @(, @($ct, $c2, "$rs"))
                } elseif ($bl -gt $lv) {
                    $parts = @(@($ct, (@($rest) + "`tRarity $rs" + "`tItemLevel >= $bl"), "$rs ilvl $bl+"), @('BASE81', (@($rest) + "`tRarity $rs" + "`tItemLevel >= $lv"), "$rs ilvl $lv"))
                } else {
                    $parts = @(, @($ct, (@($rest) + "`tRarity $rs" + "`tItemLevel >= $lv"), "$rs ilvl $lv+"))
                }
                foreach ($p in $parts) {
                    $txt = $p[1] -join "`r`n"
                    if ($craftSeen.ContainsKey($txt)) { continue }; $craftSeen[$txt] = 1
                    [void]$sb.AppendLine((Style-Block $p[0] "Show # craft base ($($p[0])) from base filter: $($b.Key) - $($p[2])" $txt $tierSound[$p[0]]))
                    $craftCount++
                }
            }
        }
        foreach ($m in [regex]::Matches(($cond -join ' '), '"([^"]+)"')) { $craftBases += $m.Groups[1].Value }
    }
    $craftBases = @($craftBases | Sort-Object -Unique)
}

# 2в) белые базы под шанс (Heavy Belt -> Headhunter) — тоже зелёным, любого уровня
$knownNames = $knownAll
$chance = @(@($cfg.ChanceBases) | Where-Object { $_ -and (-not $baseText -or $knownNames.ContainsKey($_)) })
if ($chance.Count) {
    [void]$sb.AppendLine((Style-Block 'BASE' "Show # chance base (BASE): white, any item level" ("`tMirrored False`r`n`tCorrupted False`r`n`tRarity Normal`r`n`tBaseType == " + (Quote-List $chance)) $tierSound['BASE']))
}
# особые уники из основы (дважды осквернённые, vaal, лишние гнёзда…) и «всегда показывать» (таблички, фрагменты) —
# ставятся после дорогих уников, но раньше правила «прятать дешёвые уники»
$keptU = 0; $specialDone = $false
function Emit-Special {
    foreach ($b in $baseBlocks) {
        # uniques/restex («неизвестный уник») ловит все уники подряд — он стоит в конце, в строгом блоке, после «прятать дешёвые»
        if ($b.Key -like 'uniques/*' -and $b.Key -ne 'uniques/restex' -and (Test-Key $b.Key $cfg.KeepFromBase)) {
            [void]$sb.AppendLine($b.Head); foreach ($l in $b.Lines) { [void]$sb.AppendLine($l) }; [void]$sb.AppendLine(''); $script:keptU++
        }
    }
    $cls = @(@($cfg.AlwaysShowClasses) | Where-Object { $_ })
    if ($cls.Count) {
        [void]$sb.AppendLine("Show # always show: $($cls -join ', ')`r`n`tClass " + (($cls | ForEach-Object { '"' + $_ + '"' }) -join ' ') + "`r`n`t" + (@('SetFontSize 40', 'SetTextColor 255 255 255 255', 'SetBorderColor 200 80 255 255', 'SetBackgroundColor 70 20 100 255', 'PlayAlertSound 3 150', 'PlayEffect Purple Temp', 'MinimapIcon 1 Purple Hexagon') -join "`r`n`t") + "`r`n")
    }
    $script:specialDone = $true
}
# 3) уникальные предметы: база с дорогим уником — показать со звуком, база только с дешёвыми — спрятать
$uniqHigh = @(); $uniqLow = @(); $uniqInfo = $null
$uniqPath = Join-Path $data 'uniques.json'
if ($cfg.Uniques -and (Test-Path -LiteralPath $uniqPath)) {
    $uniqInfo = Read-Json $uniqPath
    $byBase = @{}
    foreach ($u in $uniqInfo.items) {
        if (-not $byBase.ContainsKey($u.filterBase)) { $byBase[$u.filterBase] = New-Object System.Collections.Generic.List[object] }
        $byBase[$u.filterBase].Add($u)
    }
    $thr = $cfg.Uniques.MinPrice
    $runeMode = if ($cfg.Uniques.RuneVersions) { $cfg.Uniques.RuneVersions } else { 'show' }
    $uniqRune = @(); $uniqMid = @()
    # порог «показать тихо» в хаосах -> в div по курсу poe.ninja
    $chaosPerDiv = [double]$uniqInfo.chaosPerDiv
    if (-not $chaosPerDiv) {
        $itemsPath = Join-Path $data 'items.json'
        if (Test-Path -LiteralPath $itemsPath) { $co = (Read-Json $itemsPath).categories.items | Where-Object { $_.name -eq 'Chaos Orb' } | Select-Object -First 1; if ($co -and $co.price) { $chaosPerDiv = 1 / [double]$co.price } }
    }
    $showThr = [double]$thr
    if ([double]$cfg.Uniques.ShowMinChaos -gt 0 -and $chaosPerDiv) { $showThr = [math]::Min([double]$thr, [double]$cfg.Uniques.ShowMinChaos / $chaosPerDiv) }
    foreach ($b in $byBase.Keys) {
        $max    = [double]($byBase[$b] | Measure-Object -Property price -Maximum).Maximum
        $regular = @($byBase[$b] | Where-Object { $_.base -eq $_.filterBase })
        $maxReg = if ($regular.Count) { [double]($regular | Measure-Object -Property price -Maximum).Maximum } else { 0 }
        if ($maxReg -ge $thr) { $uniqHigh += $b }
        elseif ($max -ge $thr) {
            switch ($runeMode) { 'sound' { $uniqHigh += $b } 'ignore' { $uniqLow += $b } default { $uniqRune += $b } }
        }
        elseif ($max -ge $showThr) { $uniqMid += $b }
        else { $uniqLow += $b }
    }
    # Уники, которые часто носят в билдах (poe.ninja builds), — тоже со звуком, даже если дешёвые
    $popAdded = @()
    $popPath = Join-Path $data 'popular-uniques.json'
    if ($cfg.Uniques.PopularMinPercent -and (Test-Path -LiteralPath $popPath)) {
        $popInfo = Read-Json $popPath
        $popNames = @{}
        foreach ($p in $popInfo.items) { if ([double]$p.percent -ge [double]$cfg.Uniques.PopularMinPercent) { $popNames[$p.name] = 1 } }
        foreach ($u in $uniqInfo.items) {
            if ($popNames.ContainsKey($u.name) -and $uniqHigh -notcontains $u.filterBase) { $uniqHigh += $u.filterBase; $popAdded += "$($u.name) ($($u.filterBase))" }
        }
        $uniqLow  = @($uniqLow  | Where-Object { $uniqHigh -notcontains $_ })
        $uniqRune = @($uniqRune | Where-Object { $uniqHigh -notcontains $_ })
        $uniqMid  = @($uniqMid  | Where-Object { $uniqHigh -notcontains $_ })
    }
    # Игра не загружает фильтр, если в нём есть база, которой она не знает (так было с «Torment Jacket» с poe.ninja).
    # Оставляем только базы, которые есть в фильтре-основе — его игра точно принимает.
    $uniqDropped = @()
    if ($baseText) {
        $knownU = $knownAll
        $uniqDropped = @(@($uniqHigh) + @($uniqLow) + @($uniqRune) + @($uniqMid) | Where-Object { -not $knownU.ContainsKey($_) } | Sort-Object)
        $uniqHigh = @($uniqHigh | Where-Object { $knownU.ContainsKey($_) })
        $uniqLow  = @($uniqLow  | Where-Object { $knownU.ContainsKey($_) })
        $uniqRune = @($uniqRune | Where-Object { $knownU.ContainsKey($_) })
        $uniqMid  = @($uniqMid  | Where-Object { $knownU.ContainsKey($_) })
    }
    # самые дорогие уники (Headhunter, Mageblood…) — оформлением и звуком SSS
    $sssThr = [double]$cfg.Uniques.SSSMinPrice; $uniqSSS = @()
    if ($sssThr -gt 0) {
        foreach ($b in $byBase.Keys) {
            $regular = @($byBase[$b] | Where-Object { $_.base -eq $_.filterBase })
            if ($regular.Count -and [double]($regular | Measure-Object -Property price -Maximum).Maximum -ge $sssThr -and (-not $baseText -or $knownU.ContainsKey($b))) { $uniqSSS += $b }
        }
        $uniqHigh = @($uniqHigh | Where-Object { $uniqSSS -notcontains $_ }); $uniqMid = @($uniqMid | Where-Object { $uniqSSS -notcontains $_ })
        $uniqRune = @($uniqRune | Where-Object { $uniqSSS -notcontains $_ }); $uniqLow = @($uniqLow | Where-Object { $uniqSSS -notcontains $_ })
    }
    if ($uniqSSS.Count) {
        [void]$sb.AppendLine((Style-Block 'SSS' "Show # uniques: base has a unique worth >= $sssThr div (SSS)" ("`tRarity Unique`r`n`tBaseType == " + (Quote-List $uniqSSS)) $tierSound['SSS']))
    }
    if ($uniqHigh.Count) {
        [void]$sb.AppendLine((Style-Block 'UNIQUE' "Show # uniques: base has a unique worth >= $($cfg.Uniques.MinPrice) div" ("`tRarity Unique`r`n`tBaseType == " + (Quote-List $uniqHigh)) $tierSound['UNIQUE']))
    }
    Emit-Special
    if ($uniqRune.Count -and $cfg.Strict) {
        $u = $cfg.Uniques
        [void]$sb.AppendLine("Show # uniques: only the Runemastered/Runeforged version is worth >= $thr div - shown quietly`r`n`tRarity Unique`r`n`tBaseType == $(Quote-List $uniqRune)`r`n`tSetFontSize 38`r`n`tSetTextColor $($u.Text) 255`r`n`tSetBorderColor $($u.Border) 255`r`n`tSetBackgroundColor $($u.Background) 160`r`n`tDisableDropSound True`r`n")
    }
    if ($uniqMid.Count) {
        $u = $cfg.Uniques
        [void]$sb.AppendLine("Show # uniques: worth >= $($u.ShowMinChaos) chaos - shown quietly`r`n`tRarity Unique`r`n`tBaseType == $(Quote-List $uniqMid)`r`n`tSetFontSize 38`r`n`tSetTextColor $($u.Text) 255`r`n`tSetBorderColor $($u.Border) 255`r`n`tSetBackgroundColor $($u.Background) 160`r`n`tDisableDropSound True`r`n")
    }
    $lowLabel = if ($showThr -lt $thr) { "$($cfg.Uniques.ShowMinChaos) chaos" } else { "$($cfg.Uniques.MinPrice) div" }
    if ($cfg.Uniques.HideCheaper -and $uniqLow.Count) {
        [void]$sb.AppendLine("Hide # uniques: every unique on these bases is cheaper than $lowLabel`r`n`tRarity Unique`r`n`tBaseType == $(Quote-List $uniqLow)`r`n")
    }
} elseif ($cfg.Uniques) { $warnings.Add("Нет uniques.json — уники пока решает основа. Запусти «UPDATE PRICES.bat»") }
if (-not $specialDone) { Emit-Special }

# 3б) автонастройка для кампании (data\campaign.json, настройка Campaign): оружие и броня класса, вещи на продажу — только до карт
$campCount = 0
if ($cfg.Campaign -and $cfg.Campaign.Class -and @($cfg.Campaign.Types).Count) {
    $camp = Read-Json (Join-Path $data 'campaign.json'); $sel = @{}; foreach ($x in @($cfg.Campaign.Types)) { if ($x) { $sel[[string]$x] = 1 } }
    $ma = [int]$camp.maxArea
    $rareSt = "`tSetFontSize 40`r`n`tSetTextColor 255 220 140 255`r`n`tSetBorderColor 216 179 106 255`r`n`tSetBackgroundColor 40 32 20 230`r`n`tMinimapIcon 2 Yellow Diamond"
    $normSt = "`tSetFontSize 36`r`n`tSetBorderColor 140 120 90 255`r`n`tSetBackgroundColor 25 21 16 200"
    $wcls = @(); foreach ($g in $camp.groups) { if ($g.id -eq 'weapons' -or $g.id -eq 'offhand') { foreach ($ct in $g.types) { if ($sel.ContainsKey([string]$ct.id)) { $wcls += [string]$ct.class } } } }
    if ($wcls.Count) {
        [void]$sb.AppendLine("Show # campaign: rare weapons and off-hands`r`n`tRarity Rare`r`n`tClass == $(Quote-List $wcls)`r`n`tAreaLevel <= $ma`r`n$rareSt`r`n")
        [void]$sb.AppendLine("Show # campaign: normal and magic weapons and off-hands`r`n`tRarity Normal Magic`r`n`tClass == $(Quote-List $wcls)`r`n`tAreaLevel <= $ma`r`n$normSt`r`n")
        $campCount += $wcls.Count
    }
    $acls = Quote-List @($camp.armourClasses)
    foreach ($ct in @(($camp.groups | Where-Object { $_.id -eq 'armour' }).types)) { if ($sel.ContainsKey([string]$ct.id)) {
        $def = (@($ct.defense) | ForEach-Object { "`t$_" }) -join "`r`n"
        [void]$sb.AppendLine("Show # campaign: rare armour $($ct.id)`r`n`tRarity Rare`r`n`tClass == $acls`r`n$def`r`n`tAreaLevel <= $ma`r`n$rareSt`r`n")
        [void]$sb.AppendLine("Show # campaign: normal and magic armour $($ct.id)`r`n`tRarity Normal Magic`r`n`tClass == $acls`r`n$def`r`n`tAreaLevel <= $ma`r`n$normSt`r`n")
        $campCount++
    } }
    $gcls = Quote-List @($camp.gearClasses)
    foreach ($ct in @(($camp.groups | Where-Object { $_.id -eq 'vendor' }).types)) { if ($sel.ContainsKey([string]$ct.id)) {
        [void]$sb.AppendLine("Show # campaign: vendor $($ct.id)`r`n`tRarity $($ct.rarity)`r`n`tClass == $gcls`r`n`tAreaLevel <= $([int]$ct.maxArea)`r`n`tSetFontSize 32`r`n`tSetBackgroundColor 35 35 35 200`r`n")
        $campCount++
    } }
}

# 4) валюта без тира
# новые предметы из Uber-strict (catalog.json -> nsDecides): пока без тира, их показывает NeverSink, а не прячем мы
$nsDecides = @{}; foreach ($n in @((Read-Json (Join-Path $data 'catalog.json')).nsDecides)) { if ($n) { $nsDecides[$n] = 1 } }
$untiered = @($allNames | Where-Object { -not $tierOf.ContainsKey($_) -and -not $nsDecides.ContainsKey($_) })
# Без цены на poe.ninja (нет данных — не значит дёшево) и золото слой тиров не прячет: их решает NeverSink и правило золота.
# Подсвеченное страховкой по цене уже показано выше.
$noPrice = @($untiered | Where-Object { -not $priceOf.ContainsKey($_) })
$untiered = @($untiered | Where-Object { $priceOf.ContainsKey($_) -and $_ -ne 'Gold' -and -not $autoTierOf.ContainsKey($_) })
# В строгом режиме блок не нужен (в конце и так прячется всё). Иначе берём только названия, которые знает основа:
# незнакомое игре название ломает загрузку всего фильтра.
$untieredOut = @($untiered)
if ($baseText) { $kn = $knownAll; $untieredOut = @($untiered | Where-Object { $kn.ContainsKey((Get-Match $_).Base) }) }
if ($cfg.Untiered -ne 'base' -and $untieredOut.Count) {
    foreach ($c in (Cond-Lines $untieredOut)) {
        if ($cfg.Untiered -eq 'hide') { [void]$sb.AppendLine("Hide # no tier`r`n$c`r`n") }
        else { [void]$sb.AppendLine("Show # no tier: plain`r`n$c`r`n`tSetFontSize 32`r`n`tDisableDropSound True`r`n") }
    }
}
# 4а) мягкие уровни (presets.json -> LightFromEx): предметы без тира от этой цены — простая подсветка в цветах B, без звука
if ($pre -and $null -ne $pre.LightFromEx -and $untieredOut.Count) {
    $lightEx = [double]$pre.LightFromEx
    $itemsJson = Read-Json (Join-Path $data 'items.json'); $exPerDiv = [double]$itemsJson.exPerDiv
    $priceOf = @{}; foreach ($cat in $itemsJson.categories) { foreach ($i in $cat.items) { if ($null -ne $i.price) { $priceOf[$i.name] = [double]$i.price } } }
    $lightNames = @($untieredOut | Where-Object { $lightEx -le 0 -or ($priceOf.ContainsKey($_) -and $priceOf[$_] * $exPerDiv -ge $lightEx) })
    $bs = $cfg.Tiers['B']
    if ($lightNames.Count) { foreach ($c in (Cond-Lines $lightNames)) {
        [void]$sb.AppendLine("Show # no tier: light at $($pre.label) (from $lightEx ex)`r`n$c`r`n`tSetFontSize 36`r`n`tSetTextColor $($bs.Text) 255`r`n`tSetBorderColor $($bs.Border) 255`r`n`tSetBackgroundColor $($bs.Background) 120`r`n`tDisableDropSound True`r`n")
    } }
}
# 4б) золото: мелкие кучки прячем, остаются только большие
if ([int]$cfg.GoldMinStack -gt 0) {
    [void]$sb.AppendLine("Hide # gold: piles smaller than $([int]$cfg.GoldMinStack)`r`n`tBaseType == `"Gold`"`r`n`tStackSize < $([int]$cfg.GoldMinStack)`r`n")
}
# 5) основа
if ($baseText -and $cfg.Strict) {
    # Строгий режим: из основы берём только то, без чего нельзя играть (KeepFromBase), всё остальное прячем.
    # Основа идёт целиком и в своём порядке, но всё, что она показывает и чего нет в KeepFromBase, превращается в Hide.
    # Так до блоков «неизвестный предмет» (anyremaining/restex, uniques/restex) доходят только вещи, которых NeverSink не знает
    # (новые в лиге) — их показываем, а не прячем вслепую.
    [void]$sb.AppendLine("#=============== STRICT: only KeepFromBase blocks from $baseFile are shown, the rest of it turned into Hide ===============")
    [void]$sb.AppendLine('')
    $kept = 0
    foreach ($b in $baseBlocks) {
        $isCont = @($b.Lines | Where-Object { $_ -match '^\s*Continue\b' }).Count -gt 0
        $keep = $b.Key -and (Test-Key $b.Key $cfg.KeepFromBase)
        if ($keep -and $b.Key -like 'uniques/*' -and $b.Key -ne 'uniques/restex') { continue }   # уже стоят выше, до «прятать дешёвые уники»
        if ($keep) { [void]$sb.AppendLine($b.Head); foreach ($l in $b.Lines) { [void]$sb.AppendLine($l) }; [void]$sb.AppendLine(''); $kept++; continue }
        if ($isCont) { continue }   # оформление с Continue без «показать» не нужно
        $cond = @($b.Lines | Where-Object { $_ -notmatch '^\s*(Set|Play|Minimap|CustomAlert|DisableDrop|EnableDrop)' })
        [void]$sb.AppendLine("Hide # strict: $($b.Key)"); foreach ($l in $cond) { [void]$sb.AppendLine($l) }; [void]$sb.AppendLine('')
    }
    [void]$sb.AppendLine("Hide # strict: everything not chosen above`r`n")
} elseif ($cfg.Strict) {
    [void]$sb.AppendLine("Hide # strict: everything not chosen above`r`n")
} elseif ($baseText) {
    [void]$sb.AppendLine("#=============================== BASE: $baseFile ===============================")
    [void]$sb.AppendLine('')
    [void]$sb.Append($baseText)
}

# Проверка: знает ли основа наши названия (если нет — возможно, опечатка или предмет переименовали)
if ($baseText) {
    $known = $knownAll
    $unknown = @(@($tierOf.Keys | ForEach-Object { (Get-Match $_).Base }) | Sort-Object -Unique | Where-Object { -not $known.ContainsKey($_) })
    if ($unknown.Count) { Write-Host ("  (для сведения) В основе поимённо нет: " + ($unknown -join ', ') + ". Обычно это новые предметы лиги — тогда всё в порядке; если название новое у тебя — проверь опечатку.") -ForegroundColor DarkGray }
}

$out = Join-Path $game "$fullName.filter"
[IO.File]::WriteAllText($out, $sb.ToString(), $utf8)
# копия готового фильтра со звуками — чтобы можно было просто отдать другу
$ready = Join-Path $here 'READY FILTER'
if (Test-Path -LiteralPath $ready) { Remove-Item -LiteralPath $ready -Recurse -Force }
New-Item -ItemType Directory -Force $ready | Out-Null
Copy-Item -LiteralPath $out -Destination $ready -Force
Copy-Item -LiteralPath $gameSounds -Destination $ready -Recurse -Force

# ---------- отчёт ----------
Write-Host ''
Write-Host "Готово: $out" -ForegroundColor Green
if ($pre) { Write-Host "  пресет строгости: $($pre.label) ($($pre.ru)) — основа $baseFile" }
foreach ($t in $order) {
    $snd = if ($tierSound[$t]) { "свой звук ($($tierSound[$t].Src))" } else { "встроенный звук №$($cfg.Tiers[$t].FallbackSound)" }
    Write-Host ("  {0,-3} {1,4} шт.  {2}" -f $t, $counts[$t], $snd)
}
foreach ($n in $itemSound.Keys | Sort-Object) { Write-Host "  личный звук: $n <- $($itemSound[$n].Src)" }
if ($popAdded.Count) { Write-Host ("  популярные в билдах уники (от $($cfg.Uniques.PopularMinPercent)% игроков), добавлены со звуком: $($popAdded.Count) — " + (($popAdded | Sort-Object -Unique) -join ', ')) }
if ($uniqDropped.Count) { Write-Host ("  (для сведения) Базы уников, которых игра не знает — пропущены: " + ($uniqDropped -join ', ')) -ForegroundColor DarkGray }
if ($uniqInfo) {
    $usnd = if ($tierSound['UNIQUE']) { "свой звук ($($tierSound['UNIQUE'].Src))" } else { "встроенный звук №$($cfg.Uniques.FallbackSound)" }
    Write-Host ("  уники от $($cfg.Uniques.ShowMinChaos) chaos до порога звука: $($uniqMid.Count) баз — показаны тихо")
    Write-Host ("  уники: {0} баз со звуком, {1} баз спрятано, {2} баз с дорогой только рунической версией — показаны тихо, без звука (порог {3} div, цены от {4})  {5}" -f $uniqHigh.Count, $(if ($cfg.Uniques.HideCheaper) { $uniqLow.Count } else { 0 }), $uniqRune.Count, $cfg.Uniques.MinPrice, $uniqInfo.date, $usnd)
}
if ($campCount) { Write-Host "  автонастройка кампании: $($cfg.Campaign.Class) — типов: $campCount" }
if ($autoTierOf.Count) {
    $atxt = ($order | ForEach-Object { $tt = $_; $nn = @($autoTierOf.Keys | Where-Object { $autoTierOf[$_] -eq $tt }); if ($nn.Count) { "$tt $($nn.Count)" } }) -join ', '
    Write-Host "  страховка по цене (без тира, но дорогое сегодня): $($autoTierOf.Count) шт. — $atxt" -ForegroundColor Yellow
}
if ($demoted.Count) { Write-Host ("  подешевели и опустились в тире (не ниже B): $($demoted.Count) — " + (($demoted | Sort-Object) -join ', ')) -ForegroundColor Yellow }
if ($promoted.Count) { Write-Host ("  подорожали и поднялись в тире (по цене poe.ninja): $($promoted.Count) — " + (($promoted | Sort-Object) -join ', ')) -ForegroundColor Yellow }
Write-Host "  без тира: $($untiered.Count) шт. спрятано слоем тиров (режим: $($cfg.Untiered)); без цены на poe.ninja: $($noPrice.Count) шт. — решает NeverSink"
if ($cfg.CraftBases) { Write-Host "  базы для крафта: $($craftBases.Count) баз в $craftCount блоках — от $($cfg.CraftBrightLevel) ярко-зелёным, ниже ($($cfg.CraftNormalLevel)) тёмно-зелёным, ещё ниже спрятаны; белые под шанс: $(@($cfg.ChanceBases) -join ', ')" }
if ($uniqSSS.Count) { Write-Host "  уники от $($cfg.Uniques.SSSMinPrice) div -> SSS: $(($uniqSSS | Sort-Object) -join ', ')" }
if ($cfg.Strict) { Write-Host "  СТРОГИЙ РЕЖИМ: всё невыбранное спрятано; из основы оставлено блоков: $kept ($($cfg.KeepFromBase -join ', '))" -ForegroundColor Magenta }
foreach ($w in $warnings) { Write-Host "  ВНИМАНИЕ: $w" -ForegroundColor Yellow }
Write-Host ''
Write-Host "В игре: Esc -> Options -> UI -> Item Filter -> $fullName. Уже выбран — нажми кнопку перезагрузки рядом." -ForegroundColor Cyan
