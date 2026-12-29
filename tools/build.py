"""Build sources/rebelstar.skool from the notes files.

python3 -I tools/build.py

The notes files (notes/*.ctl) are SkoolKit control files holding every block
title, description, register list, mid-block comment and hand-written
instruction comment. This script:
  1. reads them all,
  2. adds a fallback comment (tools/autocomment.py) for any instruction that
     has no hand-written comment,
  3. runs sna2skool.py with the combined control file,
  4. links bare addresses in comments (#R) and writes sources/rebelstar.skool,
  5. writes work/build_stats.txt (blocks, comments, how many are hand-written).
"""
import os, re, sys, subprocess, glob, json
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from z80 import Dis, load_mem
from autocomment import AutoCommenter, Ctx
import linkify
import twosyms

BLOCK_TYPES = 'bcgistuw'


def decode_messages(mem):
    msgs = {}
    for tab, key, n in ((42923, 'A', 112), (40667, 'B', 47)):
        for i in range(n):
            a = tab + 4 * i
            addr = mem[a] + 256 * mem[a + 1]
            ln = mem[a + 2]
            if ln and 24700 <= addr < 65536:
                msgs[(key, i)] = bytes(mem[addr:addr + ln]).decode('latin1').replace('/', ' ').replace('  ', ' ').strip()
    names = {}
    for c in range(256):
        n = mem[44876 + c]
        if c > 0 and ('A', n) in msgs and n:
            names[c] = msgs[('A', n)]
    return msgs, names


def parse_notes(files):
    blocks = []          # list of dicts
    cur = None
    for f in files:
        for raw in open(f, encoding='utf-8'):
            line = raw.rstrip('\n')
            if not line.strip() or line.startswith('#'):
                continue
            if line.startswith('%'):
                # build directive: %ctx ADDR ix=unit iy=terrain
                toks = line[1:].split()
                if toks[0] == 'ctx':
                    a = int(toks[1])
                    kv = dict(t.split('=') for t in toks[2:])
                    cur['ctx'][a] = kv
                continue
            if line[0] in BLOCK_TYPES and line[1] == ' ':
                a = int(line[2:].split()[0])
                cur = {'type': line[0], 'start': a, 'lines': [line], 'comments': {}, 'subs': [], 'ctx': {}, 'file': f}
                blocks.append(cur)
                continue
            if cur is None:
                raise SystemExit(f'{f}: line before first block: {line}')
            if line[0] == ' ':
                m = re.match(r'^\s+(\d+)(?:([,-])(\d+))?\s?(.*)$', line)
                a = int(m.group(1))
                ln = 0
                if m.group(2) == ',':
                    ln = int(m.group(3))
                elif m.group(2) == '-':
                    ln = -int(m.group(3))   # end address (last instruction), fixed later
                cur['comments'][a] = (ln, m.group(4))
                continue
                continue
            if line[0] in 'BTWSCLM' and line[1] == ' ':
                spec = line[2:].split()[0]
                a = int(spec.split(',')[0])
                ln = spec.split(',')[1] if ',' in spec else None
                cur['subs'].append((line[0], a, ln))
            cur['lines'].append(line)
    blocks.sort(key=lambda b: b['start'])
    return blocks


def sub_length(spec_len, a, mem):
    if spec_len is None:
        return None
    total = 0
    for part in spec_len.split(','):
        n = part.split(':')[0]
        try:
            total = total + int(n)
        except ValueError:
            return None
        break
    return total


def add_labels(text, titles):
    """Julian Gollop's own labels (tools/twosyms.py): [LABEL] before the comment of the instruction. Those of a whole routine or table are in its description (see main)."""
    for a, name in twosyms.labels_1p().items():
        if a in titles:
            continue
        text, n = re.subn(rf'(?m)^(.{a} [^;\n]*; )(\{{?)', lambda m: f'{m.group(1)}{m.group(2)}[{name}] ', text, count=1)
        if not n:
            text, n = re.subn(rf'(?m)^(.{a} [^;\n]*?)\s*(;\s*)?$', lambda m: f'{m.group(1)} ; [{name}]', text, count=1)
        assert n == 1, (a, name)
    return text


