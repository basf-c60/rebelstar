"""Tiny wrapper around SkoolKit's disassembler, plus a static code tracer."""
import os, re
from types import SimpleNamespace
from skoolkit.disassembler import Disassembler

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


class Ins:
    def __init__(self, address, operation, data):
        self.address = address
        self.operation = operation
        self.bytes = list(data)


def load_mem(path=None):
    return list(open(path or os.path.join(ROOT, 'work', 'mem.bin'), 'rb').read())


_cfg = SimpleNamespace(asm_hex=False, asm_lower=False, defb_size=8, defm_size=66, defw_size=1,
                       handle_rst=False, imaker=Ins, opcodes='', wrap=False)


class Dis:
    def __init__(self, mem):
        self.mem = mem
        self.d = Disassembler(mem, _cfg)

    def one(self, a):
        i = self.d.disassemble(a, a + 1, 'n')[0]
        return i.operation, len(i.bytes)


BRANCH = re.compile(r'^(JP|JR|CALL|DJNZ)\s+(?:(NZ|Z|NC|C|PO|PE|P|M),)?(\d+)$')


def successors(op, a, ln):
    """Return (targets, falls_through)."""
    m = BRANCH.match(op)
    nxt = a + ln
    if m:
        kind, cond, tgt = m.group(1), m.group(2), int(m.group(3))
        if kind == 'CALL':
            return [tgt], True
        if kind == 'DJNZ' or cond:
            return [tgt], True
        return [tgt], False
    if op.startswith('RST'):
        return [int(op.split()[1])], True
    if op in ('RET', 'RETI', 'RETN') or op.startswith('JP (') or op == 'HALT' and False:
        return [], False
    return [], True


def trace(mem, starts, lo=24700, hi=65536, stop=()):
    """Follow code statically from the given addresses; return set of instruction starts."""
    dis = Dis(mem)
    seen = set()
    todo = list(starts)
    while todo:
        a = todo.pop()
        while lo <= a < hi and a not in seen and a not in stop:
            op, ln = dis.one(a)
            seen.add(a)
            tg, ft = successors(op, a, ln)
            for t in tg:
                if lo <= t < hi:
                    todo.append(t)
            if not ft:
                break
            a += ln
    return seen
