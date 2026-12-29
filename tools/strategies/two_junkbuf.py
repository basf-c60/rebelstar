"""2 Players game: the Operatives' opportunity fire buffer (46100) is not cleared before the Raiders' first turn, and holds bytes left on the tape. The move check reads it whenever a
Raider moves (each entry is a row, a column and a firer's code; 166 entries are read). Some junk entries name cells on the map: (0,0), (0,1), (1,67), (1,77), (1,78).
Test: in the Raiders' turn 1, Leon Trotsky (201) is put at (1,2) with floor round him, and steps west (A) into (1,1) as a control, then into (0,1) (W from (1,1)) and (0,0)
(Q from (1,1)), each from a fresh start. Logged: where he ends, his action points and constitution, the program counter, and whether the turn loop is reached again."""
from drive2 import Driver2, CONTROL


def trial(key, start=(1, 1), turn2=False):
    d = Driver2()
    if turn2:
        for _ in range(2):
            d.press('K'); d.frames(20)
            d.g.tracer.down = {'0'}; d.g.frames(15); d.g.tracer.down = set(); d.frames(200)
    for r in range(0, 4):
        for c in range(0, 5):
            if d.cell(r, c) >= 200 and d.cell(r, c) != 201:
                pass
            d.setcell(r, c, 0)
    d.move_unit(201, *start)
    buf = list(d.m[46100:46106])
    ap0, con0 = d.ub(201, 7), d.ub(201, 9)
    d.select(201)
    d.press(key)
    d.frames(400)
    pc = d.g.reg[24]
    pcs = set()
    for _ in range(60):
        d.g.frames(50)
        pcs.add(d.g.reg[24])
    return dict(pos=d.find(201), ap=(ap0, d.ub(201, 7)), con=(con0, d.ub(201, 9)), pc=pc, pcs_next_3000_frames=sorted(pcs)[:8], buf_first=buf, panel=' / '.join(x.strip() for x in d.panel().split('\n') if x.strip())[:80])


def run(log):
    for label, key, start in (('control: west into (1,1) from (1,2)', 'A', (1, 2)), ('north into (0,1)', 'W', (1, 1)), ('north-west into (0,0)', 'Q', (1, 1)),
                              ('control: north into (1,3) from (2,3)', 'W', (2, 3))):
        log(label, trial(key, start))
    log('after the Operatives\' first turn (buffer cleared at its start):')
    log('north into (0,1), Raiders\' turn 2', trial('W', (1, 1), turn2=True))
    d = Driver2()
    log('the 2 Players code at 26696-26706 (31376-31386 in the 1 Player game, the division loop of #R31370):', list(d.m[26696:26707]))
