"""2 Players game: the rewritten PISTOL (object 149). Crimson Pluck (unit 227, an Operative human) fires it in the Operatives' turn at Leon Trotsky (201, armour 0,
constitution 250) 4 cells away, 40 aimed shots and 40 snap shots with different timer values: the panel's chance and costs, and the damage of each hit.
Expected from the record: damage row 5 (18 against a human, two rolls 0-18 added), one point lost per 40 distance units travelled."""
import random
from drive2 import Driver2
from two_flow import end_turn
from combat import open_strip
from two_oppfire import aim2


def shot(seed, key):
    d = Driver2()
    d.clear_units({227, 201})
    r, c = open_strip(d, 8)
    d.move_unit(227, r, c)
    d.move_unit(201, r, c + 4)
    d.setub(227, 19, 149); d.setub(227, 1, 8); d.setub(227, 21, 149); d.setub(227, 22, 8)
    d.setub(201, 13, 0); d.setub(201, 9, 250); d.setub(201, 8, 250)
    rnd = random.Random(seed)
    for k in range(32):
        d.m[31223 - 4680 + k] = rnd.randrange(256)
    d.m[23672] = rnd.randrange(256)
    end_turn(d)
    d.select(227)
    ap0 = d.ub(227, 7)
    aim2(d, (r, c + 4))
    d.frames(10)
    chance = d.m[33084 - 4680]
    d.press(key)
    d.frames(400)
    return chance, ap0 - d.ub(227, 7), 250 - d.ub(201, 9), 8 - d.ub(227, 1), d.ub(227, 6), d.ub(227, 16)


def run(log):
    for key, label in (('1', 'aimed'), ('2', 'snap')):
        res = [shot(s, key) for s in range(40)]
        dmg = [x[2] for x in res if x[2] > 0]
        log(f'{label} shots: chance on the panel {sorted({x[0] for x in res})}, cost {sorted({x[1] for x in res})}, rounds used {sorted({x[3] for x in res})}; '
            f'unit max AP {res[0][4]}, weapon skill {res[0][5]}; {len(dmg)} of 40 did damage; damage range {min(dmg) if dmg else None} to {max(dmg) if dmg else None}; damages {sorted(dmg)}')
