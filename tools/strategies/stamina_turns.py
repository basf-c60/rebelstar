"""Stamina over turns: the formula read from the code at 25053-25167, tested against the game.
Each Raider is given a stamina and an 'action points spent' value (byte 34), the turn is ended, and the new stamina is compared with the formula;
then a unit that spends all its points (byte 34 set again each turn) and a resting unit are followed for five turns."""
from drive import Driver
from aitest import clear_units
from morale_ap import next_turn, RAIDERS


def rnd(a, b):
    if b == 255:
        return 1  # 8-bit wrap of (B+1)/2 in the rounding routine at 36621: always rounds up
    return (2 * a + b) // (2 * b) if b else 0


def model(d, u, stam, spent):
    mx = d.ub(u, 6)
    A = 2 * mx
    S = 2 * spent
    S = min(S, A)
    C = rnd(S, d.ub(u, 35))
    G = rnd(A - S, d.ub(u, 36))
    return max(0, min(d.ub(u, 32), stam - C + G))


def run(log):
    bad = tot = 0
    for stam, spent in ((100, 0), (100, 5), (100, 10), (100, 20), (50, 30), (10, 0), (10, 15)):
        d = Driver()
        clear_units(d, set(RAIDERS))
        us = [u for u in RAIDERS if d.find(u)]
        exp = {}
        for u in us:
            d.setub(u, 33, min(stam, d.ub(u, 32)))
            d.setub(u, 34, spent)
            d.setub(u, 7, 0)
            exp[u] = model(d, u, d.ub(u, 33), spent)
        next_turn(d)
        got = {u: d.ub(u, 33) for u in us}
        diff = [(u, d.ub(u, 35), d.ub(u, 36), exp[u], got[u]) for u in us if exp[u] != got[u]]
        bad += len(diff); tot += len(us)
        log(f'stamina {stam}, spent {spent}: {len(us)} units, formula differs for {len(diff)}; {diff[:4]} (unit, cost div, recovery div, formula, game)')
    log(f'total: {tot - bad} of {tot} agree')
    # five turns: one unit resting, one that spends all its points each turn
    d = Driver()
    clear_units(d, {200, 201})
    for u in (200, 201):
        d.setub(u, 33, d.ub(u, 32))
    for t in range(5):
        d.setub(200, 34, 0)
        d.setub(201, 34, d.ub(201, 6))
        d.setub(200, 7, 0); d.setub(201, 7, 0)
        next_turn(d)
        log(f'turn {t + 1}: resting unit 200 stamina {d.ub(200, 33)} (max {d.ub(200, 32)}, AP {d.ub(200, 7)}), busy unit 201 stamina {d.ub(201, 33)} (max {d.ub(201, 32)}, AP {d.ub(201, 7)} of {d.ub(201, 6)})')
