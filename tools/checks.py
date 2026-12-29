"""Release checks: links, callers, unverified wording and copy-editing.

python3 -I tools/checks.py   (after tools/package.sh)
Prints a report and writes work/checks.txt."""
import os, re, sys, glob, html
from html.parser import HTMLParser
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from z80 import Dis, load_mem, BRANCH

HTMLDIR = os.path.join(ROOT, 'out', 'rebelstar-disassembly', 'html', 'rebelstar')
report = []


def out(*a):
    s = ' '.join(str(x) for x in a)
    report.append(s)
    print(s)


# ---------------------------------------------------------------- A. links
class LinkParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links, self.ids, self.text, self.in_a, self.in_code = [], set(), [], 0, 0

    def handle_starttag(self, tag, attrs):
        d = dict(attrs)
        for k in ('href', 'src'):
            if k in d:
                self.links.append(d[k])
        for k in ('id', 'name'):
            if k in d:
                self.ids.add(d[k])
        if tag == 'a':
            self.in_a += 1
        if tag == 'code':                    # addresses of other builds are set in <code>
            self.in_code += 1
        if tag in ('img',) and 'alt' not in d:
            self.text.append(('NOALT', d.get('src')))

    def handle_endtag(self, tag):
        if tag == 'a':
            self.in_a -= 1
        if tag == 'code':
            self.in_code -= 1

    def handle_data(self, data):
        self.text.append((self.in_a or self.in_code, data))


def check_links():
    files = glob.glob(os.path.join(HTMLDIR, '**', '*.html'), recursive=True)
    parsed = {}
    for f in files:
        p = LinkParser()
        p.feed(open(f, encoding='utf-8').read())
        parsed[os.path.normpath(f)] = p
    broken = []
    noalt = []
    for f, p in parsed.items():
        for kind, s in p.text:
            if kind == 'NOALT':
                noalt.append((f, s))
        for link in p.links:
            if re.match(r'^[a-z]+:', link):
                continue
            path, _, anchor = link.partition('#')
            target = os.path.normpath(os.path.join(os.path.dirname(f), path)) if path else f
            if not os.path.exists(target):
                broken.append((os.path.relpath(f, HTMLDIR), link))
                continue
            if anchor and target.endswith('.html'):
                if anchor not in parsed[target].ids:
                    broken.append((os.path.relpath(f, HTMLDIR), link))
    out(f'A1 broken links: {len(broken)}')
    for b in broken[:30]:
        out('   ', b)
    out(f'A1 images without alt text: {len(noalt)}')
    return parsed


def check_bare(parsed, addrs):
    """Five-digit entry/instruction addresses in page text that are not links."""
    hits = []
    for f, p in parsed.items():
        rel = os.path.relpath(f, HTMLDIR)
        if rel.startswith('asm'):
            continue
        for in_a, data in p.text:
            if in_a == 'NOALT' or in_a:
                continue
            for m in re.finditer(r'(?<![\d,.#$])(\d{5})(?![\d,])', data):
                a = int(m.group(1))
                ctx = data[max(0, m.start() - 12):m.end() + 6]
                if a in addrs and not re.search(r'(USR|CODE|CLEAR|LOAD|[-+*/=x])\s*$', data[:m.start()]) and not re.match(r'\s*[-+*/=x]', data[m.end():]):
                    hits.append((rel, a, ctx.replace('\n', ' ')))
    out(f'A2 bare addresses in pages: {len(hits)}')
    for h in hits[:40]:
        out('   ', h)


# ---------------------------------------------------------------- B. callers
def check_callers():
    skool = open(os.path.join(ROOT, 'sources', 'rebelstar.skool')).read().split('\n')
    blocks = []
    cur = None
    desc = {}
    pending = []
    for line in skool:
        if line.startswith(';'):
            pending.append(line[1:].strip())
            continue
        m = re.match(r'^([bcgstuw])(\d{5}) ', line)
        if m:
            cur = (m.group(1), int(m.group(2)))
            blocks.append(cur)
            desc[cur[1]] = ' '.join(pending)
        if not line.strip():
            pending = []
        elif not line.startswith(';'):
            pending = [] if m is None else pending
    starts = sorted(b[1] for b in blocks)
    types = dict((b[1], b[0]) for b in blocks)

    def block_of(a):
        k = None
        for s in starts:
            if s <= a:
                k = s
            else:
                break
        return k
    mem = load_mem()
    dis = Dis(mem)
    callers = {}
    for i, s in enumerate(starts):
        if types[s] != 'c':
            continue
        e = starts[i + 1] if i + 1 < len(starts) else 65536
        a = s
        while a < e:
            op, ln = dis.one(a)
            mm = BRANCH.match(op)
            if mm:
                t = int(mm.group(3))
                b = block_of(t)
                if b is not None and b != s and types.get(b) == 'c':
                    callers.setdefault(b, set()).add(s)
            a += ln
    problems = 0
    for s in starts:
        if types[s] != 'c':
            continue
        d = desc.get(s, '')
        m = re.search(r'Used by the routines? at (.*?)(\.\s|\.$|$| when | while | each | after | once | to | if )', re.sub(r'\([^)]*\)', '', d))
        if not m:
            continue
        claimed = {int(x) for x in re.findall(r'#R(\d{5})', re.sub(r'\([^)]*\)', '', m.group(1)))}
        actual = callers.get(s, set())
        if claimed != actual:
            problems += 1
            out(f'B5 {s}: claimed {sorted(claimed)} actual {sorted(actual)}')
    out(f'B5 caller mismatches: {problems}')


