"""Daily price update from poe.ninja — no AI, only the public poe.ninja API.

Updates prices only; tiers (data/tiers.json) are never touched.
  * finds the current league on poe.ninja (new league -> picked up automatically, settings.psd1 League updated);
  * data/items.json   — prices of every builder item (in Divine Orb) + exalted per divine;
  * data/uniques.json — prices of all uniques (drives the unique rules at build time);
  * data/catalog.json — prices_date.
If poe.ninja answers with too little data, nothing is written (old prices stay).
Run: python engine/update-prices.py [--league "Name"]
"""
import datetime
import io
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, 'data')
UA = {'User-Agent': 'Mozilla/5.0 (SkuffDXB-filter price updater)'}
EXCHANGE = ['Currency', 'Fragments', 'Abyss', 'Essences', 'SoulCores', 'Idols', 'Runes', 'Ritual', 'Expedition',
            'Delirium', 'Breach', 'Verisium', 'Forgemarks', 'UncutGems', 'LineageSupportGems']
UNIQUES = ['UniqueWeapons', 'UniqueArmours', 'UniqueAccessories', 'UniqueFlasks', 'UniqueCharms', 'UniqueJewels',
           'UniqueSanctumRelics', 'UniqueTablets']


def get(url):
    last = None
    for k in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=40) as r:
                return json.loads(r.read().decode('utf-8'))
        except urllib.error.HTTPError as e:  # 4xx = wrong league/type: retrying will not help (429 = too fast: retry)
            last = e
            if e.code < 500 and e.code != 429:
                break
        except Exception as e:  # network hiccup -> wait and retry
            last = e
            time.sleep(3 * (k + 1))
    raise RuntimeError(f'{url}: {last}')


def rj(p):
    return json.load(io.open(p, encoding='utf-8-sig'))


def wj(p, d):
    io.open(p, 'w', encoding='utf-8', newline='\n').write(json.dumps(d, ensure_ascii=False, indent=1) + '\n')


def r3(v):
    return float(f'{v:.3g}') if v else 0


def current_league():
    idx = get('https://poe.ninja/poe2/api/data/index-state')
    for l in idx.get('economyLeagues', []):
        n = l.get('name', '')
        if not l.get('hardcore') and not l.get('isPrivate') and n not in ('Standard', 'Early Access') and not n.startswith('SSF'):
            return n
    raise RuntimeError('poe.ninja: no current league found')


