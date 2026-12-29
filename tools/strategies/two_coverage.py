"""2 Players game: which parts of the image are executed in a play session (selecting, firing, opportunity fire, info, ending turns)?
The block at 41031-44500 holds a second copy of 25 object routines; none of it should run."""
import collections
from drive2 import Driver2, SIDE
from two_flow import end_turn
from two_oppfire import aim2
from combat import open_strip


def run(log):
    d = Driver2()
    d.clear_units({201, 227, 208})
    r, c = open_strip(d, 16)
    d.move_unit(201, r, c)
    d.move_unit(227, r, c + 3)
    d.move_unit(208, r, c + 6)
    for u in (201, 227, 208):
        d.setub(u, 19, 146); d.setub(u, 1, 6); d.setub(u, 21, 146); d.setub(u, 22, 6)
    for rep in range(4):
        for u in (201, 227, 208):
            if d.ub(u, 18) != d.m[SIDE] or not d.find(u):
                continue
            d.select(u)
            for k in ('I', 'K'):
                d.press(k); d.frames(20)
            d.select(u); aim2(d, (r, c + 9)); d.press('2'); d.frames(200)
            d.select(u); aim2(d, (r, c + 9)); d.press('U'); d.frames(40)
            d.select(u)
            for k in ('D', 'M', 'P', 'L', 'O', 'K'):
                d.press(k); d.frames(30)
        end_turn(d)
    ex = d.g.exec_map
    log(f'distinct instruction addresses executed: {len(ex)}')
    log('by thousand (address: count): ' + ', '.join(f'{k}: {v}' for k, v in sorted(collections.Counter(a // 1000 * 1000 for a in ex if a >= 25000).items())))
    log(f'executed between 41000 and 44600: {len([a for a in ex if 41000 <= a < 44600])}')
    log(f'executed between 25000 and 41000: {len([a for a in ex if 25000 <= a < 41000])}')