# ---------------------------------------------------------------- B/C. wording
def prose_sources():
    """(name, text) for every piece of the documentation's own prose."""
    items = []
    for f in sorted(glob.glob(os.path.join(ROOT, 'notes', '*.ctl'))):
        for n, line in enumerate(open(f, encoding='utf-8'), 1):
            if line[:2] in ('D ', 'N ') or re.match(r'^[bcgstuw] \d', line) or re.match(r'^\s+\d+', line) or line.startswith('R '):
                items.append((f'{os.path.basename(f)}:{n}', line.rstrip('\n')))
    for f in sorted(glob.glob(os.path.join(ROOT, 'sources', '*.ref'))):
        for n, line in enumerate(open(f, encoding='utf-8'), 1):
            items.append((f'{os.path.basename(f)}:{n}', line.rstrip('\n')))
    return items


def strip_markup(s):
    s = re.sub(r'<code>.*?</code>', ' ', s)
    s = re.sub(r'<[^>]+>', ' ', s)
    s = re.sub(r'#R\d+', ' ADDR ', s)
    s = re.sub(r'#(LINK|HTML|TABLE|LIST|INCLUDE)\S*', ' ', s)
    s = re.sub(r'"[^"]*"', ' QUOTE ', s)
    s = re.sub(r"'[A-Z0-9 !?=,./-]+'", ' ', s)
    return html.unescape(s)


def check_wording():
    items = prose_sources()
    pats = {
        'first person': r'\b(we|I|our|us|my)\b',
        'contraction': r"\b\w+(n't|'re|'ve|'ll|'d)\b|\b(it's|that's|there's|let's)\b",
        'repeated word': r'\b(\w+)\s+\1\b',
        'hex notation': r'(\$[0-9A-F]{2,4}\b|&[0-9A-F]{4}\b|#[0-9A-F]{4}\b)',
        'unverified': r'\b(not tested|not tried|was not|should|probably|unclear|TODO|first draft|earlier version)\b',
    }
    counts = {}
    for name, line in items:
        if re.match(r'^(R \d+ [IO]:|[BTWS] \d)', line) or line.startswith('<tr>') or re.match(r'^\{ ', line):
            continue
        raw = re.sub(r'^\s+\d+(,\d+)?\s', '', line) if re.match(r'^\s+\d', line) else line
        for k, p in (('double space', r'[^\s|]  +[^\s|]'), ('space before punctuation', r'[a-z]\s+[,.;:](\s|$)')):
            for m in re.finditer(p, raw):
                counts.setdefault(k, []).append((name, m.group(0), raw.strip()[:120]))
        text = strip_markup(line)
        if line.startswith((' ', '  ')) and re.match(r'^\s+\d+', line):
            text = re.sub(r'^\s+\d+(,\d+)?', '', text)
        for k, p in pats.items():
            flags = 0 if k in ('first person', 'hex notation', 'unverified') else re.I
            for m in re.finditer(p, text, flags):
                w = m.group(0)
                if k == 'first person' and w == 'I' and re.search(r"\{ I \||Is it I \(", line):
                    continue
                if k == 'first person' and w == 'I' and re.search(r"\bI\b (key|register|=)|'I'|\bI\b\)|\| I |press(es)? I\b|\bI\b (shows|works|is pressed)", text):
                    continue
                if k == 'repeated word' and (w.lower() in ('that that', 'had had') or re.match(r'\d', w) or w.isupper()):
                    continue
                counts.setdefault(k, []).append((name, w, text.strip()[:120]))
    for k in list(pats) + ['double space', 'space before punctuation']:
        lst = counts.get(k, [])
        out(f'C {k}: {len(lst)}')
        for x in lst[:25]:
            out('   ', x)


