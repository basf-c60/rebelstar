"""The cover decision in 60 random lay-outs: random wall cells near the droid, one to three Raiders at random cells 5 to 10 cells away.
Unit 230 (18 maximum action points, snap cost 4) starts its turn with 6 action points (below cost + 3, so the cover rule decides).
Prediction: the number of Raiders seen from each of the nine cells (its own, then the eight neighbours in the table's order) is counted with the game's own sight routine (27111),
a wall cell counts as 255, and the cell with the fewest wins, ties going to the earlier cell.  If that is the droid's own cell it fires (a round is used) and stays;
otherwise it steps there first.  Compared with what the game did."""
import random
from aitest import *
from drive import call

ORDER = [(0, 0), (-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]


def count_seen(d, cell):
    d.m[35804], d.m[35805] = cell
    call(d.g, 27111)
    n = 0
    p = 27030
    while d.m[p] != 255 and n < 25:
        n += 1
        p += 2
    return n


def run(log):
    rng = random.Random(5150)
    agree = 0
    total = 0
    rows = []
    for k in range(60):
        start = (28, 12)
        d = Driver()
        u = 230
        nr = rng.choice((1, 2, 3))
        codes = [200, 201, 202][:nr]
        clear_units(d, {u, *codes})
        walls = set()
        while len(walls) < 7:
            c = (rng.randrange(25, 32), rng.randrange(9, 17))
            if abs(c[0] - start[0]) + abs(c[1] - start[1]) > 0:
                walls.add(c)
        arena(d, 20, 37, 6, 30, walls=sorted(walls))
        cells = []
        while len(cells) < nr:
            c = (rng.randrange(21, 36), rng.randrange(17, 29))
            if c not in walls and c not in cells and 5 <= abs(c[1] - start[1]) <= 16:
                cells.append(c)
        for r in codes:
            d.setub(r, 9, 250); d.setub(r, 8, 250); d.setub(r, 13, 0)
        d.move_unit(u, *start)
        for r, c in zip(codes, cells):
            d.move_unit(r, *c)
        # prediction
        d.setcell(*start, 0)
        counts = []
        for dr, dc in ORDER:
            cell = (start[0] + dr, start[1] + dc)
            if d.cell(*cell) == 1:
                counts.append(255)
            else:
                counts.append(count_seen(d, cell))
        d.setcell(*start, u)
        d.m[35804], d.m[35805] = start
        best = min(range(9), key=lambda i: (counts[i], i))
        pred = (start[0] + ORDER[best][0], start[1] + ORDER[best][1])
        if counts[0] == 0:
            continue   # sees nobody from its own cell: nothing to decide
        ammo0 = d.ub(u, 1)
        path, info = ai_turn(d, u, start, list(zip(codes, cells)), ap=18, limit=3000, ap_now=6)
        moved = [p for _, p, *_ in path if p and p != start]
        fired = ammo0 - d.ub(u, 1)
        total += 1
        if best == 0:
            ok = not moved and fired >= 1
            obs = f'stayed and fired {fired}' if ok else f'moved {moved[:2]}, fired {fired}'
        else:
            ok = bool(moved) and moved[0] == pred
            obs = f'first step {moved[0] if moved else None}'
        agree += ok
        rows.append((nr, counts, pred, obs, ok))
    log(f'{agree} of {total} lay-outs agree with the prediction (those with no Raider in sight from the droid\'s own cell are left out)')
    for nr, counts, pred, obs, ok in rows:
        log(f'  {nr} Raiders, counts own cell then neighbours {counts}; predicted {pred}; game: {obs}; {"agree" if ok else "DIFFERENT"}')
