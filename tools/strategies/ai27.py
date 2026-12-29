"""Timing instead of seeds: the 32-byte pool and the R register are left as the saved state has them, and only the number of idle frames before the computer's turn varies (0 to 700, at random), as when a person takes a different time over a move.
Three and four Raiders, 600 shots each. Based on ai25: Which of five and six visible Raiders does the computer aim at? (Continuation of ai23.) The target cell of each shot is read from the saved cursor position (33035-33038)
after the shot, so a shot that misses is counted by the Raider it was aimed at.  Android 230 at (28,12), one snap shot (7 action points);
five Raiders, then six, spread to the east of it in map order.
Expected: the counted odds on the random numbers page."""
import random
from aitest import *


def target_cell(d):
    top, left = d.m[33035], d.m[33036]
    return (top + d.m[33037] // 16, left + d.m[33038] // 16)


def run(log):
    for label, cells, n in [x for x in (('three', [(26, 16), (28, 18), (30, 16)], 600), ('four', [(24, 16), (26, 18), (28, 20), (30, 18)], 600)) if x[2]]:
        codes = [200, 201, 202, 203, 204, 205][:len(cells)]
        counts = [0] * len(cells)
        other = 0
        for seed in range(n):
            d = Driver()
            clear_units(d, {230, *codes})
            arena(d, 20, 36, 10, 26)
            for r in codes:
                d.setub(r, 9, 250); d.setub(r, 8, 250); d.setub(r, 13, 0)
            rnd = random.Random(seed + 8000)
            d.frames(rnd.randrange(0, 700))
            d.m[33037] = d.m[33038] = 0
            ai_turn(d, 230, (28, 12), list(zip(codes, cells)), ap=18, limit=3000, ap_now=7)
            t = target_cell(d)
            if t in cells:
                counts[cells.index(t)] += 1
            else:
                other += 1
        tot = sum(counts)
        log(f'{label} Raiders in sight, {n} snap shots: aimed at the first, second, ... {counts} = {[round(100 * c / max(1, tot), 1) for c in counts]} per cent; target not one of the Raiders {other}')
