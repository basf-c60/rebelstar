"""Small harness around SkoolKit's C simulator for running Rebelstar.

Usage (from other scripts):
    from sim import Game
    g = Game()                # loaded snapshot, PC at 24700 (inside LOAD)
    g.frames(50)              # run 50 frames with no key pressed
    g.press('3')              # press and release a key
    g.png('work/shot.png')    # save the screen
"""
import os, sys
from skoolkit.snapshot import Snapshot
from skoolkit.simutils import from_snapshot
from skoolkit import CSimulator
from skoolkit.simulator import Simulator

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

ROWS = ["^ZXCV", "ASDFG", "QWERT", "12345", "09876", "POIUY", "\nLKJH", " $MNB"]
KEYPOS = {}
for r, keys in enumerate(ROWS):
    for b, k in enumerate(keys):
        KEYPOS[k] = (r, b)
FRAME = 69888


class Tracer:
    def __init__(self):
        self.down = set()
        self.border = 0
        self.reads = 0

    def read_port(self, registers, port):
        if port % 2 == 0:
            self.reads += 1
            h = (port >> 8) ^ 0xFF
            v = 0
            for k in self.down:
                r, b = KEYPOS[k]
                if h & (1 << r):
                    v |= 1 << b
            return (v ^ 0xFF) & 0xBF | 0xA0
        return 0xFF

    def write_port(self, registers, port, value, *args):
        if port % 2 == 0:
            self.border = value & 7


class Game:
    def __init__(self, snapshot=None, python=False):
        snapshot = snapshot or os.path.join(ROOT, 'work', 'loaded.z80')
        snap = Snapshot.get(snapshot)
        cls = Simulator if python else CSimulator
        self.sim = from_snapshot(cls, snap, {}, {}, {'fast_djnz': False, 'fast_ldir': False})
        self.tracer = Tracer()
        self.sim.set_tracer(self.tracer)
        self.mem = self.sim.memory
        self.reg = self.sim.registers
        self.exec_map = set()
        self.python = python

    # --- running -------------------------------------------------------
    def run_tstates(self, t, stop=-1):
        s = self.sim
        start = self.reg[24]
        end = self.reg[25] + t
        if hasattr(s, 'trace'):
            cond, ops = s.trace(start, stop, 0, end, 1, None, self.exec_map, None, None, None)
            return cond
        # pure Python fallback
        opcodes = s.opcodes
        mem = self.mem
        reg = self.reg
        while reg[25] < end:
            pc = reg[24]
            self.exec_map.add(pc)
            opcodes[mem[pc]]()
            if reg[26] and reg[25] % FRAME < s.int_active:
                s.accept_interrupt(reg, mem, pc)
            if reg[24] == stop:
                return 3
        return 2

    def frames(self, n=1):
        for _ in range(n):
            self.run_tstates(FRAME)

    def hold(self, keys, n=3):
        self.tracer.down = set(keys)
        self.frames(n)
        self.tracer.down = set()

    def press(self, keys, down=3, up=6):
        for k in keys:
            self.hold([k] if k != '+' else [], down)
            self.frames(up)

    def run_until(self, pc, max_frames=5000):
        for _ in range(max_frames):
            if self.run_tstates(FRAME, pc) == 3:
                return True
        return False

    # --- inspection ----------------------------------------------------
    def peek(self, a):
        return self.mem[a]

    def wpeek(self, a):
        return self.mem[a] + 256 * self.mem[a + 1]

    def poke(self, a, v):
        self.mem[a] = v

    def screen_text(self):
        """Read the screen using the game's character set by matching the ROM font."""
        rom = bytes(self.mem[15616:16384])
        font = {bytes(rom[i * 8:i * 8 + 8]): chr(32 + i) for i in range(96)}
        lines = []
        for row in range(24):
            s = ''
            for col in range(32):
                addr = 16384 + (row & 24) * 256 + (row & 7) * 32 + col
                cell = bytes(self.mem[addr + 256 * k] for k in range(8))
                s += font.get(cell, font.get(bytes(255 - c for c in cell), '.' if any(cell) else ' '))
            lines.append(s)
        return '\n'.join(lines)

    def png(self, fname, scale=2):
        from PIL import Image
        pal = [(0, 0, 0), (0, 0, 205), (205, 0, 0), (205, 0, 205), (0, 205, 0), (0, 205, 205), (205, 205, 0), (205, 205, 205),
               (0, 0, 0), (0, 0, 255), (255, 0, 0), (255, 0, 255), (0, 255, 0), (0, 255, 255), (255, 255, 0), (255, 255, 255)]
        img = Image.new('RGB', (256, 192))
        px = img.load()
        m = self.mem
        for y in range(192):
            base = 16384 + ((y & 0xC0) << 5) + ((y & 7) << 8) + ((y & 0x38) << 2)
            for cx in range(32):
                b = m[base + cx]
                at = m[22528 + (y >> 3) * 32 + cx]
                br = 8 if at & 64 else 0
                ink = pal[(at & 7) + br]
                paper = pal[((at >> 3) & 7) + br]
                for bit in range(8):
                    px[cx * 8 + bit, y] = ink if b & (128 >> bit) else paper
        if scale != 1:
            img = img.resize((256 * scale, 192 * scale), Image.NEAREST)
        img.save(fname)

    def save_state(self):
        return (list(self.mem[0:65536]), list(self.reg))

    def load_state(self, st):
        mem, reg = st
        for i in range(16384, 65536):
            self.mem[i] = mem[i]
        for i, v in enumerate(reg):
            self.reg[i] = v


def call(g, addr, max_frames=2000, **regs):
    """Call a routine in the game and run until it returns."""
    sentinel = 0xFFF0 if False else 23300  # a RET-free spot in the printer buffer
    g.mem[sentinel] = 0  # NOP (never executed: execution stops when PC gets here)
    sp = g.reg[12] if False else None
    from skoolkit.simutils import PC, SP
    regidx = {'A': 0, 'F': 1, 'B': 2, 'C': 3, 'D': 4, 'E': 5, 'H': 6, 'L': 7, 'IXh': 8, 'IXl': 9, 'IYh': 10, 'IYl': 11}
    for k, v in regs.items():
        if k in ('BC', 'DE', 'HL', 'IX', 'IY'):
            hi, lo = {'BC': ('B', 'C'), 'DE': ('D', 'E'), 'HL': ('H', 'L'), 'IX': ('IXh', 'IXl'), 'IY': ('IYh', 'IYl')}[k]
            g.reg[regidx[hi]] = v >> 8
            g.reg[regidx[lo]] = v & 255
        else:
            g.reg[regidx[k]] = v
    oldpc = g.reg[PC]
    sp = g.reg[SP] - 2
    g.reg[SP] = sp
    g.mem[sp] = sentinel & 255
    g.mem[sp + 1] = sentinel >> 8
    g.reg[PC] = addr
    ok = False
    for _ in range(max_frames):
        if g.run_tstates(FRAME, sentinel) == 3 or g.reg[PC] == sentinel:      # the second test: the frame ended just as the routine returned
            ok = True
            break
    g.reg[PC] = oldpc
    return ok
