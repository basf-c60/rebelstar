"""The first morale test (morale.txt) had a PANICKED unit do damage in 17 of 150 melee attacks and the same unit at full morale in 35 of 150. The only thing that differs between the two is
the word printed on the panel: the words have different lengths, so the random number routine, which uses the R register, is reached at a different moment.
1. The same melee attack (Leon Trotsky, LASER GUN in use, against a Sentry droid with armour 0) with a random wait of 0 to 249 frames before the key, 600 attacks at each morale.
2. The first 150 again with the panel's morale read patched to a constant (36451, as in morale_isolate): the results at the two morales are compared one by one.
3. The chance to hit (38961) the game works out, at five values of morale, and the same for the chance and costs shown in fire mode (33084 to 33086)."""
import random, multiprocessing
from drive import Driver
from combat import open_strip, aim
from morale_isolate import patch


def attack(args):
    morale, seed, fixed = args
    d = Driver()
    if fixed:
        patch(d)
    r, c = open_strip(d, 4)
    d.move_unit(201, r, c); d.move_unit(220, r, c + 1)
    for off, v in ((19, 146), (1, 6), (21, 146), (22, 6), (12, morale)):
        d.setub(201, off, v)
    d.setub(220, 13, 0); d.setub(220, 8, 250); d.setub(220, 9, 250)
    rnd = random.Random(seed + 31000)
    for k in range(32):
        d.m[31223 + k] = rnd.randrange(256)
    d.m[23672] = rnd.randrange(256)
    d.select(201)
    d.frames(rnd.randrange(250))
    d.press('D'); d.frames(200)
    return 250 - d.ub(220, 9)


def run(log):
    with multiprocessing.Pool(2) as pool:
        for mor in (0, 230):
            res = pool.map(attack, [(mor, s, False) for s in range(600)], 10)
            log(f'morale {mor}: {sum(x > 0 for x in res)} of 600 attacks did damage, mean damage of those {sum(res) / max(1, sum(x > 0 for x in res)):.2f}')
        a = pool.map(attack, [(0, s, True) for s in range(150)], 10)
        b = pool.map(attack, [(230, s, True) for s in range(150)], 10)
        log(f'panel time made constant: {sum(x == y for x, y in zip(a, b))} of 150 attacks gave the same result at morale 0 and 230 ({sum(x > 0 for x in a)} did damage)')
    out = []
    for mor in (0, 31, 100, 160, 230):
        d = Driver()
        r, c = open_strip(d, 5)
        d.move_unit(201, r, c); d.move_unit(220, r, c + 1)
        for off, v in ((19, 146), (1, 6), (21, 146), (22, 6), (12, mor)):
            d.setub(201, off, v)
        d.select(201); d.press('D'); d.frames(200)
        melee = d.m[38961]
        d = Driver()
        r, c = open_strip(d, 5)
        d.move_unit(201, r, c); d.move_unit(220, r, c + 4)
        for off, v in ((19, 146), (1, 6), (21, 146), (22, 6), (12, mor)):
            d.setub(201, off, v)
        d.select(201); aim(d, (r, c + 4))
        out.append((mor, melee, d.m[33084], d.m[33085], d.m[33086]))
    log('morale, melee chance, aimed chance, aimed cost, snap cost:', out)
