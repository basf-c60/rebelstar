"""Operatives' stamina: at the start of the Operatives' turn (the computer player routine at 25621) the stamina of one unit of each kind is read,
after the Raiders' turn has ended with stamina 100 and 'points spent' set by hand."""
from drive import Driver
from aitest import clear_units

KINDS = {'unit 220': 220, 'unit 230': 230, 'unit 240': 240, 'unit 245': 245}


def run(log):
    for name, u in KINDS.items():
        for spent in (0, 6, 12):
            d = Driver()
            ok = d.find(u)
            keep = {200, u}
            clear_units(d, keep)
            d.setub(u, 33, 100); d.setub(u, 34, spent); d.setub(u, 7, 0)
            mx = d.ub(u, 6); cost = d.ub(u, 35); rec = d.ub(u, 36)
            d.press('K'); d.frames(20)
            d.g.exec_map.discard(25621)
            d.g.tracer.down = {'0'}
            ok2 = d.g.run_until(25621, 6000)
            d.g.tracer.down = set()
            S = min(2 * spent, 2 * mx)
            C = (2 * S + cost) // (2 * cost)
            exp = 100 - C + (1 if rec == 255 else (2 * (2 * mx - S) + rec) // (2 * rec))
            log(f'{name} (unit {u}, max AP {mx}, divisors {cost}/{rec}) found on map {bool(ok)}, reached start of Operatives turn {ok2}: stamina 100, spent {spent} -> {d.ub(u, 33)} (formula {exp})')
