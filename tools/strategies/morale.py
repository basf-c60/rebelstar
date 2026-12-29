"""Does morale change anything? The same 30 random seeds are run with the firer's morale at 0 (PANICKED) and at its maximum, for
a melee attack, an aimed shot and the number of action points a unit has when its turn begins. The results are compared exactly."""
from drive import Driver, name
from combat import setup, aim, FIRER, TARGET


def melee(seed, morale):
    d, f, t = setup(seed + 7000, gap=1, weapon=0, ammo=0)
    d.setub(FIRER, 12, morale)
    d.select(FIRER)
    con0, ap0 = d.ub(TARGET, 9), d.ub(FIRER, 7)
    d.press('D')
    d.frames(300)
    return d.m[38961], ap0 - d.ub(FIRER, 7), con0 - d.ub(TARGET, 9)


def shot(seed, morale):
    d, f, t = setup(seed + 9000, gap=6, weapon=146, ammo=6)
    d.setub(FIRER, 12, morale)
    d.select(FIRER)
    con0, ap0, am0 = d.ub(TARGET, 9), d.ub(FIRER, 7), d.ub(FIRER, 1)
    aim(d, t)
    d.frames(200)
    return ap0 - d.ub(FIRER, 7), am0 - d.ub(FIRER, 1), con0 - d.ub(TARGET, 9)


def run1(log):
    mx = Driver().ub(FIRER, 11)
    for label, fn in (('melee (chance, AP cost, damage)', melee), ('aimed shot (AP cost, ammunition, damage)', shot)):
        same = 0
        diff = []
        for s in range(30):
            a, b = fn(s, 0), fn(s, mx)
            if a == b:
                same += 1
            else:
                diff.append((s, a, b))
        log(f'{label}: 30 seeds, morale 0 against morale {mx}: identical in {same}; different: {diff}')
    # action points at the start of a turn
    for morale in (0, mx):
        d = Driver()
        d.setub(FIRER, 12, morale)
        d.setub(FIRER, 7, 0)
        d.press('0')
        d.frames(400)
        log(f'morale {morale}: Raider AP after a new turn began {[d.ub(u, 7) for u in (FIRER, TARGET)]}, AP allowance {d.ub(FIRER, 6)}')


def run2(log):
    """Hit rates over many seeds: the game's chance is 24%, so any real effect of morale would show as a different rate. The
    same morale run twice measures the noise."""
    mx = Driver().ub(FIRER, 11)
    for morale in (0, mx, 0, mx):
        h = sum(melee(s, morale)[2] > 0 for s in range(150))
        log(f'melee, morale {morale}: {h}/150 attacks did damage')


def run(log):
    run1(log)
    run2(log)
