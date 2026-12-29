"""Every event that changes morale, measured on all 55 unit records before and after (1 Player game).
1. A unit is hit and survives: 40 random hits on each of the 55 units (the damage routine 31394 called directly, armour 0, random constitution left), against the rule
   loss = 16 x (8 x damage / maximum constitution, rounded down), never below 0. Humans and droids counted separately.
2. A unit dies: one of each kind killed by an enemy and by a friend, with every unit at morale 100 (maxima as in the game). Logged: the killer, the dead unit's side, the other side, and the
   units that are dead or have not arrived yet. Then the same with everybody at the maximum, and at 1.
3. Things that might be expected to change it but are not in the code: three whole turns without fighting, a medi-probe, picking up and dropping, being wounded.
4. Coffee: a human Raider and a combat droid with a cup in use, 40 cups each for the human."""
import random
from drive import Driver, name, call
from aitest import clear_units, arena
from combat import open_strip

TYPES = ['human', 'sentry droid', 'android', 'master droid', 'patrol droid', 'combat droid']


def morale(d):
    return {u: d.ub(u, 12) for u in range(200, 255)}


def hit(d, killer, target, base, cell):
    d.m[37802], d.m[37803] = d.rec(killer) & 255, d.rec(killer) >> 8
    d.m[31388] = target
    d.m[35804], d.m[35805] = cell
    call(d.g, 31394, A=base)


def seed_pool(d, rnd):
    for k in range(32):
        d.m[31223 + k] = rnd.randrange(256)
    d.m[23672] = rnd.randrange(256)


def run(log):
    log('## 1. Hit and survived')
    rnd = random.Random(5)
    d = Driver()
    clear_units(d, {200, 220})
    r, c = open_strip(d, 4)
    tally = {}
    worst = {}
    for u in range(200, 255):
        t = 'human' if d.ub(u, 0) == 0 else 'droid'
        d.move_unit(u, r, c + 2)
        d.setub(u, 13, 0)
        mx = d.ub(u, 8)
        for _ in range(40):
            seed_pool(d, rnd)
            con, mor = rnd.randrange(1, mx + 1), rnd.choice((d.ub(u, 11), rnd.randrange(0, 256)))
            d.setub(u, 9, con); d.setub(u, 12, mor)
            hit(d, 200 if u != 200 else 201, u, rnd.randrange(1, max(2, mx // 2)), (r, c + 2))
            dam = con - d.ub(u, 9)
            if d.ub(u, 9) == 0:
                d.setcell(r, c + 2, u)
                continue
            loss = mor - d.ub(u, 12)
            want = min(mor, 16 * (8 * dam // mx))
            a = tally.setdefault(t, [0, 0, 0])
            a[0] += 1; a[1] += loss == want; a[2] += dam > 0 and loss == 0
            worst[t] = max(worst.get(t, 0), loss)
        d.setcell(r, c + 2, 0)
    for t, (n, ok, z) in tally.items():
        log(f'{t}: {n} hits survived, morale loss as the rule says in {ok}; {z} hits did damage but cost no morale; largest loss {worst[t]}')
    log('')
    log('## 2. Deaths')
    for start in (100, 'maximum', 1):
        for target, killer in ((202, 220), (202, 201), (208, 220), (220, 201), (230, 201), (240, 201), (250, 201), (250, 208), (220, 230)):
            d = Driver()
            r, c = open_strip(d, 4)
            d.move_unit(target, r, c + 2)
            for u in range(200, 255):
                d.setub(u, 12, d.ub(u, 11) if start == 'maximum' else start)
            d.setub(target, 13, 0); d.setub(target, 9, 1)
            absent = [u for u in range(200, 255) if d.find(u) is None]
            before = morale(d)
            seed_pool(d, rnd)
            for _ in range(20):
                hit(d, killer, target, 90, (r, c + 2))
                if d.ub(target, 9) == 0:
                    break
            after = morale(d)
            side = d.ub(target, 18)
            ch = {u: after[u] - before[u] for u in before}
            g = lambda us: sorted({ch[u] for u in us})
            log(f'everyone at {start}: {TYPES[d.ub(target, 0)]} {target} (value {d.ub(target, 2)}) killed by {TYPES[d.ub(killer, 0)]} {killer} ({"own side" if d.ub(killer, 18) == side else "enemy"}): '
                f'killer {ch[killer]:+d}; rest of the dead unit\'s side {g(u for u in ch if d.ub(u, 18) == side and u not in (killer, target))}; '
                f'other side {g(u for u in ch if d.ub(u, 18) != side and u != killer)}; units not on the map {g(u for u in absent if u != killer)}')
    log('')
    log('## 3. No change expected')
    from morale_ap import next_turn
    d = Driver()
    clear_units(d, set(range(200, 220)))
    for u in range(200, 255):
        d.setub(u, 12, 100)
    b = morale(d)
    for _ in range(3):
        next_turn(d)
    log('three whole turns with no fighting: morale changes', sorted({morale(d)[u] - b[u] for u in b}))
    d = Driver()
    r, c = open_strip(d, 3)
    d.move_unit(201, r, c); d.move_unit(202, r, c + 1)
    for off, v in ((19, 164), (21, 164), (1, 0), (22, 0)):
        d.setub(201, off, v)
    for u in range(200, 255):
        d.setub(u, 12, 100)
    d.setub(202, 9, 10)
    d.select(201); d.press('D'); d.frames(300)
    log(f'medi-probe: constitution of 202 10 -> {d.ub(202, 9)}; morale changes', sorted({x - 100 for x in morale(d).values()}))
    log('')
    log('## 4. Coffee')
    got = []
    for u, n in ((201, 40), (208, 3)):
        res = []
        for k in range(n):
            d = Driver()
            seed_pool(d, rnd)
            d.setub(u, 12, 100); d.setub(u, 33, 100)
            d.setub(u, 19, 173); d.setub(u, 21, 173); d.setub(u, 7, d.ub(u, 6))
            d.select(u)
            asked = 'COFFEE' in d.panel()
            d.press('Y'); d.frames(200)
            res.append((asked, d.ub(u, 12) - 100, d.ub(u, 33) - 100, d.ub(u, 7)))
        log(f'{name(u)} ({u}): asked {sorted({x[0] for x in res})}, morale gains {sorted(x[1] for x in res)}, stamina gains {sorted(x[2] for x in res)}, action points left {sorted({x[3] for x in res})}')
    d = Driver()
    log('droids: can they pick up (bit 1 of the flags set means no)?', sorted({d.ub(u, 39) >> 1 & 1 for u in range(200, 255) if d.ub(u, 0)}), 'humans:', sorted({d.ub(u, 39) >> 1 & 1 for u in range(200, 255) if not d.ub(u, 0)}))
