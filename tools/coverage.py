"""Play many random games and record every executed address.

python3 -I tools/coverage.py NGAMES NKEYS SEED
Writes work/cover/execmap_SEED.txt (one decimal address per line) and a few screenshots.
"""
import os, sys, random, time, pickle
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sim import Game, ROOT

KEYS = list("QWEADZXC") * 6 + list("SSSSSS") + list("0NNIJKFMOPL1234UYNK") + ['+']


def play(seed, nkeys, level=None):
    rnd = random.Random(seed)
    g = Game()
    g.frames(30)
    g.press(str(level or rnd.randint(1, 8)))
    g.frames(100)
    for i in range(nkeys):
        k = rnd.choice(KEYS)
        g.press(k, down=rnd.choice((2, 3, 5)), up=rnd.choice((3, 6, 10)))
    return g


if __name__ == '__main__':
    n, nk, seed = (int(a) for a in sys.argv[1:4])
    out = os.path.join(ROOT, 'work', 'cover')
    os.makedirs(out, exist_ok=True)
    allmap = set()
    t = time.time()
    for k in range(n):
        g = play(seed * 1000 + k, nk)
        allmap |= g.exec_map
        g.png(os.path.join(out, f'end_{seed}_{k}.png'), 1)
        print(k, len(allmap), round(time.time() - t, 1), flush=True)
    with open(os.path.join(out, f'execmap_{seed}.txt'), 'w') as f:
        f.write('\n'.join(str(a) for a in sorted(allmap)))
