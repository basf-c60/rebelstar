"""Complete 2 Players games: a script for each side, both giving their orders through the game's own keys (commander2.py). Used by the strategy two_games.
Raiders     advance: everybody walks the cheapest way to the computer and shoots at whoever comes into sight; the combat droids walk ahead and blast the doors, and the computer if a shot is left; a
            Raider who finds a KEY picks it up and uses it;
            race: the same, but combat droid 219 and the humans who land with it do not stop to shoot;
            lasers: the two parties in the south go for the three defence lasers first while the others hold their airlocks, so that the eight late Raiders can land; then everybody advances.
Operatives  stand: nobody walks; everybody shoots at whoever comes into sight and sets opportunity fire;
            guard: Burt opens the armoury with his KEY and three take AUTO-RIFLEs, Stike Vomit fetches the DROID KEY and switches the sleeping droids on, whoever can reach the computer stands round it, and the
            others hunt;
            hunt: everybody walks towards the nearest Raider who can be reached; those without a weapon attack hand to hand."""
from plans import *
from commander2 import Commander2

PISTOL, KEYOBJ, DROIDKEY, RIFLE, CLIP = 149, 171, 165, 150, 170
POSTS = [(12, 37), (14, 39), (14, 37), (12, 39), (8, 41), (9, 43), (14, 31), (10, 38), (15, 40), (12, 41), (8, 35), (15, 36), (11, 36), (11, 43), (14, 35), (10, 40)]
STOREDOOR = (19, 40)
LASERS = {(45, 27): (209, 206, 204, 205, 207), (45, 46): (219, 217, 216), (45, 61): (218, 219)}      # defence laser: who goes for it


