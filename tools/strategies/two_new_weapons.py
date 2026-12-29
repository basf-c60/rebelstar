"""2 Players game, other weapons: new Raiders 220 and 225 and original Leon Trotsky (201) fire the laser pistol, pistol, auto-rifle and PHOTON; panel chance against byte 3 + byte 4 x skill of the weapon record, aimed cost against 8 x max AP / rate (byte 6).
(Based on two_new_raiders: the five new Raiders (220, 221, 222, 224, 225) fire their laser gun (object in use set to the laser gun in their first slot) in the Raiders' turn at Crimson Pluck (227, armour 0, constitution 250), 4 cells away,
20 aimed shots each: the chance and costs on the panel against the record (24 + 4 x skill; aimed cost 8 x max AP / 8), hits and damage."""
import random, sys
sys.path.insert(0, 'tools/strategies')
from drive2 import Driver2
from combat import open_strip
from two_oppfire import aim2


def run(log):
    for u, w in [(u, w) for w in (147, 149, 150, 154) for u in (201, 220, 225)]:
        res = []
        for seed in range(20):
            d = Driver2()
            d.clear_units({u, 227})
            r, c = open_strip(d, 8)
            d.move_unit(u, r, c)
            d.move_unit(227, r, c + 4)
            d.setub(u, 19, w); d.setub(u, 1, 6); d.setub(u, 21, w); d.setub(u, 22, 6)
            d.setub(u, 7, d.ub(u, 6))
            d.setub(227, 13, 0); d.setub(227, 9, 250); d.setub(227, 8, 250)
            rnd = random.Random(seed + 31)
            for k in range(32):
                d.m[31223 - 4680 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(u)
            ap0 = d.ub(u, 7)
            aim2(d, (r, c + 4))
            d.frames(10)
            chance = d.m[33084 - 4680]
            d.press('1'); d.frames(400)
            res.append((chance, ap0 - d.ub(u, 7), 250 - d.ub(227, 9)))
        dm = [x[2] for x in res if x[2] > 0]
        log(f'weapon {w}, unit {u} (max AP {d.ub(u, 6)}, skill {d.ub(u, 16)}): panel chance {sorted({x[0] for x in res})} (record: {d.m[61950 + 16 * (w - 146) + 3] + d.m[61950 + 16 * (w - 146) + 4] * d.ub(u, 16)}), aimed cost {sorted({x[1] for x in res})} (record: {8 * d.ub(u, 6) // d.m[61950 + 16 * (w - 146) + 6]}); {len(dm)} of 20 shots did damage, largest {max(dm) if dm else None}')
