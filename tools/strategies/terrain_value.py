"""The 'value' of terrain: what the attacker gains when a piece of terrain with a value is destroyed, by melee and by a shot, whether
the gain stops at the maximum morale, and what the scores do. Only three terrain types have a value (map codes 42, 114, 125)."""
from drive import Driver, name
from combat import setup, aim, FIRER, TARGET


def attack(code, how, morale, seed):
    weapon = 153 if how == 'melee' else 146
    d, f, t = setup(seed, gap=1, weapon=weapon, ammo=6)
    d.setub(FIRER, 12, morale)
    d.setub(FIRER, 11, 230)
    d.setcell(t[0], t[1], code)
    for n in range(1, 60):
        d.setub(FIRER, 7, d.ub(FIRER, 6))
        d.setub(FIRER, 1, 6)
        d.select(FIRER)
        if how == 'melee':
            d.press('D')
        else:
            aim(d, t)
            d.press('1')
        d.frames(250)
        if d.cell(*t) != code:
            return n, d.cell(*t), d.ub(FIRER, 12), d.m[30606] + 256 * d.m[30607], d.m[30608] + 256 * d.m[30609]
        d.press('K')
        d.frames(10)
    return None


def run(log):
    names = {42: 'DEFENCE LASER', 114: 'ISAAC COMPUTER', 125: 'REACTOR', 70: 'CHAIR'}
    for code in (42, 114, 125):
        rec = [Driver().tb(code, k) for k in range(10)]
        log(f'{names[code]} (map code {code}): record {rec}: toughness {rec[4]}, value {rec[5]}')
        for how in ('melee', 'shot'):
            for morale in (100, 200):
                res = attack(code, how, morale, 11)
                log(f'  {how}, morale {morale} (maximum 230): attacks until destroyed / cell after / morale after / scores (Raiders, Operatives): {res}')
