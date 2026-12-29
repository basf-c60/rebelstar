"""2 Players game: what can the MINER DROID (unit 235) do? Weapon skill 255, unarmed damage row 9 (0 against everything), nothing carried, flags 1 (a droid,
but it may pick up, drop and change objects). The SERVO DROID (unit 241: weapon skill 0, unarmed damage row 13, flags 1) does the same things as a control."""
import random
from drive2 import Driver2, SH, MAP, TERRBASE, OBJBASE, OBJTAB, N2
from two_flow import end_turn
from combat import open_strip

MINER, SERVO = 235, 241
FIREMODE = 33023 + SH      # not 0 in fire mode
CHANCE = 38961 + SH        # melee chance to hit
GUNS = (146, 147, 149, 150, 152, 154)
DIRS = {'A': (0, -1), 'D': (0, 1), 'W': (-1, 0), 'X': (1, 0)}


def nm(o):
    return N2[o].replace('- ', '-') if o else 'nothing'


def run(log):
    d = Driver2()
    raiders_turn = d.g.save_state()
    end_turn(d)
    ops_turn = d.g.save_state()

    def fresh(state, keep, seed=1):
        d.g.load_state(state)
        d.clear_units(set(keep))
        rnd = random.Random(seed + 4000)
        for k in range(32):
            d.m[31223 + SH + k] = rnd.randrange(256)
        d.m[23672] = rnd.randrange(256)

    def hold(u, o, ammo):
        for off, v in ((19, o), (1, ammo), (21, o), (22, ammo)):
            d.setub(u, off, v)

    log('## The records')
    for u in (MINER, SERVO):
        log(f'{N2[u]} ({u}): action points {d.ub(u, 6)}, constitution {d.ub(u, 8)}, armour {d.ub(u, 13)}, size {d.ub(u, 3)}, weapon skill {d.ub(u, 16)}, strength {d.ub(u, 17)}, '
            f'unarmed damage row {d.ub(u, 15)}: {[d.m[40748 + 8 * d.ub(u, 15) + c] for c in range(3)]} against humans, droids and terrain; flags {d.ub(u, 39):08b}; found at {d.find(u)}')

    log('## Fire mode (key F) with each weapon in use and 9 rounds in it')
    for u in (MINER, SERVO):
        res = []
        for o in GUNS:
            fresh(ops_turn, [u])
            d.move_unit(u, *open_strip(d, 4))
            hold(u, o, 9)
            d.select(u)
            ok = 'K=CANCEL' in d.panel()
            d.press('F'); d.frames(60)
            res.append(f'{nm(o)}: ' + ('fire mode' if d.m[FIREMODE] else 'nothing happens') + ('' if ok else ' (NOT SELECTED)'))
        log(f'{N2[u]}: ' + '; '.join(res))

    log('## Melee: 60 blows each at a Raider in the next cell, whose armour is set to 0 and constitution to 250')
    for u in (MINER, SERVO):
        for target in (202, 208):
            for o in (0, 146, 150, 153):
                dm, costs, chances = [], set(), set()
                for seed in range(60):
                    fresh(ops_turn, [u, target], seed)
                    r, c = open_strip(d, 4)
                    d.move_unit(u, r, c); d.move_unit(target, r, c + 1)
                    d.setub(target, 13, 0); d.setub(target, 8, 250); d.setub(target, 9, 250)
                    hold(u, o, 6 if o else 0)
                    d.select(u)
                    ap = d.ub(u, 7)
                    d.press('D'); d.frames(250)
                    dm.append(250 - d.ub(target, 9)); costs.add(ap - d.ub(u, 7)); chances.add(d.m[CHANCE])
                hits = [x for x in dm if x]
                log(f'{N2[u]} against {N2[target]}, holding {nm(o)}: chance {sorted(chances)}, action points {sorted(costs)}, {len(hits)} of 60 blows did damage, largest {max(dm)}')

    log('## Blows at terrain: 60 each at a defence laser (toughness 7) and a security door (toughness 40)')
    for u in (MINER, SERVO):
        for t in (42, 66):
            for o in (0, 153):
                n, costs = 0, set()
                for seed in range(60):
                    fresh(ops_turn, [u], seed)
                    r, c = open_strip(d, 4)
                    d.move_unit(u, r, c); d.setcell(r, c + 1, t)
                    hold(u, o, 0)
                    d.select(u)
                    ap = d.ub(u, 7)
                    d.press('D'); d.frames(250)
                    n += d.cell(r, c + 1) != t; costs.add(ap - d.ub(u, 7))
                log(f'{N2[u]} holding {nm(o)} against terrain {t} (toughness {d.m[TERRBASE + 10 * t + 4]}): destroyed {n} of 60 times, action points {sorted(costs)}')

    log('## Picking up what lies on the map: the droid is put beside an object, walks onto it and presses P, then 1')
    seen = set()
    for i in range(200):
        o, r, c, under, ammo = d.m[OBJTAB + 5 * i:OBJTAB + 5 * i + 5]
        if not o or o in seen:
            continue
        fresh(ops_turn, [MINER])
        spot = next(((k, r - a, c - b) for k, (a, b) in DIRS.items() if d.cell(r - a, c - b) == 0), None)
        if not spot:
            continue
        seen.add(o)
        k, rr, cc = spot
        d.move_unit(MINER, rr, cc)
        d.select(MINER)
        a0 = d.ub(MINER, 7)
        d.press(k); d.frames(60)
        a1, at = d.ub(MINER, 7), d.find(MINER)
        d.press('P'); d.frames(40); d.press('1'); d.frames(120)
        log(f'{nm(o)} at {(r, c)}: walked to {at} for {a0 - a1}; after P and 1 it carries {[nm(d.ub(MINER, s)) for s in (21, 23, 25, 27) if d.ub(MINER, s)]}, in use {nm(d.ub(MINER, 19))}, action points {a1} -> {d.ub(MINER, 7)}')

    log('## Keys: a security door with the KEY in use; a switched-off droid with the DROID KEY in use')
    fresh(ops_turn, [MINER])
    d.move_unit(MINER, 8, 43); hold(MINER, 171, 0); d.select(MINER); a0 = d.ub(MINER, 7)
    d.press('W'); d.frames(80)
    log(f'KEY at the door (7,43): map code 67 -> {d.cell(7, 43)}, action points {a0} -> {d.ub(MINER, 7)}')
    fresh(ops_turn, [MINER, 239])
    r, c = open_strip(d, 4)
    d.move_unit(MINER, r, c); d.move_unit(239, r, c + 1); hold(MINER, 165, 0); d.select(MINER); a0, f0 = d.ub(MINER, 7), d.ub(239, 39)
    d.press('D'); d.frames(80)
    log(f'DROID KEY on Sentry droid 239: flags {f0:08b} -> {d.ub(239, 39):08b}, action points {a0} -> {d.ub(MINER, 7)}')

    log('## Squeezing past: a friendly unit steps into the droid in a corridor one cell wide, then on')
    for u in (MINER, SERVO):
        for mover in (227, 244):
            fresh(ops_turn, [u, mover])
            r, c = open_strip(d, 4)
            for k in range(-1, 5):
                d.setcell(r - 1, c + k, 1); d.setcell(r + 1, c + k, 1)
            d.move_unit(mover, r, c); d.move_unit(u, r, c + 1)
            d.select(mover)
            d.press('D'); d.frames(120); d.press('D'); d.frames(120)
            log(f'{N2[mover]} (size {d.ub(mover, 3)}) into {N2[u]} (size {d.ub(u, 3)}): from {(r, c)} to {d.find(mover)}')

    log('## Killed while carrying an AUTO-RIFLE and a KEY (constitution set to 1, blows from Leon Trotsky with a LIGHT SABRE)')
    for u in (MINER, 238):
        for seed in range(40):
            fresh(raiders_turn, [201, u], seed)
            r, c = open_strip(d, 4)
            d.move_unit(201, r, c); d.move_unit(u, r, c + 1)
            hold(201, 153, 0)
            for s, o in ((21, 150), (23, 171)):
                d.setub(u, s, o)
            d.setub(u, 9, 1); d.setub(u, 13, 0)
            d.select(201); d.press('D'); d.frames(300)
            if d.ub(u, 9) == 0:
                break
        left = [nm(d.m[OBJTAB + 5 * i]) for i in range(200) if d.m[OBJTAB + 5 * i] and tuple(d.m[OBJTAB + 5 * i + 1:OBJTAB + 5 * i + 3]) == (r, c + 1)]
        log(f'{N2[u]}: dead {d.ub(u, 9) == 0}, left in the cell: {left}')
