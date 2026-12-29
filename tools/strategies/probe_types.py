"""DROID PROBE and MEDI-PROBE used on every kind of unit (friend and enemy): effect on constitution and action points.
Leon Trotsky (201) steps into a damaged unit standing next to him; each case is run with five random seeds."""
import random
from drive import Driver, name
from combat import open_strip

TARGETS = [(202, 'human Raider'), (208, 'combat droid (Raider)'), (220, 'Sentry droid (Operative)'), (230, 'android'),
           (240, 'patrol droid'), (250, 'master droid')]


def run(log):
    d0 = Driver()
    log('unit types:', {u: d0.ub(u, 0) for u, _ in TARGETS}, '; flags bit 1 (droid):', {u: (d0.ub(u, 39) >> 1) & 1 for u, _ in TARGETS})
    for probe in (163, 164):
        for target, label in TARGETS:
            res = []
            for seed in range(5):
                d = Driver()
                r, c = open_strip(d, 3)
                d.move_unit(201, r, c)
                d.move_unit(target, r, c + 1)
                for off, v in ((19, probe), (21, probe), (1, 0), (22, 0)):
                    d.setub(201, off, v)
                d.setub(target, 8, 100)
                d.setub(target, 9, 30)
                rnd = random.Random(seed + 77)
                for k in range(32):
                    d.m[31223 + k] = rnd.randrange(256)
                d.m[23672] = rnd.randrange(256)
                d.select(201)
                ap0 = d.ub(201, 7)
                d.press('D')
                d.frames(300)
                res.append((d.ub(target, 9) - 30, ap0 - d.ub(201, 7), d.find(201) == (r, c)))
            log(f'{name(probe)} on {label}: constitution change {[x for x, _, _ in res]}, AP spent {sorted({y for _, y, _ in res})}, Leon stayed put {all(z for _, _, z in res)}')
