"""Burdened units: the cost of one step east on floor for Leon Trotsky (strength 20) with different loads.
Claimed: a unit is burdened when the total weight it carries is at least its strength, and every move then costs double."""
from drive import Driver, name

U = 201


def weight(d, o):
    return d.ob(o, 3)   # replaced below if the weight byte differs


def step_cost(d, load):
    pos = d.find(U)
    for k in range(4):
        d.setub(U, 21 + 2 * k, 0); d.setub(U, 22 + 2 * k, 0)
    d.setub(U, 19, 0)
    for k, o in enumerate(load):
        d.setub(U, 21 + 2 * k, o); d.setub(U, 22 + 2 * k, 0)
    d.setub(U, 7, 19)
    d.select(U)
    ap0 = d.ub(U, 7)
    p0 = d.find(U)
    d.press('D'); d.frames(120)
    p1 = d.find(U)
    d.press('K'); d.frames(10)
    return ap0 - d.ub(U, 7), p0, p1, d.panel()


def run(log):
    loads = [([], 'nothing'), ([146, 146, 146, 150], 'LASER GUN x3 + AUTO-RIFLE (5+5+5+4 = 19, one less than the strength)'),
             ([146, 146, 146, 146], 'LASER GUN x4 (20, equal to the strength)'), ([148], 'LASER HEAD (24)'), ([162], 'CRATES (50)')]
    for load, label in loads:
        costs = []
        for row, col in ((20, 11), (31, 1), (28, 14)):
            d = Driver()
            d.move_unit(U, row, col)
            cost, p0, p1, panel = step_cost(d, load)
            costs.append((cost, p0, p1))
        w = sum(d.ob(o, 8) for o in load)
        log(f'{label}: weight {w}; one step east: action points spent, from, to: {costs}')
