"""Aiming at a cell outside the first window: in fire mode the cursor is moved with the D key until the window has scrolled and the cursor is on the target
(20 or 30 cells away), then 1 fires. 30 shots each, a Sentry droid (armour 0, constitution 250) as the target, Leon Trotsky's laser gun (chance 32).
After the shot the window should be back on the firer (the routine puts it back, 39490)."""
import random, sys
sys.path.insert(0, 'tools/strategies')
from drive import Driver
from combat import FIRER, TARGET


def run(log):
    for gap in (20, 30):
        dmg = []
        info = None
        for seed in range(30):
            d = Driver()
            r, c0 = 25, 5
            for cc in range(0, c0 + gap + 3):
                for rr in (r - 1, r, r + 1):
                    d.setcell(rr, cc, 0)
            d.move_unit(FIRER, r, c0)
            d.move_unit(TARGET, r, c0 + gap)
            d.setub(FIRER, 19, 146); d.setub(FIRER, 1, 6); d.setub(FIRER, 21, 146); d.setub(FIRER, 22, 6)
            d.setub(TARGET, 13, 0); d.setub(TARGET, 9, 250); d.setub(TARGET, 8, 250)
            rnd = random.Random(seed + 8)
            for k in range(32):
                d.m[31223 + k] = rnd.randrange(256)
            d.m[23672] = rnd.randrange(256)
            d.select(FIRER)
            d.press('F'); d.frames(30)
            w0 = (d.m[33464], d.m[33465])
            for step in range(400):
                cellc = d.m[33465] + d.m[34015] // 16
                if cellc >= c0 + gap:
                    break
                d.g.hold(['D'], 3)
            d.frames(5)
            cur = (d.m[33464] + d.m[34014] // 16, d.m[33465] + d.m[34015] // 16)
            chance = d.m[33084]
            wmid = (d.m[33464], d.m[33465])
            d.press('1'); d.frames(500)
            x = 250 - d.ub(TARGET, 9)
            if x > 0:
                dmg.append(x)
            info = (w0, wmid, cur, chance, (d.m[33464], d.m[33465]))
        log(f'{gap} cells: window before {info[0]}, when firing {info[1]}, cursor on cell {info[2]} (target at {(25, 5 + gap)}), panel chance {info[3]}, window after the shot {info[4]}; {len(dmg)} of 30 shots did damage, mean damage {sum(dmg) / max(1, len(dmg)):.1f}, largest {max(dmg) if dmg else None}')
