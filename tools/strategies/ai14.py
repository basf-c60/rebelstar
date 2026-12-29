"""Cover: the droid at (28,12) sees a Raider at (28,18); a wall at (27,13)-(27,15) hides the cell above the droid (27,12).
Action points at the start of the turn are varied. Prediction from the code: a droid with at least snap cost + 3 action
points fires; with fewer it steps to the hidden cell and stops; if it cannot afford the step it does nothing."""
from aitest import *
import aimodel


def run(log):
    for u in (230, 250):
        d0 = Driver()
        maxap = d0.ub(u, 6)
        rate = d0.ob(d0.ub(u, 19), 7)
        cost = 8 * maxap // rate
        log(f'## unit {u}: max AP {maxap}, snap shot cost 8 x {maxap} / {rate} = {cost}, fires freely from AP {cost + 3}')
        for ap in range(2, maxap + 1):
            d = Driver()
            clear_units(d, {u, 200})
            arena(d, 25, 30, 10, 30, walls=[(27, 13), (27, 14), (27, 15)])
            d.setub(200, 9, 250)
            d.setub(200, 8, 250)
            path, info = ai_turn(d, u, (28, 12), [(200, (28, 18))], ap=maxap, limit=3000, ap_now=ap)
            cells = []
            for _, p, *_ in path:
                if p and (not cells or cells[-1] != p):
                    cells.append(p)
            log(f'  AP {ap:2d}: ammo spent {d0.ub(u, 1) - d.ub(u, 1)}, route {cells}')
