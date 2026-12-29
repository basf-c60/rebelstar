"""Which of two visible Raiders does the computer shoot at? Android 230 (one snap shot: 7 action points) at (28,12) sees Raider A
at (26,16) (higher up the map) and Raider B at (30,16). The routine at 27111 lists Raiders in map order and #R26084 picks
one with the random number routine (range 2: real odds 42.77% for the first, 57.23% for the second)."""
import random
from aitest import *
from combat import aim


def run(log):
    hitA = hitB = both = none = 0
    n = 120
    for seed in range(n):
        d = Driver()
        clear_units(d, {230, 200, 201})
        arena(d, 24, 33, 10, 20)
        for r in (200, 201):
            d.setub(r, 9, 250)
            d.setub(r, 8, 250)
            d.setub(r, 13, 0)
        rnd = random.Random(seed)
        for k in range(32):
            d.m[31223 + k] = rnd.randrange(256)
        d.m[23672] = rnd.randrange(256)
        path, info = ai_turn(d, 230, (28, 12), [(200, (26, 16)), (201, (30, 16))], ap=18, limit=3000, ap_now=7)
        a, b = 250 - d.ub(200, 9), 250 - d.ub(201, 9)
        hitA += a > 0 and b == 0
        hitB += b > 0 and a == 0
        both += a > 0 and b > 0
        none += a == 0 and b == 0
    log(f'{n} single snap shots: only the upper Raider was hit {hitA}, only the lower {hitB}, both {both}, neither {none}')
    log('(a shot that is aimed at one Raider can still end on the other or on nothing, so the counts are only roughly 43:57)')
