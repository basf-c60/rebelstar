"""Opportunity fire and the firer's action points. As ai16 (Leon Trotsky sets opportunity fire along row 28 to (28,50); a Sentry droid with sight switched off walks
along the row through six cells of the line), but Leon's action points are set to 9, 19 or 30 before the computer's turn (snap shot cost 9). The block text of #R41493 said the
firer loses all its action points after one shot; the code only zeroes them when it cannot afford the shot (or is dead or empty). Logged: shots fired (ammunition used) and
Leon's action points at the end of the computer's turn."""
import random
from aitest import *
from combat import aim


def run(log):
    for ap in (9, 19, 30):
        for seed in range(3):
            d = Driver()
            blind(d)
            clear_units(d, {201, 220})
            arena(d, 26, 31, 42, 60)
            d.move_unit(201, 28, 44)
            for off, v in ((19, 146), (1, 6), (21, 146), (22, 6)):
                d.setub(201, off, v)
            d.setub(220, 13, 0); d.setub(220, 9, 250); d.setub(220, 8, 250)
            rnd = random.Random(seed)
            for k in range(32):
                d.m[31223 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(201)
            aim(d, (28, 50))
            d.press('U'); d.frames(40)
            d.press('K'); d.frames(20)
            d.setub(201, 7, ap)
            path, info = ai_turn(d, 220, (28, 54), [(201, (28, 44))], ap=12, limit=3000)
            log(f'Leon AP {ap} (snap cost 9), seed {seed}: shots fired {6 - d.ub(201, 1)}, Leon AP at the end {d.ub(201, 7)}, droid con 250->{d.ub(220, 9)}')
