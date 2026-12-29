"""Driver for the 2 Players game (the 1 Player Driver with the addresses of the 2 Players image).
The code and its variables are 4,680 bytes lower than in the 1 Player game; the unit, map, object and terrain tables are not."""
import os, sys, pickle
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from sim import Game, call, FRAME
import two

SH = -4680
UNITBASE, OBJBASE, TERRBASE, OBJTAB, MAP = 46600, 61950, 62440, 63900, 50000
V = dict(top=33464 + SH, left=33465 + SH, cur_r=34014 + SH, cur_c=34015 + SH, row=35804 + SH, col=35805 + SH, side=35933 + SH,
         turn=30645 + SH - 264, drawmap=33852 + SH, cursorinfo=34662 + SH)
TURN = 25701      # turn number
SIDE = 31253      # side whose turn it is
CONTROL = 25966   # the human control loop (30646 in the 1 Player game)
ENDCHECK = 25058  # game over check (30002 in the 1 Player game)
N2 = two.N2


class Driver2:
    def __init__(self, state=None):
        self.g = Game(snapshot=os.path.join(ROOT, 'work', 'two', 'r2.z80'))
        self.m = self.g.mem
        if state:
            self.g.load_state(pickle.load(open(state, 'rb')))
        else:
            self.g.frames(60)
            self.g.press('K', 8, 20)
            self.g.frames(30)

    def rec(self, u):
        return UNITBASE + 40 * (u - 200)

    def ub(self, u, off):
        return self.m[self.rec(u) + off]

    def setub(self, u, off, v):
        self.m[self.rec(u) + off] = v & 255

    def cell(self, r, c):
        return self.m[MAP + 80 * r + c]

    def setcell(self, r, c, v):
        self.m[MAP + 80 * r + c] = v

    def find(self, code):
        i = bytes(self.m[MAP:MAP + 4000]).find(bytes([code]))
        return divmod(i, 80) if i >= 0 else None

    def move_unit(self, u, row, col):
        pos = self.find(u)
        if pos:
            self.setcell(*pos, self.ub(u, 20))
        self.setub(u, 20, self.cell(row, col))
        self.setcell(row, col, u)

    def clear_units(self, keep):
        for u in range(200, 255):
            if u not in keep:
                p = self.find(u)
                if p:
                    self.setcell(*p, self.ub(u, 20))

    def view(self, row, col):
        top = min(max(row - 5, 0), 39)
        left = min(max(col - 5, 0), 69)
        self.m[V['top']], self.m[V['left']] = top, left
        self.m[V['cur_r']], self.m[V['cur_c']] = row - top, col - left
        self.m[V['row']], self.m[V['col']] = row, col
        call(self.g, V['drawmap'])
        call(self.g, V['cursorinfo'])

    def press(self, keys, down=8, up=20):
        self.g.press(keys, down, up)

    def frames(self, n):
        self.g.frames(n)

    def select(self, u):
        self.view(*self.find(u))
        self.frames(5)
        self.press('S')
        self.frames(60)

    def panel(self):
        m = self.m
        font = {bytes(m[49200 + 8 * i:49208 + 8 * i]): chr(32 + i) for i in range(96)}
        lines = []
        for row in range(24):
            s = ''
            for col in range(24, 32):
                addr = 16384 + (row & 24) * 256 + (row & 7) * 32 + col
                cellb = bytes(m[addr + 256 * k] for k in range(8))
                s += font.get(cellb, '?' if any(cellb) else ' ')
            lines.append(s.rstrip())
        return '\n'.join(lines)

    def screen(self, path):
        self.g.png(path, 2)
