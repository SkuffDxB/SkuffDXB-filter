# Собирает однофайловую программу «конструктор фильтра» (HTML) из данных папки.
# Запуск: python make_web.py   (это делает Альтрон при обновлении лиги/цен)
import base64, gzip, io, json, os, re

WEB = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(WEB))
DATA = os.path.join(ROOT, 'data')
OUT = os.path.join(ROOT, 'SkuffDXB filter builder.html')

def rj(p): return json.load(io.open(p, encoding='utf-8-sig'))
def b64(p): return base64.b64encode(open(p, 'rb').read()).decode()

items = rj(os.path.join(DATA, 'items.json'))
icons = {}
for c in items['categories']:
    for it in c['items']:
        f = it['icon']
        if f and f not in icons:
            ext = f.rsplit('.', 1)[-1]
            icons[f] = 'data:image/%s;base64,%s' % (ext, b64(os.path.join(DATA, 'icons', f)))

settings = rj(os.path.join(WEB, 'default-settings.json'))
uq = rj(os.path.join(DATA, 'uniques.json'))
bases, name_to_bases = {}, {}
for u in uq['items']:
    nb = name_to_bases.setdefault(u['name'], [])
    if u['filterBase'] not in nb: nb.append(u['filterBase'])
    b = bases.setdefault(u['filterBase'], [0, 0])
    if u['base'] == u['filterBase']: b[0] = max(b[0], u['price'])
    b[1] = max(b[1], u['price'])

# пресеты строгости: основа по умолчанию — обычным текстом, остальные — gzip+base64
# (каждая ~300 КБ текста, сжатая ~40 КБ; браузер распаковывает DecompressionStream при выборе пресета)
presets = rj(os.path.join(DATA, 'presets.json'))
pmap = {p['id']: p for p in presets['presets']}
settings.setdefault('Preset', presets['default'])
if settings['Preset'] not in pmap: settings['Preset'] = presets['default']
base_name = pmap[settings['Preset']]['file']
base_text = io.open(os.path.join(DATA, base_name), encoding='utf-8-sig').read()
bases_gz, known = {}, set()
for f in sorted(os.listdir(DATA)):   # всё, что знают все основы NeverSink в data (и те, на которых сейчас не стоит пресет)
    if f.startswith('NeverSink ') and f.endswith('.filter'):
        known.update(re.findall(r'"([^"]+)"', io.open(os.path.join(DATA, f), encoding='utf-8-sig').read()))
for p in presets['presets']:
    t = io.open(os.path.join(DATA, p['file']), encoding='utf-8-sig').read()
    known.update(re.findall(r'"([^"]+)"', t))
    if p['id'] != settings['Preset'] and p['file'] != base_name:   # та же основа, что у пресета по умолчанию, — уже есть в baseText
        bases_gz[p['id']] = base64.b64encode(gzip.compress(t.encode('utf-8'), 9, mtime=0)).decode()

LIB = [  # звуки Oryx, зашитые в программу
    ('oryx-vadim',   '«Вадим, у тебя будильник хуярит» (16 с)', 'SSS.mp3'),
    ('oryx-turbina', '«Я насрал в турбину самолёта»',           'S.mp3'),
    ('oryx-pornhub', '«Порнхаб»',                               'items/Fracturing Orb.mp3'),
    ('oryx-oplata',  '«Оплата»',                                'B.mp3'),
    ('oryx-pizza',   '«Пицца, четыре сына, доставка»',          'UNIQUE.mp3'),
]
lib = [{'id': i, 'title': t, 'file': i + '.mp3', 'data': b64(os.path.join(ROOT, 'sounds', f))} for i, t, f in LIB]

data = {
    'league': items['league'], 'date': items['date'], 'exPerDiv': items['exPerDiv'],
    'categories': items['categories'], 'icons': icons,
    'campaign': rj(os.path.join(DATA, 'campaign.json')),
    'campaignImg': {f: 'data:image/webp;base64,' + b64(os.path.join(DATA, 'icons', 'campaign', f)) for f in sorted(os.listdir(os.path.join(DATA, 'icons', 'campaign')))},
    'catalog': rj(os.path.join(DATA, 'catalog.json'))['items'],
    'nsDecides': rj(os.path.join(DATA, 'catalog.json')).get('nsDecides', []),
    'defaultTiers': rj(os.path.join(DATA, 'tiers.json'))['tiers'],
    'defaultSettings': settings,
    'defaultSounds': {'SSS': 'oryx-vadim', 'S': 'oryx-turbina', 'A': 'oryx-oplata', 'B': 'oryx-oplata', 'UNIQUE': 'oryx-pizza', 'BASE': 'oryx-oplata', 'BASE81': 'oryx-oplata'},
    'defaultItemSounds': {'Fracturing Orb': 'oryx-pornhub'},
    'uniques': {'date': uq['date'], 'league': uq['league'], 'bases': bases, 'nameToBases': name_to_bases,
                'chaosPerDiv': uq.get('chaosPerDiv') or next((1 / i['price'] for c in items['categories'] for i in c['items'] if i['name'] == 'Chaos Orb' and i.get('price')), None)},
    'popular': (lambda p: {'date': p['date'], 'items': [[i['name'], i['percent']] for i in p['items']]})(rj(os.path.join(DATA, 'popular-uniques.json'))),
    'baseName': base_name, 'baseText': base_text,
    'presets': presets['presets'], 'defaultPreset': settings['Preset'], 'basesGz': bases_gz,
    'knownNames': sorted(known),  # всё, что знают основы NeverSink: незнакомое игре название ломает фильтр
    'lib': lib,
}
js = json.dumps(data, ensure_ascii=False, separators=(',', ':')).replace('<', '\\u003c')
tpl = io.open(os.path.join(WEB, 'template.html'), encoding='utf-8').read()
assert '/*__DATA__*/' in tpl
assert '/*__I18N__*/' in tpl
i18n = io.open(os.path.join(WEB, 'i18n.js'), encoding='utf-8').read()
io.open(OUT, 'w', encoding='utf-8', newline='\n').write(tpl.replace('/*__DATA__*/', 'const DATA = ' + js + ';').replace('/*__I18N__*/', i18n))
print('OK', OUT, round(os.path.getsize(OUT) / 1e6, 2), 'MB, icons', len(icons), 'unique bases', len(bases))
