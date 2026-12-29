"""Routes to the ISAAC computer (row 13, column 38) for the 1 Player map: where the sealed part of the base can be broken into, and the cheapest routes in action points for a human and for
a combat droid, with every breakable cell on the way. Movement costs are those of the game's own move check (30876) for movement class 0 (humans) and 1 (combat droids):
terrain cost + 1 for a diagonal step + the obstruction of an object in the cell. Writes work/obs/winroute.txt."""
import os, sys, heapq
HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(os.path.join(HERE, '..'))
sys.path.insert(0, HERE)
from two import A1, N1
from z80 import load_mem
from build import decode_messages
N = decode_messages(load_mem())[1]
N[0] = 'floor'
OBJ = {}
for k in range(200):
    e = A1[63900 + 5 * k:63905 + 5 * k]
    if e[0]:
        OBJ.setdefault((e[1], e[2]), []).append((e[0], e[3]))
GOAL = (13, 38)


def terrain(r, c):
    v = A1[50000 + 80 * r + c]
    if v >= 200:
        return A1[46600 + 40 * (v - 200) + 20]
    if v >= 146:
        return OBJ[(r, c)][0][1] if (r, c) in OBJ else 0
    return v


def rec(v):
    return A1[62440 + 10 * v:62450 + 10 * v]


def obstruction(r, c):
    v = A1[50000 + 80 * r + c]
    return A1[61950 + 16 * (v - 146) + 10] if 146 <= v < 200 else 0


def grid(cls):
    """cost to enter (straight), toughness if it must be broken first (else 0); None = indestructible and impassable."""
    g = {}
    for r in range(50):
        for c in range(80):
            t = rec(terrain(r, c))
            if t[cls] != 255:
                g[(r, c)] = (t[cls] + obstruction(r, c), 0)
            elif t[4] != 255:
                g[(r, c)] = (2, t[4])
            else:
                g[(r, c)] = None
    return g


def neighbours(p):
    for dr in (-1, 0, 1):
        for dc in (-1, 0, 1):
            if (dr or dc) and 0 <= p[0] + dr < 50 and 0 <= p[1] + dc < 80:
                yield (p[0] + dr, p[1] + dc), bool(dr and dc)


def flood(g, start):
    seen, st = {start}, [start]
    while st:
        p = st.pop()
        for n, _ in neighbours(p):
            if n not in seen and g[n] and not g[n][1]:
                seen.add(n); st.append(n)
    return seen


def cheapest(g, starts, goals, price):
    """Dijkstra. price(toughness) = action points charged for breaking a cell, or None if it cannot be broken."""
    q = [(0, s, None) for s in starts]
    best, prev = {}, {}
    while q:
        d, p, frm = heapq.heappop(q)
        if p in best:
            continue
        best[p] = d; prev[p] = frm
        if p in goals:
            path = [p]
            while prev[path[-1]] is not None:
                path.append(prev[path[-1]])
            return d, path[::-1]
        for n, diag in neighbours(p):
            if n in best or not g[n]:
                continue
            cost, tough = g[n]
            extra = 0
            if tough:
                extra = price(tough)
                if extra is None:
                    continue
            heapq.heappush(q, (d + cost + diag + extra, n, p))
    return None


AREAS = {'top left': (4, 0, 9, 4), 'left': (25, 0, 11, 3), 'bottom left': (40, 4, 5, 6), 'bottom middle': (38, 51, 5, 9)}
NEXT = [(12, 37), (12, 39), (14, 37), (14, 39)]

