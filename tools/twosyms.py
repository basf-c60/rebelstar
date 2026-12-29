"""The leftovers of Julian Gollop's assembler in the 2 Players image, 40861 to 46599: an older build of the second half of the program, still at the address it was assembled for, and straight after
it the assembler's symbol table with his own labels. This script decodes the table, checks its structure, places every label in both finished games, and compares the older build with them.
Writes work/obs/two_symbols.txt and work/obs/two_oldbuild.txt. tools/build.py takes the labels for the 1 Player listing from labels_1p(), tools/labelspage.py uses the functions and the logs."""
import sys, os, re, difflib, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
os.chdir(ROOT)
from two import B2, A1
import z80

FIRST, END = 44474, 46600            # the first complete name in the table; the unit records start at 46600
OLD = 40861                          # the older build survives from here (the live tables end just before)
D_CODE = 4479                        # older build address less 1 Player address, for the screen, cursor and message part
D_MSG = 2917                         # 2 Players address less label value, for the message texts and the name and picture tables
TABA1, TABB1, TABA2, TABB2 = 42923, 40667, 38233, 35977
EQU = ('CHARS', 'UNITS', 'OBJECT', 'TERAIN', 'LOCOBJ', 'MAP')
NAMES = ('NAMDAT', 'QQ_OBJ', 'QQ_CHR', 'PUTDAT')
word = lambda m, a: m[a] + 256 * m[a + 1]


# ---- the table -------------------------------------------------------------
def records():
    """(address of the name, name, value, left, right, flag). A record is: left pointer, right pointer, a 1, the name (bit 7 set on its last letter), the value; the pointers point at names."""
    out, a = [], FIRST
    while a < END:
        s, n = a, ''
        while True:
            c = B2[a]
            a += 1
            n += chr(c & 127)
            if c & 128:
                break
        lost = s == FIRST                      # its pointers have been overwritten by the end of the program
        out.append((s, n, word(B2, a), None if lost else word(B2, s - 5), None if lost else word(B2, s - 3), None if lost else B2[s - 1]))
        a += 7
    return out


def labels_1p():
    """{1 Player address: label} for every label that has a place in the 1 Player program, without the message labels M<n> and R<n>."""
    out = {}
    for s, n, v, l, r, f in records():
        if re.match(r'[MR]\d+$', n) or n == 'CHARS':
            continue
        if n in EQU:
            out[v] = n
        elif n in NAMES:
            out[{'NAMDAT': 44876, 'QQ_OBJ': 44876 + 146, 'QQ_CHR': 44876 + 200, 'PUTDAT': 45132}[n]] = n
        elif n == 'MDATA2':
            out[TABB1] = n
        else:
            out[v - D_CODE] = n
    return out


# ---- comparing code ----------------------------------------------------------
def lin(mem, a, b):
    dis, out = z80.Dis(list(mem)), []
    while a < b:
        op, ln = dis.one(a)
        out.append((a, op, ln))
        a += ln
    return out


def skel(i):
    a, op, ln = i
    if op in ('CALL 42767', 'CALL 38077'):       # the sound routine of the finished games, which the older build does not call
        return 'CALL sound'
    m = re.match(r'^(JR|DJNZ)\s*(?:(NZ|Z|NC|C),)?(\d+)$', op)
    if m:
        return f'{m.group(1)} {m.group(2)} {"+" if int(m.group(3)) > a else "-"}'
    return re.sub(r'\d{4,5}', '#', op)


nums = lambda op: [int(x) for x in re.findall(r'\b\d{4,5}\b', op)]


def align(x, y):
    return difflib.SequenceMatcher(None, [skel(i) for i in x], [skel(i) for i in y], autojunk=False).get_opcodes()


def operand_pairs(x, y, least=1):
    """{operand in y: Counter(operand in x)} over the instructions that match, and {address in y: address in x}."""
    pairs, at = collections.defaultdict(collections.Counter), {}
    for tag, i1, i2, j1, j2 in align(x, y):
        if tag == 'equal' and i2 - i1 >= least:
            for p, q in zip(x[i1:i2], y[j1:j2]):
                at[q[0]] = p[0]
                for u, v in zip(nums(p[1]), nums(q[1])):
                    pairs[v][u] += 1
    return pairs, at


def one_to_two():
    """{1 Player address: 2 Players address}, from the instructions that match in the two finished games and the operands in them."""
    pairs, at = operand_pairs(lin(B2, 25058, 37800), lin(A1, 30002, 42467), 4)
    out = dict(at)
    for v, c in pairs.items():
        if v not in out and len(c) == 1:
            out[v] = next(iter(c))
    return out


