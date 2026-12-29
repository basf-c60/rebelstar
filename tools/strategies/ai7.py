"""Eight-bit overflow in the zone score: a crowd of Raiders in one zone can score LESS than a single Raider
in another zone. Found with the model, then run in the game (sight switched off)."""
from aitest import *
from ai6 import zone_cells, zone_of, GROUP_UNIT
from drive import call


def run(log):
    d0 = Driver()
    cells, rects = zone_cells(d0)
    close = {}
    for a in range(40):
        for b in range(40):
            d0.m[26962], d0.m[26963] = a, b
            call(d0.g, 26966)
            close[(a, b)] = d0.g.reg[0]
    found = []
    for g in range(1, 6):
        w = d0.m[26491 + 40 * g:26531 + 40 * g]
        for uz in range(40):
            if not cells[uz]:
                continue
            for A in range(40):
                for B in range(40):
                    if A == B or not cells[A] or not cells[B] or not w[A] or not w[B]:
                        continue
                    for k in range(2, 9):
                        if len(cells[A]) < k:
                            continue
                        sa = (k * (w[A] * 3 & 255)) & 255
                        sb = w[B] * 3 & 255
                        true_a, true_b = k * w[A] * 3 * close[(uz, A)], w[B] * 3 * close[(uz, B)]
                        wa, wb = (sa * close[(uz, A)]) & 255, (sb * close[(uz, B)]) & 255
                        if true_a > true_b and wb > wa and uz not in (0, 36, 37, 38, 39) and A != 0 and B != 0 and A < 36 and B < 36:
                            found.append((k, g, uz, A, B, wa, wb, true_a, true_b))
    log('cases where the crowd scores less than a single Raider (model):', len(found))
    other = sorted(c for c in found if c[3] != c[2])
    own = sorted(c for c in found if c[3] == c[2])
    log('  of which the crowd is in another zone than the unit:', len(other))
    for cse in own[:1] + other[:3]:
        k, g, uz, A, B, wa, wb, ta, tb = cse
        d = Driver()
        blind(d)
        u = GROUP_UNIT[g]
        upos = cells[uz][len(cells[uz]) // 2]
        raiders = [(200 + i, cells[A][i * 3 % len(cells[A])]) for i in range(k)]
        raiders.append((200 + k, cells[B][0]))
        path, info = ai_turn(d, u, upos, raiders, ap=2, limit=4000)
        log(f'group {g} unit in zone {uz}: {k} Raiders (value 12) in zone {A} and 1 in zone {B}; '
            f'scores without overflow {ta} against {tb}; with 8-bit wrap {wa} against {wb}; '
            f'the game chose zone {d.m[25304]} (the crowd is in zone {A})')
