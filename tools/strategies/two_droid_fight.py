"""2 Players game: the changed droid records (SERVO DROID = android type, MINER DROID = master type) in melee.
Leon Trotsky (201, light sabre, Raiders' turn) hits each kind of droid in the next cell, armour left as it is in the record, constitution set to 250 so that none dies.
Sabre: damage row 1, 14 against droids (two rolls 0-14 added) less the droid's armour, so the largest possible is 28 - armour."""
import random
from drive2 import Driver2
from combat import open_strip


def run(log):
    d0 = Driver2()
    kinds = {}
    for u in range(200, 255):
        t = d0.ub(u, 0)
        if t in (1, 2, 3, 4) and u not in kinds.get(t, []):
            kinds.setdefault(t, []).append(u)
    names = {1: 'sentry droid', 2: 'servo droid', 3: 'miner droid', 4: 'patrol droid'}
    log('droid unit codes by type byte:', {names[t]: us[:3] for t, us in kinds.items()})
    for t in (2, 3):
        u = kinds[t][0]
        res = []
        for seed in range(40):
            d = Driver2()
            d.clear_units({201, u})
            r, c = open_strip(d, 4)
            d.move_unit(201, r, c)
            d.move_unit(u, r, c + 1)
            d.setub(201, 19, 153); d.setub(201, 21, 153); d.setub(201, 1, 0); d.setub(201, 22, 0)
            arm = d.ub(u, 13)
            d.setub(u, 9, 250); d.setub(u, 8, 250)
            rnd = random.Random(seed + 900)
            for k in range(32):
                d.m[31223 - 4680 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(201)
            d.press('D'); d.frames(300)
            res.append(250 - d.ub(u, 9))
        hits = sorted(x for x in res if x > 0)
        log(f'{names[t]} (unit {u}): armour {arm}, max constitution {d.ub(u, 8) if False else 250}; {len(hits)} of 40 sabre blows did damage; largest {max(hits) if hits else None} (limit {28 - arm}); damages {hits}')
