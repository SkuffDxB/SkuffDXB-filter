# ============================================================================
#  НАСТРОЙКИ ФИЛЬТРА. Проще всего менять их в программе («ЗАПУСТИТЬ ПРОГРАММУ.bat»).
#  Можно и руками: меняй значения справа от "=", кавычки не трогай,
#  потом дважды кликни «ОБНОВИТЬ ФИЛЬТР.bat».
# ============================================================================
@{
    # Как фильтр будет называться в игре (Options -> UI -> Item Filter)
    FilterName = 'SkuffDXB filter v1.0'

    # Папка со звуками в папке игры (латиницей — так игра надёжнее их находит)
    SoundFolder = 'FourSonsSounds'

    # ПРЕСЕТ СТРОГОСТИ (как переключатель в шапке конструктора): soft, regular, semi-strict, strict, very-strict,
    # uber-strict, uber-plus-strict — см. data\presets.json. Выбирает основу NeverSink и дописывает тип в имя файла:
    # «SkuffDXB filter v1.0 Very-strict.filter». '' — без пресета, основа из BaseFilter, имя без типа.
    Preset = 'very-strict'

    # АВТОНАСТРОЙКА ДЛЯ КАМПАНИИ (конструктор: «Предметы» → «Автонастройка»): класс и типы предметов из data\campaign.json.
    # Показывает оружие, броню и вещи на продажу, пока не начались карты. Class = '' — выключено.
    Campaign = @{ Class = ''; Types = @() }

    # Фильтр-основа, если пресета нет (Preset = ''). Ищется в папке data, потом в папке игры.
    BaseFilter = 'NeverSink uber-strict.filter'

    # Лига — для цен с poe.ninja. Новая лига — впиши её название как на poe.ninja.
    League = 'Conquerors of Wraeclast'

    # СТРОГИЙ РЕЖИМ. $true — видно только выбранное (тиры, дорогие уники, базы для крафта), остальное спрятано.
    # $false — всё невыбранное решает фильтр-основа.
    Strict = $true

    # Что в строгом режиме всё-таки берём из основы как есть:
    #   ключи блоков NeverSink (тип/тир). Понятные названия групп — в программе, вкладка «Правила».
    KeepFromBase = @(
        'gold/*'
        'waystones/*'
        'questlikeexception/*'
        'fragments->generic/*'
        'miscmapitemsextra/*'
        'maplike->special/*'
        'currency->omen/*'
        'currency->splinter/*'
        'currency/*'
        'currency->catalysts/*'
        'currency->emotions/*'
        'currency->essence/*'
        'sockets->general/*'
        'specialcurrency->wombgifts/*'
        'xenotiering/*'
        'legacytemp/*'
        'verisium/*'
        'gems/*'
        'gems->*'
        'jewels->generic/*'
        'relics->generic/*'
        'endgame->flasks/*'
        'endgame->charms/*'
        'exotic->exceptional/*'
        'exotic->state/*'
        'exoticmods/*'
        'exoticbases/assassincoins'
        'artifact/*'
        'special->alwaysshow/*'
        'uniques/sekhemaring'
        'uniques/twicecorrupteduniques'
        'uniques/vaalmodunique'
        'uniques/multispecial*'
        'uniques/overqualityuniques'
        'uniques/oversocketuniques*'
        'uniques/loreweaverecipe'
        'uniques/corrupteduniques'
        'uniques/vaaltypeuniques'
        'ut->rare/*'
        'ut->magic/*'
        'uniques/t1'
        'uniques/t2'
        'uniques/t3'
        'uniques/t3boss'
        'rr/*'
        'rr->jewellery/*'
        'rr->jewelleryeg/*'
        'anyremaining/restex'
        'uniques/restex'
        'leveling*'
        'currency->leveling/*'
    )

    # БАЗЫ ДЛЯ КРАФТА — берутся из основы (FilterBlade считает их по ценам трейда) и красятся стилем Craft (зелёный), звук — sounds\BASE.mp3.
    # Уровень предмета для баз: белые (Normal) — от CraftNormalLevel, синие (Magic) — от CraftMagicLevel, ниже — спрятаны. 0 — как в основе.
    CraftNormalLevel = 81
    CraftMagicLevel = 81
    # С этого уровня базы ярко-зелёные (стиль Craft), ниже — тёмно-зелёные (стиль CraftDark)
    CraftBrightLevel = 82
    # Белые базы под шанс (Orb of Chance) — любого уровня, тоже зелёным: Heavy Belt -> Headhunter, Utility Belt -> Mageblood
    ChanceBases = @(
        'Heavy Belt'
        'Utility Belt'
    )
    # Эти классы показывать всегда, любые (таблички и фрагменты)
    AlwaysShowClasses = @(
        'Tablet'
        'Map Fragments'
    )
    CraftBases = @(
        'endgame->jewellery/*'
        'endgame->normalcraft->economy/*'
        'exoticbases/superexoticbases'
        'exoticbases/kalandrabases'
        'exoticbases/pseudocrafts*'
        'exoticbases/commonexoticbaseshigh'
        'endgame->normalcraft->any/t1ideallevel'
        'endgame->normalcraft->extra/*'
    )

    # УНИКАЛЬНЫЕ ПРЕДМЕТЫ. Звук — файл sounds\UNIQUE.mp3.
    # Фильтр не видит название уника, только базу. Если на базе бывает уник дороже MinPrice — показываем со звуком,
    # если все уники на базе дешевле — прячем (HideCheaper).
    # RuneVersions — базы, где дорогая только Runemastered/Runeforged-версия:
    #   'show' — показать тихо, 'sound' — со звуком, 'ignore' — считать по обычным версиям (можно потерять дорогое).
    Uniques = @{
        MinPrice = 1
        SSSMinPrice = 100   # базы с уником от стольких div — оформлением и звуком тира SSS (Headhunter, Mageblood…)
        ShowMinChaos = 5   # уники от стольких хаосов показываем тихо (без звука), дешевле — прячем; 0 — выкл
        PopularMinPercent = 1   # уники, которые носят от стольких % игроков (poe.ninja builds), тоже со звуком; 0 — выключить
        HideCheaper = $true
        RuneVersions = 'show'
        Text = '255 255 255'; Border = '255 255 255'; Background = '175 96 37'; FontSize = 45
        Beam = 'Brown'; Icon = '0 Brown Star'; Volume = 300; FallbackSound = 1
    }

    # Валюта без тира: 'plain' — мелким текстом без звука, 'hide' — спрятать, 'base' — решает основа
    Untiered = 'hide'

    # Золото: показывать только кучки от стольких монет (мелкие прячутся). 0 — как в основе.
    GoldMinStack = 5000

    # Автообновление (каждые 6 часов): если игра запущена и тиры поменялись — сказать «нажми перезагрузку фильтра».
    #   'sound' — уведомление Windows + короткий системный звук (его слышно и в полноэкранной игре), 'toast' — только уведомление, 'off' — молча
    AutoUpdateNotify = 'sound'

    # Оформление тиров.
    #   Text / Border / Background — цвет RGB ("красный зелёный синий", 0-255); FontSize — до 45
    #   Beam — луч: Red, Orange, Yellow, Green, Cyan, Blue, Purple, Pink, Brown, White, Grey (+ " Temp" — гаснет после подбора); '' — без луча
    #   Icon — значок на миникарте "размер цвет форма" (размер 0/1/2); '' — без значка
    #   Volume — громкость своего звука 0-300; FallbackSound — встроенный звук игры 1-16, если своего файла нет
    # Оформление баз для крафта от CraftBrightLevel — ярко-зелёное
    Craft = @{ Text = '0 0 0'; Border = '255 255 255'; Background = '70 220 100'; FontSize = 44; Beam = 'Green'; Icon = '0 Green Square'; Volume = 250; FallbackSound = 2 }
    # Оформление баз ровно на уровне ниже яркого (81) — тёмно-зелёное
    CraftDark = @{ Text = '190 230 190'; Border = '40 130 50'; Background = '10 55 20'; FontSize = 38; Beam = 'Green Temp'; Icon = '2 Green Square'; Volume = 150; FallbackSound = 2 }

    Tiers = @{
        SSS = @{ Text = '128 0 32'; Border = '128 0 32'; Background = '255 255 255'; FontSize = 45; Beam = 'Red'; Icon = '0 Red Star'; Volume = 300; FallbackSound = 6 }
        S   = @{ Text = '255 255 255'; Border = '255 255 255'; Background = '128 0 32'; FontSize = 45; Beam = 'Red'; Icon = '0 Red Circle'; Volume = 300; FallbackSound = 1 }
        A   = @{ Text = '0 0 0'; Border = '0 0 0'; Background = '255 150 30'; FontSize = 40; Beam = 'Orange'; Icon = '1 Orange Diamond'; Volume = 250; FallbackSound = 2 }
        B   = @{ Text = '140 200 255'; Border = '63 169 255'; Background = '20 45 80'; FontSize = 36; Beam = 'Blue Temp'; Icon = '2 Blue Triangle'; Volume = 200; FallbackSound = 3 }
    }
}
