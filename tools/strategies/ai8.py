"""The closeness table is one entry short in the rows for zones 36, 37 and 38 and has no end mark for zone 39:
what that does to the choice of zone (group 1 unit, sight switched off)."""
from aitest import *
from ai6 import zone_cells, zone_of
from drive import call


def trial(log, label, uz, rz_list, cells):
    d = Driver()
    blind(d)
    upos = cells[uz][0]
    raiders = []
    for i, rz in enumerate(rz_list):
        pool = [p for p in cells[rz] if p != upos]
        raiders.append((200 + i, pool[(len(pool) // 2 + i) % len(pool)]))
    path, info = ai_turn(d, 221, upos, raiders, ap=12, limit=5000)
    log(f'{label}: unit in zone {uz}, Raiders in zones {rz_list}: target zone variable {d.m[25304]}, '
        f'unit moved: {len([1 for _, p, *_ in path if p]) > 1}, ended at {info["final"]}')


def run(log):
    d0 = Driver()
    cells, rects = zone_cells(d0)
    log('weights of group 1 for zones 34-39:', list(d0.m[26531 + 34:26531 + 40]))
    trial(log, 'own zone 39 only', 39, [39], cells)
    trial(log, 'zone 35 only', 39, [35], cells)
    trial(log, 'own zone 38 only', 38, [38], cells)
    trial(log, 'zone 37 (should be near) vs zone 38 (own)', 38, [37], cells)
    trial(log, 'unit zone 36, Raider in neighbour 35', 36, [35], cells)
    trial(log, 'unit zone 36, Raiders in 35 and 36', 36, [35, 36], cells)
    trial(log, 'control: unit zone 15, Raiders in 14 and 15', 15, [14, 15], cells)