def by_turns(out):
    """The same race with whole turns: action points left over at the end of a turn are lost, so a step or a shot that does not fit has to wait for the next turn. Every torch shot works, nobody is
    in the way, and the best landing cell of the bottom middle area is taken for each unit."""
    doors = [(37, 56), (35, 56), (12, 48)]
    land = [(r, c) for r in range(38, 43) for c in range(51, 60)]

    def near(a, b, g):
        dr, dc = abs(a[0] - b[0]), abs(a[1] - b[1])
        if (dr, dc) == (1, 1) or dr + dc == 1:
            return True
        m = ((a[0] + b[0]) // 2, (a[1] + b[1]) // 2)
        return (dr, dc) in ((0, 2), (2, 0)) and (m in doors or bool(g.get(m)) and not g[m][1] and rec(terrain(*m))[6] == 1)

    def search(g, starts, full, shots, ready):
        """Earliest (turn, points used) for every (cell, doors opened). shots: cost of a torch shot or None; ready: turn on which each door is open (for a runner)."""
        q, best, prev = [((1, 0), p, 0, None) for p in starts if g.get(p) and not g[p][1]], {}, {}
        heapq.heapify(q)

        def after(t, cost, turn=1):
            if t[0] < turn:
                t = (turn, 0)
            return (t[0], t[1] + cost) if t[1] + cost <= full else (t[0] + 1, cost)
        while q:
            t, p, k, frm = heapq.heappop(q)
            if (p, k) in best:
                continue
            best[(p, k)], prev[(p, k)] = t, frm
            if shots and k < 4:
                target = doors[k] if k < 3 else GOAL
                if near(p, target, g):
                    heapq.heappush(q, (after(t, shots), p, k + 1, (p, k)))
            for n, diag in neighbours(p):
                if n in doors:
                    i = doors.index(n)
                    if shots and i >= k:
                        continue
                    heapq.heappush(q, (after(t, 2 + diag, ready[i] if ready else 1), n, k, (p, k)))
                elif g.get(n) and not g[n][1]:
                    heapq.heappush(q, (after(t, g[n][0] + diag), n, k, (p, k)))
        return best, prev
    out.append('')
    out.append('## The earliest turn, counted in whole turns (points left over at the end of a turn are lost; every torch shot works; nobody is in the way; best landing cells)')
    best, prev = search(grid(1), land, 20, 10, None)
    ready = []
    for k in (1, 2, 3, 4):
        t, p = min((v, q[0]) for q, v in best.items() if q[1] == k)
        ready.append(t[0])
        out.append(f'droid 219: {["", "door (37,56)", "door (35,56)", "door (12,48)", "the ISAAC computer"][k]} destroyed at the earliest on turn {t[0]}, with {t[1]} of 20 action points used, from {p}')
    for u, full in ((217, 23), (218, 24), (216, 17)):
        b, prev = search(grid(0), land, full, None, ready)
        sabre = any(A1[46600 + 40 * (u - 200) + k] == 153 for k in (21, 23, 25, 27))
        blow = 8 * full // (40 if sabre else 16)
        t = min(b[(p, 0)] for p in NEXT if (p, 0) in b)
        t = (t[0], t[1] + blow) if t[1] + blow <= full else (t[0] + 1, blow)
        out.append(f'{N1[u].title()} ({u}, {full} a turn), behind the droid: first {"blow" if sabre else "shot"} at the computer at the earliest on turn {t[0]}, with {t[1]} action points used')


if __name__ == '__main__':
    os.makedirs('work/obs', exist_ok=True)
    out = ['# ' + __doc__.replace('\n', '\n# ')]
    g = grid(0)
    inside = flood(g, (12, 37))
    out.append(f'cells a human can reach from beside the computer without breaking anything: {len(inside)}')
    rim = {}
    for p in inside:
        for n, _ in neighbours(p):
            if g[n] and g[n][1]:
                out_side = [m for m, _ in neighbours(n) if g[m] and not g[m][1] and m not in inside]
                if out_side:
                    rim[n] = g[n][1]
    out.append('single cells that open the sealed part if they are broken: ' + ', '.join(f'({r},{c}) {N[terrain(r, c)]} toughness {t}' for (r, c), t in sorted(rim.items())))
    for name, (r0, c0, h, w) in AREAS.items():
        starts = [(r, c) for r in range(r0, r0 + h) for c in range(c0, c0 + w) if g[(r, c)] and not g[(r, c)][1]]
        for cls, who in ((0, 'human'), (1, 'combat droid')):
            gg = grid(cls)
            ss = [s for s in starts if gg[s] and not gg[s][1]]
            for label, price in (('breaking anything breakable, no charge for it', lambda t: 0), ('fewest things broken first', lambda t: 1000)):
                res = cheapest(gg, ss, NEXT, price)
                if not res:
                    out.append(f'{name}, {who}: no way in'); continue
                d, path = res
                broken = [(p, N[terrain(*p)], gg[p][1]) for p in path if gg[p][1]]
                steps = d - (1000 * len(broken) if 'fewest' in label else 0)
                out.append(f'{name}, {who}, {label}: {steps} action points of walking over {len(path) - 1} steps from {path[0]}; broken on the way {broken}; path {path}')
    open('work/obs/winroute.txt', 'w').write('\n'.join(out) + '\n')
    print('\n'.join(out[1:]))

    # --- the earliest possible turn --------------------------------------------------------------------------------------
    # A security door must be opened by a combat droid's torch (20 action points a turn, 10 for a snap shot, a door at most 2 cells away in a straight line or 1 diagonally: log torch_doors.txt).
    # For each droid and each security door: the fewest action points to walk to a cell from which it can shoot the door, plus 10 for every door shot. Then for each Raider who starts on the map,
    # the fewest action points from the outer side of that door to a cell next to the computer. Best landing cells, no Operatives in the way, every shot and blow works the first time.
    INF = 10 ** 6
    SEC = [(7, 43), (7, 48), (12, 48), (21, 41)]
    out.append('')
    out.append('## The earliest possible turn')
    ap = lambda u: A1[46600 + 40 * (u - 200) + 6]
    droids = {208: 'left', 209: 'bottom left', 214: 'top left', 219: 'bottom middle'}
    humans = {u: a for a, us in {'left': (200, 201, 202, 203), 'bottom left': (204, 205, 206, 207), 'top left': (212, 213), 'bottom middle': (216, 217, 218)}.items() for u in us}
    g1, g0 = grid(1), grid(0)
    outside = lambda gg: {p for p, v in gg.items() if v and p not in inside}

    def area_cells(name, gg):
        r0, c0, h, w = AREAS[name]
        return [(r, c) for r in range(r0, r0 + h) for c in range(c0, c0 + w) if gg[(r, c)] and not gg[(r, c)][1]]
    rows = []
    for u, name in droids.items():
        for s in SEC:
            fire = {(s[0] + dr, s[1] + dc) for dr in (-2, -1, 0, 1, 2) for dc in (-2, -1, 0, 1, 2) if (dr == 0 or dc == 0 or abs(dr) == abs(dc) == 1) and (dr or dc)}
            fire = {p for p in fire if g1.get(p) and not g1[p][1] and p not in inside}
            res = cheapest(g1, area_cells(name, g1), fire, lambda t: 10)
            if res:
                need = res[0] + 10
                turn = -(-need // 20)
                rows.append((need, turn, u, name, s, res[1][-1]))
    rows.sort()
    out.append('droid, door: action points to walk to it and shoot the doors on the way and the door itself, so the turn it can fall at the earliest')
    for need, turn, u, name, s, cell_ in rows[:8]:
        out.append(f'  droid {u} ({name}), security door {s}: {need} action points, turn {turn}, firing from {cell_}')
    best = other = INF
    for need, turn, u, name, s, cell_ in rows:
        gg = dict(g0)
        for k in SEC:
            if k != s:
                gg[k] = None
        gg[s] = (2, 0)
        for h, a in humans.items():
            # the Raider waits just outside the door (the cheapest cell to be at), and has its whole allowance on the turn the door falls
            near = [p for p, _ in neighbours(s) if g0[p] and not g0[p][1] and p not in inside]
            res = cheapest(gg, near, NEXT, lambda t: None)
            rest = res[0]
            blow = 8 * ap(h) // 40
            t_door = turn
            t_win = t_door + -(-(rest + blow) // ap(h)) - 1
            walk = cheapest(g0, area_cells(a, g0), near, lambda t: 0)
            t_there = -(-walk[0] // ap(h)) if walk else 99
            t_win = max(t_win, t_there - 1 + -(-(rest + blow) // ap(h)))
            if s != (12, 48):
                other = min(other, t_win)
            if t_win < best:
                best = t_win
            if t_win <= best:
                out.append(f'  {N1[h].title()} ({h}, {a}, {ap(h)} a turn) through door {s} opened on turn {t_door} by droid {u}: {rest} action points from the door to the computer and {blow} a blow: turn {t_win} at the earliest')
    out.append(f'earliest turn on which the computer can fall by the sum of action points alone: {best}; through any door but (12, 48): {other}')
    by_turns(out)
    open('work/obs/winroute.txt', 'w').write('\n'.join(out) + '\n')
    print('\n'.join(out[out.index('## The earliest possible turn'):]))
