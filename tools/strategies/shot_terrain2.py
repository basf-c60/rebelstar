"""Shots against terrain: Leon Trotsky (laser gun, aimed shots) fires at a piece of terrain in the next cell (so that almost every shot stops on it), 100 shots per kind.
Terrain of damage class 2 against the laser gun's row 2 gives base damage 12. Destroyed terrain becomes floor (code 0).
The log gives the fraction destroyed and what each reading of 'one less on each number' predicts: rolls from 0 to 10, 0 to 11 or 0 to 12."""
import random, sys
sys.path.insert(0, 'tools/strategies')
from drive import Driver
from combat import aim, FIRER


def p_destroy(n_values, tough):
    ok = sum(1 for a in range(n_values) for b in range(n_values) if a + b >= tough)
    return ok / n_values ** 2


def run_weapon(log, weapon, base):
    for code in (42, 44, 105, 43):
        tough = None
        destroyed = 0
        N = 100
        for seed in range(N):
            d = Driver()
            tough = d.tb(code, 4)
            r, c0 = 25, 5
            for cc in range(c0 - 1, c0 + 4):
                for rr in (r - 1, r, r + 1):
                    d.setcell(rr, cc, 0)
            d.move_unit(FIRER, r, c0)
            d.setcell(r, c0 + 1, code)
            d.setub(FIRER, 19, weapon); d.setub(FIRER, 1, 6); d.setub(FIRER, 21, weapon); d.setub(FIRER, 22, 6)
            rnd = random.Random(seed + 5)
            for k in range(32):
                d.m[31223 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(FIRER)
            aim(d, (r, c0 + 1))
            d.press('1')
            d.frames(300)
            destroyed += d.cell(r, c0 + 1) != code
        log(f'terrain code {code}, toughness {tough}: {destroyed} of {N} shots destroyed it; weapon {weapon} (base damage {base}); predicted with rolls 0 to base-1 (the best fit for the laser gun): {100 * p_destroy(base, tough):.0f}, 0 to base-2: {100 * p_destroy(base - 1, tough):.0f}, 0 to base: {100 * p_destroy(base + 1, tough):.0f} of 100')


def run(log):
    log('Laser gun first (as in the earlier run), then other weapons: damage table row of the weapon at terrain damage class 2 (45388 + 8 x row + 2).')
    for w, base in ((146, 12), (147, 10), (150, 14), (154, 16), (152, 90)):
        run_weapon(log, w, base)
