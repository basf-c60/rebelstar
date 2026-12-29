"""Can the computer's units get from every zone to every other zone? Uses tools/aimodel.py (checked against the
game, work/obs/ai9.txt) to walk a unit turn by turn, sight switched off, one Raider standing in the target zone.
Writes work/aireach.json."""
import os, sys, json, random, pickle
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'strategies'))
import aimodel
from drive import Driver, ROOT
from ai6 import zone_cells

MAXTURNS = 60


def reach_cost(grids, cls, rects, start, target):
    """Cheapest total movement cost from start to any cell of the target zone (Dijkstra, 8 directions), or None."""
    import heapq
    best = {start: 0}
    heap = [(0, start)]
    while heap:
        c0, p = heapq.heappop(heap)
        if best.get(p) != c0:
            continue
        if aimodel.zone_of(rects, *p) == target:
            return c0
        for dr, dc in aimodel.DIRS:
            n = (p[0] + dr, p[1] + dc)
            if not (0 <= n[0] < 50 and 0 <= n[1] < 80):
                continue
            cost = grids[(cls, int(dr != 0 and dc != 0))][n[0]][n[1]]
            if cost is None:
                continue
            c1 = c0 + cost
            if c1 < best.get(n, 1e9):
                best[n] = c1
                heapq.heappush(heap, (c1, n))
    return None


def travel(w, rects, start, ap, target, rpos):
    pos = start
    seen = {pos: 0}
    wp = (0, 0)
    for turn in range(1, MAXTURNS + 1):
        path, wp = w.turn(pos, ap, target, [rpos], stale=wp)
        pos = path[-1]
        z = aimodel.zone_of(rects, *pos)
        if z == target:
            return 'arrived', turn, pos
        if pos in seen:
            return 'stuck', turn, pos
        seen[pos] = turn
    return 'timeout', MAXTURNS, pos


def main():
    d = Driver()
    grids = pickle.load(open(os.path.join(ROOT, 'work', 'costgrids.pkl'), 'rb'))
    rects = aimodel.rects_of(d.m)
    lists = aimodel.route_table(d.m)
    cells, _ = zone_cells(d)
    out = {}
    rnd = random.Random(11)
    for cls, ap in ((1, 12), (2, 24)):
        w = aimodel.Walker(grids, rects, lists, cls)
        res = {}
        for A in range(40):
            for T in range(40):
                if A == T or not cells[A] or not cells[T]:
                    continue
                outcomes = []
                for k in range(3):
                    s = rnd.choice(cells[A])
                    rp = rnd.choice([p for p in cells[T]])
                    if rp == s:
                        continue
                    o, turns, pos = travel(w, rects, s, ap, T, rp)
                    outcomes.append((o, turns, list(s), list(pos), reach_cost(grids, cls, rects, s, T)))
                res[f'{A}>{T}'] = outcomes
        out[str(cls)] = res
    json.dump(out, open(os.path.join(ROOT, 'work', 'aireach.json'), 'w'))
    for cls in out:
        tot = arr = stuck = tout = 0
        for k, v in out[cls].items():
            for o, t, s, p, rc in v:
                tot += 1
                arr += o == 'arrived'
                stuck += o == 'stuck'
                tout += o == 'timeout'
        walls = sum(1 for k, v in out[cls].items() for o, t, s, p, rc in v if o == 'stuck' and rc is None)
        fail = sum(1 for k, v in out[cls].items() for o, t, s, p, rc in v if o == 'stuck' and rc is not None)
        closed = sum(1 for k, v in out[cls].items() for o, t, s, p, rc in v if rc is None)
        print(f'class {cls}: {tot} walks, arrived {arr}, stuck {stuck} (no route exists for anyone: {walls}; a route exists: {fail}), timeout {tout}; walks with no route at all {closed}')


if __name__ == '__main__':
    main()
