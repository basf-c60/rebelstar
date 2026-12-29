"""What is the LIGHT SABRE worth? Companion of weapon_value.py: 250 real blows for each case, by moving into a target in the next cell. Striker: Leon Trotsky (201, weapon skill 2, 20 action points),
with the LIGHT SABRE and with bare hands, and the LIGHT SABRE again with skill 0, 4 and 7 against a Sentry droid. Targets as in weapon_value.py, constitution 250 so that all the damage is counted.
For each blow the random pool, the R register and the frame counter are set at random. Logged: cost, blows a turn, share of the blows that did damage, mean damage a blow and a turn, and the
average number of whole turns needed to kill the target from full constitution."""
import random, multiprocessing
from drive import Driver
from weapon_value import KINDS

KINDS = {k: v for k, v in KINDS.items() if k != 202}       # a Raider cannot strike a Raider: he walks on to him
N = 250


def case(a):
    weapon, target, skill = a
    d = Driver()
    for r in range(22, 29):
        for c in range(0, 20):
            d.setcell(r, c, 0)
    for u in range(200, 255):
        p = d.find(u)
        if p and u not in (201, target) and 20 <= p[0] <= 30 and p[1] <= 22:
            d.setcell(*p, d.ub(u, 20))
    d.move_unit(201, 25, 5)
    d.move_unit(target, 25, 6)
    d.setub(201, 6, 20); d.setub(201, 7, 20)
    d.setub(201, 19, weapon); d.setub(201, 1, 0)
    if skill is not None:
        d.setub(201, 16, skill)
    con = d.ub(target, 8)
    d.setub(target, 8, 250); d.setub(target, 9, 250)
    d.select(201)
    assert d.g.run_until(38483, 200)
    st = d.g.save_state()
    rnd = random.Random(repr(a))
    dmg, cost = [], None
    for _ in range(N):
        d.g.load_state(st)
        for k in range(32):
            d.m[31223 + k] = rnd.randrange(256)
        d.m[23672] = rnd.randrange(256)
        d.g.reg[15] = rnd.randrange(256)
        d.g.tracer.down = {'D'}
        assert d.g.run_until(38486, 50)
        d.g.tracer.down = set()
        assert d.g.run_until(38483, 1500), d.g.reg[24]
        dmg.append(250 - d.ub(target, 9))
        cost = 20 - d.ub(201, 7)
    per = 20 // cost
    turns = []
    for _ in range(4000):
        left, t = con, 0
        while left > 0 and t < 200:
            t += 1
            for _ in range(per):
                left -= rnd.choice(dmg)
        turns.append(t)
    return a, cost, per, sum(x > 0 for x in dmg), sum(dmg) / N, max(dmg), sum(turns) / len(turns)


def run(log):
    jobs = [(w, t, None) for w in (153, 0) for t in KINDS] + [(153, 220, s) for s in (0, 4, 7)]
    with multiprocessing.Pool(2) as pool:
        for a, cost, per, hits, mean, big, turns in pool.imap(case, jobs):
            w, t, s = a
            log(f'{"LIGHT SABRE" if w else "bare hands"} | {KINDS[t]} | 1 cells | melee | skill {"own" if s is None else s}: cost {cost}, blows a turn {per}, {hits} of {N} did damage, mean damage a blow {mean:.2f}, a turn {mean * per:.1f}, largest {big}, turns to kill {turns:.1f}')
