"""How easily does the ISAAC computer break? 300 real blows or snap shots at it (13,38) for each weapon from the next cell, (12,37): LIGHT SABRE, bare hands, LASER GUN, LASER PISTOL and PHOTON in the
hands of Leon Trotsky (201, weapon skill 2, 20 action points), and the BLAST TORCH of combat droid 208. Its neighbours are left as they are. For each the random pool, the R register and the frame
counter are set at random. Logged: how many destroyed it, the cost of one try, and the chance that a full turn of tries is enough."""
import random, multiprocessing
from drive import Driver

NAMES = {153: 'LIGHT SABRE', 0: 'bare hands', 146: 'LASER GUN', 147: 'LASER PISTOL', 154: 'PHOTON', 152: 'BLAST TORCH'}
N = 300


def case(weapon):
    d = Driver()
    u = 208 if weapon == 152 else 201
    for v in range(200, 255):
        p = d.find(v)
        if p and v != u and 8 <= p[0] <= 17 and 33 <= p[1] <= 43:
            d.setcell(*p, d.ub(v, 20))
    d.move_unit(u, 12, 37)
    d.setub(u, 6, 20); d.setub(u, 7, 20)
    ammo = 0 if weapon in (0, 153) else 6
    d.setub(u, 19, weapon); d.setub(u, 1, ammo); d.setub(u, 21, weapon); d.setub(u, 22, ammo)      # in use and in slot 1
    d.select(u)
    assert d.g.run_until(38483, 200)
    gun = weapon not in (0, 153)
    if gun:
        d.press('F'); d.frames(30)
        assert d.m[33023]
        d.m[34014] = (13 - d.m[33464]) * 16 + 8
        d.m[34015] = (38 - d.m[33465]) * 16 + 8
        d.frames(3)
        assert d.g.run_until(39240, 50)
    st = d.g.save_state()
    rnd = random.Random(weapon)
    broken = hung = 0
    cost = 20
    for _ in range(N):
        d.g.load_state(st)
        for k in range(32):
            d.m[31223 + k] = rnd.randrange(256)
        d.m[23672] = rnd.randrange(256)
        d.g.reg[15] = rnd.randrange(256)
        d.g.tracer.down = {'2' if gun else 'C'}
        assert d.g.run_until(39243 if gun else 38486, 50)
        d.g.tracer.down = set()
        if not d.g.run_until(39240 if gun else 38483, 1500):
            hung += 1
            continue
        broken += d.cell(13, 38) != 114
        cost = 20 - d.ub(u, 7)
    return weapon, broken, hung, cost


def run(log):
    with multiprocessing.Pool(2) as pool:
        for w, broken, hung, cost in pool.imap(case, NAMES):
            tries = 20 // cost
            log(f'{NAMES[w]}: {broken} of {N} broke it ({100 * broken / N:.0f}%), cost {cost}, tries a turn {tries}, chance in a full turn {100 * (1 - (1 - broken / N) ** tries):.1f}%' + (f', {hung} hung' if hung else ''))
