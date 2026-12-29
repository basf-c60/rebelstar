"""Multi-turn walks in the game against the model: the route table sends units round in circles for some zone pairs
(target 35 from zone 15), and through blocked waypoint cells (zone 0 to zones 4 and 5; zone 15 to zone 16).
Sight switched off, unit 220 (class 1, 12 action points), one Raider standing in the target zone."""
import pickle, os
from aitest import *
import aimodel
from drive import ROOT


def collapse(cells):
    return [c for i, c in enumerate(cells) if i == 0 or c != cells[i - 1]]


CASES = [
    ('target zone 35 from zone 15 (the table has no entry for 35 in zone 37)', (29, 40), (14, 75), 12),
    ('target zone 5 from zone 0 (waypoint (18,34) is a wall)', (14, 12), (15, 25), 6),
    ('target zone 16 from zone 15 (waypoint (21,41) is a closed security door)', (25, 45), (24, 41), 8),
    ('control: target zone 20 from zone 3', (30, 20), (13, 36), 14),
]


def run(log):
    d0 = Driver()
    grids = pickle.load(open(os.path.join(ROOT, 'work', 'costgrids.pkl'), 'rb'))
    rects = aimodel.rects_of(d0.m)
    lists = aimodel.route_table(d0.m)
    w = aimodel.Walker(grids, rects, lists, d0.ub(220, 5))
    for label, start, rp, n in CASES:
        d = Driver()
        blind(d)
        tz = aimodel.zone_of(rects, *rp)
        ends = ai_turns(d, 220, start, [(200, rp)], n)
        log(f'## {label}; start {start} (zone {aimodel.zone_of(rects, *start)}), Raider at {rp} (zone {tz})')
        pos, wp, mends = start, (0, 0), []
        for t in range(n):
            path, wp = w.turn(pos, 12, tz, [rp], stale=wp)
            pos = path[-1]
            mends.append(pos)
        gends = [e for e, _ in ends]
        log('  game, cell at the end of each turn :', gends)
        log('  model, cell at the end of each turn:', mends)
        log('  agree:', gends == mends, '| game target zone variable', d.m[25304], '| zones at turn ends:', [aimodel.zone_of(rects, *e) for e in gends])
