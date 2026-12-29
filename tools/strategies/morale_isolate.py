"""Does anything in the game read morale, apart from the panels that print it and the sums that change it?
Those places are patched so that they take the same time and do the same thing whatever the morale is: the two panel reads give a constant (36451, 42188), the loss after a hit is
skipped (31483 returns), the adjusting routine returns at once for morale (40321, offset 11) and the melee-against-terrain gain is skipped (39069). Then the same game is played
twice from the same memory, registers and key presses, once with the morale of all 55 units at 0 and once at 255, and the whole of RAM and every register are compared after every
order and turn. The rest of the game is unpatched, so any other instruction that read morale would make the two games come apart. A control does the same with byte 33 (stamina), which the game
is known to read. Each game: nine units of each side are put close together and given four orders each every turn (melee, snap and aimed shots and opportunity fire at the nearest enemy, moves, pick up,
drop, change, load, information), then the other side has its turn. Nothing is touched until the game is back in its own control loop. Both tapes are played."""
import random, hashlib, multiprocessing
from drive import Driver
from drive2 import Driver2

def find_all(m, pat):
    b = bytes(m[24000:46000])
    out, i = [], b.find(pat)
    while i >= 0:
        out.append(24000 + i)
        i = b.find(pat, i + 1)
    return out


def patch(d):
    """Patch by byte pattern so that the same code serves both tapes; returns the addresses patched."""
    m = d.m
    src = Driver().m
    where = {}
    # panel word: LD A,(IX+12); CP 160   -> LD A,160; NOP; CP 160
    a = [x for x in find_all(m, bytes([0xDD, 0x7E, 12, 0xFE, 160]))]
    for x in a:
        m[x:x + 3] = [0x3E, 160, 0]
    where['panel word'] = a
    # information screen: LD A,(IX+12); CALL print
    a = [x for x in find_all(m, bytes([0xDD, 0x7E, 12, 0xCD])) if x > 30000]
    for x in a:
        m[x:x + 3] = [0x3E, 160, 0]
    where['information screen'] = a
    # loss after a hit: LD A,(damage); LD B,(IX+8); CALL divide; LD A,C; SLA A x4; CP (IX+12)
    a = find_all(m, bytes([0x79, 0xCB, 0x27, 0xCB, 0x27, 0xCB, 0x27, 0xCB, 0x27, 0xDD, 0xBE, 12]))
    for x in a:
        m[x] = 0xC9
    where['loss after a hit'] = a
    # melee against terrain: LD A,(IX+12); ADD A,(IY+5); CP (IX+11) ... LD (IX+12),A  (17 bytes) -> JR over
    a = find_all(m, bytes([0xDD, 0x7E, 12, 0xFD, 0x86, 5, 0xDD, 0xBE, 11]))
    for x in a:
        m[x:x + 2] = [0x18, 15]
    where['terrain gain'] = a
    # adjusting routine: LD (36630),IX; LD HL,(36630); LD D,0 -> jump to a stub that returns if the offset is 11
    a = [x for x in find_all(m, bytes([0xDD, 0x22])) if bytes(m[x + 4:x + 5]) == b'\x2a' and bytes(m[x + 7:x + 9]) == b'\x16\x00']
    for x in a:
        first = list(m[x:x + 4])
        off = m[x + 10] + 256 * m[x + 11]
        stub = [0xF5, 0x3A, off & 255, off >> 8, 0xFE, 11, 0x20, 2, 0xF1, 0xC9, 0xF1] + first + [0xC3, (x + 4) & 255, (x + 4) >> 8]
        m[23310:23310 + len(stub)] = stub
        m[x:x + 3] = [0xC3, 23310 & 255, 23310 >> 8]
    where['adjusting routine'] = a
    return where


def set_all(d, off, v):
    for u in range(200, 255):
        d.setub(u, off, v)


def snapshot(d, off):
    """A digest of all RAM (with the varied byte of every unit blanked) and every register."""
    m = bytearray(bytes(d.m[16384:65536]))
    for u in range(200, 255):
        m[46600 + 40 * (u - 200) + off - 16384] = 0
    return hashlib.md5(bytes(m) + repr(tuple(d.g.reg)).encode()).hexdigest()


ORDERS = ['Q', 'W', 'E', 'A', 'D', 'Z', 'X', 'C', 'P1', 'M', 'O1', 'O2', 'L', 'I']
STEP = {(-1, -1): 'Q', (-1, 0): 'W', (-1, 1): 'E', (0, -1): 'A', (0, 1): 'D', (1, -1): 'Z', (1, 0): 'X', (1, 1): 'C'}


class Stuck(Exception):
    pass


def ready(d, control, limit=300):
    """Leave whatever panel is open and wait for the human control loop, so that nothing is touched while another routine is running. K is tapped, not held: some of the
    game's pauses wait for all keys to be released."""
    for _ in range(limit):
        d.g.tracer.down = {'K'}
        d.frames(5)
        d.g.tracer.down = set()
        if d.g.run_until(control, 10):      # stops exactly at the start of the loop: a safe place to call the drawing routines
            return True
    raise Stuck


