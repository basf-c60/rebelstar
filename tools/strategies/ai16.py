"""Opportunity fire for real: Leon Trotsky (Raider 201) sets opportunity fire along row 28 (key U in fire mode), then ends the turn;
a Sentry droid (220), sight switched off, walks towards him along that row. Control: no opportunity fire set."""
import random
from aitest import *
from combat import aim


def run(log):
    for seed in range(6):
        for setfire in (True, False):
            d = Driver()
            blind(d)
            clear_units(d, {201, 220})
            arena(d, 26, 31, 42, 60)
            d.move_unit(201, 28, 44)
            d.setub(201, 19, 146)
            d.setub(201, 1, 6)
            d.setub(201, 21, 146)
            d.setub(201, 22, 6)
            d.setub(220, 13, 0)
            d.setub(220, 9, 250)
            d.setub(220, 8, 250)
            rnd = random.Random(seed)
            for k in range(32):
                d.m[31223 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(201)
            if setfire:
                aim(d, (28, 50))
                ap0 = d.ub(201, 7)
                d.press('U')
                d.frames(40)
                log(f'seed {seed}: pressed U, Leon AP {ap0}->{d.ub(201, 7)}, buffer cells:', [(d.m[46100 + 3 * i], d.m[46101 + 3 * i]) for i in range(20) if d.m[46100 + 3 * i] != 255])
                d.press('K')
                d.frames(20)
            if not setfire:
                d.press('K')
                d.frames(20)
            ammo0, con0 = d.ub(201, 1), d.ub(220, 9)
            path, info = ai_turn(d, 220, (28, 54), [(201, (28, 44))], ap=12, limit=3000)
            cells = []
            for _, p, *_ in path:
                if p and (not cells or cells[-1] != p):
                    cells.append(p)
            log(f'  seed {seed} opportunity fire {"set" if setfire else "not set"}: droid route {cells}; Leon ammo {ammo0}->{d.ub(201, 1)}; droid con {con0}->{d.ub(220, 9)}')
            if seed == 0 and setfire:
                pass
