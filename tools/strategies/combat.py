"""Firing and melee: costs, chance to hit, ammunition, damage, and
opportunity fire. The firer and target are put on open floor by hand."""
from drive import Driver, name, call
import random

FIRER, TARGET = 201, 220   # Leon Trotsky (laser gun, skill 2) and a Sentry droid


def open_strip(d, length):
    for r in range(1, 49):
        for c in range(1, 79 - length):
            if all(d.cell(rr, cc) == 0 for rr in (r - 1, r, r + 1) for cc in range(c - 1, c + length + 1)):
                return r, c
    return None


def setup(seed, gap=4, weapon=146, ammo=6):
    d = Driver()
    r, c = open_strip(d, gap + 1)
    d.move_unit(FIRER, r, c)
    d.move_unit(TARGET, r, c + gap)
    d.setub(FIRER, 19, weapon)
    d.setub(FIRER, 1, ammo)
    d.setub(FIRER, 21, weapon)
    d.setub(FIRER, 22, ammo)
    d.setub(TARGET, 13, 0)    # no armour, so every hit shows
    d.setub(TARGET, 9, 200)   # plenty of constitution
    d.setub(TARGET, 8, 200)
    rnd = random.Random(seed)
    for k in range(32):
        d.m[31223 + k] = rnd.randrange(256)
    d.m[23672] = rnd.randrange(256)
    return d, (r, c), (r, c + gap)


def aim(d, target):
    """Enter fire mode and put the fire cursor on the middle of the target cell."""
    d.press('F')
    d.frames(30)
    top, left = d.m[33464], d.m[33465]
    d.m[34014] = (target[0] - top) * 16 + 8
    d.m[34015] = (target[1] - left) * 16 + 8


def run(log):
    log('## Aimed shots with a LASER GUN at a Sentry droid 4 cells away (armour set to 0)')
    hits = 0
    n = 60
    dmg = []
    for seed in range(n):
        d, f, t = setup(seed)
        d.select(FIRER)
        aim(d, t)
        if seed == 0:
            log('panel in fire mode:', ' / '.join(l for l in d.panel().split('\n') if l))
            log('chance', d.m[33084], 'aimed cost', d.m[33085], 'snap cost', d.m[33086])
        ap0, con0 = d.ub(FIRER, 7), d.ub(TARGET, 9)
        d.press('1')
        d.frames(400)
        hit = d.ub(TARGET, 9) < con0
        hits += hit
        if hit:
            dmg.append(con0 - d.ub(TARGET, 9))
        if seed < 3:
            log(f'seed {seed}: AP {ap0}->{d.ub(FIRER, 7)}, ammo 6->{d.ub(FIRER, 1)} (slot {d.ub(FIRER, 22)}), '
                f'target con {con0}->{d.ub(TARGET, 9)}')
    log(f'hits {hits}/{n}; damage on each hit: {dmg}')
    log('expected chance to hit 24+4*2=32%; base damage vs class 1 (droid) for row 2 = 17, so damage 0-34')

    log('')
    log('## Snap shots (half the chance)')
    hits = 0
    for seed in range(n):
        d, f, t = setup(seed + 1000)
        d.select(FIRER)
        aim(d, t)
        con0 = d.ub(TARGET, 9)
        ap0 = d.ub(FIRER, 7)
        d.press('2')
        d.frames(400)
        hits += d.ub(TARGET, 9) < con0
        if seed == 0:
            log(f'AP {ap0}->{d.ub(FIRER, 7)}, chance now {d.m[33084]}')
    log(f'hits {hits}/{n}')

    log('')
    log('## No ammunition')
    d, f, t = setup(5, ammo=0)
    d.select(FIRER)
    aim(d, t)
    d.press('1')
    d.frames(30)
    log('panel:', ' / '.join(l for l in d.panel().split('\n') if l), '| AP', d.ub(FIRER, 7))

    log('')
    log('## Range: BLAST TORCH (range 5) at targets 1 to 5 cells away (combat droid 208 fires)')
    for gap in (1, 2, 3, 4, 5):
        hits = 0
        for seed in range(8):
            d = Driver()
            r, c = open_strip(d, gap + 1)
            d.move_unit(208, r, c)
            d.move_unit(TARGET, r, c + gap)
            d.setub(TARGET, 13, 0)
            d.setub(TARGET, 9, 200)
            d.setub(TARGET, 8, 200)
            d.m[23672] = seed * 31 & 255
            con0 = d.ub(TARGET, 9)
            d.select(208)
            aim(d, (r, c + gap))
            d.press('1')
            d.frames(400)
            hits += d.ub(TARGET, 9) < con0
        log(f'gap {gap}: {hits}/8 shots did damage')

    log('')
    log('## Melee: Leon Trotsky (skill 2) with a LIGHT SABRE and unarmed, against a Sentry droid')
    for weapon in (153, 0):
        hits = 0
        n2 = 40
        cost = None
        for seed in range(n2):
            d, f, t = setup(seed + 2000, gap=1, weapon=weapon, ammo=0)
            d.select(FIRER)
            con0, ap0 = d.ub(TARGET, 9), d.ub(FIRER, 7)
            d.press('D')
            d.frames(300)
            hits += d.ub(TARGET, 9) < con0
            cost = ap0 - d.ub(FIRER, 7)
        log(f'{name(weapon) if weapon else "unarmed"}: {hits}/{n2} hits did damage, cost {cost} AP, '
            f'chance {d.m[38961]}%')
    log('expected: sabre chance 20+2=22%, cost 8*19/40=3; unarmed chance 20+2*2=24%, row 11 vs class 1 = 2')

    log('')
    log('## Opportunity fire: a Sentry droid moves into a cell on Leon Trotsky\'s line')
    d, f, t = setup(7, gap=4)
    # fill the Raiders' buffer with one entry for the target's cell, as #R41132 would
    buf = 46100
    for k in range(500):
        d.m[buf + k] = 255
    d.m[buf], d.m[buf + 1], d.m[buf + 2] = t[0], t[1], FIRER
    d.m[41090], d.m[41091] = (buf + 3) & 255, (buf + 3) >> 8
    d.m[35933] = 1          # the Operatives' turn
    d.m[35806] = TARGET
    rec = d.rec(TARGET)
    d.m[37802], d.m[37803] = rec & 255, rec >> 8
    d.view(*t)
    con0, ap0, ammo0 = d.ub(TARGET, 9), d.ub(FIRER, 7), d.ub(FIRER, 1)
    call(d.g, 41374)
    log(f'firer AP {ap0}->{d.ub(FIRER, 7)}, ammo {ammo0}->{d.ub(FIRER, 1)}, target con {con0}->{d.ub(TARGET, 9)}')
    d.m[35933] = 0
