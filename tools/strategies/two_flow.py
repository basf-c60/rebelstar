"""2 Players game: the turn order, and whether each side can be played by hand (Driver2: the image of the 2 Players tape)."""
from drive2 import Driver2, SIDE, TURN, N2


def end_turn(d):
    d.press('K')
    d.frames(20)
    d.g.tracer.down = {'0'}
    d.g.frames(15)
    d.g.tracer.down = set()
    d.frames(200)


def banner(d):
    return ' '.join(d.panel().split()[:2])


def run(log):
    d = Driver2()
    log(f'start: side {d.m[SIDE]} (0 Raiders), turn {d.m[TURN]}, banner on the panel: {banner(d)}')
    seq = []
    for i in range(6):
        end_turn(d)
        seq.append((d.m[SIDE], d.m[TURN]))
    log('after each press of K, 0 (side, turn number): ', seq)
    log('so every turn is played by hand for both sides: Raiders first, then Operatives, and the turn number goes up when the Raiders start')

    # control of an Operative by hand during the Operatives' turn
    d = Driver2()
    end_turn(d)
    log(f'Operatives\' turn: side {d.m[SIDE]}, turn {d.m[TURN]}')
    for u in (227, 226):
        pos = d.find(u)
        d.select(u)
        ap0 = d.ub(u, 7)
        lines = [l for l in d.panel().split('\n') if l.strip()]
        d.press('D')
        d.frames(40)
        log(f'unit {u} {N2.get(u)} at {pos}: panel {" / ".join(x.strip() for x in lines[:8])[:100]}; after D: at {d.find(u)}, AP {ap0}->{d.ub(u, 7)}')
        d.press('K')
        d.frames(20)
    # and during the Raiders' turn: can an Operative be selected?
    d = Driver2()
    pos = d.find(227)
    d.view(*pos)
    d.frames(5)
    d.press('S')
    d.frames(60)
    log(f'Raiders\' turn: pressing S on Operative 227: panel {" / ".join(x.strip() for x in d.panel().split(chr(10)) if x.strip())[:140]}')
