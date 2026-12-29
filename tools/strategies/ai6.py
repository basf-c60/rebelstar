"""Which zone the computer heads for: 60 random set-ups run in the game (sight switched off)
against a model of the code at 25811-25908 and 26813-26961 (score = weight x value/4 per Raider in the zone,
times the closeness factor, all in 8-bit arithmetic; the first zone with the highest score wins)."""
import random
from aitest import *
from drive import call

GROUP_UNIT = {1: 221, 2: 224, 3: 223, 4: 226, 5: 228}


def zone_cells(d):
    rects = [tuple(d.m[28614 + 5 * i:28619 + 5 * i]) for i in range(52)]
    cells = {z: [] for z in range(40)}
    for r in range(50):
        for c in range(80):
            if d.cell(r, c) == 0:
                for r0, r1, c0, c1, z in rects:
                    if r0 <= r < r1 and c0 <= c < c1 and z < 40:
                        cells[z].append((r, c))
                        break
    return cells, rects


def zone_of(rects, r, c):
    for r0, r1, c0, c1, z in rects:
        if r0 <= r < r1 and c0 <= c < c1:
            return z
    return 255


def run(log):
    d0 = Driver()
    cells, rects = zone_cells(d0)
    close = {}
    for a in range(40):
        for b in range(40):
            d0.m[26962], d0.m[26963] = a, b
            call(d0.g, 26966)
            close[(a, b)] = d0.g.reg[0]
    rnd = random.Random(2024)
    agree = 0
    rows = []
    n = 60
    for t in range(n):
        g = rnd.randint(1, 5)
        u = GROUP_UNIT[g]
        uz = rnd.choice([z for z in range(40) if cells[z]])
        upos = rnd.choice(cells[uz])
        nr = rnd.randint(1, 6)
        raiders = []
        used = {upos}
        for k in range(nr):
            rz = rnd.choice([z for z in range(40) if cells[z]])
            p = rnd.choice(cells[rz])
            if p in used:
                continue
            used.add(p)
            raiders.append((200 + k, p))
        d = Driver()
        blind(d)
        # model
        w = d.m[26491 + 40 * g:26531 + 40 * g]
        score = [0] * 40
        for code, p in raiders:
            z = zone_of(rects, *p)
            if z == 255:
                continue
            v = d.ub(code, 2) >> 2
            score[z] = (score[z] + (w[z] * v & 255)) & 255
        weighted = [(score[z] * close[(uz, z)]) & 255 for z in range(40)]
        best = max(weighted)
        pred = weighted.index(best) if best else None
        path, info = ai_turn(d, u, upos, raiders, ap=2, limit=4000)
        got = d.m[25304]
        ok = (pred is None and got == 0) or pred == got
        agree += ok
        raw_best = max(range(40), key=lambda z: (score[z] * close[(uz, z)], -z))
        rows.append((t, g, uz, [zone_of(rects, *p) for _, p in raiders], pred, got, ok, 'WRAP' if (pred != raw_best and best) else ''))
        if not ok or rows[-1][-1]:
            log(f'  trial {t}: group {g} unit zone {uz} Raider zones {rows[-1][3]} model {pred} game {got} {"" if ok else "MISMATCH"} {rows[-1][-1]}')
    log(f'model agrees with the game in {agree} of {n} trials')
