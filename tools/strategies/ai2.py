"""AI movement inside one zone (zone 6): open floor, a wall with a gap, a dead-end pocket.
Cells are cleared to floor first. The path is drawn: S start, R Raider, letters in order of arrival."""
from aitest import *

U = 220
ZONE_BOX = (4, 13, 12, 32)   # rows, cols inside zone 6


def one(log, label, start, rp, walls=(), ap=200, note=''):
    d = Driver()
    r0, r1, c0, c1 = ZONE_BOX
    arena(d, r0, r1, c0, c1, walls)
    path, info = ai_turn(d, U, start, [(200, rp)], ap=ap)
    log('##', label, note)
    log(drawpath(d, r0, r1, c0, c1 + 1, path, start, rp))
    log('  cells in order:', [p for _, p, *_ in path if p])
    log('  ', info)
    return path, info


def run(log):
    one(log, 'A. open floor', (5, 13), (11, 30))
    one(log, 'B. open floor, Raider up and left', (11, 30), (5, 13))
    one(log, 'C. open floor, same row', (8, 13), (8, 30))
    one(log, 'D. open floor, same column', (5, 20), (12, 20))
    g = wall_line(4, 13, 21, 22, gaps={(12, 21)})
    one(log, 'E. long wall in column 21, gap at the bottom (12,21)', (6, 13), (6, 30), g)
    g = wall_line(4, 13, 21, 22, gaps={(4, 21)})
    one(log, 'F. long wall in column 21, gap at the top (4,21)', (10, 13), (10, 30), g)
    g = wall_line(4, 13, 21, 22)
    one(log, 'G. wall in column 21, no gap', (8, 13), (8, 30), g)
    # dead-end pocket: a U open towards the unit, Raider behind the back of the U
    g = [(r, 22) for r in range(6, 11)] + [(6, c) for c in range(18, 22)] + [(10, c) for c in range(18, 22)]
    one(log, 'H. U-shaped pocket opening to the left, Raider just behind it', (8, 13), (8, 25), g)
