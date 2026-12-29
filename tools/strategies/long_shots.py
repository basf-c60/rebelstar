"""Long shots and scrolling: Leon Trotsky (laser gun, chance 32) fires aimed shots at a Sentry droid (armour 0, constitution 250) in a cleared row of floor,
at 4, 10, 20, 30 and 40 cells, 30 shots each with different timer values. The cursor is put 8 cells away (inside the window) for the longer shots, so the shot flies on past the cursor, out of the window, and the window scrolls.
Hits: shots that did damage; the damage figures should not depend on distance (the laser gun has no drop-off)."""
import random, sys
sys.path.insert(0, 'tools/strategies')
from drive import Driver
from combat import aim, FIRER, TARGET


def run(log):
    for gap in (4, 10, 20, 30, 40):
        dmg = []
        top0 = None
        for seed in range(30):
            d = Driver()
            r, c0 = 25, 5
            for cc in range(c0 - 1, c0 + gap + 2):
                for rr in (r - 1, r, r + 1):
                    d.setcell(rr, cc, 0)
            d.move_unit(FIRER, r, c0)
            d.move_unit(TARGET, r, c0 + gap)
            d.setub(FIRER, 19, 146); d.setub(FIRER, 1, 6); d.setub(FIRER, 21, 146); d.setub(FIRER, 22, 6)
            d.setub(TARGET, 13, 0); d.setub(TARGET, 9, 250); d.setub(TARGET, 8, 250)
            rnd = random.Random(seed + 77)
            for k in range(32):
                d.m[31223 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(FIRER)
            ap0 = d.ub(FIRER, 7)
            aim(d, (r, c0 + min(gap, 8)))
            d.press('1')
            d.frames(500)
            x = 250 - d.ub(TARGET, 9)
            if x > 0:
                dmg.append(x)
        log(f'{gap} cells: {len(dmg)} of 30 shots did damage; mean damage {sum(dmg) / max(1, len(dmg)):.1f}; largest {max(dmg) if dmg else None}; window top-left after the shots (row, column) {d.m[33464]}, {d.m[33465]}')
