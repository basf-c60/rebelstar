"""(Longer wait after each step.) 2 Players game: opportunity fire for both sides. An Operative (Crimson Pluck, 227, a human with a laser gun) sets opportunity fire
along a row (fire mode, key U) in the Operatives' turn; in the Raiders' turn Leon Trotsky (201) walks along the row. Then the
other way round. Control: no opportunity fire set. The Raider/Operative buffers are read after pressing U."""
import random
from drive2 import Driver2, SIDE, TURN
from two_flow import end_turn
from combat import open_strip

BUF = {0: 45600, 1: 46100}
WAIT = 40


def aim2(d, target):
    d.press('F')
    d.frames(30)
    top, left = d.m[28784], d.m[28785]
    d.m[29334] = (target[0] - top) * 16 + 8
    d.m[29335] = (target[1] - left) * 16 + 8


def trial(setter, mover, side_setter, seed, setfire, log=None):
    d = Driver2()
    d.clear_units({setter, mover})
    r, c = open_strip(d, 16)
    d.move_unit(setter, r, c)
    d.move_unit(mover, r, c + 12)
    for u in (setter, mover):
        d.setub(u, 19, 146); d.setub(u, 1, 6); d.setub(u, 21, 146); d.setub(u, 22, 6)
        d.setub(u, 13, 0); d.setub(u, 9, 250); d.setub(u, 8, 250)
    rnd = random.Random(seed)
    for k in range(32):
        d.m[31223 - 4680 + k] = rnd.randrange(256)
    d.m[23672] = rnd.randrange(256)
    if side_setter == 1:
        end_turn(d)           # now the Operatives' turn
    d.select(setter)
    if setfire:
        aim2(d, (r, c + 8))
        ap0 = d.ub(setter, 7)
        d.press('U')
        d.frames(40)
        cells = [(d.m[BUF[side_setter] + 3 * i], d.m[BUF[side_setter] + 3 * i + 1]) for i in range(20) if d.m[BUF[side_setter] + 3 * i] != 255]
        if log and seed == 0:
            log(f'  setter side {side_setter}: pressed U, AP {ap0}->{d.ub(setter, 7)}; buffer at {BUF[side_setter]} holds {cells[:12]}; other buffer holds '
                f'{[(d.m[BUF[1 - side_setter] + 3 * i], d.m[BUF[1 - side_setter] + 3 * i + 1]) for i in range(20) if d.m[BUF[1 - side_setter] + 3 * i] != 255][:4]}')
        d.press('K'); d.frames(20)
    else:
        d.press('K'); d.frames(20)
    # now the other side's turn: the mover walks left along the row, step by step
    end_turn(d)
    # the turn number and side should now belong to the mover
    ammo0, con0 = d.ub(setter, 1), d.ub(mover, 9)
    d.select(mover)
    pos0 = d.find(mover)
    for step in range(10):
        d.press('A', down=8, up=40)
        d.frames(WAIT)
    return (d.m[SIDE], pos0, d.find(mover), ammo0 - d.ub(setter, 1), con0 - d.ub(mover, 9))


def run(log):
    global WAIT
    WAIT = 400
    log('Same test with 400 frames after each step instead of 40 (the walker may have lost key presses while the shots were drawn)')
    for label, setter, mover, s in (('Operative sets, Raider walks', 227, 201, 1), ('Raider sets, Operative walks', 201, 227, 0)):
        log(label)
        for setfire in (True, False):
            res = [trial(setter, mover, s, seed, setfire, log) for seed in range(5)]
            log(f'  opportunity fire {"set" if setfire else "not set"}: (side playing, start, end, shots fired, damage to walker) per seed: {res}')
