"""Helpers for experiments: set up game states, select units, press keys,
read unit records, and log what happened.

Each experiment lives in tools/strategies/NAME.py, defines run(log), and
writes its log to work/obs/NAME.txt:

    python3 -I tools/drive.py NAME [NAME...]
"""
import os, sys, pickle, importlib, random
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'strategies'))
from sim import Game, call, FRAME
from build import decode_messages
from z80 import load_mem

MSGS, NAMES = decode_messages(load_mem())
NAMES[0] = 'floor'
UNITBASE, OBJBASE, TERRBASE, OBJTAB, MAP = 46600, 61950, 62440, 63900, 50000


def name(c):
    return NAMES.get(c, f'code {c}')


class Driver:
    def __init__(self, state='after_level'):
        self.g = Game()
        self.g.load_state(pickle.load(open(os.path.join(ROOT, 'work', state + '.pkl'), 'rb')))
        self.m = self.g.mem

    # --- memory helpers ------------------------------------------------
    def rec(self, u):
        return UNITBASE + 40 * (u - 200)

    def ub(self, u, off):
        return self.m[self.rec(u) + off]

    def setub(self, u, off, v):
        self.m[self.rec(u) + off] = v & 255

    def ob(self, o, off):
        return self.m[OBJBASE + 16 * (o - 146) + off]

    def tb(self, t, off):
        return self.m[TERRBASE + 10 * t + off]

    def cell(self, row, col):
        return self.m[MAP + 80 * row + col]

    def setcell(self, row, col, v):
        self.m[MAP + 80 * row + col] = v

    def find(self, code):
        for i in range(4000):
            if self.m[MAP + i] == code:
                return divmod(i, 80)
        return None

    def inventory(self, u):
        r = self.rec(u)
        return [(self.m[r + 21 + 2 * k], self.m[r + 22 + 2 * k]) for k in range(4)]

    def objects_at(self, row, col):
        out = []
        for i in range(200):
            a = OBJTAB + 5 * i
            if self.m[a] and self.m[a + 1] == row and self.m[a + 2] == col:
                out.append((self.m[a], self.m[a + 4]))
        return out

    def add_object(self, o, row, col, ammo=0, terrain=None):
        for i in range(200):
            a = OBJTAB + 5 * i
            if self.m[a] == 0:
                self.m[a] = o
                self.m[a + 1] = row
                self.m[a + 2] = col
                self.m[a + 3] = terrain if terrain is not None else 0
                self.m[a + 4] = ammo
                return
        raise RuntimeError('object table full')

    def move_unit(self, u, row, col):
        """Teleport a unit (keeping the map consistent)."""
        pos = self.find(u)
        if pos:
            self.setcell(*pos, self.ub(u, 20))
        self.setub(u, 20, self.cell(row, col))
        self.setcell(row, col, u)

    def unit_summary(self, u):
        r = self.rec(u)
        m = self.m
        inv = ', '.join(f'{name(o)} x{a}' for o, a in self.inventory(u) if o) or 'nothing'
        return (f'{name(u)} ({u}): AP {m[r+7]}/{m[r+6]}, con {m[r+9]}/{m[r+8]}, morale {m[r+12]}/{m[r+11]}, '
                f'stamina {m[r+33]}/{m[r+32]}, in use {name(m[r+19]) if m[r+19] else "nothing"} x{m[r+1]}, '
                f'carries {inv}, under {m[r+20]}, flags {m[r+39]:08b}, pos {self.find(u)}')

    # --- view and keys -------------------------------------------------
    def view(self, row, col):
        """Put the cursor on a cell (window centred where possible) and redraw."""
        top = min(max(row - 5, 0), 39)
        left = min(max(col - 5, 0), 69)
        self.m[33464], self.m[33465] = top, left
        self.m[34014], self.m[34015] = row - top, col - left
        self.m[35804], self.m[35805] = row, col
        call(self.g, 33852)
        call(self.g, 34662)   # also sets the map code under the cursor (34661)

    def press(self, keys, down=8, up=20):
        self.g.press(keys, down, up)

    def frames(self, n):
        self.g.frames(n)

    def select(self, u):
        pos = self.find(u)
        self.view(*pos)
        self.frames(5)
        self.press('S')
        self.frames(60)

    def screen(self, path):
        self.g.png(path, 2)

    def panel(self):
        """Text on the right-hand panel (columns 24-31), read with the game's font."""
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
        return '\n'.join(l for l in lines)

    def save(self):
        return self.g.save_state()

    def load(self, st):
        self.g.load_state(st)


def run(names):
    obsdir = os.environ.get('OBSDIR') or os.path.join(ROOT, 'work', 'obs')
    os.makedirs(obsdir, exist_ok=True)
    for n in names:
        mod = importlib.import_module(n)
        path = os.path.join(obsdir, n + '.txt')
        lines = []

        def log(*a):
            s = ' '.join(str(x) for x in a)
            lines.append(s)
            print(s)
        log(f'# Experiment {n}: {mod.__doc__.strip() if mod.__doc__ else ""}')
        mod.run(log)
        open(path, 'w').write('\n'.join(lines) + '\n')


if __name__ == '__main__':
    run(sys.argv[1:])
