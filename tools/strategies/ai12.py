"""What the computer's units can see (the routine at 27111, called directly): range, and which cells block the line."""
from aitest import *
from drive import call


def visible(d, u, upos, rpos):
    rec = d.rec(u)
    d.m[37802], d.m[37803] = rec & 255, rec >> 8
    d.m[35804], d.m[35805] = upos
    for i in range(27030, 27040):
        d.m[i] = 255
    call(d.g, 27111)
    return d.m[27030] != 255 and (d.m[27030], d.m[27031]) == rpos


def run(log):
    d = Driver()
    clear_units(d, {220, 200})
    arena(d, 26, 30, 0, 80)
    log('## Range: Sentry droid at (28,2) and a Raider on the same row, open floor in rows 26-29')
    far = [dist for dist in (5, 10, 20, 30, 40, 50, 60, 70, 77) if (d.move_unit(220, 28, 2), d.move_unit(200, 28, 2 + dist), visible(d, 220, (28, 2), (28, 2 + dist)))[2]]
    log('  seen at distances', far, 'of 5, 10, 20, 30, 40, 50, 60, 70, 77')
    d.move_unit(220, 26, 2)
    d.move_unit(200, 29, 77)
    log('  diagonal-ish line (26,2) to (29,77):', visible(d, 220, (26, 2), (29, 77)))

    log('## Blockers: one cell between the droid at (28,10) and the Raider at (28,14), middle cell (28,12) set to each terrain code')
    d.move_unit(220, 28, 10)
    d.move_unit(200, 28, 14)
    mism = []
    seen_codes, blocked_codes = [], []
    for code in range(1, 140):
        d.setcell(28, 12, code)
        s = visible(d, 220, (28, 10), (28, 14))
        (seen_codes if s else blocked_codes).append(code)
        if s != bool(d.tb(code, 6)):
            mism.append((code, name(code), d.tb(code, 6), s))
    log('  codes that let the droid see through:', len(seen_codes), '; codes that block:', len(blocked_codes))
    log('  codes where the result differs from the terrain record sight byte (code, name, sight byte, seen):', mism)
    d.setcell(28, 12, 0)
    log('## Objects in the middle cell (146-174): seen =', [visible(d, 220, (28, 10), (28, 14)) if d.setcell(28, 12, o) is None else None for o in range(146, 175)].count(True), 'of 29 object codes')
    d.setcell(28, 12, 0)
    for blocker in (221, 200 + 1, 230):
        d.move_unit(blocker, 28, 12)
        log(f'## unit {blocker} standing in the middle cell: seen = {visible(d, 220, (28, 10), (28, 14))}')
        d.move_unit(blocker, 20, 70)
        d.setcell(28, 12, 0)
