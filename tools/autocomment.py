"""Fallback instruction comments.

The build uses these only for instructions that have no hand-written comment
in the notes files. They are written from the symbol tables in symbols.py, the
titles of the routines called, and a little tracking of what each register
holds, so they read in terms of the game where that is known."""
import re
from symbols import UNIT, OBJ, TERR, VARS, VARS16, A_INPUT, HL_INPUT

COND = {'Z': 'zero', 'NZ': 'not zero', 'C': 'carry', 'NC': 'no carry', 'P': 'positive', 'M': 'negative',
        'PE': 'parity even', 'PO': 'parity odd'}
FIELDS = {'unit': UNIT, 'object': OBJ, 'terrain': TERR, 'target': UNIT, 'weapon': OBJ, 'objlist': None}
REGS8 = 'ABCDEHL'


def attr_desc(v):
    ink = v & 7
    paper = (v >> 3) & 7
    names = ['black', 'blue', 'red', 'magenta', 'green', 'cyan', 'yellow', 'white']
    s = f'{names[ink]} ink on {names[paper]}'
    if v & 64:
        s = 'bright ' + s
    if v & 128:
        s = 'flashing ' + s
    return s


def var_desc(a):
    if a in VARS:
        return VARS[a][1]
    if a - 1 in VARS and VARS[a - 1][0] == 2:
        return VARS[a - 1][1] + ' (high byte)'
    return None


class Ctx:
    def __init__(self, ix=None, iy=None):
        self.ix = ix
        self.iy = iy
        self.reg = {}
        self.cmp = None   # (flagtext dict)


def field(kind, off, regname):
    tab = FIELDS.get(kind)
    if tab is None:
        if kind == 'objlist':
            return ['object type in the table entry', 'row of the object', 'column of the object',
                    'terrain under the object', 'ammunition of the object'][off] if 0 <= off < 5 else None
        return None
    if off in tab:
        d = tab[off]
        if kind == 'target':
            d = d.replace("unit's", "target unit's").replace('the unit', 'the target unit')
        if kind == 'weapon':
            d = d.replace("object's", "weapon's")
        return d
    return None


def idx(op):
    """Find (IX+d) / (IY+d) in an operand string."""
    m = re.search(r'\((I[XY])([+-]\d+)?\)', op)
    if not m:
        return None
    return m.group(1), int(m.group(2) or 0)


