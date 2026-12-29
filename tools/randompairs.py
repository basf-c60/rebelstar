"""Are two consecutive calls of the game's random routine (31304) independent?  Damage is the sum of two such numbers (31394).
The state of a call is the R register, the pool byte and FRAMES (see randomcount.py).  Here the second call is run straight after the first from 40,000
random starts (R, first pool byte, second pool byte, FRAMES), range N, and the pairs are compared with what independent numbers would give.

python3 -I tools/randompairs.py N [N...]   -> work/obs/random_pairs_N.txt
"""
import os, sys, pickle, random
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from sim import Game
from skoolkit.simutils import PC, SP, R, IFF


def call(g, m):
    sp = g.reg[SP] - 2
    g.reg[SP] = sp
    m[sp], m[sp + 1] = 23300 & 255, 23300 >> 8
    g.reg[PC] = 31304
    g.run_tstates(200000, 23300)
    g.reg[SP] = sp + 2
    return g.reg[0]


def main():
    g = Game()
    g.load_state(pickle.load(open(os.path.join(ROOT, 'work', 'loaded_state.pkl'), 'rb')))
    m = g.mem
    rng = random.Random(11)
    for arg in sys.argv[1:]:
        n = int(arg)
        m[31303] = n
        ptr0 = 31223
        samples = int(os.environ.get('SAMPLES', '40000'))
        table = [[0] * n for _ in range(n)]
        for _ in range(samples):
            p = rng.randrange(31223, 31254)
            m[31280], m[31281] = p & 255, p >> 8
            m[p] = rng.randrange(256)
            m[p + 1] = rng.randrange(256)
            m[23672] = rng.randrange(256)
            g.reg[R] = rng.randrange(128)
            g.reg[IFF] = 0
            a = call(g, m)
            b = call(g, m)
            if a < n and b < n:
                table[a][b] += 1
        tot = sum(map(sum, table))
        rows = [sum(r) for r in table]
        cols = [sum(table[i][j] for i in range(n)) for j in range(n)]
        chi = 0.0
        cells = 0
        for i in range(n):
            for j in range(n):
                e = rows[i] * cols[j] / tot
                if e > 0:
                    chi += (table[i][j] - e) ** 2 / e
                    cells += 1
        df = (n - 1) * (n - 1)
        mean_a = sum(i * rows[i] for i in range(n)) / tot
        mean_b = sum(j * cols[j] for j in range(n)) / tot
        cov = sum(table[i][j] * (i - mean_a) * (j - mean_b) for i in range(n) for j in range(n)) / tot
        va = sum(rows[i] * (i - mean_a) ** 2 for i in range(n)) / tot
        vb = sum(cols[j] * (j - mean_b) ** 2 for j in range(n)) / tot
        corr = cov / (va * vb) ** 0.5
        equal = sum(table[i][i] for i in range(n)) / tot
        same = sum(rows[i] * cols[i] for i in range(n)) / tot ** 2
        with open(os.path.join(ROOT, 'work', 'obs', f'random_pairs_{n}.txt'), 'w') as f:
            f.write(f'# Experiment random_pairs: two consecutive calls of the random routine with range {n}: {tot} pairs from random starts.\n')
            f.write(f'chi-square against independence {chi:.1f} with {df} degrees of freedom (mean expected {df}, the 99.9% limit is about {df + 3.1 * (2 * df) ** 0.5:.0f})\n')
            f.write(f'correlation between the first and second number {corr:+.4f}\n')
            f.write(f'chance that both numbers are equal {equal:.4f} (independent numbers with these single counts: {same:.4f})\n')
            f.write(f'mean first {mean_a:.3f}, mean second {mean_b:.3f}\n')
        print(n, chi, df, corr, equal, same)


main()