class Match(Rush, Commander2):
    GUNS = (154, 146, 150, 147, 149, 148, 151)
    SQUADS = dict(SQUADS, **{'bottom middle': (216, 217, 218, 215, 219, 220, 221, 222, 224, 225)})
    PARTY = (219, 218, 217, 216, 215)

    def __init__(self, raid, guard, seed):
        General.__init__(self, 1, seed)
        self.raid, self.guard = raid, guard
        self.phase, self.zoned = '', set()
        self.post = {}
        self.aimed, self.shots0 = False, 0
        self.stat = dict(melee=0, doors=0, rifles=0, woken=0, reloads=0, oppfire=0)

    def route(self, start, goals, cls, price, avoid=()):
        """The same as Commander.route (cheapest path), looking first in the direction of the goals."""
        g = self.costs(cls)
        goals = {q for q in goals if g.get(q)}
        if not goals:
            return None
        lo_r, hi_r = min(q[0] for q in goals), max(q[0] for q in goals)
        lo_c, hi_c = min(q[1] for q in goals), max(q[1] for q in goals)
        if getattr(self, '_grid', None) is not g:
            self._grid, self._least = g, min(e[0] for e in g.values() if e)
        least = self._least

        def ahead(p):
            return least * max(lo_r - p[0], p[0] - hi_r, lo_c - p[1], p[1] - hi_c, 0)

        q, best, prev, shut = [(ahead(start), start)], {start: 0}, {start: None}, set()
        prices = {}
        while q:
            _, p = heapq.heappop(q)
            if p in shut:
                continue
            shut.add(p)
            d = best[p]
            if p in goals:
                path = [p]
                while prev[path[-1]] is not None:
                    path.append(prev[path[-1]])
                return d, path[::-1][1:], g
            for dr in (-1, 0, 1):
                for dc in (-1, 0, 1):
                    n = (p[0] + dr, p[1] + dc)
                    if n in shut:
                        continue
                    e = g.get(n)
                    if not e or n in avoid:
                        continue
                    cost, tough = e
                    if tough:
                        if tough not in prices:
                            prices[tough] = price(tough)
                        if prices[tough] is None:
                            continue
                        cost += prices[tough]
                    x = d + cost + (1 if dr and dc else 0)
                    if x < best.get(n, 1 << 30):
                        best[n], prev[n] = x, p
                        heapq.heappush(q, (x + ahead(n), n))
        return None

    def costs_from(self, start, cls, goals):
        """{goal: action points} for every goal that can be reached without breaking anything."""
        g, q, best, out = self.costs(cls), [(0, start)], {start: 0}, {}
        shut = set()
        while q and len(out) < len(goals):
            d, p = heapq.heappop(q)
            if p in shut:
                continue
            shut.add(p)
            if p in goals and g.get(p):
                out[p] = d
            for dr in (-1, 0, 1):
                for dc in (-1, 0, 1):
                    n = (p[0] + dr, p[1] + dc)
                    e = g.get(n)
                    if e and not e[1] and n not in shut:
                        x = d + e[0] + (1 if dr and dc else 0)
                        if x < best.get(n, 1 << 30):
                            best[n] = x
                            heapq.heappush(q, (x, n))
        return out

    # -- both sides --------------------------------------------------------------
    def mine(self):
        return self.members(self.side())

    def asleep(self, u):
        """A droid that is switched off (bit 4 of its flags): it cannot be chosen, only woken with the DROID KEY."""
        return bool(self.ub(u, 39) & 16)

    def cls(self, u):
        return self.ub(u, 5)

    def order(self, key):
        if key == 'L':
            self.stat['reloads'] += 1
        return super().order(key)

    def armed(self, u):
        """A loaded gun, or one that can be loaded."""
        held = [(self.ub(u, 21 + 2 * k), self.ub(u, 22 + 2 * k)) for k in range(4)]
        return self.ub(u, 19) in self.GUNS and self.ub(u, 1) > 0 or any(o in self.GUNS and (n or any(self.ob(o, 5) == c for c, _ in held)) for o, n in held)

    def melee(self, u):
        """Attack an enemy in a neighbouring cell for as long as the action points last."""
        for _ in range(12):
            if self.g.reg[24] != self.UNITLOOP or not self.find(u):
                return
            p = self.find(u)
            near = [(self.ub(v, 9), v, q) for v, q in self.enemies() if max(abs(q[0] - p[0]), abs(q[1] - p[1])) == 1]
            if not near:
                return
            _, v, q = min(near)
            ap = self.ub(u, 7)
            self.order(KEY[(q[0] - p[0], q[1] - p[1])])
            if self.ub(u, 7) == ap:
                return
            self.stat['melee'] += 1

    def alert(self, u, reach=99):
        """Opportunity fire towards the nearest enemy."""
        if self.g.reg[24] != self.UNITLOOP or self.ub(u, 19) not in self.GUNS or not self.ub(u, 1) or self.ub(u, 7) < self.snap(u):
            return
        p = self.find(u)
        foes = sorted((max(abs(q[0] - p[0]), abs(q[1] - p[1])), q) for _, q in self.enemies())
        if not foes or foes[0][0] > reach:
            return
        n, q = foes[0]
        k = min(5, n)
        t = (p[0] + round((q[0] - p[0]) * k / n), p[1] + round((q[1] - p[1]) * k / n))
        self.tap('F', self.KEY_UNIT)
        if self.go(self.FIRELOOP, self.UNITLOOP, self.MENU) != self.FIRELOOP:
            return
        r, c = t[0] - self.m[self.WINDOW], t[1] - self.m[self.WINDOW + 1]
        if t != p and 0 <= r <= 10 and 0 <= c <= 10:
            self.m[self.CURSOR], self.m[self.CURSOR + 1] = r * 16 + 8, c * 16 + 8
            self.tap('U', self.KEY_FIRE)
            self.stat['oppfire'] += 1
        else:
            self.tap('K', self.KEY_FIRE)
        self.go(self.UNITLOOP, self.MENU)

    # -- the Raiders -------------------------------------------------------------
    def torch_left(self):
        return any(True for _ in self.torches())

    def door_price(self, u):
        """What a human Raider thinks of a shut door: airlocks can be cut with a sabre, security doors opened with a KEY, everything blasted by a droid with a shot left."""
        torch, sabre = self.torch_left(), self.slot(u, (153,))
        return lambda t: 20 if t == 30 and (sabre or torch) else (25 if t == 40 and torch else None)

    def target(self, u):
        """What this Raider is after: the computer, a defence laser, or nothing (None: hold the position)."""
        if self.raid != 'lasers' or self.phase == 'attack':
            return ISAAC
        up = [q for q in LASERS if self.cell(*q) == 42]
        south = [v for party in LASERS.values() for v in party]
        if not up or self.turn() > 30 or not any(v not in self.DROIDS and self.find(v) for v in south):
            self.notes['attack from'], self.notes['lasers left'] = self.turn(), len(up)
            self.phase = 'attack'
            return ISAAC
        if u not in south:
            return None
        own = [q for q in up if u in LASERS[q]]
        p = self.find(u)
        return own[0] if own else min(up, key=lambda q: max(abs(q[0] - p[0]), abs(q[1] - p[1])))

    def spots(self, u):
        q = self.target(u)
        return NEXT if q == ISAAC else {(q[0] + i, q[1] + j) for i in (-1, 0, 1) for j in (-1, 0, 1) if i or j}

    def smash(self, u):
        """Break what the Raider came for: the LIGHT SABRE if he has one, otherwise snap shots."""
        q = self.target(u)
        if q == ISAAC:
            self.aimed = True
            return self.breakit(u)
        p = self.find(u)
        if self.slot(u, (153,)) and self.ub(u, 19) != 153:
            self.use(self.slot(u, (153,)))
        while self.g.reg[24] == self.UNITLOOP and self.cell(*q) == 42:
            ap = self.ub(u, 7)
            if self.ub(u, 19) == 153:
                self.order(KEY[(q[0] - p[0], q[1] - p[1])])
            elif self.ub(u, 19) in self.GUNS and self.ub(u, 1):
                self.fire(q, '2')
            if self.ub(u, 7) == ap:
                return
        if self.cell(*q) != 42:
            self.notes[f'laser {q} down'] = self.turn()

    def way(self, u, blocked=()):
        """Route to the target for a human, with the doors a KEY opens."""
        NEXT = self.spots(u)
        p, price = self.find(u), self.door_price(u)
        key = self.slot(u, (KEYOBJ,))
        if key:                                     # with a KEY the security doors are ordinary doors
            g = self.costs(0)
            doors = {q: g[q] for q in ((r, c) for r in range(50) for c in range(80)) if self.cell(*q) in (66, 67)}
            for q in doors:
                g[q] = (4, 0)
            try:
                return self.route(p, NEXT, 0, price, blocked), key
            finally:
                g.update(doors)
        return self.route(p, NEXT, 0, price, blocked), key

    def loose_key(self, u):
        if 0 not in [self.ub(u, 21 + 2 * k) for k in range(4)] or any(self.slot(v, (KEYOBJ,)) for v in self.raiders()):
            return None
        for a in range(63900, 64900, 5):
            q = (self.m[a + 1], self.m[a + 2])
            if self.m[a] == KEYOBJ and (self.cell(*q) < 200 or q == self.find(u)):
                r = self.route(self.find(u), {q}, 0, lambda t: None)
                if r and r[0] < 80:
                    return q
        return None

    def aside(self, u):
        """Out of the way of a droid that has to pass."""
        p = self.find(u)
        if self.g.reg[24] != self.UNITLOOP or p not in self.lane:
            return
        g = self.costs(0)
        free = [(p[0] + i, p[1] + j) for i in range(-9, 10) for j in range(-9, 10)]
        free = {q for q in free if g.get(q) and not g[q][1] and q not in self.lane and self.cell(*q) < 200}
        self.walk(u, free, shoot=False)

    def raider(self, u, hasty=False):
        """One human Raider's turn."""
        if not self.choose(u):
            return
        self.arm(u)
        foes = set()
        for _ in range(60 if self.target(u) else 0):
            if self.g.reg[24] != self.UNITLOOP or not self.find(u):
                break
            p = self.find(u)
            if p in self.spots(u):
                if self.target(u) != ISAAC and self.armed(u) and self.shoot(u):
                    break
                self.smash(u)
                break
            if not hasty and self.armed(u):                      # without a round left he goes on with the sabre
                if self.shoot(u):
                    self.melee(u)
                    self.aside(u)
                    break
                if self.g.reg[24] != self.UNITLOOP:
                    break
            q = self.loose_key(u)
            if q:
                if not self.walk(u, {q}, shoot=not hasty) or not self.pick(KEYOBJ):
                    break
                self.stat['keys'] = self.stat.get('keys', 0) + 1
                continue
            foes = {q for _, q in self.enemies()}
            (r, key) = self.way(u, self.others(u) - foes)
            if not r:
                (r, key) = self.way(u)
            if not r or not r[1]:                                # no way in: after the Operatives who can be reached
                goals = {(q[0] + i, q[1] + j) for q in foes for i in (-1, 0, 1) for j in (-1, 0, 1)}
                if self.walk(u, {q for q in goals if 0 <= q[0] < 50 and 0 <= q[1] < 80 and self.cell(*q) < 200}):
                    self.melee(u)
                break
            n, v = r[1][0], self.cell(*r[1][0])
            shut = next((i for i, q in enumerate(r[1]) if r[2][q][1] and self.cell(*q) in SHUT), 99)
            if shut == 0 and v in (66, 67) and key:              # open it with the KEY
                if self.ub(u, 19) != KEYOBJ and not self.use(key):
                    break
                self.order(KEY[(n[0] - p[0], n[1] - p[1])])
                if self.cell(*n) in SHUT:
                    break
                self.stat['keydoors'] = self.stat.get('keydoors', 0) + 1
                self.arm(u)
                if self.g.reg[24] == self.UNITLOOP and self.ub(u, 19) == KEYOBJ:
                    self.use(0)                                  # stepping into the open door with the KEY in use would shut it again
                continue
            if shut == 0:
                if r[2][n][1] == 30 and self.slot(u, (153,)) and self.cut(u, n, 30):
                    self.stat['cut'] = self.stat.get('cut', 0) + (self.cell(*n) not in SHUT)
                    continue
                break
            if shut <= 2 and not (key and self.cell(*r[1][shut]) in (66, 67)) and not (r[2][r[1][shut]][1] == 30 and self.slot(u, (153,))):
                self.aside(u)                                    # room for the droid
                break
            if v >= 200:
                if self.ub(v, 18) == 0:
                    break
                k = self.fire(n, '2', 4, lambda: self.cell(*n) != v) if self.ub(u, 19) in self.GUNS and self.ub(u, 1) else 0
                self.shots += k
                if self.cell(*n) == v:
                    self.melee(u)
                    if self.cell(*n) == v:
                        break
                continue
            if self.ub(u, 7) < r[2][n][0] + (n[0] != p[0] and n[1] != p[1]) or not self.step(u, n):
                break
        if self.g.reg[24] == self.UNITLOOP:
            self.shoot(u)
            self.melee(u)
        self.arm(u)
        self.watch(u)
        self.leave()

    def opener(self, d):
        """Combat droid: walks the cheapest way to the computer, blasts the doors on it, and the computer itself if a shot is left."""
        target = self.target(d)
        if target is None:
            return self.melee(d)
        NEXT = self.spots(d)
        while self.g.reg[24] == self.UNITLOOP:
            p = self.find(d)
            foes = {q for _, q in self.enemies()}
            if not self.ub(d, 1):                                # torch empty: it goes on as a shield, hand to hand
                goals = {(q[0] + i, q[1] + j) for q in foes for i in (-1, 0, 1) for j in (-1, 0, 1)}
                self.melee(d)
                if self.g.reg[24] == self.UNITLOOP and self.walk(d, {q for q in goals if 0 <= q[0] < 50 and 0 <= q[1] < 80 and self.cell(*q) < 200}, shoot=False, cls=1):
                    self.melee(d)
                return
            price = lambda t: 10 if t in (30, 40) else None
            r, free = self.route(p, NEXT, 1, price, self.others(d) - foes), self.route(p, NEXT, 1, price)
            if free and (not r or r[0] > free[0] + 12):          # a friend is in the way: he will step aside in this turn
                r = free
            if not r or not r[1]:
                break
            self.lane |= set(r[1][:8])
            door = next((q for q in r[1] if r[2][q][1]), None)
            if self.reach(p, ISAAC) or p in NEXT:
                break
            if door and self.reach(p, door):
                if self.ub(d, 7) < 10 or not self.fire(door, '2'):
                    return
                self.stat['doors'] += self.cell(*door) not in SHUT
                continue
            n = r[1][0]
            if self.cell(*n) >= 200:
                if self.ub(self.cell(*n), 18) == 0:
                    return
                if not self.reach(p, n) or self.ub(d, 7) < 10 or not self.fire(n, '2'):      # an Operative in the way gets the torch
                    self.melee(d)
                    return
                continue
            if self.ub(d, 7) < r[2][n][0] + (n[0] != p[0] and n[1] != p[1]) or not self.step(d, n):
                return
        while self.g.reg[24] == self.UNITLOOP and self.reach(self.find(d), ISAAC) and self.cell(*ISAAC) == 114 and self.ub(d, 1) and self.ub(d, 7) >= 10:
            self.aimed = True
            if not self.fire(ISAAC, '2'):
                return

    def credit(self, u):
        """Who broke the computer, and whether he meant to."""
        if self.cell(*ISAAC) != 114 and 'broken by' not in self.notes:
            self.notes['broken by'] = u
            self.notes['how'] = 'aimed at it' if self.aimed else ('stray shot' if self.side() == 1 or self.shots > self.shots0 else 'stray shot of opportunity fire')
        self.aimed, self.shots0 = False, self.shots

    def raiders_turn(self):
        party = [u for u in self.PARTY if self.find(u)] if self.raid == 'race' else []
        self.lane = set()
        far = self.field({30: 20, 40: 20})
        folk = sorted(self.raiders(), key=lambda u: (u not in party, u not in self.DROIDS, far.get(self.find(u), 999)))
        for u in folk:
            if self.cell(*ISAAC) != 114:
                return
            if not self.find(u):
                continue
            if u in self.DROIDS:
                if self.choose(u):
                    self.opener(u)
                    self.leave()
            else:
                self.raider(u, hasty=u in party)
            self.credit(u)

    def watch(self, u):
        if self.side() == 0:
            self.alert(u, 14)
        else:
            self.alert(u)

    # -- the Operatives ----------------------------------------------------------
    def fight(self, u):
        """What everybody does first: shoot, and strike at a neighbour."""
        if self.ub(u, 19) in self.GUNS or self.slot(u, self.GUNS, True):
            self.arm(u)
            seen = self.shoot(u)
        else:
            seen = False
        self.melee(u)
        return seen

    def stand(self, u):
        if self.choose(u):
            self.fight(u)
            self.alert(u)
            self.leave()

    def seek(self, u):
        """Towards the nearest Raider who can be reached; shoot at the first sight of one, or strike."""
        goals = {(q[0] + i, q[1] + j) for _, q in self.enemies() for i in (-1, 0, 1) for j in (-1, 0, 1)}
        goals = {q for q in goals if 0 <= q[0] < 50 and 0 <= q[1] < 80 and self.cell(*q) < 200}
        if goals:
            self.walk(u, goals, shoot=bool(self.ub(u, 19) in self.GUNS and self.ub(u, 1)), cls=self.cls(u))
            self.melee(u)

    def hunt(self, u):
        if not self.choose(u):
            return
        self.fight(u)
        if self.g.reg[24] == self.UNITLOOP:
            self.seek(u)
        self.alert(u, 14)
        self.leave()

    def errand(self, u):
        """The armoury and the DROID KEY. True while this one is on an errand."""
        if self.cls(u) != 0 or self.enemy_near(u, 9) or self.turn() > 12:
            return False
        have = [self.ub(u, 21 + 2 * k) for k in range(4)]
        p = self.find(u)
        # the DROID KEY: Stike Vomit
        if DROIDKEY in have:
            sleepers = [v for v in self.mine() if self.asleep(v)]
            if not sleepers:
                return False
            if self.ub(u, 19) != DROIDKEY and not self.use(have.index(DROIDKEY) + 1):
                return True
            beside = {(q[0] + i, q[1] + j): v for v in sleepers for q in [self.find(v)] for i in (-1, 0, 1) for j in (-1, 0, 1)}
            if self.walk(u, {q for q in beside if self.cell(*q) < 200 or q == p}, shoot=False):
                p = self.find(u)
                v = beside[p]
                q = self.find(v)
                self.order(KEY[(q[0] - p[0], q[1] - p[1])])
                self.stat['woken'] += not self.asleep(v)
            return True
        lies = [a for a in range(63900, 64900, 5) if self.m[a] == DROIDKEY]
        if u == 228 and lies and 0 in have:
            q = (self.m[lies[0] + 1], self.m[lies[0] + 2])
            if self.walk(u, {q}, shoot=False):
                self.pick(DROIDKEY)
            return True
        # the armoury: whoever has a KEY opens it, the others near it wait until it is open
        if RIFLE in have:
            k = have.index(RIFLE)
            if self.ub(u, 19) == RIFLE and self.ub(u, 1) or self.ub(u, 22 + 2 * k):
                return False
            if CLIP not in have:
                if 0 not in have:
                    return self.drop(u)
                q = self.where(CLIP, u)
                if q and self.walk(u, {q}, shoot=False):
                    self.pick(CLIP)
                return bool(q)
            if self.ub(u, 19) != RIFLE:
                self.use(k + 1)
            if self.g.reg[24] == self.UNITLOOP and self.ub(u, 19) == RIFLE:
                self.order('L')
            return True
        if u not in (232, 233, 234) or not self.where(RIFLE, u) or not self.where(CLIP, u):
            return False
        if self.cell(*STOREDOOR) in SHUT:
            if KEYOBJ not in have:
                return False
            if self.walk(u, {(19, 41)}, shoot=False):
                if self.ub(u, 19) != KEYOBJ and not self.use(have.index(KEYOBJ) + 1):
                    return True
                if self.order(KEY[(0, -1)]) and self.cell(*STOREDOOR) not in SHUT:
                    self.stat['doors'] += 1
            return True
        if have.count(0) < 1:
            return self.drop(u)
        q = self.where(RIFLE, u)
        if self.walk(u, {q}, shoot=False) and self.pick(RIFLE):
            self.stat['rifles'] += 1
        return True

    def where(self, code, u):
        lies = [(self.m[a + 1], self.m[a + 2]) for a in range(63900, 64900, 5) if self.m[a] == code and 17 <= self.m[a + 1] <= 19]
        lies = [q for q in lies if self.cell(*q) < 200 or q == self.find(u)]
        return lies[0] if lies else None

    def drop(self, u):
        """Make room: put the PISTOL (or whatever is in use) down."""
        k = self.slot(u, (PISTOL,)) or 1
        if self.ub(u, 19) != self.ub(u, 21 + 2 * (k - 1)):
            self.use(k)
        if self.g.reg[24] == self.UNITLOOP:
            self.order('M')
        return True

    def enemy_near(self, u, reach):
        p = self.find(u)
        return any(max(abs(q[0] - p[0]), abs(q[1] - p[1])) <= reach and self.clear_line(p, q) for _, q in self.enemies())

    def guards(self):
        """Posts round the computer, each to the nearest one without a post, the best first."""
        folk = [u for u in self.mine() if self.cls(u) in (0, 1) and not self.asleep(u)]
        self.post = {u: q for u, q in self.post.items() if u in folk}
        if set(POSTS) <= set(self.post.values()) or len(self.post) == len(folk):
            return
        far = {u: self.costs_from(self.find(u), self.cls(u), set(POSTS)) for u in folk if u not in self.post}
        for q in POSTS:
            if q in self.post.values():
                continue
            free = [u for u in folk if u not in self.post]
            best = None
            for u in free:
                if q in far[u] and (best is None or far[u][q] < best[0]):
                    best = (far[u][q], u)
            if best:
                self.post[best[1]] = q

    def stand_guard(self, u):
        if not self.choose(u):
            return
        seen = self.fight(u)
        if not seen and self.g.reg[24] == self.UNITLOOP and not self.errand(u) and self.g.reg[24] == self.UNITLOOP:
            self.arm(u)
            if u in self.post:
                self.walk(u, {self.post[u]}, cls=self.cls(u))
            elif self.g.reg[24] == self.UNITLOOP:
                self.seek(u)
        if self.g.reg[24] == self.UNITLOOP:
            self.arm(u)
        self.alert(u)
        self.leave()

    def operatives_turn(self):
        if self.guard == 'guard':
            self.guards()
        near = lambda u: min((max(abs(q[0] - p[0]), abs(q[1] - p[1])) for p in [self.find(u)] for _, q in self.enemies()), default=0)
        for u in sorted(self.mine(), key=near):
            if self.find(u) and not self.asleep(u):
                {'stand': self.stand, 'hunt': self.hunt, 'guard': self.stand_guard}[self.guard](u)
                self.credit(u)

    def play_turn(self):
        if self.side() == 0:
            self.raiders_turn()
        else:
            self.operatives_turn()


def match(a, watch=None):
    """(raid, guard, seed) -> a result dictionary. watch(match, turn, side) is called after the orders of each side."""
    raid, guard, seed = a
    c = Match(raid, guard, seed)
    hist, landed = [], {}
    first = (len(c.raiders()), len(c.operatives()))
    late = [u for u in range(200, 255) if not c.find(u)]
    try:
        while True:
            t, s = c.turn(), c.side()
            for u in late:
                if u not in landed and c.find(u):
                    landed[u] = t
            c.play_turn()
            if s == 1:
                hist.append((t, len(c.raiders()), len(c.operatives())))
            if watch:
                watch(c, t, s)
            c.end_turn()
    except GameOver:
        end = c.over
        if watch:
            watch(c, c.turn(), c.side())
    except Hang as e:
        end = f'hang: {e}'
    return dict(plan=raid, level=guard, seed=seed, end=end, turn=c.turn(), side=c.side(), first=first, raiders=len(c.raiders()), operatives=len(c.operatives()), computer=c.cell(*ISAAC) == 114, keys=c.keys,
                shots=c.shots, stat=c.stat, notes=c.notes, landed=landed, hist=hist)
