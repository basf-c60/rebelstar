"""Why the four combat droids gain 1 stamina a turn although their recovery divisor is 255: read the record and vary the points spent."""
from drive import Driver
from aitest import clear_units
from morale_ap import next_turn


def run(log):
    for spent in (0, 5, 10, 20, 30, 40):
        d = Driver()
        clear_units(d, {208, 200})
        for u in (208, 200):
            d.setub(u, 33, 100); d.setub(u, 34, spent); d.setub(u, 7, 0)
        rec = [d.ub(208, i) for i in (6, 32, 35, 36)]
        next_turn(d)
        log(f'spent byte {spent}: droid 208 (max AP, max stamina, cost div, recovery div) {rec}: stamina 100 -> {d.ub(208, 33)}; unit 200 (cost div {d.ub(200, 35)}, recovery div {d.ub(200, 36)}, max AP {d.ub(200, 6)}): 100 -> {d.ub(200, 33)}')
