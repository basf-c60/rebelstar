"""More bug tests: the 80th turn, a blocked arrival, scores, and whether a
switched-off enemy droid still acts."""
from drive import Driver, name, call
from sim import FRAME


def run_to_any(d, pcs, frames=4000):
    g = d.g
    g.exec_map.clear()
    for _ in range(frames * 20):
        g.run_tstates(FRAME // 20, -1)
        hit = [a for a in pcs if a in g.exec_map]
        if hit:
            return hit[0]
    return None


def open_strip(d, length):
    for r in range(1, 49):
        for c in range(1, 79 - length):
            if all(d.cell(rr, cc) == 0 for rr in (r - 1, r, r + 1) for cc in range(c - 1, c + length + 1)):
                return r, c
    return None


def run(log):
    log('## The Raiders\' 80th turn')
    for turn, destroyed in ((80, True), (80, False), (79, True)):
        d = Driver()
        d.m[30645] = turn
        if destroyed:
            d.setcell(13, 38, 0)
        d.press('0')
        r = run_to_any(d, [30047, 30078, 25621])
        log(f'turn number {turn}, computer destroyed={destroyed}: first reached {r} '
            f'({ {30047: "RAIDERS LOSE", 30078: "RAIDERS WIN", 25621: "the Operatives play"}.get(r) })')

    log('')
    log('## A reinforcement whose arrival area is blocked')
    for blocked in (False, True):
        d = Driver()
        u = 210
        top, left, h, w = d.ub(u, 30), d.ub(u, 31), d.ub(u, 37), d.ub(u, 38)
        if blocked:
            for r in range(top, top + h):
                for c in range(left, left + w):
                    d.setcell(r, c, 1)
        d.setub(u, 29, 2)
        d.press('0')
        r = run_to_any(d, [40547])  # wait for the placement at the start of turn 2... (first call is the Operatives' at turn 1? no: only at a new turn)
        # now watch: either the Raiders' turn loop starts, or the RET at 40666 runs
        r2 = run_to_any(d, [30646, 40666], 3000)
        pc = d.g.reg[24]
        log(f'blocked={blocked}: after placement reached {r2}; unit on map at {d.find(u)}; PC now {pc}')
        if r2 == 40666:
            for _ in range(50):
                d.frames(1)
            log(f'  50 frames later PC={d.g.reg[24]} SP={d.g.reg[12]}')
            d.screen('work/obs/arrival_blocked.png')

    log('')
    log('## Destroying a defence laser (value 8) in melee: morale and scores')
    d = Driver()
    u = 200
    d.move_unit(u, 44, 27)  # just above the defence laser at row 45, column 27
    d.setub(u, 19, 153)     # LIGHT SABRE in use
    d.setub(u, 12, 100)
    tries = 0
    while d.cell(45, 27) == 42 and tries < 10:
        d.setub(u, 7, d.ub(u, 6))
        d.select(u)
        d.press('X')
        d.frames(200)
        d.press('K')
        d.frames(20)
        tries += 1
    log(f'after {tries} attacks: cell {d.cell(45, 27)}, unit morale {d.ub(u, 12)} (was 100), '
        f'scores Raiders {d.m[30606] + 256 * d.m[30607]}, Operatives {d.m[30608] + 256 * d.m[30609]}')

    log('')
    log('## Does a switched-off enemy Sentry droid still fire?')
    for off in (False, True):
        d = Driver()
        r, c = open_strip(d, 5)
        s, raider = 220, 200
        d.move_unit(s, r, c)
        d.move_unit(raider, r, c + 4)
        if off:
            d.setub(s, 39, d.ub(s, 39) | 16)
        before = d.ub(raider, 9)
        d.press('0')
        run_to_any(d, [24944], 6000)  # end of the game turn (back to BASIC)
        log(f'switched off={off}: sentry flags {d.ub(s, 39):08b}, sentry at {d.find(s)}, AP spent {d.ub(s, 34)}, '
            f'raider constitution {before} -> {d.ub(raider, 9)}, raider at {d.find(raider)}')
