"""Melee with the LAWN MOWER in use, against the LIGHT SABRE and bare hands."""
from drive import Driver, name
from combat import setup, FIRER, TARGET


def run(log):
    for weapon in (166, 153, 0, 161, 163):
        hits, dmg, chance, cost = 0, [], None, None
        for seed in range(40):
            d, f, t = setup(seed + 5000, gap=1, weapon=weapon, ammo=0)
            d.select(FIRER)
            con0, ap0 = d.ub(TARGET, 9), d.ub(FIRER, 7)
            d.press('D')
            d.frames(300)
            if d.ub(TARGET, 9) < con0:
                hits += 1
                dmg.append(con0 - d.ub(TARGET, 9))
            chance, cost = d.m[38961], ap0 - d.ub(FIRER, 7)
        log(f'{name(weapon) if weapon else "bare hands"}: melee chance {chance}%, cost {cost} AP, '
            f'{hits}/40 attacks did damage, damage {sorted(dmg)}')
