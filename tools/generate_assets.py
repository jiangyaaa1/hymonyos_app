"""Generate the app's small, dependency-free vector resources."""
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]
MEDIA = ROOT / 'entry/src/main/resources/base/media'
MEDIA.mkdir(parents=True, exist_ok=True)

ICONS = {
    'today': '<rect x="4" y="5" width="16" height="16" rx="4"/><path d="M8 3v4m8-4v4M4 10h16m-11 5 2 2 4-4"/>',
    'study': '<path d="M12 6c-3-2-6-2-9-1v14c3-1 6-1 9 1 3-2 6-2 9-1V5c-3-1-6-1-9 1Zm0 0v14"/>',
    'group': '<circle cx="9" cy="8" r="3"/><path d="M3 21v-3a6 6 0 0 1 12 0v3m2-16a3 3 0 0 1 0 6m2 10v-3a6 6 0 0 0-2-4"/>',
    'life': '<path d="M20.8 5.6a5.5 5.5 0 0 0-7.8 0L12 6.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 22l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"/>',
    'profile': '<circle cx="12" cy="8" r="4"/><path d="M4 22v-2a8 8 0 0 1 16 0v2"/>',
    'focus': '<circle cx="12" cy="13" r="8"/><path d="M9 2h6m-3 3V2m0 6v5l3 2M19 5l2 2"/>',
    'note': '<path d="M6 3h9l4 4v14H6zM15 3v5h4M9 12h7m-7 4h5"/>',
    'place': '<path d="M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/>',
    'lock': '<rect x="4" y="10" width="16" height="12" rx="3"/><path d="M7 10V7a5 5 0 0 1 10 0v3m-5 5v3"/>',
}
for name, paths in ICONS.items():
    (MEDIA / f'icon_{name}.svg').write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">'
        f'<g fill="none" stroke="#426555" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">{paths}</g></svg>',
        encoding='utf-8')

(MEDIA / 'hero_books.svg').write_text('''<svg xmlns="http://www.w3.org/2000/svg" width="140" height="150" viewBox="0 0 140 150">
<ellipse cx="75" cy="135" rx="56" ry="8" fill="#D9E2D0"/>
<path d="M43 101h67v23H43a11.5 11.5 0 0 1 0-23" fill="#D97557"/>
<path d="M43 107h64v11H43a5.5 5.5 0 0 1 0-11" fill="#FFF8EA"/>
<path d="M35 79h64v23H35a11.5 11.5 0 0 1 0-23" fill="#6C8265"/>
<path d="M35 85h62v11H35a5.5 5.5 0 0 1 0-11" fill="#FFF8EA"/>
<path d="m55 45 58 13-9 27-58-13z" fill="#E4C490"/><path d="m57 51 52 12-5 14-53-12z" fill="#FFF8EA"/>
<path d="M53 46c0-16 6-24 19-27-1 12-6 21-19 27" fill="#426555"/>
<path d="M52 47C36 43 32 33 34 20c12 5 18 13 18 27" fill="#879C77"/>
<path d="M51 55V35" fill="none" stroke="#426555" stroke-width="3" stroke-linecap="round"/>
<path d="m43 48 19 2-5 19-13-2z" fill="#CE9F7C"/>
<path d="m114 22 2 6 6 2-6 2-2 6-2-6-6-2 6-2z" fill="#D97557"/>
<circle cx="20" cy="76" r="3" fill="#CABBA0"/></svg>''', encoding='utf-8')

(MEDIA / 'empty_note.svg').write_text('''<svg xmlns="http://www.w3.org/2000/svg" width="96" height="88" viewBox="0 0 96 88">
<ellipse cx="47" cy="77" rx="32" ry="5" fill="#F0EEE6"/><path d="m23 14 44-5 7 61-44 5z" fill="#EAF0E6"/>
<path d="m31 9 43 6-8 59-43-6z" fill="#F7EADB"/><path d="m37 28 23 3m-25 8 27 4m-29 7 18 3" stroke="#C6AD8D" stroke-width="3" stroke-linecap="round"/>
<path d="m61 53 18-23 6 5-17 23-10 5z" fill="#D97557"/><path d="m58 63 10-5-6-5z" fill="#426555"/></svg>''', encoding='utf-8')
shutil.copyfile(ROOT / 'AppScope/resources/base/media/app_icon.svg', MEDIA / 'app_icon.svg')
print(f'Generated {len(ICONS) + 3} SVG resources.')