def listing():
    """1 Player listing: {address: (start of block, block title, instruction, comment)}."""
    out, cur, hdr = {}, None, None
    lines = open('sources/rebelstar.skool').read().split('\n')
    for i, l in enumerate(lines):
        if l.startswith('; ') and (i == 0 or not lines[i - 1].strip()):
            hdr = l[2:]
        m = re.match(r'^([ bcgstuw*])(\d{5}) (.*?)(;(.*))?$', l)
        if m:
            if m.group(1) in 'bcgstuw':
                cur = (int(m.group(2)), hdr)
            out[int(m.group(2))] = (*cur, m.group(3).strip(), re.sub(r'^\{?(\[\w+\] )?|\}$', '', (m.group(5) or '').strip()))
    return out


def place():
    """[(label, value, 1 Player address or None, 2 Players address or None)] for all the labels."""
    m12, out = one_to_two(), []
    for s, n, v, l, r, f in records():
        k = re.match(r'([MR])(\d+)$', n)
        if k and k.group(1) == 'M':
            i = int(k.group(2))
            p1, p2 = (word(A1, TABA1 + 4 * i) if i < 112 else None), word(B2, TABA2 + 4 * i)
            if p1 and bytes(A1[p1:p1 + A1[TABA1 + 4 * i + 2]]) != bytes(B2[p2:p2 + B2[TABA2 + 4 * i + 2]]):
                p1 = None
        elif k:
            i = int(k.group(2))
            p1, p2 = word(A1, TABB1 + 4 * i), word(B2, TABB2 + 4 * i)
        elif n in EQU:
            p1 = p2 = v
        else:
            p1 = next(a for a, x in labels_1p().items() if x == n)
            p2 = v + D_MSG if n in NAMES else m12.get(p1)
            if p2 is None and p1 - 4680 in range(28784, 30250):      # data that no matching instruction names: same block, same shift
                p2 = p1 - 4680
        out.append((n, v, p1, p2))
    return out


