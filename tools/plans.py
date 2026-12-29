"""Players for the Raiders' side of the 1 Player game, built on commander.py (every order goes through the game's own keys). Used by the strategies full_games and fast_win.
General  everybody walks straight from his landing place to the ISAAC computer, squads together, shooting at whoever comes into sight.
Rush     everybody first walks round the outside of the base to the bottom middle; a combat droid draws the Operatives into the far corner, then everybody runs.
Dash     the race from the first turn with the droid and the humans who land in the bottom middle."""
import heapq, json, multiprocessing, os
from commander import *
import aimodel

NEXT = {(12, 37), (12, 39), (14, 37), (14, 39)}
SEC = (12, 48)
GUNS = (154, 146, 147, 150)
SQUADS = {'left': (200, 201, 202, 203, 208), 'bottom left': (204, 205, 206, 207, 209), 'top left': (212, 213, 210, 211, 214), 'bottom middle': (216, 217, 218, 215, 219)}
DROIDS = (208, 209, 214, 219)
LEAD = 12
LANE = {(38, 55), (38, 56), (38, 57), (39, 56), (37, 56), (36, 56)}
CAMP = {(r, c) for r in range(38, 43) for c in range(51, 59)} - LANE
SHUT = (61, 62, 66, 67)
EAST = (224, 225, 235, 236, 244, 251)      # AI group 2, which no bait in the west draws


