# ============================================================================
#  Отказ от ответственности перед установкой (Y/N).
#  Подключается из install.ps1 и update.ps1:  . (Join-Path $engine 'disclaimer.ps1')
#  Нужна функция T 'по-русски' 'in English' (язык Windows). Confirm-Terms вернёт $true только на Y.
# ============================================================================
function Confirm-Terms {
    $line = '  ' + ('=' * 74)
    Write-Host ''
    Write-Host $line -ForegroundColor Yellow
    Write-Host (T '   SkuffDXB filter — ОТКАЗ ОТ ОТВЕТСТВЕННОСТИ' '   SkuffDXB filter — DISCLAIMER') -ForegroundColor Yellow
    Write-Host $line -ForegroundColor Yellow
    $text = T @'
   Фильтр, звуки и этот установщик предоставляются «КАК ЕСТЬ» (AS IS),
   без каких-либо гарантий — явных или подразумеваемых.

   Автор не несёт ответственности ни за какие проблемы, сбои, потерю
   настроек, предметов или данных и любой другой ущерб, связанный с
   использованием фильтра. Автор не обязан исправлять ошибки, устранять
   неполадки или оказывать поддержку. Фильтр не связан с Grinding Gear
   Games и с NeverSink.

   Что сделает установщик:
    - скопирует фильтр и папку со звуками в папку игры
      (Документы\My Games\Path of Exile 2) и уберёт там старые версии
      SkuffDXB filter (чужие фильтры не трогает);
    - изменит настройки игры poe2_production_Config.ini: выберет этот
      фильтр и включит громкость звуков фильтра. Копия прежних настроек
      сохраняется рядом: poe2_production_Config.ini.before-4sons
    - включит автообновление: задача Windows «SkuffDXB filter daily»
      каждые 6 часов скачивает с GitHub свежие цены и пересобирает
      фильтр (без окон). Выключить — «AUTO UPDATE OFF.bat».

   Ты пользуешься всем этим на свой страх и риск и по своему усмотрению.
'@ @'
   The filter, its sounds and this installer are provided "AS IS",
   without warranty of any kind, express or implied.

   The author is not responsible for any problems, malfunctions, lost
   settings, items or data, or any other damage related to using the
   filter. The author has no obligation to fix bugs, troubleshoot or
   provide support. This filter is not affiliated with Grinding Gear
   Games or with NeverSink.

   What the installer will do:
    - copy the filter and its sound folder into the game folder
      (Documents\My Games\Path of Exile 2) and remove older versions of
      SkuffDXB filter there (other filters are not touched);
    - edit the game settings file poe2_production_Config.ini: select this
      filter and turn on the item filter sound volume. A backup of the
      previous settings is kept next to it: poe2_production_Config.ini.before-4sons
    - turn on auto update: a Windows task «SkuffDXB filter daily»
      downloads fresh prices from GitHub every 6 hours and rebuilds the
      filter (no windows). To turn it off — «AUTO UPDATE OFF.bat».

   You use all of this at your own risk and at your own discretion.
'@
    Write-Host $text
    Write-Host $line -ForegroundColor Yellow
    while ($true) {
        Write-Host -NoNewline (T '  Принимаешь условия?  Y — да, установить  /  N — нет, выйти ничего не меняя: ' '  Do you accept?  Y — yes, install  /  N — no, exit without changing anything: ') -ForegroundColor Cyan
        $a = [Console]::ReadLine()
        if ($null -eq $a) { Write-Host ''; return $false }   # ввода нет (закрыли окно / пустой поток) — считаем «нет»
        $a = $a.Trim().ToLower()
        if (@('y', 'yes', 'д', 'да') -contains $a) { return $true }
        if (@('n', 'no', 'т', 'нет') -contains $a) { return $false }
        Write-Host (T '  Нажми Y или N (в английской раскладке) и Enter.' '  Type Y or N and press Enter.') -ForegroundColor Yellow
    }
}