def main():
    mem = load_mem()
    dis = Dis(mem)
    files = sorted(glob.glob(os.path.join(ROOT, 'notes', '*.ctl')))
    blocks = parse_notes(files)
    msgs, names = decode_messages(mem)
    titles = {}
    for b in blocks:
        t = b['lines'][0][2:].split(None, 1)
        if len(t) > 1:
            titles[b['start']] = t[1]
    ac = AutoCommenter(titles, msgs, names)
    own = twosyms.labels_1p()
    for b in blocks:
        if b['start'] in own:
            kind = 'routine' if b['type'] == 'c' else 'table' if b['start'] >= 40000 or b['start'] in (33584, 33981) else 'block'
            what = 'the first variable here' if b['start'] in (34013, 34190, 34847) else f'this {kind}'
            b['lines'].append(f"D {b['start']} Julian Gollop's own label for {what} was {own[b['start']]} (see #LINK(Labels)(his names)).")
    out = []
    stats = {'blocks': len(blocks), 'instructions': 0, 'hand': 0, 'auto': 0, 'code_blocks': 0,
             'untitled': [], 'nodesc': []}
    autolog = []
    for i, b in enumerate(blocks):
        end = blocks[i + 1]['start'] if i + 1 < len(blocks) else 65536
        b['end'] = end
        t = b['lines'][0][2:].split(None, 1)
        if len(t) < 2:
            stats['untitled'].append(b['start'])
        if not any(l.startswith('D ') for l in b['lines']) and b['type'] != 'i':
            stats['nodesc'].append(b['start'])
        lines = list(b['lines'])
        if b['type'] == 'c':
            stats['code_blocks'] += 1
            # data sub-blocks inside a code block: a B/T/W/S directive starts a
            # data region that lasts until the next directive (C resumes code)
            subs = sorted(b['subs'], key=lambda s: s[1])
            def region(x):
                t = 'C'
                for typ, sa, sl in subs:
                    if sa <= x:
                        t = typ
                return t
            ctx = Ctx()
            ins = []
            a = b['start']
            while a < end:
                if region(a) in 'BTWS':
                    nexts = [s[1] for s in subs if s[1] > a]
                    a = min(nexts) if nexts else end
                    continue
                op, ln = dis.one(a)
                ins.append((a, op, ln))
                a += ln
            covered_until = -1
            starts = {x[0] for x in ins}
            for ca in b['comments']:
                if ca not in starts:
                    stats.setdefault('bad_comment_addr', []).append(ca)
            for k, (a, op, ln) in enumerate(ins):
                stats['instructions'] += 1
                if a in b['ctx']:
                    kv = b['ctx'][a]
                    if 'ix' in kv:
                        ctx.ix = None if kv['ix'] == 'none' else kv['ix']
                    if 'iy' in kv:
                        ctx.iy = None if kv['iy'] == 'none' else kv['iy']
                nxt = [(x[0], x[1]) for x in ins[k + 1:k + 14]]
                auto = ac.comment(ctx, a, op, nxt)
                if a in b['comments'] and a <= covered_until:
                    stats.setdefault('overlaps', []).append(a)
                if a in b['comments']:
                    clen, ctext = b['comments'][a]
                    # work out the bytes covered, ending on an instruction boundary
                    if clen < 0:
                        last = -clen
                        end_cov = next((x[0] + x[2] for x in ins if x[0] == last), a + ln)
                    else:
                        end_cov = a + max(clen, ln)
                        for x in ins:
                            if x[0] < end_cov < x[0] + x[2]:
                                end_cov = x[0] + x[2]
                    clen = end_cov - a
                    covered_until = end_cov - 1
                    lines.append(f' {a},{clen} {ctext}' if clen > ln else f' {a} {ctext}')
                    stats['hand'] += 1
                    continue
                if a <= covered_until:
                    stats['hand'] += 1
                    continue
                if auto is None:
                    auto = op
                stats['auto'] += 1
                autolog.append(f'{a} {op:20} ; {auto}')
                lines.append(f' {a} {auto}')
        out.append((b['start'], lines))
    # write the control file
    ctl = os.path.join(ROOT, 'work', 'build.ctl')
    with open(ctl, 'w') as f:
        for start, lines in out:
            head = [l for l in lines if not l.startswith(' ') and l[0] not in 'BTWSCLM' or l[0] in BLOCK_TYPES and l[1] == ' ']
            body = [l for l in lines if l not in head]

            def key(l):
                if l[0] == ' ':
                    m = re.match(r'^ (\d+)', l)
                    return (int(m.group(1)), 1)
                m = re.match(r'^[BTWSCLM] (\d+)', l)
                return (int(m.group(1)), 0)
            body.sort(key=key)
            f.write('\n'.join(head + body) + '\n')
        f.write('i 65535\n')
    open(os.path.join(ROOT, 'work', 'autocomments.txt'), 'w').write('\n'.join(autolog))
    skool_raw = os.path.join(ROOT, 'work', 'raw.skool')
    snap = os.path.join(ROOT, 'work', 'loaded.z80')
    with open(skool_raw, 'w') as f:
        r = subprocess.run(['sna2skool.py', '-c', ctl, '-I', 'CommentWidthMin=40', '-I', 'LineWidth=120', snap],
                           stdout=f, stderr=subprocess.PIPE, text=True)
    if r.returncode:
        print(r.stderr)
        raise SystemExit('sna2skool failed')
    if r.stderr.strip():
        print(r.stderr.strip()[:3000])
    text = open(skool_raw).read()
    text = add_labels(text, titles)
    text, nlinks = linkify.linkify_skool(text)
    dest = os.path.join(ROOT, 'sources', 'rebelstar.skool')
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    open(dest, 'w').write(text)
    stats['links_added'] = nlinks
    json.dump(stats, open(os.path.join(ROOT, 'work', 'build_stats.json'), 'w'), indent=1)
    print(f"blocks {stats['blocks']} (code {stats['code_blocks']}), instructions {stats['instructions']}, "
          f"hand {stats['hand']}, fallback {stats['auto']}, untitled {len(stats['untitled'])}, "
          f"no description {len(stats['nodesc'])}, links added {nlinks}")
    if stats.get('overlaps'):
        print('Overlapping comment ranges at:', stats['overlaps'])
    if stats.get('bad_comment_addr'):
        print('Comments not at an instruction start:', stats['bad_comment_addr'][:40], len(stats['bad_comment_addr']))


if __name__ == '__main__':
    main()
