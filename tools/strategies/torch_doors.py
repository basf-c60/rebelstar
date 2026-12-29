"""How surely does a combat droid's BLAST TORCH open the doors on the way to the ISAAC computer? The Raiders' droid 219 (skill 0, 20 action points) is put on a cell near each closed door
of the real map and fires one shot at the middle of the door cell, 300 times aimed (14 points) and 300 times snap (10 points), with the random pool, R and FRAMES set at random.
The last group shows the range: the same upright airlock door from 1 to 4 cells away along the row."""
import random, multiprocessing
from commander import Commander, FIRELOOP, UNITLOOP, MENU

CASES = [((37, 56), (38, 56)), ((37, 56), (39, 56)), ((37, 56), (38, 55)), ((35, 56), (36, 56)), ((35, 56), (37, 56)), ((12, 48), (13, 48)), ((12, 48), (13, 47)), ((12, 48), (14, 47)),
         ((12, 48), (14, 48)), ((21, 41), (21, 42)), ((21, 41), (21, 43)), ((21, 41), (22, 43)), ((7, 43), (6, 42)), ((7, 43), (6, 41)), ((7, 5), (7, 4)), ((7, 5), (7, 3)), ((7, 5), (7, 2)), ((7, 5), (7, 1))]


def case(a):
    door, cell, key = a
    c = Commander(8, 3)
    for u in range(200, 255):
        p = c.find(u)
        if p and u != 219:
            c.setcell(*p, c.ub(u, 20))
    if door == (12, 48) and cell[0] == 14 or door == (35, 56):
        pass
    if door == (35, 56):
        c.setcell(37, 56, 0)
    c.move_unit(219, *cell)
    c.setub(219, 1, 4)
    assert c.choose(219)
    c.tap('F', 38486)
    assert c.go(FIRELOOP, UNITLOOP, MENU) == FIRELOOP
    c.m[34014], c.m[34015] = (door[0] - c.m[33464]) * 16 + 8, (door[1] - c.m[33465]) * 16 + 8
    st = c.g.save_state()
    rnd = random.Random(repr(a))
    n = opened = hung = 0
    for _ in range(300):
        c.g.load_state(st)
        for k in range(32):
            c.m[31223 + k] = rnd.randrange(256)
        c.m[23672] = rnd.randrange(256)
        c.g.reg[15] = rnd.randrange(256)
        c.g.tracer.down = {key}
        c.g.run_until(39243, 5)
        c.g.tracer.down = set()
        n += 1
        if not c.g.run_until(39899, 400):
            hung += 1
        opened += c.cell(*door) == 0
    return a, n, opened, hung


def run(log):
    with multiprocessing.Pool(2) as pool:
        for (door, cell, key), n, opened, hung in pool.imap(case, [(d, c, k) for d, c in CASES for k in '12'], 1):
            log(f'door {door} from {cell}, {"aimed" if key == "1" else "snap"}: opened by {opened} of {n} shots' + (f', {hung} hung' if hung else ''))
