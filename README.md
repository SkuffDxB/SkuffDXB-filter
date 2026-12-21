# SkuffDXB filter — Path of Exile 2 loot filter

[![SkuffDXB filter](assets/preview.png)](https://skuffdxb.github.io/SkuffDXB-filter/)

**[🇬🇧 English](#english) · [🇷🇺 Русский](#русский)**

---

## English

A strict Path of Exile 2 loot filter built on top of NeverSink's filter (any level from Soft to Uber-plus-strict, Very-strict by default), with its own tiers (SSS / S / A / B), custom meme sounds and an in-browser builder you can tweak however you like.

### 🛠 Online builder — open, change, download

**➡ https://skuffdxb.github.io/SkuffDXB-filter/**

* **Auto-adjust for the campaign** — the button under the tiers: pick your class (portraits), the filter lights up its weapons, off-hands and armour types until maps; add or remove types, plus rares and magic items to sell.
* **Strictness slider** — the big slider above the tiers (and the switch in the top bar) picks NeverSink's level from Soft to Uber-plus-strict; your tiers, expensive uniques, crafting bases, tablets and fragments stay on top. The softer the level, the more is lit up: on Soft every untiered item gets a simple highlight in tier B colors without sound, on Regular from 1 exalted, Semi-strict from 3, Strict from 10. The stricter, the less: Uber-strict shows everything Very-strict shows and only cuts tier B, Uber-plus-strict cuts tiers A and B (plain small text without sound); SSS and S are never cut. Every day the prices update by themselves, and the price moves your tiers automatically: more expensive goes up, cheaper goes down (never below B, so what you marked always stays visible). The level is part of the file name, so the in-game list shows it: `SkuffDXB filter v1.0 Strict`, `SkuffDXB filter v1.0 Uber-strict`…
* Click items with a tier brush (SSS / S / A / B), or auto-tier everything by poe.ninja prices.
* Change colors, beams, minimap icons and sounds for every tier.
* **🎵 Upload your sounds** — name a file `SSS.mp3`, `S.mp3`, `A.mp3`, `B.mp3`, `UNIQUE.mp3`, `BASE.mp3` or `BASE81.mp3` and it goes onto that tier; name it after an item (`Divine Orb.mp3`) and it goes onto that item.
* Download your own filter with all the sounds (or write it straight into the game folder in Chrome / Edge).
* Your changes are saved in your browser and survive new versions of the builder.
* Language: English / Russian — button in the top bar.

### ⚡ Ready-made filter in one click (Windows)

1. **[Download the latest version (zip)](https://github.com/SkuffDxB/SkuffDXB-filter/archive/refs/heads/main.zip)** and extract the whole archive.
2. Close the game and double-click **`INSTALL.bat`**. It first shows a disclaimer (Y — install, N — exit without changes). Then it finds your game folder (OneDrive too), copies the filter with its sounds, selects the filter in the game settings and turns item filter sounds on (your old settings are backed up).
3. Start the game. The installer also turns on **auto update**: every 6 hours the filter in your game gets fresh prices from GitHub by itself (your tiers, settings and sounds stay, no windows pop up). If the game is open and tiers changed, a Windows notice with a short chime asks you to press the filter reload button. `AUTO UPDATE OFF.bat` turns it off, `AUTO UPDATE ON.bat` back on. **`UPDATE FROM GITHUB.bat`** downloads the whole newest version.

**Prices update themselves every 6 hours** from [poe.ninja](https://poe.ninja) (a GitHub Action, no manual work): the builder link, the download and installed filters with auto update always have fresh prices. Only prices change — the tier picks stay as they are.

No sound in game? Check *Options → Audio*: master, effects and *Item Filter* volume. The installer writes `install-log.txt` with everything it did.

### 📺 Twitch — [twitch.tv/skuffdxbgaming](https://www.twitch.tv/skuffdxbgaming) · ▶ [YouTube](https://www.youtube.com/@SkuffDXBGaming) · ♪ [TikTok](https://www.tiktok.com/@skuffdxbgaming)

The filter is made by **Skuff**: Path of Exile 2 streams every evening, playing from Dubai. Watch it in action, ask questions about the filter or suggest what to add — **[come to the stream](https://www.twitch.tv/skuffdxbgaming)**. Videos and clips — on [YouTube](https://www.youtube.com/@SkuffDXBGaming) and [TikTok](https://www.tiktok.com/@skuffdxbgaming).

### What the filter does

* **Currency by tiers** SSS / S / A / B — each with its own color, beam and sound. SSS: Mirror of Kalandra and anything worth 100+ divines.
* **Uniques**: bases that can drop a unique worth 1+ div (or one popular in builds) get the unique sound; the most expensive ones (Headhunter, Mageblood, Temporalis…) are SSS; cheap ones are hidden.
* **Crafting bases** (white and magic): item level 82+ — bright green, 81 — dark green, lower — hidden. White Heavy Belt / Utility Belt are shown for chancing.
* **Tablets and fragments** are always shown. Runes, soul cores and idols worth 10+ exalted are tier A.
* **Strict mode**: everything you did not choose is hidden; gold (5000+), waystones, quest items and other NeverSink essentials stay. Nothing valuable slips through: uniques on bases NeverSink rates as valuable, rares on the best ilvl 82+ bases and rare jewellery are shown as NeverSink shows them, and brand-new items NeverSink does not know yet are shown in pink.
* **Price safety net**: an item without a tier that is worth 5+ exalted today (poe.ninja, updated daily) is highlighted automatically — tier B from 5 ex, A from 10 ex, S from 1 div, SSS from 100 div — so nothing that went up in price gets hidden. Items poe.ninja has no price for are never hidden by the tier layer: NeverSink decides them.

Prices: [poe.ninja](https://poe.ninja). Base filter: [NeverSink's filter](https://github.com/NeverSinkDev/NeverSink-Filter-for-PoE2) via [FilterBlade](https://www.filterblade.xyz). The default sounds are Russian memes — upload your own if you prefer.

### ⚠ Disclaimer

The filter, its sounds, the builder and the installer are provided **"as is", without warranty of any kind**, express or implied. The author is not responsible for any problems, malfunctions, lost settings, items or data, or any other damage related to using them, and has no obligation to fix bugs, troubleshoot or provide support. `INSTALL.bat` edits the game settings file `poe2_production_Config.ini` (a backup `poe2_production_Config.ini.before-4sons` is made next to it), turns on auto update (a Windows task «SkuffDXB filter daily» that fetches prices from GitHub every 6 hours; `AUTO UPDATE OFF.bat` removes it) and asks you to accept these terms (Y/N) first. Not affiliated with Grinding Gear Games or NeverSink. **Use at your own risk.**

### License

[MIT](LICENSE). The NeverSink base filters in `data/` belong to their authors (see the [NeverSink repository](https://github.com/NeverSinkDev/NeverSink-Filter-for-PoE2)); Path of Exile names and the class and item art in `data/icons` (taken from [PoE2DB](https://poe2db.tw)) belong to Grinding Gear Games.

---

## Русский

Строгий лут-фильтр для Path of Exile 2 на основе фильтра NeverSink (любой уровень от Soft до Uber-plus-strict, по умолчанию Very-strict): свои тиры SSS / S / A / B, мемные звуки и конструктор в браузере, где можно всё поменять под себя.

### 🛠 Конструктор по ссылке — открыл, поменял, скачал

**➡ https://skuffdxb.github.io/SkuffDXB-filter/**

* **Автонастройка для кампании** — кнопка под тирами: выбираешь класс (портреты персонажей), и фильтр подсвечивает его оружие, щиты и тип брони, пока не начались карты; типы можно добавлять и убирать, плюс редкие и магические вещи на продажу.
* **Ползунок строгости** — большой ползунок над тирами (и переключатель вверху) выбирает уровень NeverSink от Soft до Uber-plus-strict; твои тиры, дорогие уники, базы для крафта, таблички и фрагменты остаются поверх. Чем мягче уровень, тем больше подсвечивается: на Soft всё без тира получает простую подсветку в цветах B без звука, на Regular — от 1 exalted, Semi-strict — от 3, Strict — от 10. Чем строже, тем меньше: Uber-strict показывает всё, что Very-strict, и отсекает только тир B, Uber-plus-strict — тиры A и B (мелкий текст без звука); SSS и S не отсекаются никогда. Цены обновляются сами каждый день, и цена сама двигает тиры: подорожал — выше, подешевел — ниже (но не ниже B, отмеченное всегда видно). Уровень дописывается к имени файла, и в игре в списке видно, какой это фильтр: `SkuffDXB filter v1.0 Strict`, `SkuffDXB filter v1.0 Uber-strict`…
* Кликай по предметам кистью тира (SSS / S / A / B) или разметь всё автоматически по ценам poe.ninja.
* Меняй цвета, лучи, значки на миникарте и звуки для каждого тира.
* **🎵 Загрузить свои звуки** — назови файл `SSS.mp3`, `S.mp3`, `A.mp3`, `B.mp3`, `UNIQUE.mp3`, `BASE.mp3` или `BASE81.mp3`, и он сам встанет на этот тир; назови как предмет (`Divine Orb.mp3`) — встанет на этот предмет.
* Скачай свой фильтр со всеми звуками (или запиши прямо в папку игры в Chrome / Edge).
* Твои правки хранятся в браузере и не пропадают, когда выходит новая версия.
* Язык: русский / английский — кнопка вверху.

### ⚡ Готовый фильтр в один клик (Windows)

1. **[Скачай последнюю версию (zip)](https://github.com/SkuffDxB/SkuffDXB-filter/archive/refs/heads/main.zip)** и распакуй архив целиком.
2. Закрой игру и дважды кликни **`INSTALL.bat`**. Сначала он покажет отказ от ответственности (Y — ставить, N — выйти без изменений). Потом сам найдёт папку игры (и в OneDrive), положит фильтр со звуками, выберет фильтр в настройках игры и включит звуки фильтра (прежние настройки сохраняются).
3. Запускай игру. Установщик заодно включает **автообновление**: каждые 6 часов фильтр в игре сам берёт свежие цены с GitHub (твои тиры, настройки и звуки остаются, окна не выскакивают). Если игра открыта и тиры поменялись — уведомление Windows с коротким звуком попросит нажать перезагрузку фильтра. `AUTO UPDATE OFF.bat` — выключить, `AUTO UPDATE ON.bat` — включить. **`UPDATE FROM GITHUB.bat`** скачает всю свежую версию целиком.

**Цены обновляются сами каждые 6 часов** с [poe.ninja](https://poe.ninja) (GitHub Action, без ручной работы): по ссылке на конструктор, в архиве и в установленном фильтре с автообновлением всегда свежие цены. Меняются только цены — разметка тиров остаётся как есть.

Нет звуков в игре? Проверь *Options → Audio*: общая громкость, эффекты и *Item Filter*. Установщик пишет отчёт `install-log.txt`.

### 📺 Twitch — [twitch.tv/skuffdxbgaming](https://www.twitch.tv/skuffdxbgaming) · ▶ [YouTube](https://www.youtube.com/@SkuffDXBGaming) · ♪ [TikTok](https://www.tiktok.com/@skuffdxbgaming)

Фильтр делает **Skuff**: стримы Path of Exile 2 каждый вечер, играю из Дубая. Заходи посмотреть фильтр в деле, спросить или предложить, что добавить — **[на стрим](https://www.twitch.tv/skuffdxbgaming)**. Видео и нарезки — на [YouTube](https://www.youtube.com/@SkuffDXBGaming) и в [TikTok](https://www.tiktok.com/@skuffdxbgaming).

### Что делает фильтр

* **Валюта по тирам** SSS / S / A / B — у каждого свой цвет, луч и звук. SSS — Mirror of Kalandra и всё дороже 100 div.
* **Уники**: база, на которой бывает уник от 1 div (или популярный в билдах), — со звуком уников; самые дорогие (Headhunter, Mageblood, Temporalis…) — SSS; дешёвые спрятаны.
* **Базы для крафта** (белые и синие): ilvl 82+ — ярко-зелёные, 81 — тёмно-зелёные, ниже — спрятаны. Белые Heavy Belt / Utility Belt — под шанс.
* **Таблички и фрагменты** — всегда видно. Руны, ядра душ и идолы от 10 ex — тир A.
* **Строгий режим**: всё невыбранное спрятано; золото (от 5000), вейстоуны, квестовые и другие важные вещи NeverSink остаются. Ценное не теряется: уники на базах, которые NeverSink считает ценными, редкие вещи на лучших базах ilvl 82+ и редкая бижутерия показываются как в NeverSink, а совсем новые предметы, которых NeverSink ещё не знает, — розовым.
* **Страховка по цене**: предмет без тира, который сегодня стоит от 5 ex (poe.ninja, обновляется каждые 6 часов), подсвечивается сам — тир B от 5 ex, A от 10 ex, S от 1 div, SSS от 100 div, — так подорожавшее не спрячется. Предметы без цены на poe.ninja слой тиров не прячет: их решает NeverSink.

Цены — [poe.ninja](https://poe.ninja). Основа — [фильтр NeverSink](https://github.com/NeverSinkDev/NeverSink-Filter-for-PoE2) через [FilterBlade](https://www.filterblade.xyz).

### ⚠ Отказ от ответственности

Фильтр, звуки, конструктор и установщик предоставляются **«как есть», без каких-либо гарантий** — явных или подразумеваемых. Автор не несёт ответственности ни за какие проблемы, сбои, потерю настроек, предметов или данных и любой другой ущерб, связанный с их использованием, и не обязан исправлять ошибки, устранять неполадки или оказывать поддержку. `INSTALL.bat` меняет файл настроек игры `poe2_production_Config.ini` (копия `poe2_production_Config.ini.before-4sons` сохраняется рядом), включает автообновление (задача Windows «SkuffDXB filter daily» каждые 6 часов берёт цены с GitHub; `AUTO UPDATE OFF.bat` её убирает) и перед этим просит принять эти условия (Y/N). Фильтр не связан с Grinding Gear Games и с NeverSink. **Используешь на свой страх и риск.**

### Лицензия

[MIT](LICENSE). Основы NeverSink в `data/` принадлежат их авторам (см. [репозиторий NeverSink](https://github.com/NeverSinkDev/NeverSink-Filter-for-PoE2)); названия из Path of Exile и картинки классов и предметов в `data/icons` (взяты с [PoE2DB](https://poe2db.tw)) принадлежат Grinding Gear Games.
