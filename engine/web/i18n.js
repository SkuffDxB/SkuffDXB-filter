// ---------- язык интерфейса: RU / EN (перевод накладывается на готовую страницу) ----------
const LANG_KEY='skuffdxb-lang';
let LANG=(()=>{try{const v=localStorage.getItem(LANG_KEY);if(v==='ru'||v==='en')return v;}catch{}return /^(ru|uk|be|kk)\b/i.test(navigator.language||'')?'ru':'en';})();
const EN_LIB={'«Вадим, у тебя будильник хуярит» (16 с)':'“Vadim, your alarm is blasting” (16 s)','«Я насрал в турбину самолёта»':'“I crapped in the plane’s turbine”','«Порнхаб»':'“Pornhub”','«Оплата»':'“Payment”','«Пицца, четыре сына, доставка»':'“Pizza, Four Sons, delivery”'};
const EN={
'SkuffDXB filter — конструктор лут-фильтра PoE2':'SkuffDXB filter — PoE2 loot filter builder','конструктор лут-фильтра PoE2':'PoE2 loot filter builder','Лут-фильтр PoE2':'PoE2 loot filter','Лут-фильтр':'Loot filter',
'Предметы':'Items','Оформление и звуки':'Looks & sounds','Правила':'Rules','Скачать фильтр':'Download filter','Скачать фильтр ▶':'Download filter ▶','🎵 Загрузить свои звуки':'🎵 Upload your sounds',
'Поиск по названию…':'Search by name…','Показывать все':'Show all','Только с тиром':'Only tiered','Только без тира':'Only untiered','✕ Снять':'✕ Clear',
'Выбери тир-кисть и кликай по предметам. Клик тем же тиром — снять. ♪ — свой звук на предмет.':'Pick a tier brush and click items. Click again with the same tier to remove it. ♪ — custom sound for an item.',
'Разметить автоматически по ценам poe.ninja':'Auto-tier by poe.ninja prices','SSS от':'SSS from','div, S от':'div, S from','div, A от':'div, A from','div, B от':'div, B from','div,':'div,','Разметить':'Apply',
'Пустое поле — тир не ставится. Перезапишет тиры у всех предметов, у которых есть цена.':'Empty field — that tier is not used. Overwrites the tiers of every item that has a price.',
'Начать заново / взять выбор Oryx':'Start over / use Oryx’s picks','Взять тиры и настройки Oryx':'Use Oryx’s tiers and settings','Снять все тиры':'Clear all tiers',
'Ничего не нашлось.':'Nothing found.','нет цены':'no price','Свой звук на этот предмет':'Custom sound for this item',
'Так предмет будет выглядеть на земле. Звук: звуки Oryx уже встроены, можно загрузить свой файл (mp3, wav, ogg, m4a, flac — всё, что играет браузер) или взять встроенный звук игры.':'This is how the item will look on the ground. Sound: Oryx’s sounds are built in; you can upload your own file (mp3, wav, ogg, m4a, flac — anything your browser can play) or use a built-in game sound.',
'Мои звуки':'My sounds','mp3, wav, ogg, m4a, flac — можно сразу несколько. Звуки сохраняются в этом браузере и сами кладутся в фильтр при скачивании.':'mp3, wav, ogg, m4a, flac — several at once. Sounds are kept in this browser and packed into the filter automatically when you download it.',
'Назови файл':'Name a file','или':'or','— он сам встанет на этот тир. Назови как предмет (например':'— and it goes onto that tier by itself. Name it after an item (for example',
') — сам встанет на этот предмет. Остальные появятся в списке «Звук» у каждого тира и у ♪ каждого предмета.':') — and it goes onto that item. Any other file shows up in the “Sound” list of every tier and in every item’s ♪ menu.',
'Пока своих звуков нет.':'No sounds of your own yet.','не назначен':'not used','Удалить':'Delete',
'SSS — ультра':'SSS — ultra','S — топ':'S — top','A — средний':'A — mid','B — мелкий':'B — small','Уники (дороже порога)':'Uniques (above threshold)','Базы для крафта — ярко (82+)':'Crafting bases — bright (82+)','Базы для крафта — тёмно (81)':'Crafting bases — dark (81)',
'Цвета':'Colors','текст':'text','рамка':'border','фон':'background','Размер текста':'Text size','Луч':'Beam','без луча':'no beam','гаснет после подбора':'fades after pickup','Значок на карте':'Minimap icon','без значка':'no icon','большой':'large','средний':'medium','маленький':'small',
'Звук':'Sound','Загрузить свой файл…':'Upload your file…','встроенный звук игры':'built-in game sound','без звука':'no sound','Обрезать':'Trim','с':'from','до':'to','сек':'sec','конца':'end','Номер звука':'Sound number','1–16, послушать можно только в игре':'1–16, can only be heard in game','Громкость':'Volume',
'Сначала дай предмету тир — свой звук работает только у предметов с тиром.':'Give the item a tier first — custom sounds only work on tiered items.','звук тира':'tier sound','▶ Послушать':'▶ Listen','Готово':'Done',
'Фильтр':'Filter','Название в игре':'Name in game','Папка звуков':'Sound folder','латиницей':'Latin letters only','Что прятать':'What to hide','Строгий режим':'Strict mode',
'Включён — видно только выбранное здесь: валюта с тирами, дорогие уники и базы для крафта, остальное спрятано. Выключен — невыбранное показывает основа NeverSink выбранной строгости. Переключатель «Строгость» вверху ставит эту галочку сам.':'On — only what you choose here is shown: tiered currency, expensive uniques and crafting bases; everything else is hidden. Off — anything you did not choose is handled by NeverSink’s base at the chosen strictness. The “Strictness” switch at the top sets this checkbox for you.',
'Строгость':'Strictness','Строгость фильтра':'Filter strictness','Строгость: сколько показывать сверх твоих тиров. Основа — фильтр NeverSink от Soft до Uber-plus. Тиры, дорогие уники, базы для крафта, таблички и фрагменты видны при любой строгости.':'Strictness: how much is shown besides your tiers. The base is NeverSink’s filter, from Soft to Uber-plus. Tiers, expensive uniques, crafting bases, tablets and fragments are shown at any strictness.',
'Файл фильтра':'Filter file','Тип фильтра (строгость из переключателя вверху) дописывается к названию сам — так в игре в списке видно, какой это фильтр.':'The filter type (the strictness from the switch at the top) is added to the name automatically, so the in-game list shows which filter it is.',
'Этот браузер не умеет распаковать основу NeverSink — обнови Chrome / Edge / Firefox или выбери строгость Very-strict':'This browser cannot unpack the NeverSink base — update Chrome / Edge / Firefox or choose Very-strict',
'В строгом режиме всё равно показывать (как в NeverSink):':'In strict mode, still show (as NeverSink does):','Золото':'Gold','Вейстоуны (карты)':'Waystones (maps)','Квестовые предметы':'Quest items',
'Таблички и фрагменты (Delirium / Breach / Ritual … Tablet, Triskelion)':'Tablets and fragments (Delirium / Breach / Ritual … Tablet, Triskelion)','Ключи испытаний (Djinn Barya, Inscribed Ultimatum …)':'Trial keys (Djinn Barya, Inscribed Ultimatum …)',
'Ключи хранилищ, ключи пиннаклов, логбуки':'Vault keys, pinnacle keys, logbooks','Омены':'Omens','Сплинтеры Breach / Simulacrum (стаки)':'Breach / Simulacrum splinters (stacks)',
'Валюта, катализаторы, ликвиды и эссенции, которых нет в каталоге (по тирам NeverSink)':'Currency, catalysts, liquid emotions and essences that are not in the catalog (NeverSink tiers)','Руны, ядра душ, идолы':'Runes, soul cores, idols',
'Материалы лиги (Gold / Iron / Hide / Bloodvial…), Legacy, стаки Verisium':'League materials (Gold / Iron / Hide / Bloodvial…), Legacy, Verisium stacks','Камни: родословные (Lineage), особые, неогранённые, дважды осквернённые':'Gems: Lineage, special, uncut, twice-corrupted',
'Самоцветы (редкие, Time-Lost, осквернённые)':'Jewels (rare, Time-Lost, corrupted)','Реликвии Санктума':'Sanctum relics','Топовые фласки и чармы':'Top flasks and charms',
'Особые вещи: лишнее качество и гнёзда, дважды осквернённые, редкие моды, монеты, удочка':'Special items: extra quality and sockets, twice-corrupted, rare mods, coins, fishing rod',
'Особые уники (дважды осквернённые, vaal, качество и гнёзда, Sekhema, кольца для Loreweave) — даже на дешёвых базах':'Special uniques (twice-corrupted, vaal, quality and sockets, Sekhema, Loreweave rings) — even on cheap bases',
'Редкие и синие вещи — только с высоким тиром модов (обычные прячутся)':'Rare and magic items — only with high-tier mods (the rest is hidden)','Уники на базах, которые NeverSink считает ценными (t1, t2, t3, боссы) — даже если на poe.ninja по ним мало данных':'Uniques on bases NeverSink rates as valuable (t1, t2, t3, bosses) — even when poe.ninja has little data on them','Редкие вещи на лучших базах (ilvl 82+) и редкие кольца, амулеты, пояса — как в NeverSink':'Rare items on the best bases (ilvl 82+) and rare rings, amulets, belts — as NeverSink shows them','Неизвестные предметы (новые в лиге, NeverSink их ещё не знает) — розовым':'Unknown items (new in the league, NeverSink does not know them yet) — in pink','Ещё с poe.ninja':'More from poe.ninja','нет в каталоге · дорогие подсвечиваются сами (страховка по цене), тир можно дать руками · список обновляется каждый день':'not in the catalog · expensive ones are highlighted automatically (price safety net), you can give a tier by hand · the list updates daily','Прокачка в кампании (до 65 уровня зоны): фласки, вещи, валюта':'Campaign leveling (area level below 65): flasks, gear, currency',
'показывать кучки от':'show stacks from','монет (0 — все)':'coins (0 — all)','Валюта без тира':'Untiered currency','прятать':'hide','мелким текстом без звука':'small text, no sound','как в NeverSink':'as in NeverSink',
'Уникальные предметы':'Unique items','Порог':'Threshold','div — уники дороже показываются со звуком уников':'div — uniques worth more are shown with the unique sound','SSS-уники':'SSS uniques','от':'from',
'div — база с таким уником получает оформление и звук SSS (Headhunter, Mageblood…)':'div — a base with such a unique gets the SSS look and sound (Headhunter, Mageblood…)','Дешёвые':'Cheap ones',
'chaos — показывать тихо, без звука; дешевле — прятать (0 — выкл)':'chaos — show quietly, no sound; cheaper ones — hide (0 — off)','Популярные':'Popular','% игроков в билдах — тоже со звуком (0 — выкл)':'% of players in builds — also with sound (0 — off)',
'Прятать дешёвые':'Hide cheap ones','Рунные версии':'Rune versions','показывать тихо, без звука':'show quietly, no sound','со звуком, как дорогие':'with sound, like expensive ones','считать по обычным (можно потерять дорогое)':'judge by regular versions (may miss expensive ones)',
'Фильтр видит только базу уника, не его название. Если на базе бывает дорогой уник — со звуком будут все уники этой базы.':'The filter only sees a unique’s base, not its name. If a base can be an expensive unique, every unique on that base gets the sound.',
'Популярность — poe.ninja builds,':'Popularity — poe.ninja builds,','Базы для крафта':'Crafting bases','Белые под шанс':'White chance bases','через запятую, любого уровня, зелёным (Heavy Belt → Headhunter)':'comma-separated, any item level, green (Heavy Belt → Headhunter)',
'Уровень баз':'Base item level','белые от':'white from',', синие от':', magic from',', ярко-зелёные от':', bright green from','(ниже яркого — тёмно-зелёные, ещё ниже — спрятаны; 0 — как в основе)':'(below bright — dark green, lower — hidden; 0 — as in the base filter)',
'Лучшие кольца и амулеты (Amethyst / Breach / Prismatic Ring, Solar Amulet и др.)':'Best rings and amulets (Amethyst / Breach / Prismatic Ring, Solar Amulet etc.)','Дорогие белые базы под крафт (нужный уровень предмета)':'Valuable white crafting bases (right item level)',
'Редкие базы, которые почти не падают':'Rare bases that almost never drop','Базы Калландры (Dusk / Gloam / Penumbra / Tenebrous)':'Kalandra bases (Dusk / Gloam / Penumbra / Tenebrous)','Особые кольца, амулеты и пояса':'Special rings, amulets and belts',
'Топовые базы 82+ (лучшие базы каждого слота, белые и синие)':'Top bases 82+ (best base of each slot, white and magic)','Хорошие базы 82+ (второй эшелон — их много)':'Good bases 82+ (second tier — lots of them)','Топовые жезлы 81+ (Dueling / Galvanic / Withered Wand)':'Top wands 81+ (Dueling / Galvanic / Withered Wand)',
'Списки баз — из фильтра NeverSink (FilterBlade считает их по ценам трейда).':'Base lists come from NeverSink’s filter (FilterBlade ranks them by trade prices).',
'Поделиться настройками':'Share settings','Сохранить проект в файл':'Save project to file','Открыть проект…':'Open project…','В файл проекта попадают тиры, оформление и все твои звуки — отправь его другу, он откроет его здесь же.':'The project file holds your tiers, looks and all your sounds — send it to a friend and they can open it here.',
'Поставить фильтр в игру':'Put the filter into the game','Записать прямо в папку игры':'Write straight into the game folder','Скачать архив (.zip)':'Download archive (.zip)','Скачать архив':'Download the archive',
'(Chrome / Edge): в окне выбора открой':'(Chrome / Edge): in the folder picker open','Документы → My Games → Path of Exile 2':'Documents → My Games → Path of Exile 2','и нажми «Выбрать папку». В следующий раз окно само откроется там.':'and click “Select Folder”. Next time the picker opens there by itself.',
'Или':'Or','и распаковать его содержимое в':'and extract its contents into','Документы\\My Games\\Path of Exile 2':'Documents\\My Games\\Path of Exile 2','В игре: Esc → Options → UI → Item Filter →':'In game: Esc → Options → UI → Item Filter →',
'. Если уже выбран — нажми кнопку перезагрузки рядом.':'. If it is already selected, press the reload button next to it.','Здесь будет отчёт о сборке.':'The build report will appear here.','Цены: валюта — poe.ninja,':'Prices: currency — poe.ninja,',
'. Основа: NeverSink\'s filter (FilterBlade.xyz). Программа работает без интернета, всё сохраняется в этом браузере.':'. Base: NeverSink’s filter (FilterBlade.xyz). Works offline; everything is saved in this browser.',
'Работаю…':'Working…','Собираю фильтр…':'Building the filter…','Работает в Chrome и Edge':'Works in Chrome and Edge','Разметил по ценам':'Tiered by prices','Взял тиры, оформление и звуки Oryx':'Loaded Oryx’s tiers, looks and sounds','Все тиры сняты':'All tiers cleared','Проект открыт':'Project opened','это не файл проекта':'this is not a project file',
// категории каталога
'Основные орбы':'Core orbs','крафт и торговля':'crafting and trade','Не валюта, но дороже 0.1 Div':'Not currency, but worth over 0.1 div','родовые камни, омены, руны, ядра душ, ключи, идолы · по poe.ninja, от дорогих к дешёвым':'lineage gems, omens, runes, soul cores, keys, idols · poe.ninja prices, high to low',
'Осколки (шарды)':'Shards','Ваал / Инкурсия':'Vaal / Incursion','Жидкие эмоции (Делириум)':'Liquid emotions (Delirium)','Эссенции':'Essences','Lesser → обычная → Greater → Perfect, плюс особые':'Lesser → regular → Greater → Perfect, plus special ones','Бездна (кости)':'Abyss (bones)',
'Экспедиция':'Expedition','артефакты, монеты, верисий, флюксы':'artifacts, coins, verisium, fluxes','Сплавы (Alloy)':'Alloys','Звёздная руда (Starlit Ore)':'Starlit Ore','Завоеватели Рэкласта':'Conquerors of Wraeclast','железо, шкуры, золото, кровь':'iron, hides, gold, blood',
'Осколки контента (сплинтеры) и прочее':'Content splinters and more','Катализаторы (Брешь)':'Catalysts (Breach)','Таблички и фрагменты':'Tablets and fragments','Ключи испытаний и хранилищ':'Trial and vault keys','Камни родословной (Lineage)':'Lineage gems','Особые камни':'Special gems','Прочая валюта':'Other currency',
'добавлено из Uber-strict; без тира — показывает как NeverSink':'added from Uber-strict; untiered ones are shown as NeverSink does',
'всё, что вставляется в гнёзда · от 10 ex — тир A, дешевле скрыто (без цены — как NeverSink)':'everything that goes into sockets · 10 ex and up — tier A, cheaper ones hidden (no price — as NeverSink)'
};
const NS_TAIL=' · добавлено из Uber-strict; без тира — показывает как NeverSink',NS_TAIL_EN=' · added from Uber-strict; untiered ones are shown as NeverSink does';
const EN_SUB={'Ritual · по тирам NeverSink':'Ritual · NeverSink tiers','Delirium / Breach / Ritual … Tablet, фрагменты боссов':'Delirium / Breach / Ritual … Tablet, boss fragments','Barya, Ultimatum, Reliquary Key':'Barya, Ultimatum, Reliquary Key','неогранённые с готовым умением':'uncut gems with a fixed skill'};
const libTr=s=>EN_LIB[s]||s;
const snameTr=s=>s.replace(/^Oryx (.+)$/,(m,a)=>'Oryx '+libTr(a)).replace(/^свой файл (.+)$/,'own file $1').replace(/^встроенный №(\d+)$/,'built-in #$1').replace(/^без звука$/,'no sound');
const EN_RX=[
[/^(\d+) из (\d+) с тиром$/,'$1 of $2 tiered'],
[/^Без тира — показывается как в NeverSink \(Uber-strict, тир (.+)\)$/,'Untiered — shown as in NeverSink (Uber-strict, tier $1)'],
[/^Oryx: (.+)$/,(m,a)=>'Oryx: '+libTr(a)],
[/^Мой: (.+)$/,'Mine: $1'],[/^файл: (.+) \(нет в этом браузере\)$/,'file: $1 (not in this browser)'],
[/^✓ (.+)$/,(m,a)=>'✓ '+a.split(', ').map(x=>EN[x]||x).join(', ')],
[/^(.*)( · добавлено из Uber-strict; без тира — показывает как NeverSink)$/,(m,a)=>(EN_SUB[a]||(a?tr(a):''))+(a?NS_TAIL_EN:NS_TAIL_EN.slice(3))],
[/^Не играет: (.*)$/,(m,a)=>'Cannot play: '+a],[/^Не открылось: (.*)$/,(m,a)=>'Could not open: '+tr(a)],[/^Ошибка: (.*)$/,(m,a)=>'Error: '+tr(a)],
[/^Удалить «([\s\S]+)»\? Где он стоял, вернётся звук Oryx\.$/,'Delete “$1”? Wherever it was used, the Oryx sound comes back.'],
[/^Ты выбрал папку «(.+)», а нужна «Path of Exile 2»\. Всё равно записать сюда\?$/,'You picked the folder “$1”, but it should be “Path of Exile 2”. Write here anyway?'],
[/^Готово: архив «(.+)» скачан\. Распакуй его в (.+)$/,(m,a,b)=>`Done: “${a}” downloaded. Extract it into ${b.replace('Документы','Documents')}`],
[/^Готово: записал «(.+)» и папку «(.+)» в «(.+)»\.$/,'Done: wrote “$1” and the folder “$2” into “$3”.'],
[/^Загружено: (\d+)\. ?([\s\S]*)$/,(m,n,rest)=>`Uploaded: ${n}. `+rest.split('; ').filter(Boolean).map(p=>p
  .replace(/^(\d+) шт\. — в списке «Мои», выбери, куда поставить$/,'$1 more in “My sounds” — choose where to use them')
  .replace(/^(.+) → (.+?)( \(дай предмету тир, иначе звук не сработает\))?$/,(x,f,t,w)=>`${f} → ${EN[t]||t}${w?' (give the item a tier, otherwise the sound will not play)':''}`)).join('; ')],
[/^Цены уников: poe\.ninja, (.+)\.$/,'Unique prices: poe.ninja, $1.'],[/^Цены: (.+)\.$/,'Prices: $1.'],[/^(.+); уники — (.+)$/,'$1; uniques — $2'],
// отчёт о сборке (по строкам)
[/^(\s*)(SSS|S|A|B)(\s+)(\d+) шт\.\s+(.*)$/,(m,s,t,sp,n,x)=>`${s}${t}${sp}${n} pcs  ${snameTr(x)}`],
[/^(\s*)свой звук: (.*)$/,'$1custom sound: $2'],
[/^(\s*)популярные в билдах уники \(от (.+)% игроков\): (\d+) баз — со звуком уников$/,'$1uniques popular in builds (from $2% of players): $3 bases — with the unique sound'],
[/^(\s*)уники от (.+) chaos до порога звука: (\d+) баз — показаны тихо$/,'$1uniques from $2 chaos up to the sound threshold: $3 bases — shown quietly'],
[/^(\s*)уники: (\d+) баз со звуком \((.*)\), (\d+) спрятано, (\d+) — дорогая только рунная версия \(порог (.+) div\)$/,(m,s,a,x,b,c,d)=>`${s}uniques: ${a} bases with sound (${snameTr(x)}), ${b} hidden, ${c} — only the rune version is expensive (threshold ${d} div)`],
[/^(\s*)без тира: (\d+) шт\. \((.+)\)$/,'$1untiered: $2 pcs ($3)'],
[/^(\s*)базы для крафта: (\d+) баз в (\d+) блоках — от (\d+) ярко-зелёным, ниже \((\d+)\) тёмно-зелёным, ещё ниже спрятаны$/,'$1crafting bases: $2 bases in $3 blocks — bright green from $4, below ($5) dark green, lower ones hidden'],
[/^(\s*)СТРОГИЙ РЕЖИМ: из NeverSink оставлено блоков: (\d+) \((.*)\)$/,(m,s,n,l)=>`${s}STRICT MODE: blocks kept from NeverSink: ${n} (${l==='ничего'?'none':l})`],
[/^(\s*)ВНИМАНИЕ: (.*)$/,(m,s,w)=>s+'WARNING: '+tr(w)],
[/^В игре: Esc → Options → UI → Item Filter → (.+)\. Уже выбран — нажми перезагрузку рядом\.$/,'In game: Esc → Options → UI → Item Filter → $1. If it is already selected, press reload next to it.'],
[/^Звук «(.+)»: файл не найден в этом браузере — загрузи его заново$/,'Sound “$1”: the file is not in this browser — upload it again'],
[/^Звук «(.+)» \((.+)\): браузер не смог прочитать этот файл$/,'Sound “$1” ($2): the browser could not read this file'],
[/^Свой звук на «(.+)» не работает: у предмета нет тира$/,'Custom sound on “$1” does nothing: the item has no tier'],
[/^Звук на «(.+)»: файл не найден$/,'Sound on “$1”: file not found'],[/^Звук на «(.+)»: браузер не смог прочитать файл$/,'Sound on “$1”: the browser could not read the file'],
];
const CYR=/[А-Яа-яЁё]/;
const SKIP_TR=n=>{const p=n&&n.parentNode;return !p||/^(SCRIPT|STYLE|TEXTAREA)$/.test(p.nodeName);};
function trLine(s){const m=s.match(/^(\s*)([\s\S]*?)(\s*)$/),core=m[2],key=core.replace(/\s+/g,' ');let out=EN[key];
  if(out==null)for(const [rx,rep] of EN_RX){if(rx.test(key)){out=key.replace(rx,rep);break;}}
  if(out==null&&EN_LIB[key])out=EN_LIB[key];return out==null?s:m[1]+out+m[3];}
