"""Does the model of the AI's walking (tools/aimodel.py) reproduce the game's own steps?
Random one-turn walks on the real map, sight switched off, unit 220 (Sentry droid, 12 action points)."""
import random, pickle, os
from aitest import *
from ai6 import zone_cells
import aimodel
from drive import ROOT


def run(log):
    d0 = Driver()
    cache = os.path.join(ROOT, 'work', 'costgrids.pkl')
    if os.path.exists(cache):
        grids = pickle.load(open(cache, 'rb'))
    else:
        grids = aimodel.cost_grids(d0)
        pickle.dump(grids, open(cache, 'wb'))
    rects = aimodel.rects_of(d0.m)
    lists = aimodel.route_table(d0.m)
    cells, _ = zone_cells(d0)
    for unit in (220, 230, 240, 250):
        walks(log, d0, grids, rects, lists, cells, unit)


def walks(log, d0, grids, rects, lists, cells, unit):
    cls = d0.ub(unit, 5)
    log(f'## unit {unit}: type {d0.ub(unit, 0)}, movement class {cls}, {d0.ub(unit, 6)} action points; cells passable for the class:',
        sum(1 for r in range(50) for c in range(80) if grids[(cls, 0)][r][c] is not None))
    w = aimodel.Walker(grids, rects, lists, cls)
    rnd = random.Random(7 + unit)
    same = 0
    stayed = 0
    n = 40
    for t in range(n):
        uz = rnd.choice([z for z in range(40) if cells[z]])
        upos = rnd.choice(cells[uz])
        tz = rnd.choice([z for z in range(40) if cells[z] and z != uz])
        # a Raider in the target zone; weights make the unit choose it only if it is the best, so set the target directly
        rz = tz
        rpos = rnd.choice([p for p in cells[rz] if p != upos])
        d = Driver()
        blind(d)
        mpath, _ = w.turn(upos, d.ub(unit, 6), tz, [rpos], stale=(0, 0))
        # make the game choose that zone: weights for group 1 are non-zero in most zones; force by poking the target zone selection:
        # run the game and read what it chose
        path, info = ai_turn(d, unit, upos, [(200, rpos)], ap=d.ub(unit, 6), limit=5000)
        gtz = d.m[25304]
        if gtz != tz:
            mpath, _ = w.turn(upos, d.ub(unit, 6), gtz, [rpos], stale=(0, 0))
        gpath = [p for _, p, *_ in path if p]
        if gtz == 0 and len(set(gpath)) == 1:
            stayed += 1   # best score 0: the game returns before moving, nothing to compare
            continue
        # collapse repeats
        gp = [gpath[0]] + [p for a, p in zip(gpath, gpath[1:]) if p != a]
        ok = gp == mpath
        same += ok
        if not ok:
            log(f'  trial {t}: start {upos} zone {uz} target {gtz} Raider {rpos}\n   game {gp}\n   model {mpath}')
    log(f'model and game agree on the whole path in {same} of {n - stayed} walks ({stayed} more: the unit had no zone worth chasing and stayed put)')
