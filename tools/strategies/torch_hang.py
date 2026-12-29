"""Does a real BLAST TORCH shot ever hang the game (the deviation routine at 33257 with a chance to hit of 85)?
Combat droid 208 fires aimed shots (chance 85, so 15% miss) at a target 3 cells away, the pool and timer being varied from shot to shot.
A shot is 'stuck' if the action points have not changed 300 frames after the key press (a normal shot is finished in under 100; the ammunition is used up before the shot is drawn, the action points after it);
a stuck shot is then given 3000 more frames and the program counter is read."""
import random, sys, time
sys.path.insert(0, 'tools/strategies')
from drive import Driver
from combat import aim, open_strip
from skoolkit.simutils import PC


def run(log):
    d = Driver()
    r, c = open_strip(d, 6)
    d.move_unit(208, r, c)
    d.move_unit(220, r, c + 3)
    d.setub(220, 13, 0); d.setub(220, 9, 250); d.setub(220, 8, 250)
    d.select(208)
    aim(d, (r, c + 3))
    chance = d.m[33084]
    st = d.save()
    rng = random.Random(99)
    t0 = time.time()
    stuck = []
    shots = misses = 0
    while time.time() - t0 < 700 and not stuck:
        d.load(st)
        for k in range(32):
            d.m[31223 + k] = rng.randrange(256)
        d.m[23672] = rng.randrange(256)
        d.m[23673] = rng.randrange(256)
        ap0, am0, con0 = d.ub(208, 7), d.ub(208, 1), d.ub(220, 9)
        d.press('1')
        d.frames(300)
        shots += 1
        if d.ub(208, 7) == ap0:   # the ammunition is used up before the shot, the action points after it
            d.frames(3000)
            stuck.append((shots, d.g.reg[PC], d.ub(208, 7) == ap0))
    log(f'chance on the panel {chance}; {shots} aimed torch shots fired in {time.time() - t0:.0f} seconds; stuck shots: {stuck}')
