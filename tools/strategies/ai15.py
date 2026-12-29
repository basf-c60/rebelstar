"""Friendly units in a one-cell corridor: two Operatives (sizes add to less than 21) and a third. Can they walk through each other?
Sight switched off. Corridor: row 28, columns 12-30, walls above and below."""
from aitest import *


def run(log):
    d0 = Driver()
    log('sizes of the Operatives by type:', {d0.ub(u, 0): d0.ub(u, 3) for u in range(220, 255)})
    by_size = {}
    for u in range(220, 255):
        by_size.setdefault(d0.ub(u, 3), []).append(u)
    small = by_size[min(by_size)][0]
    mid = by_size[sorted(by_size)[1]][0] if len(by_size) > 2 else small
    log('droid 220 (size', d0.ub(220, 3), ') against friendly units: small', small, d0.ub(small, 3), ', middle', mid, d0.ub(mid, 3), ', another droid 221', d0.ub(221, 3))
    for label, others in [('another Sentry droid (221) ahead', [221]),
                          (f'a small unit ({small}, size {d0.ub(small, 3)}) ahead', [small]),
                          (f'a middle-sized unit ({mid}, size {d0.ub(mid, 3)}) ahead', [mid]),
                          (f'two small units ahead', [small, by_size[min(by_size)][1]])]:
        d = Driver()
        blind(d)
        for o in others:
            d.setub(o, 6, 0)
            d.setub(o, 7, 0)    # no action points: the refill skips them, so only unit 220 acts
        keep = {220, 200} | set(others)
        clear_units(d, keep)
        walls = [(27, c) for c in range(11, 32)] + [(29, c) for c in range(11, 32)]
        arena(d, 27, 30, 11, 32, walls=walls)
        for c in range(11, 32):
            d.setcell(28, c, 0)
        d.move_unit(220, 28, 12)
        for i, o in enumerate(others):
            d.move_unit(o, 28, 15 + 3 * i)
        # the Raider is at the far end; invisible because of the patch
        path, info = ai_turn(d, 220, (28, 12), [(200, (28, 30))] + [(o, (28, 15 + 3 * i)) for i, o in enumerate(others)], ap=12, limit=3000)
        cells = []
        for _, p, *_ in path:
            if p and (not cells or cells[-1] != p):
                cells.append(p)
        log(f'## {label}: sizes unit 220 = {d.ub(220, 3)}, friendly = {[d.ub(o, 3) for o in others]}')
        log(f'  route of unit 220: {cells}, final {info["final"]}; friendly units now at {[pos_of(d, o) for o in others]}; under-code of 220: {d.ub(220, 20)}')