def play(args):
    two, off, value, seed, turns = args
    cls = Driver2 if two else Driver
    sh = -4680 if two else 0
    control = 25966 if two else 30646
    d = cls()
    where = patch(d)
    rnd = random.Random(seed)
    live = [u for u in range(200, 255) if d.find(u)]
    raiders = [u for u in live if d.ub(u, 18) == 0]
    ops = [u for u in live if d.ub(u, 18) == 1]
    for r in range(24, 32):
        for c in range(2, 20):
            if d.cell(r, c) < 200:
                d.setcell(r, c, 0)
    cells = [(r, c) for r in range(25, 31) for c in range(4, 15) if d.cell(r, c) == 0]
    rnd.shuffle(cells)
    placed = rnd.sample(raiders, 9) + rnd.sample(ops, 9)
    for u in placed:
        d.move_unit(u, *cells.pop())
        if not d.ub(u, 19) and 146 <= d.ub(u, 21) <= 154:
            d.setub(u, 19, d.ub(u, 21)); d.setub(u, 1, d.ub(u, 22))
    d.setcell(*cells.pop(), 42); d.setcell(*cells.pop(), 125)      # a defence laser and a reactor to hit
    for k in range(32):
        d.m[31223 + sh + k] = rnd.randrange(256)
    set_all(d, off, value)
    side_addr = 31253 if two else 35933
    snaps, orders, half, stop = [], 0, 0, ''
    d.g.exec_map.clear()
    con0 = {u: d.ub(u, 9) for u in live}
    try:
        for t in range(turns * (2 if two else 1)):
            ready(d, control)
            side = d.m[side_addr]
            mine = [u for u in placed if d.ub(u, 18) == side and d.find(u) and d.ub(u, 9)]
            for u in mine:
                for _ in range(4):
                    ready(d, control)
                    if not d.find(u):
                        break
                    d.select(u)
                    if not d.find(u):
                        break
                    r, c = d.find(u)
                    foes = sorted((max(abs(p[0] - r), abs(p[1] - c)), v, p) for v in placed if d.ub(v, 18) != side and (p := d.find(v)))
                    top, left = d.m[33464 + sh], d.m[33465 + sh]
                    near = [f for f in foes if f[0] <= 4 and 0 <= f[2][0] - top <= 10 and 0 <= f[2][1] - left <= 10]
                    x = rnd.random()
                    orders += 1
                    if near and near[0][0] == 1 and x < 0.4:
                        p = near[0][2]
                        d.press(STEP[(p[0] - r, p[1] - c)]); d.frames(250)
                    elif near and x < 0.7:
                        p = near[0][2]
                        d.press('F'); d.frames(30)
                        shot = rnd.choice('112U')
                        if d.m[33023 + sh]:      # really in fire mode (not refused): the cursor is in pixels
                            d.m[34014 + sh] = (p[0] - d.m[33464 + sh]) * 16 + 8
                            d.m[34015 + sh] = (p[1] - d.m[33465 + sh]) * 16 + 8
                            d.press(shot); d.frames(300)
                    else:
                        for k in rnd.choice(ORDERS):
                            d.press(k); d.frames(60)
                    snaps.append(snapshot(d, off))
            ready(d, control)
            d.g.tracer.down = {'0'}
            d.frames(12)
            d.g.tracer.down = set()
            if not d.g.run_until(control, 20000):
                stop = 'game over or no return to the control loop'
                snaps.append(snapshot(d, off))
                break
            half += 1
            snaps.append(snapshot(d, off))
    except Stuck:
        stop = 'did not come back to the control loop'
    lost = sum(max(0, con0[u] - d.ub(u, 9)) for u in live)
    dead = sum(1 for u in live if d.ub(u, 9) == 0)
    return snaps, where, dead, lost, set(d.g.exec_map), orders, half, stop


def run(log):
    with multiprocessing.Pool(2) as pool:
        for two, label, games in ((0, '1 Player', 20), (1, '2 Players', 20)):
            jobs = [(two, 12, v, seed, 3) for seed in range(games) for v in (0, 255)]
            res = pool.map(play, jobs, 1)
            log(f'{label}: patched at {res[0][1]}')
            pairs = list(zip(res[::2], res[1::2]))
            seen = set().union(*(a[4] for a, b in pairs))
            log(f'{label}, morale 0 against 255: {sum(a[0] == b[0] for a, b in pairs)} of {games} games identical throughout ({sum(len(a[0]) for a, b in pairs)} comparisons of all RAM and '
                f'registers); in the morale 0 games: {sum(a[5] for a, b in pairs)} orders, {sum(a[6] for a, b in pairs)} finished turns, {sum(a[2] for a, b in pairs)} deaths, '
                f'{sum(a[3] for a, b in pairs)} points of damage; {len(seen)} different instruction addresses run; games cut short: {[a[7] for a, b in pairs if a[7]]}')
            jobs = [(two, 33, v, seed, 3) for seed in range(4) for v in (0, 255)]
            res = pool.map(play, jobs, 1)
            pairs = list(zip(res[::2], res[1::2]))
            log(f'{label}, control, stamina 0 against 255: {sum(a[0] == b[0] for a, b in pairs)} of 4 games identical')