# ---- the log of the table --------------------------------------------------------
def symbols_log():
    recs, out = records(), []
    msg = [x for x in recs if re.match(r'M\d+$', x[1])]
    rmsg = [x for x in recs if re.match(r'R\d+$', x[1])]
    other = [x for x in recs if x not in msg and x not in rmsg]
    out.append(f'labels in the symbol table: {len(recs)}, names at {FIRST} to {recs[-1][0]}, the last record ends at {END - 1}, where the unit records begin')
    out.append(f'message labels M<n>: {len(msg)} ({msg[0][1]} to {msg[-1][1]}); message labels R<n>: {len(rmsg)} ({rmsg[0][1]} to {rmsg[-1][1]}); other labels: {len(other)}; longest name {max(len(x[1]) for x in recs)} letters')
    flags = collections.Counter(x[5] for x in recs if x[5] is not None)
    out.append(f'byte before the name: {dict(flags)}; first record ({recs[0][1]}) has lost the bytes before its name')
    at = {x[0]: x for x in recs}
    good = bad = 0
    up, down, parent = [], [], {}
    for s, n, v, l, r, f in recs:
        for side, p in (('left', l), ('right', r)):
            if not p:
                continue
            parent[p] = (n, side, s)
            if p in at:
                ok = at[p][1] < n if side == 'left' else at[p][1] > n
                good, bad = good + ok, bad + (not ok)
            else:
                (up if p >= END else down).append((n, side, p))
    out.append(f'tree: {good} pointers lead to a surviving record on the right side of the alphabet, {bad} to one on the wrong side; {len(up)} lead beyond {END - 1}, up to {max(p for _, _, p in up)}, and {len(down)} to before {FIRST}')
    out.append(f'every record comes after the one that points to it: {all(s < p for p, (n, side, s) in parent.items())}')
    r30 = [p for n, side, p in up if (n, side) == ('R25', 'right')] + [p for n, side, p in up if (n, side) == ('R3', 'right')]
    out.append(f'first two lost records: {r30[0]} (follows R25 in the alphabet) and {r30[1]} (follows R3): {r30[1] - r30[0]} bytes apart, four records of 10 bytes, so they are R26 and R30')

    def bounds(p):
        lo = hi = None
        while p in parent:
            n, side, s = parent[p]
            if side == 'left' and hi is None:
                hi = n
            if side == 'right' and lo is None:
                lo = n
            p = s
        return lo, hi
    lost = sorted(p for p in parent if p >= END)
    for p, q in zip(lost, lost[1:] + [None]):
        lo, hi = bounds(p)
        size = f', {q - p - 7} letters' if q and q - p <= 13 else ''
        out.append(f'lost record at {p}: a name after {lo or "?"} and before {hi or "?"}{size}')
    # where they belong
    blk = listing()
    pl = place()
    one = {n: p for n, v, p, q in pl}
    code = [n for s, n, v, l, r, f in recs if n not in EQU + NAMES and not re.match(r'M\d+$', n)]
    starts = sum(one[n] in blk for n in code)
    refs = collections.defaultdict(list)
    for a, (b, t, ins, c) in blk.items():
        if not ins.startswith('DEF'):
            for x in nums(ins):
                refs[x].append(a)
    same = [n for n in code if n != 'MDATA2']
    out.append('')
    out.append(f'values less {D_CODE}: {starts} of {len(code)} labels from B_ATTR on (MDATA2 by its place in the older build) fall on the start of an instruction or data item of the 1 Player listing')
    prog = [n for n in same if not re.match(r'R\d+$', n)]
    hist = collections.Counter(v - x for n, v, p, q in pl if n in prog for x in refs)
    first, second = hist.most_common(2)
    out.append(f'of the {len(prog)} of them that are not messages, the number that fall on an address some instruction names: {first[1]} with the shift {first[0]}; the next best shift ({second[0]}) gives {second[1]}')
    out.append(f'not named by any instruction: {[n for n in prog if one[n] not in refs]}')
    seq = []
    inv = {one[n]: n for n in code}
    for a in sorted(blk):
        if B_START <= a < 35757:
            for x in [a] + ([] if blk[a][2].startswith('DEFM') else nums(blk[a][2])):
                if x in inv and inv[x] not in seq:
                    seq.append(inv[x])
    out.append(f'order: walking through the 1 Player listing from {B_START} to 35756 and noting each of the {len(code)} labels where it is first defined or used gives the order of the table: {seq == code}')
    len2 = sum(B2[TABA2 + 4 * int(x[1][1:]) + 2] == y[2] - x[2] for x, y in zip(msg, msg[1:]))
    off = collections.Counter(word(B2, TABA2 + 4 * int(x[1][1:])) - x[2] for x in msg)
    out.append(f'M labels: 2 Players message address less label value: {dict(off)}; R labels: 1 Player message address against value less {D_CODE}: {all(word(A1, TABB1 + 4 * int(x[1][1:])) == x[2] - D_CODE for x in rmsg)}')
    dis1, dis2 = z80.Dis(list(A1)), z80.Dis(list(B2))
    both = sum(skel((p, *dis1.one(p))) == skel((q, *dis2.one(q))) if not blk[p][2].startswith('DEF') else True for n, v, p, q in pl if n in prog and q)
    out.append(f'the {len(prog)} labels that are not messages have a place in the finished 2 Players game too, with the same instruction there: {both}')
    only2 = [f'{n}={bytes(B2[q:q + B2[TABA2 + 4 * int(n[1:]) + 2]]).decode()}' for n, v, p, q in pl if n[0] == 'M' and n[1:].isdigit() and p is None]
    out.append(f'M labels whose text is only in the 2 Players game ({len(only2)}): {", ".join(only2)}')
    val = {n: v for n, v, p, q in pl}
    out.append(f'QQ_OBJ is NAMDAT+{val["QQ_OBJ"] - val["NAMDAT"]} and QQ_CHR is NAMDAT+{val["QQ_CHR"] - val["NAMDAT"]}: the first object code is 146 and the first unit code 200; PUTDAT is NAMDAT+{val["PUTDAT"] - val["NAMDAT"]}')
    out.append('')
    out.append('label | value | 1 Player address | 2 Players address | block | instruction there')
    for n, v, p, q in pl:
        b = blk.get(p) if p else None
        out.append(f'{n} | {v} | {p or "-"} | {q or "-"} | ' + (f'{b[0]} {b[1]} | {b[2]} ; {b[3]}' if b else '-'))
    return out


B_START = 33470


