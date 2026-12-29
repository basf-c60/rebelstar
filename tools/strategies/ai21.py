"""More multi-turn walks in the game against the model: 10 random pairs of zones for unit 220 (class 1, 12 action points) and 4 for unit 245 (class 2, 24 action points).
Start cell: a random free cell of a random zone; the Raider stands on a random free cell of another random zone; sight switched off, 10 Operative turns each."""
import pickle, os, random
from aitest import *
import aimodel
from drive import ROOT
from ai6 import zone_cells


def run(log):
    d0 = Driver()
    grids = pickle.load(open(os.path.join(ROOT, 'work', 'costgrids.pkl'), 'rb'))
    rects = aimodel.rects_of(d0.m)
    lists = aimodel.route_table(d0.m)
    rng = random.Random(2112)
    zc, _r = zone_cells(d0)
    agree = tot = 0
    jobs = [(220, 12)] * 10 + [(245, 24)] * 4
    for unit, ap in jobs:
        cls = d0.ub(unit, 5)
        w = aimodel.Walker(grids, rects, lists, cls)
        while True:
            za, zb = rng.sample(range(40), 2)
            ca, cb = list(zc[za]), list(zc[zb])
            ca = [c for c in ca if grids[(cls, 0)][c[0]][c[1]] is not None]
            cb = [c for c in cb if grids[(cls, 0)][c[0]][c[1]] is not None]
            if ca and cb:
                break
        start, rp = rng.choice(ca), rng.choice(cb)
        d = Driver()
        blind(d)
        n = 10
        ends = ai_turns(d, unit, start, [(200, rp)], n, ap=ap)
        pos, wp, mends = start, (0, 0), []
        for t in range(n):
            path, wp = w.turn(pos, ap, zb, [rp], stale=wp)
            pos = path[-1]
            mends.append(pos)
        gends = [e for e, _ in ends]
        ok = gends == mends
        agree += ok; tot += 1
        log(f'unit {unit} (class {cls}, {ap} AP): zone {za} {start} -> zone {zb} {rp}: game and model agree on all {n} turn ends: {ok}' + ('' if ok else f'; game {gends}; model {mends}'))
    log(f'{agree} of {tot} walks agree')
