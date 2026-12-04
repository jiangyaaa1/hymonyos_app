"""Package only intentional project files; exclude credentials and local state."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

root = Path(__file__).resolve().parents[1]
output = root / 'deliverables/qingjian-harmonyos-source.zip'
output.parent.mkdir(exist_ok=True)
files = []
for folder in ['AppScope', 'entry', 'hvigor', 'docs', 'tools']:
    files.extend(path for path in (root / folder).rglob('*')
                 if path.is_file() and not set(path.relative_to(root).parts).intersection({'build', 'oh_modules', '__pycache__'}))
files.extend(root / name for name in ['README.md', '.gitignore', 'build-profile.json5', 'hvigorfile.ts', 'oh-package.json5'])
with ZipFile(output, 'w', ZIP_DEFLATED) as archive:
    for path in sorted(set(files)):
        archive.write(path, Path('qingjian') / path.relative_to(root))
with ZipFile(output) as archive:
    assert archive.testzip() is None
print(f'Packaged {len(files)} files: {output.name} ({output.stat().st_size} bytes)')
