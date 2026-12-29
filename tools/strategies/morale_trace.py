"""Why does a PANICKED unit hit less often in melee? Stop at the hit test (38916) and read the random number and the chance."""
from drive import Driver
from combat import setup, FIRER, TARGET


def one(seed, morale):
    d, f, t = setup(seed + 7000, gap=1, weapon=0, ammo=0)
    d.setub(FIRER, 12, morale)
    d.select(FIRER)
    d.g.tracer.down = {'D'}
    ok = d.g.run_until(38916, 400)
    d.g.tracer.down = set()
    return (d.g.reg[0], d.m[38961], d.m[31303], ok)


def run(log):
    mx = Driver().ub(FIRER, 11)
    for morale in (0, mx):
        rs = [one(s, morale) for s in range(20)]
        log(f'morale {morale}: (random number, chance, PC) {rs}')
        log(f'  hits (random < chance): {sum(r[0] < r[1] for r in rs)}/20')


def run(log):
    from morale import melee as _m
    mx = Driver().ub(FIRER, 11)
    # same morale, different phase: wait k extra frames after selecting the unit; the R register and FRAMES move on
    for k in (0, 1, 2, 3, 5, 7):
        hits = 0
        for s in range(100):
            d, f, t = setup(s + 7000, gap=1, weapon=0, ammo=0)
            d.setub(FIRER, 12, mx)
            d.select(FIRER)
            d.frames(k)
            con0 = d.ub(TARGET, 9)
            d.press('D')
            d.frames(300)
            hits += d.ub(TARGET, 9) < con0
        log(f'morale {mx}, {k} extra frames before the attack: {hits}/100 attacks did damage')
