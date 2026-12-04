"""Package only intentional project files; exclude credentials and local state."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import argparse
import re

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--name', default='qingjian-harmonyos-source.zip', help='Output ZIP filename (not a path).')
args = parser.parse_args()
if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9._-]*\.zip', args.name):
    parser.error('--name must be a ZIP filename without directory separators')
output = root / 'deliverables' / args.name
output.parent.mkdir(exist_ok=True)
files = []
excluded = {'build', 'oh_modules', '__pycache__', '.hvigor', '.sign', '.idea'}
for folder in ['AppScope', 'entry', 'hvigor', 'docs', 'tools']:
    files.extend(path for path in (root / folder).rglob('*')
                 if path.is_file() and not set(path.relative_to(root).parts).intersection(excluded)
                 and path.name != 'local.properties'
                 and path.suffix.lower() not in {'.p12', '.p7b', '.cer', '.key', '.keystore'})
files.extend(root / name for name in ['README.md', '.gitignore', 'build-profile.json5', 'hvigorfile.ts', 'oh-package.json5'])
with ZipFile(output, 'w', ZIP_DEFLATED) as archive:
    for path in sorted(set(files)):
        archive.write(path, Path('qingjian') / path.relative_to(root))
with ZipFile(output) as archive:
    assert archive.testzip() is None
print(f'Packaged {len(files)} files: {output.name} ({output.stat().st_size} bytes)')
