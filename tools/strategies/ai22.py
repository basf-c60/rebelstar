"""Cover in two more geometries (the droid at (28,12) sees a Raider at (28,18); unit 230, 18 maximum action points, snap cost 4, so it fires freely from 7 action points):
 (a) a wall at (29,13)-(29,15) hides the cell below the droid: both (29,11) and (29,12) hide it; the direction table (-1,-1), (-1,0), (-1,1), (0,-1), (0,1), (1,-1), (1,0), (1,1)
     puts (1,-1) = (29,11) before (1,0) = (29,12), so a droid with 3 to 6 points should step to (29,11);
 (b) walls both above and below: the tie goes to the earlier cell in the table, (27,11);
 (c) a wall at (27,13)-(27,15) with the Raider at (28,18) but the droid at (28,13) instead: which cell it steps to, as the prediction by the same rule."""
from aitest import *


def trial(log, label, walls, ap, start=(28, 12)):
    u = 230
    d = Driver()
    maxap = d.ub(u, 6)
    clear_units(d, {u, 200})
    arena(d, 25, 30, 10, 30, walls=walls)
    d.setub(200, 9, 250)
    d.setub(200, 8, 250)
    path, info = ai_turn(d, u, start, [(200, (28, 18))], ap=maxap, limit=3000, ap_now=ap)
    cells = []
    for _, p, *_ in path:
        if p and (not cells or cells[-1] != p):
            cells.append(p)
    log(f'  {label}, AP {ap}: route {cells}')


def run(log):
    log('## (a) wall below')
    for ap in (3, 5, 6, 9):
        trial(log, 'wall (29,13)-(29,15)', [(29, 13), (29, 14), (29, 15)], ap)
    log('## (b) walls above and below')
    for ap in (3, 5, 6):
        trial(log, 'walls (27,13)-(27,15) and (29,13)-(29,15)', [(27, 13), (27, 14), (27, 15), (29, 13), (29, 14), (29, 15)], ap)
    log('## (c) droid at (28,13), wall above at (27,14)-(27,16)')
    for ap in (3, 5, 6):
        trial(log, 'droid at (28,13), wall (27,14)-(27,16)', [(27, 14), (27, 15), (27, 16)], ap, start=(28, 13))
