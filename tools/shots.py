"""Take headless-browser screenshots of pages of the HTML build.
python3 -I tools/shots.py page.html [page.html ...]  -> work/shots/*.png"""
import os, sys
from playwright.sync_api import sync_playwright
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
HTML = os.path.join(ROOT, 'out', 'rebelstar-disassembly', 'html')
os.makedirs(os.path.join(ROOT, 'work', 'shots'), exist_ok=True)
with sync_playwright() as p:
    b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
    pg = b.new_page(viewport={'width': 1280, 'height': 900})
    for rel in sys.argv[1:]:
        pg.goto('http://127.0.0.1:8765/' + rel)
        name = rel.replace('/', '_').replace('.html', '.png')
        pg.screenshot(path=os.path.join(ROOT, 'work', 'shots', name), full_page=True)
        print(name)
    b.close()
