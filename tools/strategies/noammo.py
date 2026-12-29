"""An Operative with no ammunition that can see a Raider."""
from drive import Driver
from sim import FRAME
from bugs2 import open_strip


def run(log):
    for ammo in (5, 0):
        d = Driver()
        r, c = open_strip(d, 5)
        s, raider = 220, 200
        d.move_unit(s, r, c)
        d.move_unit(raider, r, c + 4)
        d.setub(s, 1, ammo)
        d.setub(s, 22, ammo)
        d.g.exec_map.clear()
        d.press('0')
        done = False
        seen_25811 = 0
        for k in range(3000):
            d.frames(1)
            if 24944 in d.g.exec_map:
                done = True
                break
        log(f'ammo {ammo}: turn finished within 3000 frames: {done}; sentry AP {d.ub(s, 7)}, '
            f'ammo {d.ub(s, 1)}, PC {d.g.reg[24]}, turn {d.m[30645]} side {d.m[35933]}')
        log('panel:', ' / '.join(l for l in d.panel().split('\n') if l))
