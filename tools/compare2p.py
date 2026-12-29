"""Compare the 2 Players game with the 1 Player game. Every routine of the 1 Player disassembly (the 'c' blocks of the notes) is turned
into a byte pattern in which every 16-bit operand that points into the game (0x5B00 and up) is a wildcard, and the pattern is searched
for in the 2 Players memory image. A routine that matches is the same code relocated; one that does not match is different or changed.
Writes work/obs/two_routines.txt"""
import re, glob, sys
from skoolkit.snapshot import get_snapshot
from skoolkit.disassembler import Disassembler

A = bytes(get_snapshot('work/loaded.z80'))
B = bytes(get_snapshot('work/two/r2.z80'))

starts = {}
for f in sorted(glob.glob('notes/*.ctl')):
    for l in open(f):
        m = re.match(r'([a-zA-Z]) (\d+)', l)
        if m and m.group(1) in 'bcgstuw':
            starts[int(m.group(2))] = (m.group(1), f)
ks = sorted(starts)
blocks = []
for i, a in enumerate(ks):
    if starts[a][0] == 'c':
        blocks.append((a, ks[i + 1] if i + 1 < len(ks) else 65536))


SK = []
for l in open('sources/rebelstar.skool'):
    m = re.match(r'^[ *!@|]?([a-z]?)\s*(\d{5}) (\S.*?)\s*(;.*)?$', l.rstrip('\n'))
    if m and (m.group(1) == '' or m.group(1) in 'bcgstuw') and not l.startswith(';'):
        SK.append((int(m.group(2)), m.group(3)))
ADDR = {a: i for i, (a, _) in enumerate(SK)}


def pattern(a, e):
    pat = b''
    wild = 0
    i = ADDR.get(a)
    while i is not None and i < len(SK) and SK[i][0] < e:
        ad, op = SK[i]
        nxt = SK[i + 1][0] if i + 1 < len(SK) else e
        nxt = min(nxt, e)
        bs = A[ad:nxt]
        mask = [False] * len(bs)
        if len(bs) >= 3 and not op.startswith(('DEFB', 'DEFM', 'DEFS', 'DEFW')):
            for pos in range(1, len(bs) - 1):
                v = bs[pos] + 256 * bs[pos + 1]
                if v >= 23296 and re.search(r'(?<![\d+-])%d(?!\d)' % v, op):
                    mask[pos] = mask[pos + 1] = True
        for k in range(len(bs)):
            if mask[k]:
                pat += b'.'
                wild += 1
            else:
                pat += re.escape(bytes([bs[k]]))
        i += 1
    return pat, wild


def main():
    out = []
    tot = matched = 0
    rows = []
    for a, e in blocks:
        n = e - a
        pat, wild = pattern(a, e)
        rx = re.compile(pat, re.S)
        hits = [m.start() for m in rx.finditer(B, 24000, 65536)]
        tot += n
        if hits:
            matched += n
        rows.append((a, n, wild, hits[:3]))
    out.append(f'1 Player routines (the c blocks): {len(blocks)}, {tot} bytes. Found in the 2 Players image with the addresses wildcarded: '
               f'{sum(1 for r in rows if r[3])} routines, {matched} bytes ({100 * matched / tot:.1f}%)')
    sh = {}
    for a, n, w, h in rows:
        if h:
            sh[h[0] - a] = sh.get(h[0] - a, 0) + 1
    out.append('relocation (2P address - 1P address): ' + ', '.join(f'{k:+d}: {v} routines' for k, v in sorted(sh.items(), key=lambda x: -x[1])[:12]))
    out.append('')
    out.append('1P address, length, 2P address (or NOT FOUND)')
    for a, n, w, h in rows:
        out.append(f'{a} {n} ' + (', '.join(str(x) for x in h) if h else 'NOT FOUND'))
    open('work/obs/two_routines.txt', 'w').write('\n'.join(out) + '\n')
    print('\n'.join(out[:3]))


main()


def data_blocks():
    """Compare each data block of the 1 Player notes with the 2 Players image at the best nearby offset."""
    titles = {}
    for l in open('sources/rebelstar.skool'):
        pass
    sk = open('sources/rebelstar.skool').read().split('\n')
    for i, l in enumerate(sk):
        m = re.match(r'^([bwtsugc])(\d{5}) ', l)
        if m:
            k = i - 1
            while k > 0 and sk[k - 1].startswith(';'):
                k -= 1
            titles[int(m.group(2))] = (m.group(1), sk[k][2:80])
    ks = sorted(titles)
    out = ['', 'Data blocks of the 1 Player game against the 2 Players image: address, length, title, best shift, bytes equal']
    for i, a in enumerate(ks):
        kind, t = titles[a]
        if kind == 'c':
            continue
        e = ks[i + 1] if i + 1 < len(ks) else 65536
        n = e - a
        if n < 8:
            continue
        best = (-1, None)
        import numpy as np
        xa = np.frombuffer(A[a:a + n], dtype=np.uint8)
        for sh in range(-5200, 1):
            j = a + sh
            if j < 24000 or j + n > 65536:
                continue
            same = int((xa == np.frombuffer(B[j:j + n], dtype=np.uint8)).sum())
            if same > best[0]:
                best = (same, sh)
        out.append(f'{a} {n} {t} | shift {best[1]} | {best[0]}/{n} equal')
    open('work/obs/two_data.txt', 'w').write('\n'.join(out) + '\n')
    print('\n'.join(out[:2]))


data_blocks()
