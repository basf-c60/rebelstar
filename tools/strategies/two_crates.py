"""2 Players game: CRATES (object 162, weight 50, bulk 20) and the MINER DROID (unit 235, strength 120). Who can lift them, how many can be carried and at what cost,
do they stop shots, and how long does the droid need to fetch one in the game?"""
import random, heapq
from drive2 import Driver2, SH, MAP, TERRBASE, OBJBASE, OBJTAB, N2
from two_flow import end_turn
from combat import open_strip

MINER, CRATES = 235, 162
KEYS = {(0, -1): 'A', (0, 1): 'D', (-1, 0): 'W', (1, 0): 'X', (-1, -1): 'Q', (-1, 1): 'E', (1, -1): 'Z', (1, 1): 'C'}


def nm(o):
    return N2[o].replace('- ', '-') if o else 'nothing'


def run(log):
    d = Driver2()
    raiders_turn = d.g.save_state()
    end_turn(d)
    ops_turn = d.g.save_state()
    m = d.m

    def fresh(state, keep, seed=1):
        d.g.load_state(state)
        d.clear_units(set(keep))
        rnd = random.Random(seed + 5000)
        for k in range(32):
            m[31223 + SH + k] = rnd.randrange(256)
        m[23672] = rnd.randrange(256)

    def lay(o, r, c):
        """put an object on a cell of floor, as an entry of the object table"""
        i = next(i for i in range(200) if m[OBJTAB + 5 * i] == 0)
        for k, v in enumerate((o, r, c, d.cell(r, c), 0)):
            m[OBJTAB + 5 * i + k] = v
        d.setcell(r, c, o)

    def carried(u):
        return [nm(d.ub(u, s)) for s in (21, 23, 25, 27) if d.ub(u, s)]

    def here(r, c):
        return [nm(m[OBJTAB + 5 * i]) for i in range(200) if m[OBJTAB + 5 * i] and (m[OBJTAB + 5 * i + 1], m[OBJTAB + 5 * i + 2]) == (r, c)]

    log('## Who can lift them? By the records: an object can be picked up if the weight carried with it stays below twice the strength')
    who = [u for u in range(200, 255) if not d.ub(u, 39) & 2]
    for o in range(146, 175):
        w = m[OBJBASE + 16 * (o - 146) + 8]
        lift = [u for u in who if w < 2 * d.ub(u, 17)]
        if len(lift) < 5:
            log(f'{nm(o)} (weight {w}): only {[N2[u] for u in lift]} of the {len(who)} units that can pick things up')

    log('## Tested: a unit with empty slots walks onto the object, presses P, then 1')
    for u, state in ((MINER, ops_turn), (241, ops_turn), (230, ops_turn), (211, raiders_turn)):
        for o in (CRATES, 156, 160, 157, 158):
            if u != MINER and o != CRATES:
                continue
            fresh(state, [u])
            if not d.find(u) and u == 211:
                d.setub(u, 29, 0)
            r, c = open_strip(d, 4)
            d.move_unit(u, r, c); lay(o, r, c + 1)
            for s in range(21, 29):
                d.setub(u, s, 0)
            d.setub(u, 19, 0)
            d.select(u)
            a0 = d.ub(u, 7); d.press('D'); d.frames(80); a1 = d.ub(u, 7)
            d.press('P'); d.frames(40); d.press('1'); d.frames(150)
            log(f'{N2[u]} (strength {d.ub(u, 17)}) and {nm(o)} (weight {m[OBJBASE + 16 * (o - 146) + 8]}): stepped onto it for {a0 - a1}, then carries {carried(u)}, {a1 - d.ub(u, 7)} more action points')

    log('## How many crates at once, and the cost of a step on floor with them (action points set to 200 for the test, maximum 12)')
    fresh(ops_turn, [MINER])
    r, c = open_strip(d, 7)
    d.move_unit(MINER, r, c)
    for k in range(5):
        lay(CRATES, r, c + 1 + k)
    d.setub(MINER, 7, 200)
    d.select(MINER)
    for k in range(5):
        d.press('D'); d.frames(80)
        d.press('P'); d.frames(40); d.press('1'); d.frames(200); d.press('K'); d.frames(30); d.select(MINER)
        a0 = d.ub(MINER, 7)
        p0 = d.find(MINER)
        d.press('A'); d.frames(80); a1 = d.ub(MINER, 7); d.press('D'); d.frames(80)
        log(f'after crate {k + 1}: at {p0}, carries {len(carried(MINER))} crates; one step back costs {a0 - a1}')

    log('## Dropping one (M)')
    fresh(ops_turn, [MINER])
    r, c = open_strip(d, 4)
    d.move_unit(MINER, r, c)
    for s, v in ((19, CRATES), (21, CRATES), (23, CRATES)):
        d.setub(MINER, s, v)
    for step in range(2):
        d.select(MINER)
        a0 = d.ub(MINER, 7)
        d.press('M'); d.frames(150)
        log(f'drop {step + 1}: in the cell {here(r, c)}, still carries {carried(MINER)}, in use {nm(d.ub(MINER, 19))}, {a0 - d.ub(MINER, 7)} action points')
        d.setub(MINER, 19, CRATES)
        d.press('K'); d.frames(30)

    log('## Do they stop shots? Billy Bragg (LASER GUN, skill set to 9) fires 40 aimed shots at Tim, four cells away in a row, with things half way between them')
    for what in (None, CRATES, 156, 158):
        dm = []
        for seed in range(40):
            fresh(raiders_turn, [202, 230], seed)
            r, c = open_strip(d, 5)
            d.move_unit(202, r, c); d.move_unit(230, r, c + 4)
            if what:
                lay(what, r, c + 2)
            d.setub(202, 16, 9); d.setub(202, 19, 146); d.setub(202, 1, 6)
            d.setub(230, 9, 250); d.setub(230, 8, 250)
            d.select(202)
            d.press('F'); d.frames(30)
            top, left = m[33464 + SH], m[33465 + SH]
            m[34014 + SH] = (r - top) * 16 + 8
            m[34015 + SH] = (c + 4 - left) * 16 + 8
            d.press('1'); d.frames(400)
            dm.append(250 - d.ub(230, 9))
        after = d.cell(r, c + 2)
        log(f'{nm(what)} between them: chance on the panel {m[33084 + SH]}, {sum(1 for x in dm if x)} of 40 shots did damage; map code there afterwards {after}')

    log('## Fetching a crate in the game: the droid walks from where the game put it, by the direction keys, turn by turn; nobody else acts')
    def under(i):
        t = m[MAP + i]
        if 146 <= t < 200:
            return None                       # keep clear of objects
        return t if t < 146 else None

    def path(a, goal):
        q, seen = [(0, a, None)], {}
        while q:
            g, p, prev = heapq.heappop(q)
            if p in seen:
                continue
            seen[p] = prev
            if p == goal:
                out = []
                while seen[p] is not None:
                    out.append((p[0] - seen[p][0], p[1] - seen[p][1])); p = seen[p]
                return g, out[::-1]
            for (dr, dc) in KEYS:
                n = (p[0] + dr, p[1] + dc)
                if not (0 <= n[0] < 50 and 0 <= n[1] < 80) or n in seen:
                    continue
                t = 0 if n == goal else under(n[0] * 80 + n[1])
                if t is None:
                    continue
                w = m[TERRBASE + 10 * t + 1]
                if w > 12:
                    continue
                heapq.heappush(q, (g + w + (w // 2 if dr and dc else 0), n, p))
        return None, []
    for start in range(6):
        d.g.load_state(raiders_turn)
        rnd = random.Random(start)
        cells = [(r, c) for r in range(3, 35) for c in range(11, 28) if d.cell(r, c) == 0]
        if start:
            d.move_unit(MINER, *rnd.choice(cells))
        s0 = d.find(MINER)
        end_turn(d)
        crates = [(m[OBJTAB + 5 * i + 1], m[OBJTAB + 5 * i + 2]) for i in range(200) if m[OBJTAB + 5 * i] == CRATES]
        t0 = m[25701]
        done = False
        for turn in range(30):
            d.select(MINER)
            while True:
                p = d.find(MINER)
                g, steps = min((path(p, q) for q in crates), key=lambda x: x[0] or 9999)
                if not steps:
                    break
                a0 = d.ub(MINER, 7)
                d.press(KEYS[steps[0]]); d.frames(30)
                if d.find(MINER) == p:
                    break
            if d.find(MINER) in crates and d.ub(MINER, 7) >= 3:
                d.press('P'); d.frames(40); d.press('1'); d.frames(150)
                done = bool(carried(MINER))
            if done:
                break
            d.press('K'); d.frames(30)
            end_turn(d); end_turn(d)
        log(f'from {s0}: picked up {carried(MINER)} at {d.find(MINER)} in turn {m[25701]}')
