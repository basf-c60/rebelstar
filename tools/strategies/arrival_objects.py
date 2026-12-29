"""Arrival on a cell that shows an object: the routine at 40547 reads the terrain record of the map code, which for object codes (146 and up)
lies beyond the 146 terrain records, in the table of objects on the map (62440 + 1460 = 63900).
The byte read as the movement cost is the one at 62440 + 10 x code + movement class; a cost of 255 blocks the arrival.
Raider 210's arrival area is filled with one map code and the unit's movement class is set to 0, 1 or 2; the turn is ended and the log says whether the unit arrived.
Controls: floor (arrives) and wall (does not). Then the byte read is set to 255 by hand."""
from drive import Driver, name


def run(log):
    for force, codes in ((False, (0, 1, 150, 152, 148, 146)), (True, (150, 146))):
        for code in codes:
            for cls in (0, 1, 2):
                d = Driver()
                u = 210
                top, left, h, w = d.ub(u, 30), d.ub(u, 31), d.ub(u, 37), d.ub(u, 38)
                for r in range(top, top + h):
                    for c in range(left, left + w):
                        d.setcell(r, c, code)
                d.setub(u, 5, cls)
                d.setub(u, 29, 2)
                if force:
                    d.m[62440 + 10 * code + cls] = 255
                byte = d.m[62440 + 10 * code + cls]
                d.press('K')
                d.frames(20)
                d.g.tracer.down = {'0'}
                for _ in range(400):
                    d.frames(10)
                    if d.m[30645] == 2 and d.m[35933] == 0:
                        break
                d.g.tracer.down = set()
                d.frames(300)
                pos = d.find(u)
                note = ' (set to 255 by hand)' if force else ''
                log(f'area filled with {name(code)}, movement class {cls}: byte read as the cost {byte}{note}; turn {d.m[30645]}; unit arrived: {pos is not None} at {pos}')
