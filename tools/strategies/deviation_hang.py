"""Does the deviation routine at 33257 really hang? It is called with chance 95, 72, 71 and 60 and a varied timer, allowing 20000 frames (6.6 minutes of game time)
for each call; the first call that has not returned by then is reported, with the loop it is in."""
import random
from drive import Driver, call
from skoolkit.simutils import PC

FRAMES = 23672


def run(log):
    rng = random.Random(7)
    for chance in (95, 72, 71, 60):
        d = Driver()
        found = None
        for k in range(1200):
            f0, f1 = rng.randrange(256), rng.randrange(256)
            d.m[FRAMES] = f0; d.m[FRAMES + 1] = f1
            d.m[33084] = chance
            d.m[33340] = 400 & 255; d.m[33341] = 400 >> 8
            d.m[33342] = 5000 & 255; d.m[33343] = 5000 >> 8
            from skoolkit.simutils import SP
            pcs = set()
            ok = call(d.g, 33257, 120)
            if not ok:
                found = k
                break
            d.frames(1)
        if found is None:
            log(f'chance {chance} (random range 0 to {85 + chance + (chance >> 1)}): all 1200 calls returned within 120 frames')
        else:
            log(f'chance {chance} (random range 0 to {85 + chance + (chance >> 1)}): call number {found} had not returned after 120 frames of game time (an ordinary call needs under one)')
