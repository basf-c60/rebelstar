"""The sight routine (27111) against an independent model of its line, on 600 random lay-outs.
Model, written from the code at 32169 and 32434 and not from the game's results: from the unit's cell towards the Raider's cell, long axis = the larger of the row and column
distances, short axis the other; the error term starts at long / 2; at each step it gains the short length and, if it reaches the long length, loses it and the step is diagonal,
otherwise it is a straight step along the long axis. The first cell is the one after the start. At each cell: the Raider's code means seen; any other unit blocks; an object
(146 and up) lets the line through; terrain blocks when its sight byte is 0.
Lay-outs: a 30 x 30 block with 20 per cent of cells walls (sight 0), 10 per cent chairs (sight 1), the unit and one to three Raiders (one of them the target) at random cells."""
import random
from aitest import *
from drive import call


def model_sees(d, start, target, others):
    (r0, c0), (r1, c1) = start, target
    dr, dc = abs(r1 - r0), abs(c1 - c0)
    long_, short = (dc, dr) if dc >= dr else (dr, dc)
    sr = 1 if r1 >= r0 else -1
    sc = 1 if c1 >= c0 else -1
    err = long_ // 2
    r, c = r0, c0
    for _ in range(300):
        err += short
        if err >= long_:
            err -= long_
            r += sr
            c += sc
        else:
            if dc >= dr:
                c += sc
            else:
                r += sr
        code = d.cell(r, c)
        if (r, c) == target:
            return True
        if code >= 200:
            return False
        if code >= 146:
            continue
        if d.tb(code, 6) == 0:
            return False
    return False


def trace(d, start, target):
    """The cells the game's own line passes through (32169 and 32434 called directly), with the map code and sight byte of each."""
    m = d.m
    m[32114], m[32115] = start[0], 0
    m[32112], m[32113] = start[1], 0
    m[32122] = start[0]; m[32120] = start[1]
    m[32118], m[32119] = target[0], 0
    m[32116], m[32117] = target[1], 0
    call(d.g, 32169)
    out = []
    for _ in range(40):
        call(d.g, 32434)
        r, c = m[32122], m[32120]
        code = d.cell(r, c)
        out.append(((r, c), code, d.tb(code, 6) if code < 146 else None))
        if (r, c) == target:
            break
    return out


def run(log):
    rng = random.Random(1234)
    d = Driver()
    agree = seen_n = 0
    bad = []
    N = 600
    for k in range(N):
        for i in range(4000):
            if d.m[50000 + i] >= 200:
                d.m[50000 + i] = 0
        for r in range(10, 40):
            for c in range(20, 50):
                x = rng.random()
                d.setcell(r, c, 1 if x < 0.2 else (70 if x < 0.3 else 0))
        cells = set()
        while len(cells) < rng.choice((1, 2, 3)) + 1:
            cells.add((rng.randrange(10, 40), rng.randrange(20, 50)))
        cells = list(cells)
        start, rest = cells[0], cells[1:]
        codes = [200, 201, 202][:len(rest)]
        for cell in cells:
            d.setcell(*cell, 0)
        for code, cell in zip(codes, rest):
            d.setub(code, 20, 0)
            d.setcell(*cell, code)
        d.setcell(*start, 0)
        d.m[35804], d.m[35805] = start
        call(d.g, 27111)
        seen = set()
        p = 27030
        while d.m[p] != 255 and len(seen) < 25:
            seen.add((d.m[p], d.m[p + 1]))
            p += 2
        pred = {cell for cell in rest if model_sees(d, start, cell, rest)}
        ok = seen == pred
        agree += ok
        seen_n += len(seen)
        if not ok:
            d.m[35804], d.m[35805] = start
            call(d.g, 27111)
            again = d.m[27030] != 255
            variants = {}
            for name, edits in (('as it was', []), ('chair (38,40) removed', [((38, 40), 0)]), ('wall (37,37) removed', [((37, 37), 0)]), ('wall (37,37) and chair removed', [((37, 37), 0), ((38, 40), 0)])):
                saved = [(c, d.cell(*c)) for c, _ in edits]
                for c, v in edits:
                    d.setcell(*c, v)
                d.m[35804], d.m[35805] = start
                call(d.g, 27111)
                variants[name] = d.m[27030] != 255
                for c, v in saved:
                    d.setcell(*c, v)
            hook = [0xCD, 0x24, 0x84, 0xED, 0x5B, 0x00, 0x5B, 0x7D, 0x12, 0x13, 0x7C, 0x12, 0x13, 0xED, 0x53, 0x00, 0x5B, 0xC9]
            for i, b in enumerate(hook):
                d.m[23310 + i] = b
            d.m[23296], d.m[23297] = 23400 & 255, 23400 >> 8
            old = [d.m[27229 + i] for i in range(3)]
            d.m[27229], d.m[27230], d.m[27231] = 0xCD, 23310 & 255, 23310 >> 8
            d.m[35804], d.m[35805] = start
            call(d.g, 27111)
            for i in range(3):
                d.m[27229 + i] = old[i]
            end = d.m[23296] + 256 * d.m[23297]
            visited = []
            for a in range(23400, end, 2):
                off = d.m[a] + 256 * d.m[a + 1] - 50000
                visited.append(divmod(off, 80))
            others = [(divmod(i, 80), d.m[50000 + i]) for i in range(4000) if d.m[50000 + i] >= 200]
            log('every unit on the map at that moment (cell, code, side):', [(c, k, d.ub(k, 18)) for c, k in others])
            log('cells the game really looked at (in order, whole scan):', visited)
            log('variants (is the Raider seen?)', variants, 'start', start, 'raider', rest)
            bad.append((start, rest, sorted(seen), sorted(pred), trace(d, start, rest[0]), again, [d.m[27026], d.m[27027]]))
    log(f'{agree} of {N} lay-outs: the game and the model agree on which Raiders are seen ({seen_n} sightings in all)')
    for b in bad[:10]:
        log('  different: unit', b[0], 'raiders', b[1], 'game', b[2], 'model', b[3], 'game line (cell, code, sight byte)', b[4], 'seen again on a second call:', b[5])