def main():
    args = sys.argv[1:]
    league = args[args.index('--league') + 1] if '--league' in args else current_league()
    q = lambda t: urllib.parse.urlencode({'league': league, 'type': t})
    today = datetime.date.today().isoformat()
    print(f'League: {league}')

    # ---- exchange prices (currency, runes, cores, idols, omens, ...) ----
    prices, core, failed = {}, None, []
    for t in EXCHANGE:
        try:
            d = get('https://poe.ninja/poe2/api/economy/exchange/current/overview?' + q(t))
        except Exception as e:
            failed.append(t); print(f'  {t:<20} FAILED ({e})'); continue
        if t == 'Currency':
            core = d.get('core')
        ids = {i['id']: i for i in d.get('items', [])}
        n = 0
        for l in d.get('lines', []):
            i = ids.get(l['id'])
            if i and l.get('primaryValue') is not None:
                prices[i['name']] = l['primaryValue']; n += 1
        print(f'  {t:<20} {n:>4}')

    # ---- unique prices ----
    uniques, ufailed = [], []
    for t in UNIQUES:
        try:
            d = get('https://poe.ninja/poe2/api/economy/stash/current/item/overview?' + q(t))
        except Exception as e:
            ufailed.append(t); print(f'  {t:<20} FAILED ({e})'); continue
        for l in d.get('lines', []):
            uniques.append({'name': l['name'], 'base': l['baseType'],
                            'filterBase': re.sub(r'^(Runemastered|Runeforged) ', '', l['baseType']),
                            'type': t, 'price': round(float(l.get('primaryValue') or 0), 3),
                            'listings': l.get('listingCount')})
        print(f'  {t:<20} {len(d.get("lines", [])):>4}')

    # ---- sanity: never overwrite good data with an empty/broken answer ----
    items_path = os.path.join(DATA, 'items.json')
    items = rj(items_path)
    names = [x['name'] for c in items['categories'] if not c.get('auto') for x in c['items']]
    hit = sum(1 for n in names if n in prices)
    old_hit = sum(1 for c in items['categories'] if not c.get('auto') for x in c['items'] if x.get('price'))
    if 'Exalted Orb' not in prices or hit < max(100, old_hit * 0.6):
        raise SystemExit(f'poe.ninja gave too little data ({hit} of {len(names)} items) — old prices kept.')
    old_uniques = rj(os.path.join(DATA, 'uniques.json'))
    if len(uniques) < max(100, len(old_uniques.get('items', [])) * 0.6):
        raise SystemExit(f'poe.ninja gave too few uniques ({len(uniques)}) — old prices kept.')

    # ---- write: prices only ----
    changed = 0
    for c in items['categories']:
        for x in c['items']:
            if x['name'] in prices:
                p = r3(prices[x['name']])
                if x.get('price') != p:
                    changed += 1
                x['price'] = p
    # ---- everything poe.ninja prices but the catalog does not have -> category "auto" (rebuilt every day).
    #      The filter's price safety net (presets.json -> AutoTier) highlights the expensive ones; a tier can be given by hand.
    cats = [c for c in items['categories'] if not c.get('auto')]
    fixed = {x['name'] for c in cats for x in c['items']}
    icon_of = {}
    for c in cats:
        for x in c['items']:
            m = re.match(r'^(Uncut (?:Skill|Spirit|Support) Gem) \(Level \d+\)$', x['name'])
            if m and x.get('icon'): icon_of.setdefault(m.group(1), x['icon'])
    extra = sorted(((n, p) for n, p in prices.items() if n not in fixed and p), key=lambda np: -np[1])
    if extra:
        cats.append({'title': 'Ещё с poe.ninja', 'auto': True,
                     'sub': 'нет в каталоге · дорогие подсвечиваются сами (страховка по цене), тир можно дать руками · список обновляется каждый день',
                     'items': [{'name': n, 'icon': icon_of.get(re.sub(r' \(Level \d+\)$', '', n)), 'price': r3(p)} for n, p in extra]})
    items['categories'] = cats
    rates = (core or {}).get('rates', {})
    items['exPerDiv'] = round(rates.get('exalted') or 1 / prices['Exalted Orb'])
    items['league'], items['date'] = league, today
    wj(items_path, items)

    chaos = rates.get('chaos') or (1 / prices['Chaos Orb'] if prices.get('Chaos Orb') else None)
    wj(os.path.join(DATA, 'uniques.json'), {'league': league, 'date': today, 'note': 'price — в Divine Orb, по poe.ninja',
                                             'chaosPerDiv': round(chaos, 2) if chaos else old_uniques.get('chaosPerDiv'),
                                             'items': uniques})

    cat_path = os.path.join(DATA, 'catalog.json')
    cat = rj(cat_path)
    cat['league'], cat['prices_date'] = league, today
    wj(cat_path, cat)

    # new league -> settings.psd1 League follows it (kept UTF-8 with BOM, CRLF)
    sp = os.path.join(ROOT, 'settings.psd1')
    s = io.open(sp, encoding='utf-8-sig', newline='').read()
    s2 = re.sub(r"(League\s*=\s*')[^']*(')", lambda m: m.group(1) + league.replace("'", "''") + m.group(2), s, count=1)
    if s2 != s:
        io.open(sp, 'w', encoding='utf-8-sig', newline='').write(s2)
        print(f'settings.psd1: League -> {league}')

    print(f'Prices updated: {hit} of {len(names)} builder items have a poe.ninja price ({changed} changed), '
          f'{len(uniques)} uniques, 1 div = {items["exPerDiv"]} ex. Tiers not touched.')
    if failed or ufailed:
        print('Not downloaded (old prices kept for them): ' + ', '.join(failed + ufailed))


if __name__ == '__main__':
    main()
