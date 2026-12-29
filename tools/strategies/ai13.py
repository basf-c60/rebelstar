"""Shoot or take cover? An Operative sees a Raider 6 cells away on open floor; its action points at the start of its turn
are varied (the maximum stays real). Read from the code (26016-26249): it fires while action points >= snap cost + 3,
where snap cost = 8 x maximum AP / snap shot rate."""
from aitest import *


def run(log):
    d0 = Driver()
    for u in (220, 230, 240, 250):
        wpn = d0.ub(u, 19)
        maxap = d0.ub(u, 6)
        rec = [d0.ob(wpn, i) for i in range(16)]
        log(f'## unit {u} (type {d0.ub(u, 0)}): weapon {name(wpn)} ({wpn}), max AP {maxap}, weapon record {rec}')
        for ap in range(2, maxap + 1):
            d = Driver()
            clear_units(d, {u, 200})
            arena(d, 26, 30, 10, 30)
            d.setub(200, 9, 250)
            d.setub(200, 8, 250)
            d.setub(u, 6, maxap)
            path, info = ai_turn(d, u, (28, 12), [(200, (28, 18))], ap=maxap, limit=3000, ap_now=ap)
            cells = [p for _, p, *_ in path if p]
            log(f'  AP {ap:2d}: ammo spent {d0.ub(u, 1) - d.ub(u, 1)}, cells visited {len(set(cells))}, final {info["final"]}, finished {info["done"]}')
