"""Opportunity fire along a diagonal or slanting line: Leon Trotsky (201, LASER GUN) at (28,44) in an open block; the cursor is put on a cell up and to the right of him and U is
pressed. The buffer at 46100 is read: each entry is a row, a column and the firer. Read from the code (#R41132): every diagonal step adds the cell with the new row and the old
column before the diagonal cell itself."""
from aitest import *
from combat import aim


def run(log):
    for dr, dc in ((-3, 3), (-2, 4), (-1, 4), (0, 4)):
        d = Driver()
        clear_units(d, {201})
        arena(d, 22, 33, 30, 79)
        d.move_unit(201, 28, 44)
        for off, v in ((19, 146), (1, 6), (21, 146), (22, 6)):
            d.setub(201, off, v)
        d.select(201)
        aim(d, (28 + dr, 44 + dc))
        d.press('U')
        d.frames(40)
        cells = [(d.m[46100 + 3 * i], d.m[46101 + 3 * i]) for i in range(60) if d.m[46100 + 3 * i] != 255]
        log(f'cursor at ({28 + dr},{44 + dc}): {len(cells)} cells in the buffer: {cells}')
