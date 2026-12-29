"""Do shots pass a patrol droid more often? In fire mode most units are drawn as a disc filling the cell, but a patrol droid is only a small dot. Leon Trotsky (laser gun,
chance 32) fires aimed shots at a Sentry droid (220) and, with the same 60 random pools and timers, at a patrol droid (240), at 4 and at 10 cells in a cleared row of floor.
Both targets have armour 0 and constitution 250. A shot counts as a hit if it did damage."""
import random
from drive import Driver
from combat import aim, FIRER


def run(log):
    for gap in (4, 10):
        for target in (220, 240):
            hits = 0
            for seed in range(60):
                d = Driver()
                r, c0 = 25, 5
                for cc in range(c0 - 1, c0 + gap + 2):
                    for rr in (r - 1, r, r + 1):
                        d.setcell(rr, cc, 0)
                d.move_unit(FIRER, r, c0)
                d.move_unit(target, r, c0 + gap)
                d.setub(FIRER, 19, 146); d.setub(FIRER, 1, 6); d.setub(FIRER, 21, 146); d.setub(FIRER, 22, 6)
                d.setub(target, 13, 0); d.setub(target, 9, 250); d.setub(target, 8, 250)
                rnd = random.Random(seed + 500)
                for k in range(32):
                    d.m[31223 + k] = rnd.randrange(256)
                d.m[23672] = rnd.randrange(256)
                d.select(FIRER)
                aim(d, (r, c0 + min(gap, 8)))
                d.press('1')
                d.frames(500)
                hits += d.ub(target, 9) < 250
            log(f'{gap} cells, target {target} ({"sentry droid" if target == 220 else "patrol droid"}): {hits} of 60 aimed shots did damage')
