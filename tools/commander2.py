"""Plays both sides of the 2 Players game through the game's own keyboard routines: commander.py with the addresses of the 2 Players tape. In this game each side's turn is a control loop of its own, so the
same orders serve both; `side` says whose turn it is (0 Raiders, 1 Operatives)."""
import os, random
from commander import *
from sim import Game
import two


class Commander2(Commander):
    MENU, UNITLOOP, FIRELOOP, LOSE, WIN = 25966, 33803, 34560, 25103, 25134
    KEY_MENU, KEY_UNIT, KEY_FIRE, KEY_USE, KEY_SLOT, KEY_PICK, PICKED = 25969, 33806, 34563, 32126, 32250, 33314, 33466
    WINDOW, CURSOR, DRAWMAP, TURN, TARGET, UNDER, SIDE = 28784, 29334, 29172, 25701, 31124, 29982, 31253
    FOUND, LISTED = 31078, 32834          # the objects in the cell (pairs of code and ammunition); the number after the last one listed

    def __init__(self, level, seed):
        self.rnd = random.Random(seed)                  # level: there is none in this game; the argument is kept so that the players of plans.py fit
        self.g = Game(snapshot=os.path.join(ROOT2, 'work', 'two', 'r2.z80'))
        self.m = self.g.mem
        self.keys, self.log, self.over = 0, [], None
        # the program scatters the units over their landing areas as soon as it starts, with the timer and the R register in its random numbers: after a real load both can be anything
        self.m[23672], self.g.reg[15] = self.rnd.randrange(256), self.rnd.randrange(128)
        self.g.frames(60 + self.rnd.randrange(200))
        self.m[23672] = self.rnd.randrange(256)
        for _ in range(60):
            self.g.tracer.down = {'K'}
            self.g.frames(5)
            self.g.tracer.down = set()
            if self.g.run_until(self.MENU, 60):
                break
        else:
            raise Hang('start')

    def view(self, row, col):
        top, left = min(max(row - 5, 0), 39), min(max(col - 5, 0), 69)
        self.m[self.WINDOW], self.m[self.WINDOW + 1] = top, left
        self.m[self.CURSOR], self.m[self.CURSOR + 1] = row - top, col - left
        self.m[self.TARGET], self.m[self.TARGET + 1] = row, col
        call(self.g, self.DRAWMAP)
        call(self.g, self.UNDER)

    def end_turn(self):
        """0, then the banner of the other side, which waits for a key."""
        self.tap('0', self.KEY_MENU)
        g, stops = self.g, (self.MENU, self.LOSE, self.WIN)
        for s in stops:
            g.exec_map.discard(s)
        try:
            for i in range(HANG * 2):
                g.tracer.down = {'K'} if i % 24 < 12 else set()
                if g.run_tstates(FRAME // 2, self.MENU) == 3:
                    return
                if self.LOSE in g.exec_map or self.WIN in g.exec_map:
                    self.over = 'win' if self.WIN in g.exec_map else 'lose'
                    raise GameOver(self.over)
        finally:
            g.tracer.down = set()
        raise Hang('end of turn')

    def side(self):
        return self.m[self.SIDE]

    def members(self, side):
        return [u for u in range(200, 255) if self.ub(u, 18) == side and self.find(u)]

    def raiders(self):
        return self.members(0)

    def operatives(self):
        return [(u, self.find(u)) for u in self.members(1)]

    def open_view(self, t):
        """The sight byte of the 1 Player game: this tape leaves it at 0 for plain floor and 30 other kinds, because only the computer player read it."""
        return two.A1[62440 + 10 * t + 6] != 0

    def enemies(self):
        return self.operatives() if self.side() == 0 else [(u, self.find(u)) for u in self.raiders()]

    def pick(self, code):
        """From the unit loop: P and the number of an object in the list on the panel (the game lists seven at most); K if it is not there."""
        u = self.unit
        had = [self.ub(u, 21 + 2 * k) for k in range(4)].count(code)
        self.tap('P', self.KEY_UNIT)
        if self.go(self.KEY_PICK, self.UNITLOOP, self.MENU) != self.KEY_PICK:
            return False
        shown = [self.m[self.FOUND + 2 * k] for k in range(self.m[self.LISTED] - 1)]
        self.g.frames(2)
        self.tap(str(shown.index(code) + 1) if code in shown else 'K', self.PICKED)
        self.go(self.UNITLOOP, self.MENU)
        return [self.ub(u, 21 + 2 * k) for k in range(4)].count(code) > had


ROOT2 = os.path.dirname(HERE)
