"""2 Players game: can the pistol do more than 32 damage (impossible with the 1 Player pistol's row 3: 16 + 16)?  300 aimed shots at a Raider in the next cell (no distance drop), armour 0."""
import random
from drive2 import Driver2
from two_flow import end_turn
from combat import open_strip
from two_oppfire import aim2


def run(log):
    dmg = []
    for seed in range(300):
        d = Driver2()
        d.clear_units({227, 201})
        r, c = open_strip(d, 4)
        d.move_unit(227, r, c)
        d.move_unit(201, r, c + 1)
        d.setub(227, 19, 149); d.setub(227, 1, 8); d.setub(227, 21, 149); d.setub(227, 22, 8)
        d.setub(201, 13, 0); d.setub(201, 9, 250); d.setub(201, 8, 250)
        rnd = random.Random(seed + 500)
        for k in range(32):
            d.m[31223 - 4680 + k] = rnd.randrange(256)
        d.m[23672] = rnd.randrange(256)
        end_turn(d)
        d.select(227)
        aim2(d, (r, c + 1))
        d.press('1')
        d.frames(300)
        x = 250 - d.ub(201, 9)
        if x > 0:
            dmg.append(x)
    dmg.sort()
    log(f'{len(dmg)} of 300 aimed shots at 1 cell did damage; largest {dmg[-1]}; mean {sum(dmg) / len(dmg):.1f}; number above 32: {sum(x > 32 for x in dmg)}; the 8 largest {dmg[-8:]}')
