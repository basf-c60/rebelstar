"""The 80th turn check, and what happens after the blocked-arrival RET."""
from drive import Driver
from sim import FRAME


def watch(d, pcs, frames=4000):
    g = d.g
    for _ in range(frames * 20):
        g.run_tstates(FRAME // 20, -1)
        hit = [a for a in pcs if a in g.exec_map]
        if hit:
            return hit[0]
    return None


def run(log):
    log('## The Raiders\' 80th turn')
    for turn, destroyed in ((80, True), (80, False), (79, True), (79, False)):
        d = Driver()
        d.m[30645] = turn
        if destroyed:
            d.setcell(13, 38, 0)
        d.g.exec_map.clear()
        d.press('0')
        r = watch(d, [30047, 30078, 25621])
        log(f'turn number {turn}, computer destroyed={destroyed}: first reached {r} '
            f'({ {30047: "RAIDERS LOSE", 30078: "RAIDERS WIN", 25621: "the Operatives play"}.get(r) })')

    log('')
    log('## After the RET at 40666 (blocked arrival area)')
    d = Driver()
    u = 210
    top, left, h, w = d.ub(u, 30), d.ub(u, 31), d.ub(u, 37), d.ub(u, 38)
    for r in range(top, top + h):
        for c in range(left, left + w):
            d.setcell(r, c, 1)
    d.setub(u, 29, 2)
    d.setub(211, 29, 2)  # a second Raider due on the same turn, later in the unit list
    log('normal SP in the Raiders\' turn loop:', d.g.reg[12])
    d.g.exec_map.clear()
    d.press('0')
    r = watch(d, [40666])
    log('reached 40666:', r == 40666, 'turn', d.m[30645], 'side', d.m[35933])
    d.g.exec_map.clear()
    r = watch(d, [30646], 2000)
    log('then reached the Raiders\' turn loop:', r == 30646, 'SP', d.g.reg[12], 'turn', d.m[30645])
    log('unit 211 (due the same turn) on the map:', d.find(211))
    # end this turn and see whether the game goes on
    d.press('0')
    d.g.exec_map.clear()
    r = watch(d, [30646, 0], 6000)
    log('after ending turn 2: reached', r, 'turn', d.m[30645], 'side', d.m[35933], 'SP', d.g.reg[12])
    d.screen('work/obs/arrival_after.png')
