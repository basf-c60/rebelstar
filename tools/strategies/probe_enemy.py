"""Stepping into an enemy droid with a DROID PROBE in use."""
from drive import Driver, name
from combat import setup, FIRER, TARGET


def run(log):
    for seed in range(5):
        d, f, t = setup(seed + 6000, gap=1, weapon=163, ammo=0)
        d.setub(TARGET, 9, 30)  # damaged enemy Sentry droid, maximum 200
        d.select(FIRER)
        ap0 = d.ub(FIRER, 7)
        d.press('D')
        d.frames(300)
        log(f'seed {seed}: firer AP {ap0}->{d.ub(FIRER, 7)}, enemy constitution 30->{d.ub(TARGET, 9)}, '
            f'firer still at {d.find(FIRER)}')
