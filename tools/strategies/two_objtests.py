"""Objects in the 1 Player and the 2 Players game, run the same way in both. Leon Trotsky (201, a Raider in both games) in the Raiders' first turn.
1. Loading: Leon holds an empty weapon in use and carries its clip in an inventory slot, and presses L: LASER GUN + LASER PACK-1, LASER PISTOL + LASER PACK-2, PISTOL + PISTOL CLIP,
   AUTO-RIFLE + RIFLE CLIP, and a wrong pairing (LASER GUN + RIFLE CLIP) as a control. Logged: the ammunition in the weapon, action points spent, whether the clip is gone.
2. Probes: Leon steps into a damaged unit (constitution 30 of 100) next to him with the DROID PROBE or the MEDI-PROBE in use, five random seeds each: a friendly human (202),
   the friendly combat droid (208), an enemy human and an enemy droid (an Operative of each kind in that game). Logged: constitution change and action points spent."""
import random
from drive import Driver
from drive2 import Driver2
from combat import open_strip


def seed_pool(d, seed):
    rnd = random.Random(seed + 77)
    for k in range(32):
        d.m[d.POOL + k] = rnd.randrange(256)
    d.m[23672] = rnd.randrange(256)


def load_test(D, weapon, clip):
    d = D()
    d.setub(201, 19, weapon); d.setub(201, 1, 0); d.setub(201, 21, weapon); d.setub(201, 22, 0)
    d.setub(201, 23, 0); d.setub(201, 24, 0); d.setub(201, 25, clip); d.setub(201, 26, 0); d.setub(201, 27, 0); d.setub(201, 28, 0)
    ap0 = d.ub(201, 7)
    d.select(201)
    d.press('L'); d.frames(150)
    return d.ub(201, 1), ap0 - d.ub(201, 7), d.ub(201, 25) == 0


def probe_test(D, probe, target, seed):
    d = D()
    d.clear_units({201, target}) if hasattr(d, 'clear_units') else None
    r, c = open_strip(d, 3)
    d.move_unit(201, r, c)
    d.move_unit(target, r, c + 1)
    for off, v in ((19, probe), (21, probe), (1, 0), (22, 0)):
        d.setub(201, off, v)
    d.setub(target, 8, 100); d.setub(target, 9, 30); d.setub(target, 13, 0)
    seed_pool(d, seed)
    d.select(201)
    ap0 = d.ub(201, 7)
    d.press('D'); d.frames(300)
    return d.ub(target, 9) - 30, ap0 - d.ub(201, 7)


def run(log):
    Driver.POOL = 31223
    Driver2.POOL = 31223 - 4680
    games = (('1 Player', Driver, {'enemy human': None, 'enemy droid': 220}), ('2 Players', Driver2, {'enemy human': 231, 'enemy droid': 238}))
    log('## 1. Loading (ammunition after L, action points spent, clip used up)')
    for w, c, label in ((146, 167, 'LASER GUN + LASER PACK-1'), (147, 168, 'LASER PISTOL + LASER PACK-2'), (149, 169, 'PISTOL + PISTOL CLIP'),
                        (150, 170, 'AUTO-RIFLE + RIFLE CLIP'), (146, 170, 'LASER GUN + RIFLE CLIP (wrong clip)')):
        log(label + ': ' + '; '.join(f'{g}: {load_test(D, w, c)}' for g, D, _ in games))
    log('## 2. Probes (constitution change in five tries, action points spent)')
    for probe, pname in ((163, 'DROID PROBE'), (164, 'MEDI-PROBE')):
        for label in ('friendly human', 'friendly combat droid', 'enemy human', 'enemy droid'):
            parts = []
            for g, D, enemies in games:
                target = {'friendly human': 202, 'friendly combat droid': 208}.get(label) or enemies[label]
                if target is None:
                    parts.append(f'{g}: no enemy humans')
                    continue
                res = [probe_test(D, probe, target, s) for s in range(5)]
                parts.append(f'{g} (unit {target}): {[x for x, _ in res]}, AP {sorted({y for _, y in res})}')
            log(f'{pname} on {label}: ' + '; '.join(parts))
