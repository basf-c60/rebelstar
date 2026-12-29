"""How far does the opportunity fire line reach? Leon at (28,44) with each weapon; the cursor is put on (28,44+k) and U pressed.
The text of #R41132 says the line continues past the cursor to twice the distance."""
from aitest import *
from combat import aim


def run(log):
    d0 = Driver()
    for weapon in (146, 147, 148, 151, 152):
        if not (d0.ob(weapon, 0) & 2):
            continue
        log(f'## weapon {name(weapon)} ({weapon}): record {[d0.ob(weapon, i) for i in range(16)]}')
        for k in (2, 3, 4, 6, 8):
            d = Driver()
            clear_units(d, {201})
            arena(d, 26, 31, 30, 79)
            d.move_unit(201, 28, 44)
            for off, v in ((19, weapon), (1, 6), (21, weapon), (22, 6)):
                d.setub(201, off, v)
            d.select(201)
            aim(d, (28, 44 + k))
            d.press('U')
            d.frames(40)
            cells = [(d.m[46100 + 3 * i], d.m[46101 + 3 * i]) for i in range(60) if d.m[46100 + 3 * i] != 255]
            cols = [c for r, c in cells if r == 28]
            log(f'  cursor {k} cells east: {len(cells)} cells in the buffer, columns {min(cols) if cols else None}-{max(cols) if cols else None} (cursor at column {44 + k})')
