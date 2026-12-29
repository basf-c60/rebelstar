"""Where the Raiders start: in each game's snapshot the 17 Raiders that are on the map are checked against their own arrival area (record bytes 30, 31, 37, 38) and compared cell by cell."""
import sys
sys.path.insert(0, 'tools/strategies')
from drive import Driver
from drive2 import Driver2
from aitest import pos_of


def run(log):
    a, b = Driver(), Driver2()
    n = in1 = in2 = same = 0
    for u in range(200, 220):
        pa, pb = pos_of(a, u), b.find(u)
        if not pa or not pb:
            continue
        n += 1
        same += pa == pb
        for d, p in ((a, pa), (b, pb)):
            t, l, h, w = d.ub(u, 30), d.ub(u, 31), d.ub(u, 37), d.ub(u, 38)
            if t <= p[0] < t + h and l <= p[1] < l + w:
                if d is a:
                    in1 += 1
                else:
                    in2 += 1
    log(f'{n} Raiders on the map in both games; inside their own arrival area: {in1} (1 Player), {in2} (2 Players); on the same cell in both: {same}')
