"""A Python model of how an Operative walks (code 25811-26527), used to test the account of the AI
against the game and to run walks that would take too long in the simulator.
The cost grids come from the game's own move check (30876)."""
import os, sys, pickle
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'strategies'))

DIRS = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]   # table at 25402


def cost_grids(d, unit=220):
    """cost[cls][diag][r][c] = movement cost, or None when the terrain is impassable (status 1)."""
    from drive import call
    from aitest import clear_units
    clear_units(d, {unit})
    m = d.m
    rec = d.rec(unit)
    m[37802], m[37803] = rec & 255, rec >> 8
    d.setub(unit, 7, 255)
    saved = d.ub(unit, 5)
    grids = {}
    for cls in range(3):
        d.setub(unit, 5, cls)
        for diag in (0, 1):
            g = [[None] * 80 for _ in range(50)]
            for r in range(50):
                for c in range(80):
                    m[35804], m[35805] = r, c
                    m[34192] = diag
                    call(d.g, 30876)
                    if m[35809] == 5:
                        g[r][c] = m[35808]
            grids[(cls, diag)] = g
    d.setub(unit, 5, saved)
    return grids


def rects_of(m):
    return [tuple(m[28614 + 5 * i:28619 + 5 * i]) for i in range(52)]


def zone_of(rects, r, c):
    for r0, r1, c0, c1, z in rects:
        if r0 <= r < r1 and c0 <= c < c1:
            return z
    return 255


def route_table(m):
    a = 27638
    lists = {}
    cur = None
    while a < 28614:
        b = m[a]
        if b == 255 and m[a + 1] < 40 and m[a + 2] in (254, 255):
            cur = m[a + 1]
            lists[cur] = []
            a += 2
            continue
        if b == 254:
            lists[cur].append([(m[a + 1], m[a + 2]), []])
            a += 3
            continue
        if lists.get(cur):
            lists[cur][-1][1].append(b)
        a += 1
    return lists


def dist(a, b):
    dr, dc = abs(a[0] - b[0]), abs(a[1] - b[1])
    return 2 * max(dr, dc) + min(dr, dc)


def waypoint(lists, zone, target, stale):
    if zone not in lists:
        return stale
    lst = lists[zone]
    for wp, zs in lst:
        if target in zs:
            return wp
    return lst[-1][0]


class Walker:
    def __init__(self, grids, rects, lists, cls):
        self.g, self.rects, self.lists, self.cls = grids, rects, lists, cls

    def step(self, pos, wp, ap, hist, occupied=()):
        """One step as at 26258. Returns (new_pos or None, ap_left)."""
        nb = []
        for dr, dc in DIRS:
            n = (pos[0] + dr, pos[1] + dc)
            nb.append((dist(n, wp), n, dr != 0 and dc != 0))
        nb.sort(key=lambda t: t[0])             # stable (checked against the game)
        for _, n, diag in nb:
            r, c = n
            if not (0 <= r < 50 and 0 <= c < 80):
                continue
            cost = self.g[(self.cls, int(diag))][r][c]
            if n in occupied:
                continue
            if cost is None:
                continue
            if cost > ap:
                return None, ap
            if n in hist:
                continue
            return n, ap - cost
        return None, ap

    def turn(self, pos, ap, target, raiders=(), stale=(0, 0), nearest=None):
        """One turn with sight switched off. raiders: positions. Returns list of cells visited and final wp."""
        hist = [pos]
        path = [pos]
        wp = stale
        occupied = set(raiders)
        guard = 0
        while guard < 400:
            guard += 1
            z = zone_of(self.rects, *pos)
            if z == target:
                # chase the nearest Raider in this zone
                cand = [(dist(pos, p), i, p) for i, p in enumerate(raiders) if zone_of(self.rects, *p) == z]
                if not cand:
                    return path, wp
                wp = min(cand)[2]
                while True:
                    n, ap2 = self.step(pos, wp, ap, hist, occupied)
                    if n is None:
                        return path, wp
                    pos, ap = n, ap2
                    hist.append(pos)
                    path.append(pos)
            wp = waypoint(self.lists, z, target, wp)
            while True:
                n, ap2 = self.step(pos, wp, ap, hist, occupied)
                if n is None:
                    return path, wp
                pos, ap = n, ap2
                hist.append(pos)
                path.append(pos)
                if pos == wp:
                    break
        return path, wp
