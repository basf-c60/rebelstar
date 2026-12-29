"""What is each weapon worth? Real shots fired by the game's own fire mode, 250 for each case, at a target standing on open floor 1, 3, 6 or 9 cells away in the same row.
Firer: Leon Trotsky (201, weapon skill 2, the middle of the Raiders' range) for the hand weapons and the Raiders' combat droid (208, skill 0) for the BLAST TORCH; both with 20 action
points. Targets with their own armour and size: Sentry droid 220, android 230, patrol droid 240, master droid 250, and a human (202) for the 2 Players game; constitution set to 250 so
that all the damage is counted. The PISTOL is the 2 Players one (its record is copied in; the firing code is the same). For each shot the random pool, the R register and the frame counter
are set at random. The shot is run to the end of the fire routine (39899). Logged: cost, shots a turn (20 action points, no moving), share of the shots that did damage, mean damage a shot
(misses count 0), mean damage a turn, and the average number of whole turns needed to kill the target from full constitution (worked out by drawing from the damages seen)."""
import random, multiprocessing
from drive import Driver
import two

KINDS = {220: 'Sentry droid', 230: 'android', 240: 'patrol droid', 250: 'master droid', 202: 'human'}
N = 250


def firer_of(weapon):
    return 208 if weapon == 152 else 201


def prepare(weapon, target, gap, skill=None):
    d = Driver()
    firer = firer_of(weapon)
    for r in range(22, 29):
        for c in range(0, 20):
            d.setcell(r, c, 0)
    for u in range(200, 255):
        p = d.find(u)
        if p and u not in (firer, target) and 20 <= p[0] <= 30 and p[1] <= 22:
            d.setcell(*p, d.ub(u, 20))
    d.move_unit(firer, 25, 1)
    d.move_unit(target, 25, 1 + gap)
    if weapon == 149:
        a = 61950 + 48
        d.m[a:a + 16] = list(two.B2[a:a + 16])
    d.setub(firer, 6, 20); d.setub(firer, 7, 20)
    d.setub(firer, 19, weapon); d.setub(firer, 1, 6); d.setub(firer, 21, weapon); d.setub(firer, 22, 6)
    if skill is not None:
        d.setub(firer, 16, skill)
    con = d.ub(target, 8)
    d.setub(target, 8, 250); d.setub(target, 9, 250)
    d.select(firer)
    d.press('F'); d.frames(30)
    assert d.m[33023], 'not in fire mode'
    d.m[34014] = (25 - d.m[33464]) * 16 + 8
    d.m[34015] = (1 + gap - d.m[33465]) * 16 + 8
    d.frames(3)
    return d, con


def case(a):
    weapon, target, gap, key, skill = a
    d, con = prepare(weapon, target, gap, skill)
    st = d.g.save_state()
    chance, cost = d.m[33084] // (2 if key == '2' else 1), d.m[33085 if key == '1' else 33086]
    rnd = random.Random(repr(a))
    dmg = []
    for _ in range(N):
        d.g.load_state(st)
        for k in range(32):
            d.m[31223 + k] = rnd.randrange(256)
        d.m[23672] = rnd.randrange(256)
        d.g.reg[15] = rnd.randrange(256)
        d.g.tracer.down = {key}
        done = d.g.run_until(39899, 10)
        d.g.tracer.down = set()
        if not done and not d.g.run_until(39899, 600):
            dmg.append(None)
            continue
        assert d.ub(firer_of(weapon), 1) == 5 or weapon == 152, 'no shot was fired'
        dmg.append(250 - d.ub(target, 9))
    good = [x for x in dmg if x is not None]
    shots = 20 // cost
    # whole turns to kill
    tot = 0
    for _ in range(4000):
        left, t = con, 0
        while left > 0 and t < 200:
            t += 1
            for _ in range(shots):
                left -= rnd.choice(good)
        tot += t
    hits = [x for x in good if x]
    return a, chance, cost, shots, len(good), len(hits), sum(good) / len(good), max(good), tot / 4000, dmg.count(None)


def run(log):
    names = {146: 'LASER GUN', 147: 'LASER PISTOL', 154: 'PHOTON', 152: 'BLAST TORCH', 150: 'AUTO-RIFLE', 149: 'PISTOL (2 Players)'}
    cases = [(w, t, g, k, None) for w in names for t in KINDS for g in (1, 3, 6, 9) for k in '12']
    cases += [(w, 220, 6, k, s) for w in (146, 154) for s in (0, 4, 7) for k in '12']
    with multiprocessing.Pool(2) as pool:
        for a, chance, cost, shots, n, hits, mean, big, turns, hung in pool.imap(case, cases, 4):
            w, t, g, k, s = a
            log(f'{names[w]} | {KINDS[t]} | {g} cells | {"aimed" if k == "1" else "snap"} | skill {("own" if s is None else s)}: chance {chance}, cost {cost}, shots a turn {shots}, '
                f'{hits} of {n} did damage, mean damage a shot {mean:.2f}, a turn {mean * shots:.1f}, largest {big}, turns to kill {turns:.1f}' + (f', {hung} hung' if hung else ''))
