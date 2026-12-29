"""2 Players game: the melee of the five new Raiders (220, 221, 222, 224, 225) against the Operative human FRED (231), with Leon Trotsky (201, an original Raider) as the control.
Each attacker stands next to Fred in an open strip in the Raiders' turn and attacks him once with D, 40 times with different random pools, first with the weapon of its own record and
then with a light sabre (item 153 as in two_droid_fight). Fred's constitution is set to 250 so that he never dies and the damage is 250 less what he has left. Fred's armour is logged."""
import random
from drive2 import Driver2
from combat import open_strip


def fight(u, weapon, seed, target=231):
    d = Driver2()
    d.clear_units({u, target})
    r, c = open_strip(d, 4)
    d.move_unit(u, r, c)
    d.move_unit(target, r, c + 1)
    if weapon is not None:
        d.setub(u, 19, weapon); d.setub(u, 21, weapon); d.setub(u, 1, 0); d.setub(u, 22, 0)
    d.setub(target, 9, 250); d.setub(target, 8, 250)
    rnd = random.Random(seed + 700)
    for k in range(32):
        d.m[31223 - 4680 + k] = rnd.randrange(256)
    d.m[23672] = rnd.randrange(256)
    d.select(u)
    d.press('D'); d.frames(300)
    return 250 - d.ub(target, 9), 0


def run(log):
    d0 = Driver2()
    log('Fred (231): armour byte 13 =', d0.ub(231, 13), ', side', d0.ub(231, 18))
    for u in (201, 220, 221, 222, 224, 225):
        rec_weapon = (d0.ub(u, 19), d0.ub(u, 21))
        for name, w in (('own record weapon', None), ('light sabre', 153)):
            res = [fight(u, w, s) for s in range(40)]
            dam = sorted(x for x, _ in res if x > 0)
            log(f'unit {u} ({name}; record bytes 19/21 = {rec_weapon}): {len(dam)} of 40 blows did damage, largest {max(dam) if dam else None}, mean {sum(dam) / len(dam) if dam else 0:.1f}')
    log('--- every melee-capable weapon held in the hand by an original Raider (201) and a new one (220), 60 blows each (a laser gun, pistol and so on are used as clubs in melee)')
    for w in (146, 147, 149, 150, 154, 153):
        out = []
        for u in (201, 220):
            res = [fight(u, w, s + 100)[0] for s in range(60)]
            dam = [x for x in res if x > 0]
            out.append(f'unit {u}: {len(dam)} of 60 did damage, largest {max(dam) if dam else None}, mean {sum(dam) / len(dam) if dam else 0:.1f}')
        log(f'weapon {w}: ' + '; '.join(out))
