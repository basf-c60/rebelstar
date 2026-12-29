"""What is the 'value' of a unit (byte 2) and of a terrain (byte 5) for? The code adds both to morale and to the two side scores that nothing reads; the computer's Operatives also use the value of the
Raiders to choose a zone to walk to. The twin-game test of unused_fields.py is run again with these bytes changed to random values in one of the two games. The places that add to morale or print it
are patched in both games as in morale_isolate.py (morale itself is known to do nothing else), the routine that adds to the scores (40294) returns at once
in both (an endless-looking search of the AI, see the bug about zone 0, reads through all of memory and takes a few T-states more or less if a score happens to be 255), and the scratch cells through which the values pass (40319, 41089) are left out of the comparison. If the games still stay the same, the value does nothing else. Three games for each case; the Raiders' values in the 1 Player game are the control."""
import random, multiprocessing, re
import unused_fields as U
from morale_isolate import patch

SCORE = re.compile(rb'\x21..\x16\x00\x5e\x21..\x19\x19\xe5', re.S)      # the start of 40294
CASES = {0: [('terrain', 5, range(146)), ('unit', 2, range(20, 55)), ('unit', 2, range(0, 20))], 1: [('terrain', 5, range(146)), ('unit', 2, range(55))]}


def play(two, seed, turns, case):
    """Two games side by side is not possible (one simulator each), so: base snapshots first, then the changed game, compared one by one."""
    sh = -4680 if two else 0
    t, off, which = case
    b, size, n = U.TABLES[t]
    r2 = random.Random(seed * 77 + off)
    real = U.lay_out

    def same(tw, sd):
        x = real(tw, sd)
        patch(x[0])
        m = x[0].m
        a = SCORE.search(bytes(m[24000:46000])).start() + 24000
        assert a == (35604 if tw else 40294), a
        m[a] = 201
        return x

    def changed(tw, sd):
        d, rnd, placed, live, s = same(tw, sd)
        for i in which:
            a = b + size * i + off
            d.m[a] = r2.choice([x for x in range(256) if x != d.m[a]])
        return d, rnd, placed, live, s
    try:
        U.lay_out = same
        base, _ = U.play(two, seed, turns)
        U.lay_out = changed
        snaps, d = U.play(two, seed, turns)
    finally:
        U.lay_out = real
    skip = {b + size * i + off for i in range(n)} | {46600 + 40 * i + k for i in range(55) for k in (11, 12)} | ({35629, 36399} if two else {40319, 41089})
    first, where = None, {}
    for k, (x, y) in enumerate(zip(base, snaps)):
        diff = [i + 16384 for i in range(len(x[0])) if x[0][i] != y[0][i]]
        other = [a for a in diff if a >= 23296 and a not in skip]
        for a in other:
            where[a] = where.get(a, 0) + 1
        if other and first is None:
            first = (k, other[:8])
    return two, seed, t, off, (min(which), max(which)), len(base), len(snaps), first, sorted(where.items(), key=lambda q: -q[1])[:8]


def job(a):
    return play(*a)


def run(log):
    jobs = [(two, seed, 5 if not two else 3, c) for two in (0, 1) for c in CASES[two] for seed in (1, 2, 3)]
    with multiprocessing.Pool(2) as pool:
        for r in pool.imap(job, jobs, 1):
            log(f'{"2 Players" if r[0] else "1 Player"}, seed {r[1]}: {r[2]} byte {r[3]} changed in records {r[4]}: {r[5]} comparisons, first difference outside the skipped bytes {r[7]}; bytes that differed {r[8]}')
