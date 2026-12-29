"""A unit that dies where objects already lie: what is left in the cell, and does the 'ten objects' limit hold?
Leon Trotsky (light sabre) kills a Sentry droid (constitution 1, carrying four objects) standing on nine PISTOL CLIPs, then on eleven."""
import sys
sys.path.insert(0, 'tools/strategies')
from combat import setup, FIRER, TARGET
from drive import Driver, name


def trial(log, clips, seed0, human=False):
    for seed in range(seed0, seed0 + 60):
        d, f, t = setup(seed + 3000, gap=1, weapon=153, ammo=0)
        under = d.ub(TARGET, 20)
        for _ in range(clips):
            d.add_object(169, t[0], t[1], 0, under)
        for k, o in enumerate((146, 147, 150, 152)):
            d.setub(TARGET, 21 + 2 * k, o); d.setub(TARGET, 22 + 2 * k, 1)
        if human:
            d.setub(TARGET, 39, d.ub(TARGET, 39) & ~8)   # bit 3 clear: dies like a human, leaving what it carries
        d.setub(TARGET, 9, 1)
        d.setub(TARGET, 8, 1)
        d.select(FIRER)
        d.press('D'); d.frames(300)
        if d.ub(TARGET, 9) == 0 or d.find(TARGET) is None:
            objs = d.objects_at(*t)
            free = sum(1 for i in range(200) if d.m[63900 + 5 * i] == 0)
            log(f'{clips} clips under the {"unit with the droid bit cleared" if human else "droid"}, it carried LASER GUN, LASER PISTOL, AUTO-RIFLE, BLAST TORCH: killed on try {seed - seed0 + 1}; objects in the cell afterwards: {len(objs)}: {sorted(name(o) for o, a in objs)}; free table entries {free}; map code in the cell {d.cell(*t)}')
            return
    log(f'{clips} clips: no kill in 60 tries')


def run(log):
    trial(log, 0, 0)
    trial(log, 9, 0)
    trial(log, 11, 0)
    trial(log, 0, 0, True)
    trial(log, 9, 0, True)
    trial(log, 11, 0, True)