# ---- the log of the older build ------------------------------------------------------
def oldbuild_log():
    out = []
    a, m12 = OLD, one_to_two()
    parts = [('inventory part', lin(B2, OLD, 42644), lin(A1, 36382, 38183), 31702, 33503),
             ('opportunity fire, probes and details part', lin(B2, 43072, 44423), lin(A1, 41095, 42467), 36405, 37777)]
    sound1, sound2 = 42767, m12[42767]
    total = collections.Counter()
    ext = {}
    for name, old, one, t0, t1 in parts:
        two = lin(B2, t0, t1)
        for game, new, sound in (('1 Player', one, sound1), ('2 Players', two, sound2)):
            same = 0
            out.append(f'## older build against the finished {game} game, {name} ({old[0][0]} to {old[-1][0]} against {new[0][0]} to {new[-1][0]})')
            for tag, i1, i2, j1, j2 in align(old, new):
                if tag == 'equal':
                    same += i2 - i1
                    out.append(f'same: {old[i1][0]} to {old[i2 - 1][0]} = {new[j1][0]} to {new[j2 - 1][0]} (moved by {old[i1][0] - new[j1][0]})')
                else:
                    out.append(f'different: older build {[f"{x[0]} {x[1]}" for x in old[i1:i2]]}; finished game {[f"{x[0]} {x[1]}" for x in new[j1:j2]]}')
            calls = [x[0] for x in new if x[1] == f'CALL {sound}']
            out.append(f'{same} of the {len(old)} instructions of the older build are in the finished game, in the same order; the finished game has {len(new)}, with {len(calls)} calls of the sound routine: {calls}')
            total[game] += len(calls)
            if game == '2 Players':
                pairs, at = operand_pairs(old, two)
                for v, c in pairs.items():
                    for u in c:
                        if 29000 <= u < 36000:
                            ext.setdefault(v, collections.Counter())[u] += c[u]
        out.append('')
    texts = all(bytes(B2[word(B2, 42644 + 4 * i):word(B2, 42644 + 4 * i) + B2[42646 + 4 * i]]) == bytes(B2[word(B2, TABB2 + 4 * i):word(B2, TABB2 + 4 * i) + B2[TABB2 + 2 + 4 * i]]) for i in range(42, 47))
    lens = all(B2[42646 + 4 * i] == B2[TABB2 + 2 + 4 * i] == A1[TABB1 + 2 + 4 * i] for i in range(47))
    out.append(f'message table B of the older build (42644): all 47 lengths as in both finished games: {lens}; texts 42 to 46 the same: {texts}')
    r = [word(B2, 42644 + 4 * i) for i in range(26)]
    out.append(f'its first 26 entries are the values of the labels R0 to R25: {r == [x[2] for x in records() if re.match(r"R[0-9]+$", x[1])]}')
    out.append('')
    out.append('## addresses outside the surviving part (older build -> 2 Players game): the first half of the program')
    rows = sorted((next(iter(c)), v) for v, c in ext.items() if len(c) == 1 and v < 38233)
    out.append(', '.join(f'{u}->{v}' for u, v in rows))
    back = {q: p for p, q in m12.items()}
    out.append('how much longer the finished 2 Players game is between two of these addresses (2 Players addresses, 1 Player addresses in brackets; 28784 to 33502 is the inventory part of the second half, which lies inside the first half there):')
    for (u, v), (u2, v2) in zip(rows, rows[1:]):
        grown = (v2 - v) - (u2 - u) - (4719 if v < 28784 and v2 > 33502 else 0)
        if grown:
            out.append(f'longer: {v} ({back.get(v)}) to {v2} ({back.get(v2)}): {grown:+d} bytes')
    out.append('')
    out.append('## the end of the older build')
    for x in lin(B2, 44423, FIRST):
        out.append(f'{x[0]} {x[1]}')
    out.append('## the same place in the finished 2 Players game')
    for x in lin(B2, 37777, 37793):
        out.append(f'{x[0]} {x[1]}')
    # the scrap at 48800
    frag = bytes(A1[48820:48840])
    out.append('')
    out.append(f'## the scrap at 48820 to 48839, the same in both images: {frag == bytes(B2[48820:48840])}')
    x, y = lin(A1, 48821, 48839), lin(A1, 25105, 25123)
    out.append(f'48821 on: {[i[1] for i in x]}')
    out.append(f'25105 on: {[i[1] for i in y]}')
    out.append(f'the same instructions with other addresses: {[skel(i) for i in x] == [skel(i) for i in y]}; the byte before is the end of LD (IX+34),A in both: {frag[0] == A1[25104] == 34}; the byte after begins LD B,(IX+34): {frag[-1] == A1[25123] == 221}')
    return out


def main():
    for name, lines in (('two_symbols', symbols_log()), ('two_oldbuild', oldbuild_log())):
        open(f'work/obs/{name}.txt', 'w').write('\n'.join(lines) + '\n')


if __name__ == '__main__':
    main()
