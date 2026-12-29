"""A unit in no zone walks towards the stale waypoint left by the previous lookup (poked here)."""
from aitest import *

U = 220


def run(log):
    start, rp = (40, 20), (8, 20)
    for wp in [(0, 0), (47, 5), (40, 40), (20, 79)]:
        d = Driver()

        def setwp(d, wp=wp):
            d.m[25301], d.m[25302] = wp
        path, info = ai_turn(d, U, start, [(200, rp)], ap=60, limit=9000, edit=setwp)
        log(f'## no-zone unit at {start} (code {d.cell(*start)}), waypoint variable poked to {wp}')
        log('  cells:', [p for _, p, *_ in path if p][:14])
        log('  first move at frame', next((k for k, p, *_ in path if k > 0 and p), None), info)
