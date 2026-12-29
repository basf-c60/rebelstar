"""Deviation of a missed shot: the game's routine at 33257 is called directly with a chosen chance to hit (33084),
maximum deviation (33340) and coordinate (33342), 300 times for each set-up with the timer varied.
Model (read from the code): R is the game's random number with range 85 + 1.5 x chance; divisor = (R + 65) in 8 bits;
deviation = (D / 8) / divisor, rounded UP when the remainder is LESS than half the divisor (the branch at 33309 skips the increment when the remainder is at least half);
the sign is random. The routine is run for at most 2000 frames; a call that does not return counts as a hang."""
import random
from drive import Driver, call

FRAMES = 23672


def model(chance, D, r):
    div = (r + 65) & 255
    if div == 0:
        return None
    q, rem = divmod(D >> 3, div)
    if rem < (div >> 1):
        q += 1
    return q


def run(log):
    rng = random.Random(7)
    d = Driver()
    for chance in (10, 40, 72, 95):
        for D in (400, 1500):
            top = 85 + chance + (chance >> 1)
            allowed = {model(chance, D, r) for r in range(top + 1)} - {None}
            seen = []
            hangs = 0
            for k in range(300):
                d.m[FRAMES] = rng.randrange(256); d.m[FRAMES + 1] = rng.randrange(256)
                d.m[33084] = chance
                d.m[33340] = D & 255; d.m[33341] = D >> 8
                c0 = 5000
                d.m[33342] = c0 & 255; d.m[33343] = c0 >> 8
                ok = call(d.g, 33257, 400)
                if not ok:
                    hangs += 1
                    d.g.reg[:] = d.g.reg[:]
                    d = Driver()
                    continue
                hl = (d.g.reg[6] << 8) | d.g.reg[7]
                seen.append(hl - c0)
                d.frames(1)
            mags = sorted({abs(x) for x in seen})
            bad = [m for m in mags if m not in allowed]
            log(f'chance {chance}, max deviation {D}: random range 0 to {top}; |deviation| seen {mags}; model allows {sorted(allowed)}; outside the model: {bad}; calls that never returned: {hangs} of 300; moved up {sum(x > 0 for x in seen)} of {len(seen)}; mean |dev| {sum(abs(x) for x in seen) / max(1, len(seen)):.2f}')