function tr(s){if(LANG!=='en'||!s||!CYR.test(s))return s;if(/\n/.test(s.trim())){const k=s.replace(/\s+/g,' ').trim();if(EN[k]!=null)return trLine(s);return s.split('\n').map(trLine).join('\n');}return trLine(s);}
function trTree(root){if(LANG!=='en'||!root)return;const w=document.createTreeWalker(root,NodeFilter.SHOW_TEXT|NodeFilter.SHOW_ELEMENT);let n=root;
  do{if(n.nodeType===3){if(CYR.test(n.nodeValue)){if(SKIP_TR(n))continue;const v=tr(n.nodeValue);if(v!==n.nodeValue)n.nodeValue=v;}}
    else if(n.nodeType===1){for(const a of ['placeholder','title']){const v=n.getAttribute&&n.getAttribute(a);if(v&&CYR.test(v)){const t=tr(v);if(t!==v)n.setAttribute(a,t);}}}}while((n=w.nextNode()));}
if(LANG==='en'){document.documentElement.lang='en';document.title=tr(document.title);trTree(document.body);
  new MutationObserver(ms=>{for(const m of ms){if(m.type==='characterData'){const t=m.target;if(!SKIP_TR(t)&&CYR.test(t.nodeValue)){const v=tr(t.nodeValue);if(v!==t.nodeValue)t.nodeValue=v;}continue;}
    if(m.type==='attributes'){const v=m.target.getAttribute(m.attributeName);if(v&&CYR.test(v)){const t=tr(v);if(t!==v)m.target.setAttribute(m.attributeName,t);}continue;}
    for(const n of m.addedNodes){if(n.nodeType===3){if(!SKIP_TR(n)&&CYR.test(n.nodeValue)){const v=tr(n.nodeValue);if(v!==n.nodeValue)n.nodeValue=v;}}else if(n.nodeType===1&&!/^(SCRIPT|STYLE)$/.test(n.nodeName))trTree(n);}}})
   .observe(document.body,{childList:true,subtree:true,characterData:true,attributes:true,attributeFilter:['placeholder','title']});
  const _c=window.confirm.bind(window),_a=window.alert.bind(window);window.confirm=m=>_c(tr(String(m)));window.alert=m=>_a(tr(String(m)));}
(()=>{const b=document.getElementById('langBtn');if(!b)return;b.textContent=LANG==='en'?'🌐 Русский':'🌐 English';b.title=LANG==='en'?'Переключить на русский':'Switch to English';
  b.onclick=()=>{try{localStorage.setItem(LANG_KEY,LANG==='en'?'ru':'en');}catch{}location.reload();};})();