class General(Commander):
    GUNS, DROIDS, SQUADS = GUNS, DROIDS, SQUADS

    def __init__(self, level, seed):
        super().__init__(level, seed)
        self.shots = 0
        self.lead = LEAD
        self.notes = {}

    def field(self, price=None):
        """Action points from every cell to the computer (doors at a price), worked out once a turn from the far end."""
        g = self.costs(0)
        price = price or {30: 20, 40: 30}
        q, best = [(0, p) for p in NEXT], {}
        while q:
            d, p = heapq.heappop(q)
            if p in best:
                continue
            best[p] = d
            cost, tough = g[p] if g[p] else (2, 0)
            if tough and tough not in price:
                continue
            for i in (-1, 0, 1):
                for j in (-1, 0, 1):
                    n = (p[0] + i, p[1] + j)
                    if n != p and n not in best and g.get(n) and (not g[n][1] or g[n][1] in price):
                        heapq.heappush(q, (d + cost + (1 if i and j else 0) + price.get(tough, 0), n))
        return best

    def foes(self, p, reach=30):
        out = []
        for v, q in self.enemies():
            n = max(abs(q[0] - p[0]), abs(q[1] - p[1]))
            if n <= reach and self.clear_line(p, q):
                out.append((n, v, q))
        return sorted(out)

    def slot(self, u, codes, loaded=False):
        for o in codes:
            for k in range(4):
                if self.ub(u, 21 + 2 * k) == o and (not loaded or self.ub(u, 22 + 2 * k)):
                    return k + 1
        return None

    def snap(self, u):
        return 8 * self.ub(u, 6) // self.ob(self.ub(u, 19), 7) if self.ub(u, 19) in self.GUNS else 99

    def torches(self):
        """Combat droids on the map that still have a shot."""
        return [u for u in self.DROIDS if self.find(u) and self.ub(u, 1) and self.ub(u, 19) == 152]

    def others(self, u):
        return {self.find(v) for v in range(200, 255) if v != u and self.find(v)}

    def step(self, u, n):
        p = self.find(u)
        if not self.order(KEY[(n[0] - p[0], n[1] - p[1])]):
            return False
        return self.find(u) == n

    def shoot(self, u):
        """All the shooting a human can do now. Returns True if somebody is still in sight."""
        for _ in range(40):
            if self.g.reg[24] != self.UNITLOOP:
                return False
            p = self.find(u)
            fs = self.foes(p)
            if not fs:
                return False
            ap = self.ub(u, 7)
            if self.ub(u, 19) not in self.GUNS or not self.ub(u, 1):
                if self.ub(u, 19) in self.GUNS and self.slot(u, (self.ob(self.ub(u, 19), 5),)) and ap >= (self.ub(u, 6) + 1) // 2:
                    if not self.order('L'):
                        return True
                    if self.ub(u, 1):
                        continue
                k = self.slot(u, self.GUNS, True)
                if not k:
                    return True
                self.use(k)
                if self.g.reg[24] != self.UNITLOOP or self.ub(u, 7) == ap:
                    return True
                continue
            if ap < self.snap(u):
                return True
            n, v, q = fs[0]
            k = self.fire(q, '2', 12, lambda: self.cell(*q) != v)
            self.shots += k
            if not k:
                return True
        return True

    def human(self, u, move=True):
        if not self.choose(u):
            return
        p = self.find(u)
        if p in NEXT and self.cell(*ISAAC) == 114:
            self.breakit(u)
        if self.g.reg[24] == self.UNITLOOP and self.ub(u, 19) == 0:
            k = self.slot(u, self.GUNS, True) or self.slot(u, (153,))
            if k:
                self.use(k)
        seen = self.shoot(u)
        while move and not seen and self.g.reg[24] == self.UNITLOOP:
            p = self.find(u)
            if p in NEXT:
                self.breakit(u)
                break
            # reload in a quiet moment
            if self.ub(u, 19) in self.GUNS and not self.ub(u, 1) and self.slot(u, (self.ob(self.ub(u, 19), 5),)) and self.ub(u, 7) >= (self.ub(u, 6) + 1) // 2:
                if not self.order('L'):
                    break
                continue
            if self.dist.get(p, 999) < self.last - self.lead and max(abs(p[0] - 13), abs(p[1] - 38)) > 5:
                break
            bay = 38 <= p[0] <= 42 and 51 <= p[1] <= 59 and self.torches()
            r = self.route(p, NEXT, 0, lambda t: 20 if t == 30 else ((30 if self.torches() else 400) if t == 40 else None), self.others(u))
            if not r:
                break
            path, grid = r[1], r[2]
            door = next((i for i, q in enumerate(path) if grid[q][1]), None)
            if door == 0:
                if not self.cut(u, path[0], grid[path[0]][1]):
                    break
                continue
            if door is not None and door <= 3 and self.waits(u, path[door], grid[path[door]][1]):
                if p in LANE and self.cell(37, 56) in SHUT:
                    free = [q for q in ((p[0] + i, p[1] + j) for i in (-1, 0, 1) for j in (-1, 0, 1)) if q not in LANE and grid.get(q) and not grid[q][1] and self.cell(*q) < 200]
                    if free and self.step(u, max(free)):
                        continue
                break
            if bay and p[0] >= 38 and path[0][0] < 38 and self.cell(37, 56) in SHUT:
                break
            n = path[0]
            cost = grid[n][0] + (n[0] != p[0] and n[1] != p[1])
            spare = self.snap(u) if self.ub(u, 1) and self.ub(u, 19) in self.GUNS else 0
            near = max(abs(p[0] - 13), abs(p[1] - 38)) <= 6
            if self.ub(u, 7) < cost + (0 if near else min(spare, 6)):
                break
            if not self.step(u, n):
                break
            seen = self.shoot(u)
        self.watch(u)
        self.leave()

    def watch(self, u):
        """Opportunity fire (U in fire mode) towards the nearest Operative, up to five cells out."""
        if self.g.reg[24] != self.UNITLOOP or self.ub(u, 19) not in self.GUNS or not self.ub(u, 1) or self.ub(u, 7) < self.snap(u):
            return
        p = self.find(u)
        ops = sorted((max(abs(q[0] - p[0]), abs(q[1] - p[1])), q) for _, q in self.enemies())
        if not ops or ops[0][0] > 14:
            return
        q = ops[0][1]
        n = max(abs(q[0] - p[0]), abs(q[1] - p[1]))
        k = min(5, n)
        t = (p[0] + round((q[0] - p[0]) * k / n), p[1] + round((q[1] - p[1]) * k / n))
        self.tap('F', self.KEY_UNIT)
        if self.go(self.FIRELOOP, self.UNITLOOP, self.MENU) != self.FIRELOOP:
            return
        r, c = t[0] - self.m[self.WINDOW], t[1] - self.m[self.WINDOW + 1]
        if t != p and 0 <= r <= 10 and 0 <= c <= 10:
            self.m[self.CURSOR], self.m[self.CURSOR + 1] = r * 16 + 8, c * 16 + 8
            self.tap('U', self.KEY_FIRE)
        else:
            self.tap('K', self.KEY_FIRE)
        self.go(self.UNITLOOP, self.MENU)

    def waits(self, u, door, tough):
        """Stand back from a shut door that a torch will open."""
        if tough == 30 and self.slot(u, (153,)):
            return False
        return bool(self.torches()) or not self.slot(u, (153,))

    def cut(self, u, door, tough):
        if self.waits(u, door, tough) or not self.slot(u, (153,)):
            return False
        if self.ub(u, 19) != 153:
            ap = self.ub(u, 7)
            self.use(self.slot(u, (153,)))
            if self.g.reg[24] != self.UNITLOOP or self.ub(u, 19) != 153:
                return False
        p = self.find(u)
        ap = self.ub(u, 7)
        self.order(KEY[(door[0] - p[0], door[1] - p[1])])
        return self.g.reg[24] == self.UNITLOOP and self.ub(u, 7) != ap

    def breakit(self, u):
        p = self.find(u)
        if self.slot(u, (153,)) and self.ub(u, 19) != 153:
            self.use(self.slot(u, (153,)))
        while self.g.reg[24] == self.UNITLOOP and self.cell(*ISAAC) == 114:
            ap = self.ub(u, 7)
            if self.ub(u, 19) == 153:
                self.order(KEY[(13 - p[0], 38 - p[1])])
            elif self.ub(u, 19) in self.GUNS and self.ub(u, 1):
                self.fire(ISAAC, '2')
            else:
                return
            if self.ub(u, 7) == ap:
                return

    def droid(self, u, squad):
        """Open the next shut door on the way if the squad is near; never wander off alone."""
        if not self.ub(u, 1) or not self.find(u):
            return
        p = self.find(u)
        r = self.route(p, NEXT, 1, lambda t: 20 if t in (30, 40) else None, {q for q in self.others(u)})
        if not r:
            return
        door = next((q for q in r[1] if r[2][q][1]), None)
        if door is None:
            return
        mates = [q for q in (self.find(v) for v in self.raiders() if v not in self.DROIDS) if q and max(abs(q[0] - p[0]), abs(q[1] - p[1])) <= 7]
        landing = p[1] <= 9 or 38 <= p[0] <= 42 and 51 <= p[1] <= 59 or p[0] == 36
        if not landing and self.last - self.dist.get(p, 0) > self.lead + 25:
            return
        if len(mates) < (0 if landing else 2) or r[2][door][1] == 30 and sum(1 for v in squad if self.find(v) and self.slot(v, (153,))) >= 2:
            return
        if self.foes(p, 8) and not landing:
            return
        if not self.choose(u):
            return
        while self.g.reg[24] == self.UNITLOOP and self.cell(*door) in SHUT:
            p = self.find(u)
            if self.reach(p, door):
                if self.ub(u, 7) < 10 or not self.ub(u, 1) or not self.fire(door, '2'):
                    break
                continue
            goals = {(door[0] + i, door[1] + j) for i in range(-2, 3) for j in range(-2, 3)}
            goals = {q for q in goals if 0 <= q[0] < 50 and 0 <= q[1] < 80 and self.reach(q, door) and self.cell(*q) < 200}
            r = self.route(p, goals, 1, lambda t: None, self.others(u))
            if not r or not r[1]:
                break
            n = r[1][0]
            if self.ub(u, 7) < r[2][n][0] + (n[0] != p[0] and n[1] != p[1]) or not self.step(u, n) or self.foes(self.find(u), 8):
                break
        self.leave()

    def reach(self, a, b):
        dr, dc = abs(a[0] - b[0]), abs(a[1] - b[1])
        if not ((dr == 0 or dc == 0) and 0 < dr + dc <= 2 or (dr, dc) == (1, 1)):
            return False
        if dr + dc == 1 or (dr, dc) == (1, 1):
            return True
        mid = ((a[0] + b[0]) // 2, (a[1] + b[1]) // 2)
        return self.cell(*mid) < 200 and self.open_view(self.ground(*mid)[0])

    def play_turn(self):
        people = [u for u in self.raiders() if u not in self.DROIDS]
        self.dist = self.field()
        far = sorted(self.dist.get(self.find(u), 0) for u in people)
        self.last = far[-1] if far else 0
        rank = lambda u: (0 if self.slot(u, (154,)) else 1, u)
        people.sort(key=rank)
        for u in people:
            if self.find(u) and self.foes(self.find(u)):
                self.human(u, move=False)
        for name, squad in self.SQUADS.items():
            for u in squad:
                if u in self.DROIDS and self.find(u):
                    self.droid(u, squad)
        dist = lambda u: abs(self.find(u)[0] - 13) + abs(self.find(u)[1] - 38)
        for u in sorted((u for u in people if self.find(u)), key=dist):
            if self.find(u):
                self.human(u)


class Rush(General):
    """Droid 209 opens the bottom-left airlock from outside and steps into its inner doorway (42,12), which lies in zone 1. The AI groups 3 and 4 have a weight for that zone and walk there; groups 1,
    2 and 5 have none, but group 1 starts in the west anyway. When it is hurt, or after 9 turns, the droid steps back into the airlock, outside every zone; nobody then has a Raider to head for, and
    the Operatives stand still where they are. Meanwhile everybody else has walked round the outside of the base and stands in and in front of the bottom middle airlock, outside every zone, with
    droid 219 in front and the fastest behind it. The droid walks straight to (13,47) and blasts the security door; the runners follow without stopping to shoot; the others engage whoever comes.
    The droids in the left and top-left airlocks (zones 3 and 6) step in when the rush starts, and droid 209 again two turns later, to keep as many as possible in the west."""
    BAIT = {214: ((7, 5), {(7, 3)}, (7, 9), {(7, 7)}, [(7, 9)], [(9, 7), (9, 6), (8, 6), (9, 8)]),
            208: ((28, 3), {(28, 1), (28, 2)}, (28, 10), {(28, 8)}, [(28, 10)], [(30, 8), (31, 8), (30, 7)]),
            209: ((42, 10), {(42, 9), (42, 8)}, (42, 12), {(42, 11)}, [(42, 12)], [(42, 11)])}
    LURER = 209
    LURE = 9             # turns at most to wait for the Operatives to come west
    SAFE = 22            # the bait steps back when it has less constitution than this
    REACH = 8            # during the rush nobody shoots further than this
    RUNNERS = (218, 217, 200, 205, 213, 204)
    QUEUE = [(37, 56), (38, 55), (38, 56), (38, 57), (39, 56), (39, 55), (39, 57), (40, 56), (40, 55), (40, 57), (41, 56), (41, 55), (41, 57)]

    def __init__(self, level, seed):
        super().__init__(level, seed)
        rects = aimodel.rects_of(self.m)
        self.zoned = {(r, c) for r in range(50) for c in range(80) if aimodel.zone_of(rects, r, c) != 255}
        self.phase, self.t0 = 'gather', None

    # -- walking ----------------------------------------------------------
    def walk(self, u, goals, forbid=(), keep=0, shoot=True, cls=0):
        """Towards the goals step by step, shooting at whoever comes into sight. True when there."""
        while self.g.reg[24] == self.UNITLOOP:
            if shoot and self.shoot(u):
                return False
            if self.g.reg[24] != self.UNITLOOP:
                return False
            p = self.find(u)
            if p in goals:
                return True
            mates = self.others(u)
            r = self.route(p, goals - mates, cls, lambda t: None, set(forbid) | mates)
            free = self.route(p, goals, cls, lambda t: None, forbid)
            if free and (not r or r[0] > free[0] + 12):                       # somebody is in the way: queue behind him, no long way round
                r = free
                if not r[1] or self.cell(*r[1][0]) >= 200:
                    return False
            if not r:
                return False
            n = r[1][0]
            if self.ub(u, 7) < r[2][n][0] + (n[0] != p[0] and n[1] != p[1]) + keep:
                return False
            if not self.step(u, n):
                return False
        return False

    def arm(self, u):
        """Best loaded gun in hand; reload an empty one when the clip is there."""
        if self.g.reg[24] != self.UNITLOOP:
            return
        if self.ub(u, 19) in self.GUNS and self.ub(u, 1):
            return
        if self.ub(u, 19) in self.GUNS and self.slot(u, (self.ob(self.ub(u, 19), 5),)) and self.ub(u, 7) >= (self.ub(u, 6) + 1) // 2:
            self.order('L')
            return
        k = self.slot(u, self.GUNS, True)
        if k:
            self.use(k)
        elif self.slot(u, (153,)) and self.ub(u, 19) != 153:
            self.use(self.slot(u, (153,)))

    def people(self):
        return [u for u in range(200, 220) if u not in DROIDS and self.find(u)]

    # -- the bait and the way in -------------------------------------------------
    def bait_doors(self):
        """Open both doors of each bait's airlock and wait inside it, outside every zone."""
        ready = True
        for u, (d1, s1, d2, s2, post, back) in self.BAIT.items():
            if not self.find(u) or not self.ub(u, 1):
                continue
            for d, s in ((d1, s1), (d2, s2)):
                if self.cell(*d) in SHUT and self.ub(u, 7) and self.choose(u):
                    if self.walk(u, s, self.zoned, shoot=False, cls=1):
                        while self.g.reg[24] == self.UNITLOOP and self.cell(*d) in SHUT and self.ub(u, 1) and self.ub(u, 7) >= 10:
                            if not self.fire(d, '2'):
                                break
                    self.leave()
            if self.cell(*d2) in SHUT:
                ready = False
        return ready

    def bait_step(self, u, goals):
        goals = {q for q in goals if self.cell(*q) < 200 or q == self.find(u)}
        if self.find(u) and self.find(u) not in goals and goals and self.choose(u):
            self.walk(u, goals, shoot=False, cls=1)
            self.leave()

    def lure(self):
        """One turn of the bait. True when it is time for the strike."""
        u = self.LURER
        if not self.find(u) or self.cell(*self.BAIT[u][2]) in SHUT:
            return True
        if self.ub(u, 9) < self.SAFE or self.turn() >= self.t0 + self.LURE:
            self.bait_step(u, self.BAIT[u][5])
            return True
        self.bait_step(u, self.BAIT[u][4])
        return False

    def gather(self):
        there = True
        for u in self.raiders():
            if u in self.BAIT or self.find(u) in CAMP:
                continue
            if self.choose(u):
                if u not in DROIDS:
                    self.arm(u)
                if not self.walk(u, CAMP, self.zoned | LANE, shoot=u not in DROIDS, cls=1 if u in DROIDS else 0):
                    there = False
                self.leave()
            else:
                there = False
        return there

    def blast(self, door, stands):
        """The droids open a door from one of the cells named."""
        for u in sorted((u for u in self.torches() if u not in self.BAIT), key=lambda u: sum(abs(a - b) for a, b in zip(self.find(u), door)))[:1]:
            if not self.choose(u):
                continue
            if self.walk(u, stands, shoot=False, cls=1):
                while self.g.reg[24] == self.UNITLOOP and self.cell(*door) in SHUT and self.ub(u, 1) and self.ub(u, 7) >= 10:
                    if not self.fire(door, '2'):
                        break
            self.leave()
            if self.find(u) in stands:
                return self.cell(*door) not in SHUT
        return self.cell(*door) not in SHUT

    def open_airlock(self):
        if self.cell(37, 56) in SHUT and not self.blast((37, 56), {(38, 56)}):
            return False
        return self.blast((35, 56), {(37, 56), (36, 56)})

    # -- the rush ------------------------------------------------------------
    def foes(self, p, reach=30):
        return super().foes(p, min(reach, self.REACH) if self.phase == 'strike' else reach)

    def form_up(self):
        """While the bait works: the droid in the airlock, the runners first in the queue."""
        d = next(iter(self.torches_party()), None)
        order = [u for u in self.RUNNERS if self.find(u)] + [u for u in (206, 201, 202, 203, 207, 212, 216) if self.find(u)]
        if d and self.find(d) != (36, 56) and self.choose(d):
            self.walk(d, {(36, 56)}, shoot=False, cls=1)
            self.leave()
        for u, q in zip(order, self.QUEUE):
            if self.find(u) != q and self.cell(*q) < 200 and self.choose(u):
                self.arm(u)
                self.walk(u, {q}, self.zoned, shoot=False)
                self.leave()

    def droid_run(self, d):
        """A combat droid with a shot left can break the computer itself: it walks there and fires its torch at it."""
        if not self.find(d) or not self.ub(d, 1) or not self.choose(d):
            return
        spots = {(r, c) for r in range(11, 16) for c in range(36, 41) if self.reach((r, c), ISAAC) and self.costs(1).get((r, c)) and not self.costs(1)[(r, c)][1]}
        if self.walk(d, spots, shoot=False, cls=1):
            while self.g.reg[24] == self.UNITLOOP and self.cell(*ISAAC) == 114 and self.ub(d, 1) and self.ub(d, 7) >= 10:
                if not self.fire(ISAAC, '2'):
                    break
        self.leave()

    def torches_party(self):
        return [u for u in self.torches() if u not in self.BAIT]

    def run(self, u):
        """A runner: along the shortest way; shoots only at somebody standing in it."""
        while self.g.reg[24] == self.UNITLOOP:
            p = self.find(u)
            if p in NEXT:
                self.breakit(u)
                return
            if self.cell(*SEC) in SHUT:
                goals = {(r, c) for r in (13, 14, 15, 16, 17) for c in (45, 46, 47, 48, 49)} - {(13, 47), (13, 48), (14, 47)}
            else:
                goals = NEXT
            if p in goals:
                return
            mates = self.others(u)
            r = self.route(p, goals - mates, 0, lambda t: None, mates)
            free = self.route(p, goals, 0, lambda t: None)
            if free and (not r or r[0] > free[0] + 8):
                r = free
            if not r or not r[1]:
                return
            n = r[1][0]
            v = self.cell(*n)
            if v >= 220:
                k = self.fire(n, '2', 4, lambda: self.cell(*n) != v) if self.ub(u, 19) in self.GUNS and self.ub(u, 1) else 0
                self.shots += k
                if not k or self.cell(*n) == v:
                    return
                continue
            if v >= 200 or self.ub(u, 7) < r[2][n][0] + (n[0] != p[0] and n[1] != p[1]) or not self.step(u, n):
                return

    def strike(self):
        d = next(iter(self.torches_party()), None)
        if self.cell(*SEC) in SHUT:
            if not d:
                self.notes.setdefault('no torch left', self.turn())
            self.blast(SEC, {(13, 47), (13, 48), (13, 49)})
        if self.cell(*SEC) not in SHUT:
            self.notes.setdefault('door open', self.turn())
        people = self.people()
        for u in DROIDS:
            if self.cell(*SEC) not in SHUT and self.find(u) and self.ub(u, 1) and (u not in self.BAIT or not people):
                self.droid_run(u)
                if self.cell(*ISAAC) != 114:
                    return
            elif not people and self.find(u) and self.choose(u):              # nobody left who can win: into the enemy, to finish the game
                self.walk(u, {q for _, q in self.operatives()} | {(28, 45)}, shoot=False, cls=1)
                self.leave()
            elif self.find(u) in ((13, 47), (13, 48), (13, 49)) and self.cell(*SEC) not in SHUT and self.choose(u):
                self.walk(u, {(13, 45), (13, 44), (13, 51)}, shoot=False, cls=1)
                self.leave()
        self.dist = self.field()
        folk = sorted(self.people(), key=lambda u: self.dist.get(self.find(u), 999))
        left = [u for u in folk if u in self.RUNNERS] or folk
        for u in folk:                                              # the gunners who already see somebody shoot first
            if u not in left and self.find(u) and self.foes(self.find(u)) and self.choose(u):
                self.arm(u)
                self.shoot(u)
                self.leave()
        for u in left:
            if self.find(u) and self.choose(u):
                if self.ub(u, 19) == 0 or self.ub(u, 19) in self.GUNS and not self.ub(u, 1):
                    self.arm(u)
                self.run(u)
                if self.cell(*ISAAC) != 114:
                    self.notes['broken by'] = u
                    self.leave()
                    return
                if self.g.reg[24] == self.UNITLOOP:
                    self.shoot(u)
                self.leave()
        for u in folk:
            if u in left or not self.find(u) or not self.choose(u):
                continue
            self.arm(u)
            ops = [q for v, q in self.operatives() if v in EAST and self.foe_near(q)]
            goals = set(ops) and {(q[0] + i, q[1] + j) for q in ops for i in range(-3, 4) for j in range(-3, 4)} or {(27, 53), (27, 52), (26, 52), (26, 53), (27, 57), (28, 52)}
            goals = {q for q in goals if 0 <= q[0] < 50 and 0 <= q[1] < 80 and self.cell(*q) < 200}
            self.walk(u, goals, keep=self.snap(u) if self.ub(u, 19) in self.GUNS else 0)
            self.watch(u)
            self.leave()

    def foe_near(self, q):
        return 20 <= q[0] <= 34 and 41 <= q[1] <= 62

    def play_turn(self):
        t = self.turn()
        if self.phase == 'bait':
            self.form_up()
        if self.phase == 'gather':
            a, b = self.bait_doors(), self.gather()
            if a and b or t >= 30:
                self.phase = 'airlock'
                self.notes['gathered'] = (t, len(self.raiders()))
        elif self.phase == 'airlock':
            if self.open_airlock():
                self.phase, self.t0 = 'bait', t
                self.notes['airlock open'] = t
        if self.phase == 'bait' and self.lure():
            self.phase, self.t1 = 'strike', t
            self.notes['rush'] = (t, len(self.raiders()), len(self.operatives()), sum(1 for _, q in self.operatives() if q[1] <= 30))
        if self.phase == 'strike':
            for u in self.BAIT:
                if u != self.LURER or t > self.t1 + 1:
                    self.bait_step(u, self.BAIT[u][4])
        if self.phase == 'strike':
            self.strike()


class Dash(Rush):
    """The race from the first turn: droid 219 opens the way for the humans who land with it (Rita Rumpole, Don Caloni, Slarty Bartfast); everybody else goes into the base in the west at once, to
    keep the Operatives there busy. Nobody waits for anybody."""
    RUNNERS = (218, 217, 216)
    EVERY = 14

    def __init__(self, level, seed):
        super().__init__(level, seed)
        self.phase = 'dash'

    def approach(self, u):
        """Humans while an airlock door is still shut: as near as possible without standing in the droid's way."""
        p = self.find(u)
        spots = [(38, 55), (38, 57), (39, 55), (39, 57)]
        free = [q for q in spots if self.cell(*q) < 200]
        if p not in spots and free:
            self.walk(u, {free[0]}, {(38, 56), (39, 56)}, shoot=False)

    def danger(self, q):
        """How exposed a cell is: Operatives with a clear line count in full, the others a little, near ones more."""
        x = 0
        for v, o in self.operatives():
            n = max(abs(o[0] - q[0]), abs(o[1] - q[1]))
            if n <= 24:
                x += (1 if n <= 14 and self.clear_line(q, o) else 0.25) / (3 + n)
        return x

    def hurry(self, u, door_turn):
        """A runner goes no further than it must to reach the computer on the turn after the door falls (or as soon after that as it can), and stops in the least exposed cell it can find."""
        p, ap, t, full = self.find(u), self.ub(u, 7), self.turn(), self.ub(u, 6)
        blow = 8 * full // 40 if self.slot(u, (153,)) else 8 * full // 16
        need = self.far.get(p, 999)
        w = max(door_turn + 1, t)
        while need > ap + full * (w - t) - blow:
            w += 1
        self.notes[f'{u} aims at'] = w
        if w == t or need <= ap - blow:
            return self.run(u)
        limit = full * (w - t) - blow
        g, taken = self.costs(0), self.others(u)
        q, best = [(0, p)], {}
        while q:
            d, c = heapq.heappop(q)
            if c in best or d > ap:
                continue
            best[c] = d
            for i in (-1, 0, 1):
                for j in (-1, 0, 1):
                    n = (c[0] + i, c[1] + j)
                    if n not in best and g.get(n) and not g[n][1] and n not in taken:
                        heapq.heappush(q, (d + g[n][0] + (1 if i and j else 0), n))
        keep = {(13, 47), (13, 48), (13, 49)}
        good = [c for c in best if self.far.get(c, 999) <= limit and c not in keep] or [min(best, key=lambda c: self.far.get(c, 999))]
        goal = min(good, key=lambda c: (round(self.danger(c), 3), self.far.get(c, 999)))
        self.walk(u, {goal}, shoot=False)

    def play_turn(self):
        if self.turn() > self.EVERY:
            self.over = 'given up'
            raise GameOver
        d = 219 if self.find(219) and self.ub(219, 1) else None
        shut = [q for q in ((37, 56), (35, 56), SEC) if self.cell(*q) in SHUT]
        if shut and not d:
            self.over = 'no torch'
            raise GameOver
        runners = [u for u in self.RUNNERS if self.find(u)]
        if not runners and not (d and self.ub(d, 1) > len(shut)):
            self.over = 'no runner'
            raise GameOver
        stands = {(37, 56): {(38, 56)}, (35, 56): {(37, 56), (36, 56)}, SEC: {(13, 47), (13, 48), (13, 49)}}
        if d and self.choose(d):                      # as far as its action points go
            while shut and self.g.reg[24] == self.UNITLOOP:
                q = shut[0]
                if not self.walk(d, stands[q], shoot=False, cls=1):
                    break
                while self.g.reg[24] == self.UNITLOOP and self.cell(*q) in SHUT and self.ub(d, 1) and self.ub(d, 7) >= 10:
                    if not self.fire(q, '2'):
                        break
                if self.cell(*q) in SHUT:
                    break
                self.notes[f'{q} open'] = self.turn()
                shut.pop(0)
            if not shut and self.g.reg[24] == self.UNITLOOP and not self.ub(d, 1):
                self.walk(d, {(13, 45), (13, 44), (13, 51)}, shoot=False, cls=1)
            self.leave()
            if not shut and self.find(d) and self.ub(d, 1):
                self.droid_run(d)
                if self.cell(*ISAAC) != 114:
                    self.notes['broken by'] = d
                    return
        self.far = self.field({30: 1, 40: 1})
        door_turn = self.turn()
        if shut:
            r = self.route(self.find(d), {(13, 47)}, 1, lambda t: 0 if t == 40 else None) if d and self.find(d) else None
            door_turn += max(1, -(-(r[0] + 10 * len(shut)) // 20)) if r else 9
        for u in sorted(runners, key=lambda u: self.far.get(self.find(u), 999)):
            if not self.choose(u):
                continue
            if self.ub(u, 19) == 0:
                self.arm(u)
            if self.cell(35, 56) in SHUT:
                self.approach(u)
            else:
                self.hurry(u, door_turn)
                if self.cell(*ISAAC) != 114:
                    self.notes['broken by'] = u
                    self.leave()
                    return
                if self.g.reg[24] == self.UNITLOOP and not shut:
                    self.shoot(u)
            self.leave()
        self.west()

    def west(self):
        self.bait_doors()
        for u in self.BAIT:
            if self.find(u) and self.cell(*self.BAIT[u][2]) not in SHUT:
                self.bait_step(u, self.BAIT[u][4])


PLANS = {'straight on': General, 'bait and rush': Rush, 'dash': Dash}


def game(a, watch=None):
    """(plan, level, seed) -> a result dictionary. watch(commander, turn) is called after the orders of every turn."""
    plan, level, seed = a
    c = PLANS[plan](level, seed)
    hist, arrived = [], None
    try:
        while True:
            t = c.turn()
            c.play_turn()
            hist.append((t, len(c.raiders()), len(c.operatives())))
            if watch:
                watch(c, t)
            c.end_turn()
    except GameOver:
        end = c.over
        if watch:
            watch(c, c.turn())
    except Hang as e:
        end = f'hang: {e}'
    return dict(plan=plan, level=level, seed=seed, end=end, turn=c.turn(), raiders=len(c.raiders()), operatives=len(c.operatives()), keys=c.keys, shots=c.shots, notes=c.notes, hist=hist)


def play_all(jobs, store, player=game):
    """Play many games on two processors. Each result is added to a file in work/ as soon as the game is over, and games already in the file are not played again."""
    path = os.path.join(os.path.dirname(HERE), 'work', store)
    done = {}
    if os.path.exists(path):
        for line in open(path):
            try:
                r = json.loads(line)
            except ValueError:
                continue                                # the last line of an interrupted run
            done[(r['plan'], r['level'], r['seed'])] = r
    todo = [j for j in jobs if j not in done]
    if todo:
        with multiprocessing.Pool(2) as pool, open(path, 'a') as f:
            for r in pool.imap_unordered(player, todo, 1):
                f.write(json.dumps(r) + '\n')
                f.flush()
                done[(r['plan'], r['level'], r['seed'])] = r
    return json.loads(json.dumps([done[j] for j in jobs]))
