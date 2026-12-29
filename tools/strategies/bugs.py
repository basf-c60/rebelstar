"""Tests of the suspected bugs."""
from drive import Driver, name, call, MAP
from sim import FRAME


def run_until_pc(d, pcs, frames=3000):
    """Run until the program counter reaches one of the addresses."""
    for _ in range(frames):
        for pc in pcs:
            pass
        hit = None
        # run frame by frame, stopping at the first of the addresses
        for pc in pcs:
            pass
        cond = d.g.run_tstates(FRAME, pcs[0])
        if cond == 3:
            return pcs[0]
    return None


def run_to_any(d, pcs, frames=3000):
    """Run one instruction-accurate frame at a time and report which address in pcs is reached first."""
    g = d.g
    for _ in range(frames):
        start = g.reg[25]
        while g.reg[25] < start + FRAME:
            for pc in pcs:
                pass
            r = g.run_tstates(500, -1)
            if g.reg[24] in pcs:
                return g.reg[24]
            if any(a in g.exec_map for a in pcs):
                return min(a for a in pcs if a in g.exec_map)
    return None


def run(log):
    # 1. Turn 80: destroy the ISAAC computer during the Raiders' 80th turn
    log('## Turn 80 with the ISAAC computer destroyed')
    for turn, destroyed in ((79, True), (79, False), (40, True)):
        d = Driver()
        d.m[30645] = turn + 1 - 1  # the turn number is incremented at the start of each game turn
        d.m[30645] = turn
        # we are in the Raiders' turn of game turn 1; set the number so that this is the given turn
        d.m[30645] = turn
        if destroyed:
            d.setcell(13, 38, 0)
        d.g.exec_map.clear()
        d.press('0')
        r = run_to_any(d, [30047, 30078, 25621], 4000)
        log(f'turn {turn}, computer destroyed={destroyed}: first reached {r} '
            f'({ {30047: "RAIDERS LOSE", 30078: "RAIDERS WIN", 25621: "Operatives play (game goes on)"}.get(r) })')

    # 2. Arrival: block a reinforcement's whole arrival area
    log('')
    log('## A unit that cannot be placed after 255 tries')
    for blocked in (False, True):
        d = Driver()
        u = 210  # Topper Henley (reinforcement)
        top, left, h, w = d.ub(u, 30), d.ub(u, 31), d.ub(u, 37), d.ub(u, 38)
        log(f'unit {u} {name(u)} area rows {top}-{top + h - 1}, columns {left}-{left + w - 1}')
        if blocked:
            for r in range(top, top + h):
                for c in range(left, left + w):
                    d.setcell(r, c, 1)  # wall
        d.setub(u, 29, 2)  # arrive next turn
        d.g.exec_map.clear()
        d.press('0')
        # run until the Raiders' next turn or a crash
        ok = False
        for _ in range(4000):
            d.frames(10)
            if d.m[35933] == 0 and d.m[30645] == 2 and 30646 in d.g.exec_map:
                ok = True
                break
            if not (16384 <= d.g.reg[24] < 65536) or d.g.reg[24] < 24700 and d.g.reg[24] > 16384:
                break
        log(f'blocked={blocked}: reached the Raiders\' turn 2: {ok}; unit on map: {d.find(u)}; PC={d.g.reg[24]}; '
            f'40666 executed: {40666 in d.g.exec_map}')
        if blocked:
            d.screen('work/obs/arrival_blocked.png')

    # 3. Score: destroy a piece of terrain by melee and look at the scores
    log('')
    log('## Scores after destroying terrain in melee')
    d = Driver()
    u = 200
    d.move_unit(u, 20, 10)
    # a weak piece of terrain next to the unit: map code 70 (CHAIR)
    d.setcell(20, 11, 70)
    log('chair record', [d.tb(70, k) for k in range(10)], 'unit morale', d.ub(u, 12))
    d.setub(u, 12, 100)
    for k in range(6):
        if d.cell(20, 11) != 70:
            break
        d.select(u)
        d.press('D')
        d.frames(150)
        d.press('K')
        d.frames(20)
        d.setub(u, 7, d.ub(u, 6))
    log('cell now', d.cell(20, 11), '| unit morale', d.ub(u, 12), '| scores', d.m[30606] + 256 * d.m[30607], d.m[30608] + 256 * d.m[30609])

    # 4. Zone closeness when both zones are 0
    log('')
    log('## Zone closeness factor (26966) for pairs of zones')
    d = Driver()
    for a, b in ((0, 0), (5, 5), (0, 5), (5, 0), (1, 0), (39, 38)):
        d.m[26962], d.m[26963] = a, b
        t0 = d.g.reg[25]
        call(d.g, 26966)
        log(f'zones {a},{b}: factor {d.g.reg[0]}, T-states {d.g.reg[25] - t0}')

    # 5. Names of units 229 and 240
    log('')
    log('## What the panel calls units 229 and 240')
    d = Driver()
    for u in (228, 229, 239, 240, 241):
        pos = d.find(u)
        d.view(*pos)
        log(u, 'type', d.ub(u, 0), 'leaves', name(d.ub(u, 4)), 'weapon', name(d.ub(u, 19)), '| panel UNIT:', d.panel().split('\n')[9:11])

    # 6. A switched-off droid cannot be selected
    log('')
    log('## Selecting the Raiders\' combat droid when switched off')
    for off in (False, True):
        d = Driver()
        if off:
            d.setub(208, 39, d.ub(208, 39) | 16)
        d.select(208)
        log(f'switched off={off}: panel top line', d.panel().split('\n')[:2])
