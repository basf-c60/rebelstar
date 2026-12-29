"""Does morale change the action points a unit gets at the start of its turn, as low stamina does (halved below 32)?
Each Raider is given morale and stamina in turn, its action points are set to 0, and the game plays through to the next Raiders' turn.
The action points are read once the Raiders' turn has begun, before any order is given."""
from drive import Driver
from aitest import clear_units

RAIDERS = list(range(200, 220))


def next_turn(d):
    d.press('K')
    d.frames(20)
    d.g.exec_map.discard(25751)
    d.g.tracer.down = {'0'}
    d.g.run_until(25751, 4000)
    d.g.tracer.down = set()
    d.frames(120)


def trial(morale, stamina):
    d = Driver()
    clear_units(d, set(RAIDERS))
    us = [u for u in RAIDERS if d.find(u)]
    for u in us:
        d.setub(u, 12, morale)
        d.setub(u, 33, stamina)
        d.setub(u, 34, 0)
        d.setub(u, 7, 0)
    next_turn(d)
    # the Raiders' new turn: action points are given at its start
    got = {u: (d.ub(u, 7), d.ub(u, 6), d.ub(u, 33)) for u in us}
    return got


def run(log):
    for morale, stamina in ((230, 180), (0, 180), (60, 180), (230, 20), (0, 20)):
        got = trial(morale, stamina)
        ratio = sorted({round(a / mx, 2) for a, mx, s in got.values() if mx})
        ex = [(u, *got[u]) for u in list(got)[:4]]
        log(f'morale {morale}, stamina {stamina}: action points / maximum for the Raiders: {ratio}; examples (unit, AP, max AP, stamina after): {ex}')
