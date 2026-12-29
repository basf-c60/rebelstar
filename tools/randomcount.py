"""Count the exact output distribution of the game's random number routine
(31304) by running it in the simulator from every starting state.

The routine's result depends on the R register (7 bits: 128 values) and on
the sum of the current random pool byte and the low byte of FRAMES (256
values); everything else it reads is fixed (the ROM bytes) or follows from
those. So 128 x 256 = 32768 runs cover every case. Interrupts are disabled
during the runs (in the game an interrupt could change FRAMES in the middle
of a call, which these counts ignore).

python3 -I tools/randomcount.py N [N...]   -> work/obs/random_N.txt
"""
import os, sys, pickle
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from sim import Game
from skoolkit.simutils import PC, SP, R, IFF


def counts(g, n):
    m = g.mem
    m[31303] = n
    ptr = m[31280] + 256 * m[31281]
    out = [0] * 256
    fallback = 0
    for r0 in range(128):
        for s in range(256):
            m[23672] = 0
            m[ptr] = s
            g.reg[R] = r0
            g.reg[IFF] = 0
            sp = g.reg[SP] - 2
            g.reg[SP] = sp
            m[sp], m[sp + 1] = 23300 & 255, 23300 >> 8
            g.reg[PC] = 31304
            g.run_tstates(200000, 23300)
            a = g.reg[0]
            out[a] += 1
            if m[ptr] == (s + 255) & 255:
                fallback += 1
            m[31280], m[31281] = ptr & 255, ptr >> 8  # undo the pointer move
    return out, fallback


def main():
    g = Game()
    g.load_state(pickle.load(open(os.path.join(ROOT, 'work', 'loaded_state.pkl'), 'rb')))
    os.makedirs(os.path.join(ROOT, 'work', 'obs'), exist_ok=True)
    for arg in sys.argv[1:]:
        n = int(arg)
        out, fb = counts(g, n)
        total = sum(out)
        lines = [f'# Random number routine 31304 with range {n}: counts over all {total} starting states',
                 f'# (R register 0-127 x pool byte + FRAMES 0-255). Runs that tried 255 times and fell back to {n // 2}: {fb}']
        for v in range(n):
            lines.append(f'{v} {out[v]} {100 * out[v] / total:.2f}%')
        open(os.path.join(ROOT, 'work', 'obs', f'random_{n}.txt'), 'w').write('\n'.join(lines) + '\n')
        lo, hi = min(out[:n]), max(out[:n])
        print(n, 'min', lo, 'max', hi, 'fallbacks', fb)


if __name__ == '__main__':
    main()
