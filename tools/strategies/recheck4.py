"""Release review: the sight test of ai12 for the terrain codes it left out (140 and 141, the open security doors, and 142 to 145), with the same set-up: a Sentry droid at (28,10),
a Raider at (28,14), the middle cell (28,12) set to the code. Floor (0) and a wall (1) are run again as controls."""
from aitest import *
from ai12 import visible


def run(log):
    d = Driver()
    clear_units(d, {220, 200})
    arena(d, 26, 30, 0, 80)
    d.move_unit(220, 28, 10)
    d.move_unit(200, 28, 14)
    for code in (0, 1, 140, 141, 142, 143, 144, 145):
        d.setcell(28, 12, code)
        log(f'code {code}: sight byte {d.tb(code, 6)}, seen {visible(d, 220, (28, 10), (28, 14))}')
