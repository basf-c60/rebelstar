"""An Operative that starts its turn in no zone (zone 255), with a Raider in a zone."""
from aitest import *

U = 220


def run(log):
    for label, start, rp in [
        ('unit in the no-zone rectangle (30,6); Raider in zone 6 at (8,20)', (30, 6), (8, 20)),
        ('unit outside every rectangle (40,20); Raider in zone 6 at (8,20)', (40, 20), (8, 20)),
        ('control: unit in zone 3 (31,23); Raider in zone 6 at (8,20)', (31, 23), (8, 20)),
    ]:
        d = Driver()
        log('##', label, '| cell code', d.cell(*start), 'passable-class0 cost', d.tb(d.cell(*start), 0))
        d.g.exec_map.clear()
        path, info = ai_turn(d, U, start, [(200, rp)], ap=60, limit=9000)
        log(summarize(path[:12]))
        log('  ', info, '| 25305 (route lookup) reached:', 25305 in d.g.exec_map, '| 26966 reached:', 26966 in d.g.exec_map,
            '| target zone var', d.m[25304], 'unit zone var', d.m[25303])
