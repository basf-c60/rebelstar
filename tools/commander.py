"""Plays the Raiders in the 1 Player game through the game's own keyboard routines, from the level menu to the end of the game. Used by the strategies fast_win and full_games.
Keys are given one at a time, exactly when the game polls the keyboard. The only things set directly are the positions of the two cursors (the map cursor when choosing a unit, the
fire cursor when aiming), which a player would move with the direction keys; everything else (moves, shots, melee, ending the turn) goes through the keys."""
import os, sys, heapq, random
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'strategies'))
from drive import Driver, call
from sim import Game, FRAME

MENU, UNITLOOP, FIRELOOP, LOSE, WIN = 30646, 38483, 39240, 30047, 30078
KEY = {(-1, -1): 'Q', (-1, 0): 'W', (-1, 1): 'E', (0, -1): 'A', (0, 1): 'D', (1, -1): 'Z', (1, 0): 'X', (1, 1): 'C'}
ISAAC = (13, 38)
HANG = 3000
UNITS_ALIKE = bytes(min(b, 200) for b in range(256))


class GameOver(Exception):
    pass


class Hang(Exception):
    pass


class Commander(Driver):
    # where the game is: the loops, the reads of the keyboard and the variables (Commander2 has the addresses of the 2 Players tape)
    MENU, UNITLOOP, FIRELOOP, LOSE, WIN = MENU, UNITLOOP, FIRELOOP, LOSE, WIN
    KEY_MENU, KEY_UNIT, KEY_FIRE, KEY_USE, KEY_SLOT = 30649, 38486, 39243, 36806, 36930
    WINDOW, CURSOR, DRAWMAP, TURN = 33464, 34014, 33852, 30645

    def __init__(self, level, seed):
        self.rnd = random.Random(seed)
        self.g = Game()
        self.m = self.g.mem
        self.keys = 0
        self.log = []
        # the level menu; the wait before the key and the frame counter make each game different
        self.g.frames(60 + self.rnd.randrange(200))
        self.m[23672] = self.rnd.randrange(256)
        for _ in range(60):
            self.g.tracer.down = {str(level)}
            self.g.frames(5)
            self.g.tracer.down = set()
            if self.g.run_until(self.MENU, 60):
                break
        else:
            raise Hang('menu')
        self.over = None

    # --- keys ----------------------------------------------------------------
    def go(self, *stops, limit=HANG):
        """Run until the program counter is at one of the stops (checked in turn, a quarter of a frame at a time)."""
        g = self.g
        ex = g.exec_map
        for s in stops + (self.LOSE, self.WIN):
            ex.discard(s)
        for _ in range(limit * 4):
            if g.run_tstates(FRAME // 4, stops[0]) == 3:
                return stops[0]
            for s in stops[1:]:
                if s in ex:
                    if g.run_until(s, 200):
                        return s
            if self.LOSE in ex or self.WIN in ex:
                self.over = 'win' if self.WIN in ex else 'lose'
                raise GameOver(self.over)
        raise Hang(f'waiting for {stops}, PC {g.reg[24]}')

    def tap(self, key, polled):
        """Hold a key from here until the keyboard has been read (polled), then let go."""
        self.keys += 1
        self.g.tracer.down = {key}
        self.g.exec_map.discard(polled)
        ok = self.g.run_until(polled, 200) or polled in self.g.exec_map       # the second test: it was passed just as a frame ended
        self.g.tracer.down = set()
        if not ok:
            raise Hang(f'key {key} not read, PC {self.g.reg[24]}')

    def choose(self, u):
        """At the menu: put the cursor on the unit and press S. True if the unit is now under control."""
        p = self.find(u)
        if not p or self.ub(u, 7) == 0:
            return False
        self.view(*p)
        self.tap('S', self.KEY_MENU)
        self.unit = u
        return self.go(self.UNITLOOP, self.MENU) == self.UNITLOOP

    def order(self, key):
        """In the unit loop: one key. Returns True while the unit is still under control."""
        self.tap(key, self.KEY_UNIT)
        return self.go(self.UNITLOOP, self.MENU) == self.UNITLOOP

    def leave(self):
        while self.g.reg[24] == self.UNITLOOP:
            if not self.order('K'):
                return

    def fire(self, target, key, shots=1, stop=None):
        """From the unit loop: fire mode, up to `shots` shots ('1' aimed, '2' snap) at the middle of a cell, back to the unit loop. The window is moved to show the target if it has to be, as it
        is when the player scrolls it with the direction keys. Stops early when stop() is true. Returns the number of shots fired (0 if fire mode was refused)."""
        self.tap('F', self.KEY_UNIT)
        if self.go(self.FIRELOOP, self.UNITLOOP, self.MENU) != self.FIRELOOP:
            return 0
        top, left = self.m[self.WINDOW], self.m[self.WINDOW + 1]
        t2 = min(max(top, target[0] - 10), target[0]) if not 0 <= target[0] - top <= 10 else top
        l2 = min(max(left, target[1] - 10), target[1]) if not 0 <= target[1] - left <= 10 else left
        n = 0
        for _ in range(shots):
            if (self.m[self.WINDOW], self.m[self.WINDOW + 1]) != (t2, l2):
                self.m[self.WINDOW], self.m[self.WINDOW + 1] = t2, l2
                call(self.g, self.DRAWMAP)
                self.g.run_until(self.FIRELOOP, 50)
            self.m[self.CURSOR], self.m[self.CURSOR + 1] = (target[0] - t2) * 16 + 8, (target[1] - l2) * 16 + 8
            ap = self.ub(self.unit, 7)
            self.tap(key, self.KEY_FIRE)
            self.go(self.FIRELOOP, limit=1500)
            if self.ub(self.unit, 7) == ap:
                break
            n += 1
            if stop and stop():
                break
        self.tap('K', self.KEY_FIRE)
        self.go(self.UNITLOOP, self.MENU)
        return n

    def use(self, slot):
        """From the unit loop: O and a slot number (1 to 4). The menu reads the keyboard at 36806."""
        self.tap('O', self.KEY_USE)
        self.g.frames(2)
        self.tap(str(slot), self.KEY_SLOT)
        return self.go(self.UNITLOOP, self.MENU) == self.UNITLOOP

    def end_turn(self):
        self.tap('0', self.KEY_MENU)
        self.go(self.MENU, limit=30000)

    # --- the map -------------------------------------------------------------
    def find(self, u):
        i = bytes(self.m[50000:54000]).find(u)
        return divmod(i, 80) if i >= 0 else None

    def turn(self):
        return self.m[self.TURN]

    def ground(self, r, c):
        """Terrain code of a cell, whatever stands or lies on it, and the obstruction of an object."""
        v = self.cell(r, c)
        if v >= 200:
            v = self.ub(v, 20)
        if v >= 200:
            v = 0
        if v >= 146:
            ob = self.ob(v, 10)
            for k in range(200):
                a = 63900 + 5 * k
                if self.m[a] and self.m[a + 1] == r and self.m[a + 2] == c:
                    return self.m[a + 3], ob
            return 0, ob
        return v, 0

    def costs(self, cls):
        """{cell: (cost, toughness if it must be broken first)}; None = impassable for good. Kept until the terrain or the objects change."""
        ground = bytes(self.m[50000:54000])
        key = (cls, ground.translate(UNITS_ALIKE), bytes(self.m[63900:64900]))
        if getattr(self, '_ckey', {}).get(cls) == key:
            return self._cgrid[cls]
        if not hasattr(self, '_ckey'):
            self._ckey, self._cgrid = {}, {}
        look = []
        for t in range(146):
            k, tough = self.tb(t, cls), self.tb(t, 4)
            look.append((k, 0) if k != 255 else ((2, tough) if tough != 255 else None))
        g = {}
        for i, v in enumerate(ground):
            p = divmod(i, 80)
            if v < 146:
                g[p] = look[v]
            else:
                t, ob = self.ground(*p)
                e = look[t]
                g[p] = (e[0] + ob, e[1]) if e else None
        self._ckey[cls], self._cgrid[cls] = key, g
        return g

    def route(self, start, goals, cls, price, avoid=()):
        """Cheapest path (list of cells after start) to one of the goals; price(toughness) gives the charge for a cell that must be broken, None for never."""
        g = self.costs(cls)
        q, best, prev = [(0, start, None)], {}, {}
        while q:
            d, p, frm = heapq.heappop(q)
            if p in best:
                continue
            best[p], prev[p] = d, frm
            if p in goals:
                path = [p]
                while prev[path[-1]] is not None:
                    path.append(prev[path[-1]])
                return d, path[::-1][1:], g
            for dr in (-1, 0, 1):
                for dc in (-1, 0, 1):
                    n = (p[0] + dr, p[1] + dc)
                    if n == p or n in best or not g.get(n) or n in avoid:
                        continue
                    cost, tough = g[n]
                    if tough:
                        e = price(tough)
                        if e is None:
                            continue
                        cost += e
                    heapq.heappush(q, (d + cost + (1 if dr and dc else 0), n, p))
        return None

    def raiders(self):
        return [u for u in range(200, 220) if self.find(u)]

    def operatives(self):
        return [(u, self.find(u)) for u in range(220, 255) if self.find(u)]

    def enemies(self):
        return self.operatives()

    def open_view(self, t):
        return self.tb(t, 6) != 0

    def clear_line(self, a, b, through=()):
        """A rough line of fire: no blocking terrain (sight byte 0) and no unit strictly between the two cells."""
        n = max(abs(a[0] - b[0]), abs(a[1] - b[1])) * 4
        for i in range(1, n):
            p = (int(a[0] + (b[0] - a[0]) * i / n + 0.5), int(a[1] + (b[1] - a[1]) * i / n + 0.5))
            if p in (a, b) or p in through:
                continue
            if self.cell(*p) >= 200 or not self.open_view(self.ground(*p)[0]):
                return False
        return True
