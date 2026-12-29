"""LIGHT SABRE blows against the two airlock doors: the upright one (map code 61, toughness 30) and the horizontal one (code 62, toughness 40). As melee_terrain: Leon Trotsky
(201) with a LIGHT SABRE in use (base damage 20 against damage class 2) moves into the door in the next cell east, 300 blows for each door, each from a fresh start with a
different random pool and timer. The prediction is two rolls from 0 to 20 adding up to the toughness, with the real odds of the random number routine (log random_21.txt)."""
import random
from drive import Driver
from melee_terrain import p_real


def run(log):
    for code in (61, 62):
        destroyed = 0
        N = 300
        for seed in range(N):
            d = Driver()
            r, c0 = 25, 5
            for cc in range(c0 - 1, c0 + 4):
                for rr in (r - 1, r, r + 1):
                    d.setcell(rr, cc, 0)
            d.move_unit(201, r, c0)
            d.setcell(r, c0 + 1, code)
            d.setub(201, 19, 153); d.setub(201, 1, 0); d.setub(201, 23, 153); d.setub(201, 24, 0)
            rnd = random.Random(seed + 9000)
            for k in range(32):
                d.m[31223 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            ap0 = d.ub(201, 7)
            d.select(201)
            d.press('D')
            d.frames(150)
            destroyed += d.cell(r, c0 + 1) != code
        t = d.tb(code, 4)
        log(f'map code {code}, toughness {t}: {destroyed} of {N} blows destroyed it; predicted {N * p_real(21, t):.1f}; action points per blow {ap0 - d.ub(201, 7)}')
