"""Static configuration/resource checks. This is NOT an ArkTS compiler."""
import json
import re
import sqlite3
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
errors = []
excluded = {'.git', '.hvigor', 'oh_modules', 'build', 'deliverables', 'backups', '.sign', '__pycache__'}
files = [p for p in ROOT.rglob('*') if not set(p.relative_to(ROOT).parts).intersection(excluded)]
configs = [p for p in files if p.suffix in ('.json', '.json5') and 'deliverables' not in p.parts]
for path in configs:
    try:
        json.loads(path.read_text())  # Project files deliberately use JSON-compatible JSON5.
    except Exception as error:
        errors.append(f'{path.relative_to(ROOT)}: {error}')

module_root = ROOT / 'entry/src/main'
project = json.loads((ROOT / 'build-profile.json5').read_text())
package = json.loads((ROOT / 'oh-package.json5').read_text())
hvigor = json.loads((ROOT / 'hvigor/hvigor-config.json5').read_text())
assert package['modelVersion'] == hvigor['modelVersion'], 'Project and Hvigor model versions must agree.'
assert package['modelVersion'] == '26.0.1', 'This delivery targets DevEco Studio 26.0.1.'
product = project['app']['products'][0]
assert product['compileSdkVersion'] == '26.0.1', 'Use the SDK bundled with DevEco Studio 26.0.1.'
assert product['targetSdkVersion'] == '6.0.0(20)', 'Keep the existing target behavior explicit.'
assert product['compatibleSdkVersion'] == '5.0.0(12)', 'Do not raise the minimum device version as part of a toolchain upgrade.'
assert product['runtimeOS'] == 'HarmonyOS'
assert json.loads((ROOT / 'entry/build-profile.json5').read_text())['buildOption']['arkOptions']['arkTSVersion'] == '1.0'
resources = module_root / 'resources/base'
strings = {v['name'] for v in json.loads((resources / 'element/string.json').read_text())['string']}
colors = {v['name'] for v in json.loads((resources / 'element/color.json').read_text())['color']}
media = {p.stem for p in (resources / 'media').glob('*')}
profiles = {p.stem for p in (resources / 'profile').glob('*.json')}
for path in module_root.rglob('*'):
    if path.suffix not in ('.ets', '.json', '.json5'):
        continue
    source = path.read_text()
    for name in re.findall(r"\$r\('app.media.([^']+)'\)", source):
        if name not in media:
            errors.append(f'{path.relative_to(ROOT)}: missing app.media.{name}')
    for kind, name in re.findall(r'\$(string|color|media|profile):([A-Za-z0-9_]+)', source):
        if name not in {'string': strings, 'color': colors, 'media': media, 'profile': profiles}[kind]:
            errors.append(f'{path.relative_to(ROOT)}: missing {kind}:{name}')
    for target in re.findall(r"from ['\"](\.[^'\"]+)['\"]", source):
        resolved = path.parent / f'{target}.ets'
        if not resolved.is_file():
            errors.append(f'{path.relative_to(ROOT)}: missing import {target}')

module = json.loads((module_root / 'module.json5').read_text())['module']
assert module['installationFree'] is False, 'Must remain a native installed application.'
assert module['type'] == 'entry'
assert not module.get('requestPermissions'), 'Local edition must not request network/broad media permissions.'
for ability in module['abilities'] + module['extensionAbilities']:
    if not (module_root / ability['srcEntry']).is_file():
        errors.append(f'Missing ability entry: {ability["srcEntry"]}')
for page in json.loads((resources / 'profile/main_pages.json').read_text())['src']:
    if not (module_root / f'ets/{page}.ets').is_file():
        errors.append(f'Missing page: {page}')
for form in json.loads((resources / 'profile/form_config.json').read_text())['forms']:
    if not (module_root / form['src']).is_file():
        errors.append(f'Missing form source: {form["src"]}')
for path in files:
    if path.suffix == '.svg':
        try:
            ET.parse(path)
        except ET.ParseError as error:
            errors.append(f'Invalid SVG {path.name}: {error}')

# Execute actual SQL extracted from the repository against SQLite: composite keys,
# quote-containing input, kind isolation and delete are meaningful persistence cases.
repository = (module_root / 'ets/data/Repository.ets').read_text()
sqls = re.findall(r"(?:executeSql|querySql)\('([^']+)'", repository)
db = sqlite3.connect(':memory:')
for sql in sqls:
    if sql.startswith('CREATE '):
        db.execute(sql)
insert = next(s for s in sqls if s.startswith('INSERT '))
select = next(s for s in sqls if s.startswith('SELECT '))
delete = next(s for s in sqls if s.startswith('DELETE '))
payload = json.dumps({'title': "同学的 '实验报告'; DROP TABLE records; --"}, ensure_ascii=False)
db.execute(insert, ('same-id', 'task', payload, 1))
db.execute(insert, ('same-id', 'journal', '{"private":true}', 1))
assert db.execute(select, ('task',)).fetchone()[0] == payload
db.execute(insert, ('same-id', 'task', '{"done":true}', 2))
assert len(db.execute(select, ('task',)).fetchall()) == 1
db.execute(delete, ('task', 'same-id'))
assert not db.execute(select, ('task',)).fetchall()
assert len(db.execute(select, ('journal',)).fetchall()) == 1
db.close()

if errors:
    raise SystemExit('\n'.join(errors))
print(f'PASS: {len(configs)} configs, resources/imports/pages/forms/SVG, native-app configuration, SQLite persistence cases.')
print('ArkTS compilation, signing, PreviewKit, PhotoPicker and desktop cards still require DevEco Studio + a HarmonyOS device.')
