"""Which figures does the game never use? For every byte of the 40-byte unit records, the 16-byte object records and the 10-byte terrain records, the same game is played with the records
as they are and again with that byte changed to a random value in every record (a different one in each), and all of RAM (apart from the changed bytes) and every register are compared after
every order and turn. If nothing in the game uses the byte, the two games stay the same; a byte that is used makes them come apart. Bits of the two flag bytes (unit byte 39, object byte 0)
are also tried one at a time. Both tapes, three games for each byte. Each game: nine units of each side put close together with four random orders each every turn (melee, aimed and
snap shots, opportunity fire, moves, pick up, drop, change, load, information), three to five turns, with the three defence lasers already destroyed so that reinforcements arrive.
Objects lie among the units so that they can be picked up."""
import random, multiprocessing, sys
from drive import Driver
from drive2 import Driver2
from morale_isolate import ready, Stuck, ORDERS, STEP

TABLES = {'unit': (46600, 40, 55), 'object': (61950, 16, 29), 'terrain': (62440, 10, 146)}


def lay_out(two, seed):
    cls = Driver2 if two else Driver
    sh = -4680 if two else 0
    d = cls()
    rnd = random.Random(seed)
    live = [u for u in range(200, 255) if d.find(u)]
    for r in range(24, 32):
        for c in range(2, 20):
            if d.cell(r, c) < 200:
                d.setcell(r, c, 0)
    cells = [(r, c) for r in range(25, 31) for c in range(4, 15) if d.cell(r, c) == 0]
    rnd.shuffle(cells)
    placed = rnd.sample([u for u in live if d.ub(u, 18) == 0], 9) + rnd.sample([u for u in live if d.ub(u, 18) == 1], 9)
    for u in placed:
        d.move_unit(u, *cells.pop())
        if not d.ub(u, 19) and 146 <= d.ub(u, 21) <= 154:
            d.setub(u, 19, d.ub(u, 21)); d.setub(u, 1, d.ub(u, 22))
    for t in (42, 125, 101, 76, 115, 124, 90, 77):      # some terrain: laser, reactor, rubble, chairs, bush, grass, belt, coffee machine
        d.setcell(*cells.pop(), t)
    for i in range(4000):
        if d.m[50000 + i] == 42 and not (24 <= i // 80 < 32 and i % 80 < 20):
            d.m[50000 + i] = 0
    for o in (167, 169, 153, 161, 173, 164, 162):
        r, c = cells.pop()
        for k in range(200):
            a = 63900 + 5 * k
            if d.m[a] == 0:
                d.m[a:a + 5] = [o, r, c, 0, 5]
                break
        d.setcell(r, c, o)
    for k in range(32):
        d.m[31223 + sh + k] = rnd.randrange(256)
    return d, rnd, placed, live, sh


def play(two, seed, turns, change=None, base=None):
    """change: (table, offset, bit or None). base: the list of snapshots to compare with; returns at the first difference. Without base, returns the snapshots."""
    d, rnd, placed, live, sh = lay_out(two, seed)
    control = 25966 if two else 30646
    side_addr = 31253 if two else 35933
    mask = []
    if change:
        t, off, bit = change
        b, size, n = TABLES[t]
        r2 = random.Random(seed * 1000 + off)
        for i in range(n):
            a = b + size * i + off
            mask.append(a - 16384)
            d.m[a] = (d.m[a] ^ (1 << bit)) if bit is not None else r2.choice([x for x in range(256) if x != d.m[a]])
    snaps = []

    def snap():
        m = bytearray(bytes(d.m[16384:65536]))
        reg = tuple(d.g.reg)
        if base is None:
            snaps.append((bytes(m), reg))
            return False
        k = len(snaps)
        snaps.append(None)
        if k >= len(base):
            return True
        bm = bytearray(base[k][0])
        for a in mask:
            m[a] = bm[a] = 0
        if m == bm and reg == base[k][1]:
            return False
        diff = [i + 16384 for i in range(len(m)) if m[i] != bm[i]]
        play.where = (k, len(diff), all(a < 23296 for a in diff), diff[:6])
        return True

    play.where = None
    try:
        for t in range(turns * (2 if two else 1)):
            ready(d, control)
            side = d.m[side_addr] & 1
            mine = [u for u in placed if (u < 220) == (side == 0) and d.find(u)]
            for u in mine:
                for _ in range(4):
                    ready(d, control)
                    if not d.find(u):
                        break
                    d.select(u)
                    if not d.find(u):
                        break
                    r, c = d.find(u)
                    foes = sorted((max(abs(p[0] - r), abs(p[1] - c)), v, p) for v in placed if (v < 220) != (side == 0) and (p := d.find(v)))
                    top, left = d.m[33464 + sh], d.m[33465 + sh]
                    near = [f for f in foes if f[0] <= 4 and 0 <= f[2][0] - top <= 10 and 0 <= f[2][1] - left <= 10]
                    x = rnd.random()
                    if near and near[0][0] == 1 and x < 0.35:
                        p = near[0][2]
                        d.press(STEP[(p[0] - r, p[1] - c)]); d.frames(250)
                    elif near and x < 0.6:
                        p = near[0][2]
                        d.press('F'); d.frames(30)
                        shot = rnd.choice('112U')
                        if d.m[33023 + sh]:
                            d.m[34014 + sh] = (p[0] - d.m[33464 + sh]) * 16 + 8
                            d.m[34015 + sh] = (p[1] - d.m[33465 + sh]) * 16 + 8
                            d.press(shot); d.frames(300)
                    else:
                        for k in rnd.choice(ORDERS):
                            d.press(k); d.frames(60)
                    if snap():
                        return snaps, d
            ready(d, control)
            d.g.tracer.down = {'0'}
            d.frames(12)
            d.g.tracer.down = set()
            if not d.g.run_until(control, 20000):
                snap()
                break
            if snap():
                return snaps, d
    except Stuck:
        if base is not None and len(snaps) < len(base):
            play.where = play.where or (len(snaps), 0, False, ['stuck'])
    return snaps, d


def job(a):
    two, seed, changes, turns = a
    base, d = play(two, seed, turns)
    arrived = sum(1 for u in range(200, 255) if d.find(u))
    out = {}
    for ch in changes:
        play(two, seed, turns, ch, base)
        out[ch] = play.where
    return two, seed, len(base), out


def run(log):
    changes = [(t, o, None) for t, (b, size, n) in TABLES.items() for o in range(size)] + [('unit', 39, b) for b in range(8)] + [('object', 0, b) for b in range(8)]
    jobs = [(two, seed, changes, 5 if not two else 3) for two in (0, 1) for seed in (1, 2, 3)]
    with multiprocessing.Pool(2) as pool:
        res = list(pool.imap(job, jobs, 1))
    for two, label in ((0, '1 Player'), (1, '2 Players')):
        rs = [r for r in res if r[0] == two]
        log(f'## {label}: three games of {[r[2] for r in rs]} comparisons')
        same = []
        for ch in changes:
            w = [r[3][ch] for r in rs]
            nm = f'{ch[0]} byte {ch[1]}' + (f' bit {ch[2]}' if ch[2] is not None else '')
            if all(x is None for x in w):
                same.append(nm)
            else:
                log(f'{nm}: used (games came apart: {sum(x is not None for x in w)} of 3; first difference at comparison {[x and x[0] for x in w]}, only on the screen: {[x and x[2] for x in w]})')
        log(f'{label}, no difference in any of the three games: ' + '; '.join(same))
