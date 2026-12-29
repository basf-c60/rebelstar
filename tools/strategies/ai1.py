"""AI movement: open ground, one Raider in the same zone and in another zone."""
from aitest import *

U = 220


def run(log):
    d0 = Driver()
    log('unit 220 record: type', d0.ub(U, 0), 'max AP', d0.ub(U, 6), 'group byte', d0.ub(U, 17), 'class', d0.ub(U, 16) if True else '')
    log(show(d0, 13, 24, 11, 30))
    for label, start, rp in [
        ('same zone (0): unit at (14,12), Raider at (22,16)', (14, 12), (22, 16)),
        ('same zone (0) Raider due east: unit (18,12), Raider (18,16)', (18, 12), (18, 16)),
    ]:
        d = Driver()
        path, info = ai_turn(d, U, start, [(200, rp)])
        log('##', label)
        log(summarize(path))
        log(info)
