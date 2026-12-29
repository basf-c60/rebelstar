"""Melee against terrain: Leon Trotsky (201) with a LIGHT SABRE in use (melee damage row 1: base damage 20 against terrain damage class 2) moves into a piece of destructible
terrain in the next cell (east), 150 blows for each of four kinds, each blow from a fresh start with a different random pool and timer.
The page says melee destroys terrain if two random numbers from 0 to the base damage add up to at least the toughness (shots use one less on each number); the log gives the
fraction destroyed and what rolls from 0 to 20 and from 0 to 19 predict."""
import random
from drive import Driver


def p(n, tough):
    return sum(1 for a in range(n) for b in range(n) if a + b >= tough) / n ** 2


def p_real(n, tough):
    import os
    lines = open(os.path.join(os.path.dirname(__file__), '..', '..', 'work', 'obs', f'random_{n}.txt')).read().splitlines()
    c = [int(x.split()[1]) for x in lines[2:] if x.strip()]
    t = sum(c)
    q = [x / t for x in c]
    return sum(q[a] * q[b] for a in range(n) for b in range(n) if a + b >= tough)


def run(log):
    for code in (42, 44, 105, 43):
        destroyed = 0
        N = 150
        for seed in range(N):
            d = Driver()
            r, c0 = 25, 5
            for cc in range(c0 - 1, c0 + 4):
                for rr in (r - 1, r, r + 1):
                    d.setcell(rr, cc, 0)
            d.move_unit(201, r, c0)
            d.setcell(r, c0 + 1, code)
            d.setub(201, 19, 153); d.setub(201, 1, 0); d.setub(201, 23, 153); d.setub(201, 24, 0)
            rnd = random.Random(seed + 77)
            for k in range(32):
                d.m[31223 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(201)
            d.press('D')
            d.frames(150)
            destroyed += d.cell(r, c0 + 1) != code
        t = d.tb(code, 4)
        log(f'terrain code {code}, toughness {t}: {destroyed} of {N} blows destroyed it; predicted with rolls 0-20: {N * p(21, t):.0f}, rolls 0-19: {N * p(20, t):.0f}; with the real odds of the random routine (log random_21.txt) for rolls 0-20: {N * p_real(21, t):.0f}')
