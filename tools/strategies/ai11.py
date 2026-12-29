"""Security doors: the route table uses closed security doors as waypoints. With the door closed the unit never gets
through; with the door opened (map code poked to the 'opened' code in byte 9 of the terrain record) it does."""
import pickle, os
from aitest import *
import aimodel
from drive import ROOT


def run(log):
    d0 = Driver()
    rects = aimodel.rects_of(d0.m)
    for code in (66, 67, 140, 141):
        log(f'terrain {code} {name(code)}: costs by class {[d0.tb(code, i) for i in range(3)]}, opens with object {d0.tb(code, 8)}, becomes code {d0.tb(code, 9)}')
    cases = [
        ('zone 3 to zone 20 through door (7,43)', (30, 20), (13, 36), 14, [(7, 43)]),
        ('zone 15 to zone 16 through door (21,41)', (25, 45), (24, 41), 8, [(21, 41)]),
    ]
    for label, start, rp, n, doors in cases:
        for opened in (False, True):
            d = Driver()
            blind(d)
            if opened:
                for r, c in doors:
                    d.setcell(r, c, d.tb(d.cell(r, c), 9))
            ends = ai_turns(d, 220, start, [(200, rp)], n)
            gz = [aimodel.zone_of(rects, *e) for e, _ in ends]
            log(f'## {label}, door {"opened" if opened else "closed"}: turn-end cells {[e for e, _ in ends]}')
            log(f'   zones {gz}; target zone {aimodel.zone_of(rects, *rp)}; reached it: {gz[-1] == aimodel.zone_of(rects, *rp)}')