def check_spelling():
    from spellchecker import SpellChecker
    sp = SpellChecker(language='en')
    allow = set('''raiders operatives rebelstar gollop firebird skoolkit sjasmplus pyz80 simulator subroutine subroutines
    tzx tap z80 sna basic usr rom ram skool html css png ctl asm readme md5 opcode opcodes nop nops ret jp jr djnz ld ix iy
    hl de bc af sp pc ula chars frames tstates bitmap bitmaps tileset beeper keypress keypresses keyboard sabre armour colour
    colours centre centred metre medi droid droids android androids isaac airlock loo defence analyser genera vid comp
    flanigan rumpole caloni bartfast camay prune kenobi henley levine digriz freuyh bragg trotsky krenon leeder mcnee narkey
    dolittle turvey pluck vomit vicious spark slarty zeera topper obiwan jasper jill joey nelson rita ned zac luke basil shona
    dick crimson stike sid jim kurt elane leon billy don ratface
    playthrough playthroughs disassembly disassembled disassembler struct pixel pixels ink attr attrs unarmed recalc
    pathfinding waypoint waypoints bresenham triangular unblocked lookup multiplier dropoff ammo ammunition burdened
    stamina morale zeeker photon cannisters cannis ters probe probes mower mowing mows mown subtraction workspace
    tick ticks whine overlaps recompute recomputed redrawn redraws redraw blanked offscreen inc dec sla srl rr cp
    neg ldir lsb msb tiles fallback fallbacks pseudo bytecode py ref txt json zip init skoolkit's raiders' operatives'
    '''.split())
    words = {}
    for name, line in prose_sources():
        if line.startswith(('W ', 'B ', 'T ', 'S ', '[', ';')) or re.match(r'^[A-Za-z]+=', line) or re.match(r'^[A-Za-z]+$', line):
            continue
        text = strip_markup(line)
        text = re.sub(r'\b[A-Z][A-Z0-9-]{1,}\b', ' ', text)
        text = re.sub(r'#LINK\([^)]*\)', ' ', text)   # game words in capitals, register names
        text = re.sub(r'\b\w*\d\w*\b', ' ', text)
        for w in re.findall(r"[a-zA-Z']+", text):
            w2 = w.strip("'").lower()
            if len(w2) < 3 or w2 in allow:
                continue
            words.setdefault(w2, name)
    unknown = sorted(sp.unknown(list(words)))
    out(f'C spelling: {len(unknown)} words not in the dictionary')
    for w in unknown:
        out('   ', w, words[w])
    # American spellings to avoid (the documentation uses British spelling, as the game does)
    am = re.compile(r'\b(color|center|armor|defense|analyze|organize|organization|behavior|favor|gray|meter)\w*\b', re.I)
    hits = [(n, m.group(0)) for n, l in prose_sources() for m in am.finditer(strip_markup(l))]
    out(f'C American spellings: {len(hits)}', hits[:10])


def check_ref_dots():
    bad = []
    for f in glob.glob(os.path.join(ROOT, 'sources', '*.ref')):
        for n, line in enumerate(open(f), 1):
            if line.strip() == '.':
                bad.append((os.path.basename(f), n))
    out(f'C lone "." lines in ref files: {len(bad)}', bad)


def check_numbers():
    """Numbers of 10,000 and more without commas in prose, other than addresses."""
    hits = []
    for name, line in prose_sources():
        if line.startswith(('W ', 'B ', 'T ', 'S ', '[', ';')) or 'PageContent' in line:
            continue
        text = strip_markup(line)
        if re.match(r'^\s+\d+', line):
            text = re.sub(r'^\s+\d+(,\d+)?', '', text)
        text = re.sub(r'^[A-Za-z@] \d+(,\d+)*', '', text)
        for m in re.finditer(r'(?<![\d,#$])(\d{5,})(?![\d,])', text):
            v = int(m.group(1))
            if 15360 <= v <= 65535:
                continue
            hits.append((name, m.group(1), text.strip()[:100]))
    out(f'C numbers without commas: {len(hits)}')
    for h in hits[:20]:
        out('   ', h)


def main():
    skool = open(os.path.join(ROOT, 'sources', 'rebelstar.skool')).read()
    addrs = {int(a) for a in re.findall(r'^[bcgistuw* ](\d{5}) ', skool, re.M)}
    parsed = check_links()
    check_bare(parsed, addrs)
    check_callers()
    check_wording()
    check_spelling()
    check_ref_dots()
    check_numbers()
    open(os.path.join(ROOT, 'work', 'checks.txt'), 'w').write('\n'.join(report) + '\n')


if __name__ == '__main__':
    main()
