"""2 Players game: where the Operatives' humans (units 227 to 254) are at the start, against the arrival area in their own records (bytes 30, 31, 37, 38), and the Raiders' new units."""
import sys
sys.path.insert(0, 'tools/strategies')
from drive2 import Driver2


def run(log):
    d = Driver2()
    inside = outside = absent = 0
    out = []
    for u in range(220, 255):
        if d.ub(u, 18) != 1 and u < 226:
            pass
        p = d.find(u)
        t, l, h, w = d.ub(u, 30), d.ub(u, 31), d.ub(u, 37), d.ub(u, 38)
        if p is None:
            absent += 1
            continue
        if t <= p[0] < t + h and l <= p[1] < l + w:
            inside += 1
        else:
            outside += 1
            out.append((u, p, (t, l, h, w)))
    log(f'units 220 to 254 on the map at the start: inside their record area {inside}, outside {outside}, not on the map {absent}; outside: {out}')
    for u in (220, 221, 222, 223, 224, 225):
        log(f'unit {u}: type {d.ub(u, 0)}, side {d.ub(u, 18)}, max AP {d.ub(u, 6)}, con {d.ub(u, 8)}, skill {d.ub(u, 16)}, strength {d.ub(u, 17)}, arrival turn {d.ub(u, 29)}, area (top, left, height, width) {(d.ub(u, 30), d.ub(u, 31), d.ub(u, 37), d.ub(u, 38))}, carries {[d.ub(u, k) for k in (19, 21, 23, 25, 27)]}')