class AutoCommenter:
    def __init__(self, titles, messages, names):
        self.titles = titles      # addr -> title of routine
        self.messages = messages  # ('A'|'B', n) -> text
        self.names = names        # map code -> name

    def describe_mem(self, ctx, operand, wide=False):
        """Describe a memory operand like (12345) or (IX+3)."""
        m = re.match(r'^\((\d+)\)$', operand)
        if m and wide and int(m.group(1)) in VARS16:
            return VARS16[int(m.group(1))]
        if m:
            d = var_desc(int(m.group(1)))
            return d
        ix = idx(operand)
        if ix:
            reg, off = ix
            kind = ctx.ix if reg == 'IX' else ctx.iy
            if kind:
                return field(kind, off, reg)
        if operand == '(HL)':
            return ctx.reg.get('HLptr')
        return None

    def value_desc(self, ctx, reg):
        return ctx.reg.get(reg)

    def comment(self, ctx, addr, op, nxt):
        """Return a comment for one instruction; nxt = following (addr, op) list."""
        c = self._comment(ctx, addr, op, nxt)
        return c

    def _const_meaning(self, reg, n, nxt):
        # look ahead a few instructions to see what the constant is used for
        for a2, op2 in nxt[:4]:
            if reg == 'A' and op2 == 'LD (33471),A':
                return f'{n} ({attr_desc(n)})'
            if reg == 'A' and op2 == 'LD (33470),A':
                return f'{n} ({attr_desc(n)})'
            if reg == 'A' and op2.startswith('CALL '):
                t = int(op2.split()[1]) if op2.split()[1].isdigit() else None
                kind = A_INPUT.get(t)
                if kind == 'msgA' and ('A', n) in self.messages:
                    return f'message {n} ("{self.messages[("A", n)]}")'
                if kind == 'msgB' and ('B', n) in self.messages:
                    return f'message {n} ("{self.messages[("B", n)]}")'
                if kind in ('unit', 'object', 'name', 'terrain', 'tile') and n in self.names:
                    return f'{n} ({self.names[n]})'
                break
            if reg == 'HL' and op2.startswith('CALL '):
                t = op2.split()[1]
                if t.isdigit() and HL_INPUT.get(int(t)) == 'sound':
                    return f'sound effect data at {n}'
                break
            if reg == 'HL' and op2 == 'LD (34850),HL':
                return f'print position: row {n & 255}, column {n >> 8}'
            if reg == 'HL' and op2 == 'LD (33468),HL':
                return f'print position: row {n & 255}, column {n >> 8}'
            if reg == 'HL' and op2 == 'LD (23606),HL':
                return f'graphics at {n}'
            if op2.startswith(('JR', 'JP', 'RET', 'DJNZ')):
                break
        return None

    def _comment(self, ctx, addr, op, nxt):
        parts = op.replace(',', ' ', 1).split()
        mn = parts[0]
        args = op[len(mn):].strip()
        a1, _, a2 = args.partition(',')
        R = ctx.reg

        def setreg(r, d):
            if d:
                R[r] = d
            else:
                R.pop(r, None)
            if r in ('H', 'L', 'HL'):
                R.pop('HLptr', None)

        # ------------------------------------------------------------ loads
        if mn == 'LD':
            # pointer/record base loads that set IX/IY context
            m = re.match(r'^(I[XY]),\((\d+)\)$', args)
            if m:
                reg, a = m.group(1), int(m.group(2))
                kind = {37802: 'unit', 31389: 'target', 33032: 'weapon', 35802: 'objlist', 36630: None}.get(a)
                setattr(ctx, reg.lower(), kind)
                d = var_desc(a)
                return f'{reg}={d}' if d else f'{reg}=({a})'
            m = re.match(r'^(I[XY]),(\d+)$', args)
            if m:
                reg, n = m.group(1), int(m.group(2))
                base = {46600: ('unit', 'the first unit record'), 61950: ('object', 'the first object type record'),
                        62440: ('terrain', 'the terrain record table')}.get(n)
                if base:
                    setattr(ctx, reg.lower(), base[0])
                    return f'Point {reg} at {base[1]}'
                return f'{reg}={n}'
            # register from memory
            if a1 in REGS8 or a1 in ('HL', 'DE', 'BC', 'SP', 'IX', 'IY'):
                if a2.startswith('('):
                    d = self.describe_mem(ctx, a2, a1 in ('HL', 'DE', 'BC', 'SP', 'IX', 'IY'))
                    setreg(a1, d)
                    if a1 == 'HL' and d:
                        pass
                    if d:
                        return f'{a1}={d}'
                    if a2 == '(HL)':
                        return f'{a1}=byte at HL'
                    if a2 in ('(DE)', '(BC)'):
                        return f'{a1}=byte at {a2[1:3]}'
                    m = re.match(r'^\((\d+)\)$', a2)
                    if m:
                        return f'{a1}=contents of {m.group(1)}'
                    return f'Load {a1} from {a2}'
                if a2.isdigit():
                    n = int(a2)
                    mean = self._const_meaning(a1, n, nxt)
                    if a1 == 'HL' and n in VARS:
                        setreg('HL', None)
                        R['HLptr'] = VARS[n][1]
                        return f'HL={n} ({VARS[n][1]})'
                    if a1 == 'HL' and n - 1 in VARS and VARS[n - 1][0] == 2:
                        setreg('HL', None)
                        R['HLptr'] = VARS[n - 1][1] + ' (high byte)'
                        return f'HL={n}'
                    setreg(a1, mean)
                    if mean:
                        return f'{a1}={mean}'
                    if a1 == 'B':
                        return f'B={n} (loop counter)' if any(o.startswith('DJNZ') for _, o in nxt[:12]) else f'B={n}'
                    return f'{a1}={n}'
                if a2 in REGS8 or a2 in ('HL', 'DE', 'IX', 'IY'):
                    setreg(a1, R.get(a2))
                    d = R.get(a2)
                    return f'{a1}={d}' if d else f'{a1}={a2}'
                if a2 in ('I', 'R'):
                    return f'{a1}={a2} register (a pseudo-random value)' if a2 == 'R' else f'{a1}=I'
            # memory from register / constant
            if a1.startswith('('):
                special = {'(34850),HL': 'Set the message print position', '(33468),HL': 'Set the print position',
                           '(33471),A': 'Set the print attribute', '(33466),HL': 'Set the tile position',
                           '(23606),HL': 'Point CHARS at the graphics', '(37802),IX': 'Make this the current unit',
                           '(30618),HL': 'Set the tile graphic table'}
                if args in special:
                    return special[args]
                d = self.describe_mem(ctx, a1, a2 in ('HL', 'DE', 'BC', 'SP', 'IX', 'IY'))
                src = R.get(a2) if a2 in R else None
                if a2.isdigit():
                    n = int(a2)
                    if d:
                        return f'Set {d} to {n}'
                    if a1 == '(HL)':
                        return f'Store {n} at HL'
                    return f'Store {n} at {a1[1:-1]}'
                if d:
                    if src:
                        return f'Set {d} to {src}' if len(src) < 40 else f'Set {d}'
                    return f'Set {d}' + ('' if a2 == 'A' else f' from {a2}')
                if a1 == '(HL)':
                    return f'Store {src or a2} at HL'
                if a1 in ('(DE)', '(BC)'):
                    return f'Store {a2} at {a1[1:3]}'
                return f'Store {a2} at {a1[1:-1]}'
        # ------------------------------------------------------------ calls/jumps
        if mn == 'CALL':
            cond, _, tgt = args.rpartition(',')
            t = int(tgt) if tgt.isdigit() else None
            title = self.titles.get(t)
            if t == 34782:
                ctx.ix = 'unit'
            elif t == 34811:
                ctx.ix = 'object'
            elif t == 34828:
                ctx.iy = 'terrain'
            if t is not None and t < 16384:
                rom = {654: 'KEY-SCAN', 703: 'KEYBOARD', 3435: 'CLS'}.get(t, 'ROM routine')
                s = f'Call the ROM {rom} routine at {t}'
                if t == 654:
                    s = 'Scan the keyboard (ROM KEY-SCAN): E=key number, or 255 if none'
                if t == 703:
                    s = 'Read the keyboard (ROM KEYBOARD routine): A=key code'
            else:
                s = title[0].upper() + title[1:] if title else f'Call {tgt}'
            R.clear()
            ctx.cmp = None
            if cond:
                return f'{s} if {self._cond(ctx, cond)}'
            return s
        if mn in ('JP', 'JR'):
            if args.startswith('('):
                return f'Jump to the address in {args[1:-1]}'
            cond, _, tgt = args.rpartition(',')
            t = int(tgt)
            where = 'back' if t < addr else 'forward'
            if t in self.titles and t != addr:
                where = f'to {self.titles[t].rstrip(".")}' if not cond else where
            if cond:
                return f'Jump if {self._cond(ctx, cond)}'
            if t in self.titles:
                return f'Jump {where} ({self.titles[t]})' if not where.startswith('to') else f'Jump {where}'
            return f'Jump {where}'
        if mn == 'DJNZ':
            return 'Loop back until B is zero'
        if mn == 'RET':
            if args:
                return f'Return if {self._cond(ctx, args)}'
            return 'Return'
        # ------------------------------------------------------------ compares
        if mn == 'CP':
            what = R.get('A') or 'A'
            if a1.isdigit():
                v = a1
                n = int(a1)
                if 'map code' in what or 'object in use' in what or 'code' in what:
                    if n in self.names:
                        v = f'{n} ({self.names[n]})'
            else:
                v = self.describe_mem(ctx, a1) or a1
            ctx.cmp = ('cp', what, v)
            if a1.isdigit():
                return f'Compare {what} with {v}'
            return f'Compare {what} with {v}'
        if mn == 'OR' and a1 == 'A':
            ctx.cmp = ('zero', R.get('A') or 'A')
            return f'Is {R.get("A") or "A"} zero?'
        if mn == 'AND' and a1 == 'A':
            ctx.cmp = ('zero', R.get('A') or 'A')
            return f'Is {R.get("A") or "A"} zero?'
        if mn == 'BIT':
            b, _, where = args.partition(',')
            d = self.describe_mem(ctx, where) or where
            ctx.cmp = ('bit', b, d)
            return f'Test bit {b} of {d}'
        if mn in ('SET', 'RES'):
            b, _, where = args.partition(',')
            d = self.describe_mem(ctx, where) or where
            return f'{"Set" if mn == "SET" else "Reset"} bit {b} of {d}'
        # ------------------------------------------------------------ arithmetic
        if mn in ('ADD', 'ADC', 'SUB', 'SBC') and (a1 == 'A' and a2 or mn == 'SUB'):
            src = a2 if a2 else a1
            if mn == 'SUB':
                src = a1
            d = self.describe_mem(ctx, src) if src.startswith('(') else (R.get(src) if src in R else src)
            ctx.cmp = ('arith', mn)
            prev = R.get('A')
            sign = {'ADD': '+', 'ADC': '+', 'SUB': '-', 'SBC': '-'}[mn]
            setreg('A', None)
            extra = ' (with carry)' if mn in ('ADC', 'SBC') else ''
            return f'A=A{sign}{d or src}{extra}'
        if mn in ('ADD', 'ADC', 'SBC') and a1 in ('HL', 'IX', 'IY'):
            ctx.cmp = ('arith16', mn, a1, a2)
            if a2 == a1:
                setreg(a1, None)
                return f'{a1}={a1}*2'
            sign = '+' if mn != 'SBC' else '-'
            R.pop('HLptr', None)
            if a1 == 'HL':
                setreg('HL', None)
            return f'{a1}={a1}{sign}{a2}' + (' (with carry)' if mn != 'ADD' else '')
        if mn in ('INC', 'DEC'):
            d = self.describe_mem(ctx, a1) if a1.startswith('(') else None
            ctx.cmp = ('incdec', mn, d or a1)
            verb = 'Increment' if mn == 'INC' else 'Decrement'
            if d:
                return f'{verb} {d}'
            if a1 in ('HL', 'DE', 'BC', 'IX', 'IY'):
                if a1 == 'HL':
                    R.pop('HLptr', None)
                return f'Move {a1} to the {"next" if mn == "INC" else "previous"} byte' if a1 in ('HL', 'DE') else f'{verb} {a1}'
            setreg(a1, None)
            return f'{verb} {a1}'
        if mn in ('SLA', 'SRL', 'SRA', 'RL', 'RR', 'RLC', 'RRC'):
            d = self.describe_mem(ctx, a1) if a1.startswith('(') else (R.get(a1) or a1)
            if mn == 'SLA':
                return f'Double {d}'
            if mn == 'SRL':
                return f'Halve {d}'
            if a1 in ('L', 'E', 'C') and mn == 'RR':
                return 'Carry the shifted bit into the low byte'
            return f'Rotate {d}'
        if mn in ('RRA', 'RLA', 'RRCA', 'RLCA'):
            return 'Rotate A ' + ('right' if 'R' == mn[1] else 'left')
        if mn == 'NEG':
            setreg('A', None)
            return 'A=-A'
        if mn == 'XOR':
            if a1 == 'A':
                setreg('A', None)
                ctx.cmp = ('zero', 'A')
                return 'A=0 (and clear the carry flag)'
            return f'Flip the bits of A given by {a1}'
        if mn == 'AND':
            return f'Keep only the bits of A given by {a1}'
        if mn == 'OR':
            return f'Merge {self.describe_mem(ctx, a1) or a1} into A'
        if mn == 'CPL':
            return 'Invert A'
        if mn == 'SCF':
            return 'Set the carry flag'
        if mn == 'CCF':
            return 'Complement the carry flag'
        # ------------------------------------------------------------ stack/misc
        if mn == 'PUSH':
            if a1 == 'BC':
                return 'Save the loop counter' if any(o.startswith('DJNZ') or o == 'DEC B' for _, o in nxt[:60]) else 'Save BC'
            return f'Save {a1}'
        if mn == 'POP':
            if a1 == 'BC':
                return 'Restore the loop counter' if any(o.startswith(('DJNZ', 'DEC B')) for _, o in nxt[:3]) else 'Restore BC'
            if a1 in ('IX', 'IY'):
                setattr(ctx, a1.lower(), None)
            setreg(a1, None)
            return f'Restore {a1}'
        if mn == 'EX':
            if args == 'DE,HL':
                R['HL'], R['DE'] = R.get('DE'), R.get('HL')
                R.pop('HLptr', None)
                return 'Exchange DE and HL'
            return f'Exchange {args}'
        if mn == 'LDIR':
            return 'Copy BC bytes from HL to DE (a fill when DE=HL+1)'
        if mn == 'NOP':
            return 'Do nothing'
        if mn == 'DI':
            return 'Disable interrupts'
        if mn == 'EI':
            return 'Enable interrupts'
        if mn == 'OUT':
            return 'Send A to the ULA (border colour and speaker)'
        if mn == 'HALT':
            return 'Wait for the next interrupt'
        return None

    def _cond(self, ctx, cond):
        c = ctx.cmp
        if c is None:
            return {'Z': 'the zero flag is set', 'NZ': 'the zero flag is reset', 'C': 'the carry flag is set',
                    'NC': 'the carry flag is reset', 'P': 'the result is positive', 'M': 'the result is negative'}.get(cond, cond)
        if c[0] == 'cp':
            what, v = c[1], c[2]
            return {'Z': f'{what} = {v}', 'NZ': f'{what} is not {v}', 'C': f'{what} < {v}',
                    'NC': f'{what} >= {v}', 'P': f'{what} >= {v} (signed)', 'M': f'{what} < {v} (signed)'}.get(cond, cond)
        if c[0] == 'zero':
            return {'Z': f'{c[1]} is 0', 'NZ': f'{c[1]} is not 0', 'P': f'{c[1]} is positive', 'M': f'{c[1]} is negative',
                    'C': 'the carry flag is set', 'NC': 'the carry flag is reset'}.get(cond, cond)
        if c[0] == 'bit':
            return {'Z': f'bit {c[1]} of {c[2]} is reset', 'NZ': f'bit {c[1]} of {c[2]} is set'}.get(cond, cond)
        if c[0] == 'incdec':
            return {'Z': f'{c[2]} is now 0', 'NZ': f'{c[2]} is not yet 0', 'P': f'{c[2]} is positive', 'M': f'{c[2]} is negative'}.get(cond, cond)
        if c[0] == 'arith16':
            if c[1] == 'SBC':
                return {'Z': f'{c[2]} was equal to {c[3]}', 'NZ': f'{c[2]} was not equal to {c[3]}',
                        'C': f'{c[2]} was less than {c[3]}', 'NC': f'{c[2]} was at least {c[3]}'}.get(cond, cond)
            return {'C': 'the addition overflowed', 'NC': 'the addition did not overflow'}.get(cond, cond)
        if c[0] == 'arith':
            if c[1] in ('SUB', 'SBC'):
                return {'Z': 'the result is 0', 'NZ': 'the result is not 0', 'C': 'the subtraction went below 0',
                        'NC': 'the result is not negative', 'P': 'the result is positive', 'M': 'the result is negative'}.get(cond, cond)
            return {'Z': 'the result is 0', 'NZ': 'the result is not 0', 'C': 'the sum went past 255',
                    'NC': 'the sum did not go past 255', 'P': 'the result is positive', 'M': 'the result is negative'}.get(cond, cond)
        return cond
