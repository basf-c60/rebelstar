"""Does the computer fire at a Raider that it can see but cannot reach with its weapon? Sentry droid 220 (laser head), android 230
(laser pistol), patrol droid 240 (ZEEKER) and master droid 250 (pistol) shoot at a Raider on open floor, distance varied."""
from aitest import *


def run(log):
    d0 = Driver()
    for u in (220, 230, 240, 250):
        wpn = d0.ub(u, 19)
        log(f'## unit {u}: {name(wpn)} record {[d0.ob(wpn, i) for i in range(16)]}')
        for dist in (4, 8, 12, 16, 20, 30, 45, 60):
            hits = shots = 0
            for seed in range(3):
                d = Driver()
                clear_units(d, {u, 200})
                arena(d, 26, 30, 5, 79)
                d.setub(200, 9, 250)
                d.setub(200, 8, 250)
                d.setub(200, 13, 0)
                path, info = ai_turn(d, u, (28, 8), [(200, (28, 8 + dist))], ap=d.ub(u, 6), limit=3000)
                shots += d0.ub(u, 1) - d.ub(u, 1)
                hits += 250 - d.ub(200, 9)
            log(f'  distance {dist:2d}: ammo spent {shots} in 3 turns, damage to the Raider {hits}')
