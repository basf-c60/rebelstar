"""Does the bait work? One of the Raiders' combat droids opens both doors of its western airlock with its BLAST TORCH and stands in the inner doorway, the first cell of the way in that lies in an AI
zone; every other Raider stays where he landed, outside every zone. Level 8, eight games for each of the three airlocks, everything through the game's own keys. Logged: how many Operatives stand
within 15 cells of the doorway and how many are left in the eastern half (column 42 on) after each turn, by AI group; then the droid steps back into the airlock (when it has less than 22
constitution left, or after 9 turns), and for five more turns any Operative that still moves is counted.
At the end: the game's own sight routine (27111), asked whether an Operative at (24,15), where the two that moved had stood, sees a droid that has stepped back to (30,8) in the left airlock."""
import multiprocessing, collections
from plans import *

DOORS = {214: 'top left, zone 6', 208: 'left, zone 3', 209: 'bottom left, zone 1'}


def one(a):
    bait, seed = a
    c = Rush(8, seed)
    group = {u: c.ub(u, 17) - 200 for u in range(220, 255)}
    first = dict(c.operatives())
    post, back = Rush.BAIT[bait][4], Rush.BAIT[bait][5]
    c.BAIT = {bait: Rush.BAIT[bait]}
    rows, t0, moved, still = [], None, [], 0
    try:
        for _ in range(40):
            if t0 is None and c.bait_doors():
                t0 = c.turn()
            before = dict(c.operatives())
            gone = False
            if t0 is not None:
                if not c.find(bait):
                    return bait, seed, 'the droid died', rows, moved, first, group
                gone = still or c.ub(bait, 9) < 22 or c.turn() >= t0 + 9
                c.bait_step(bait, back if gone else post)
                if gone and c.find(bait) in c.zoned:
                    gone = False
            left = c.find(bait)
            c.end_turn()
            now = dict(c.operatives())
            if t0 is not None:
                if gone:
                    still += 1
                    moved.append(sorted(u for u in now if now[u] != before.get(u)))
                    if still == 5:
                        break
                else:
                    q = post[0]
                    near = collections.Counter(group[u] for u, p in now.items() if max(abs(p[0] - q[0]), abs(p[1] - q[1])) <= 15)
                    east = collections.Counter(group[u] for u, p in now.items() if p[1] >= 42)
                    rows.append((c.turn() - 1 - t0, c.ub(bait, 9) if c.find(bait) else 0, dict(sorted(near.items())), dict(sorted(east.items()))))
        return bait, seed, 'stepped back', rows, moved, first, group
    except (GameOver, Hang) as e:
        return bait, seed, f'{type(e).__name__} {e}', rows, moved, first, group


def run(log):
    with multiprocessing.Pool(2) as pool:
        res = pool.map(one, [(b, s) for b in DOORS for s in range(8)], 1)
    for b, name in DOORS.items():
        rs = [r for r in res if r[0] == b]
        log(f'## bait droid {b} in the inner doorway of the {name} airlock')
        for r in rs:
            start = collections.Counter(r[6][u] for u, p in r[5].items() if p[1] >= 42)
            log(f'seed {r[1]}: {r[2]}; in the east at the start by group {dict(sorted(start.items()))}')
            for t, con, near, east in r[3]:
                log(f'  turn {t}: droid constitution {con}; within 15 cells by group {near} (all {sum(near.values())}); in the east by group {east} (all {sum(east.values())})')
            log(f'  after it stepped back, Operatives that moved in each of the next turns: {r[4]}')
        n = max(len(r[3]) for r in rs)
        for t in range(n):
            x = [r[3][t] for r in rs if len(r[3]) > t]
            log(f'{b} mean after turn {t}: {len(x)} games, within 15 cells {sum(sum(q[2].values()) for q in x) / len(x):.1f}, in the east {sum(sum(q[3].values()) for q in x) / len(x):.1f}, of group 2 {sum(q[3].get(2, 0) for q in x) / len(x):.1f}, of group 5 {sum(q[3].get(5, 0) for q in x) / len(x):.1f}')
        log(f'{b}: outcomes {dict(collections.Counter(r[2] for r in rs))}; Operatives that moved after the droid had stepped back: {sum(len(m) for r in rs for m in r[4])} in {sum(len(r[4]) for r in rs)} turns')
    from ai12 import visible
    from aitest import Driver as D1, clear_units
    d = D1()
    clear_units(d, {237, 208})
    d.setcell(28, 10, 0)
    for op in ((24, 15), (25, 15)):
        d.move_unit(237, *op)
        d.move_unit(208, 30, 8)
        log(f'sight: an Operative at {op} sees the droid at (30, 8) through the open doorway (28, 10): {visible(d, 237, op, (30, 8))}')
