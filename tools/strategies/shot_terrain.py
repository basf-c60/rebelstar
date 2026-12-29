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


def run(log):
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
            d.setub(FIRER, 19, 146); d.setub(FIRER, 1, 6); d.setub(FIRER, 21, 146); d.setub(FIRER, 22, 6)
            rnd = random.Random(seed + 5)
            for k in range(32):
                d.m[31223 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(FIRER)
            aim(d, (r, c0 + 1))
            d.press('1')
            d.frames(300)
            destroyed += d.cell(r, c0 + 1) != code
        log(f'terrain code {code}, toughness {tough}: {destroyed} of {N} shots destroyed it; predicted for rolls 0-10: {100 * p_destroy(11, tough):.0f}, 0-11: {100 * p_destroy(12, tough):.0f}, 0-12: {100 * p_destroy(13, tough):.0f} of 100')
