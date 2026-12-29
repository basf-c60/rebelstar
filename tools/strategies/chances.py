"""The highest chance to hit any unit can have: base accuracy (object byte 3) + multiplier (byte 4) x weapon skill (unit byte 16) read for every unit and weapon."""
from drive import Driver, name


def run(log):
    d = Driver()
    log('unit record bytes of Leon Trotsky (201):', [d.ub(201, k) for k in range(41)])
    weapons = [o for o in range(146, 153)]
    best = []
    for u in range(200, 255):
        for o in weapons:
            sk = d.ub(u, 16)
            c = d.ob(o, 3) + d.ob(o, 4) * sk
            best.append((c, u, name(o), sk))
    best.sort(reverse=True)
    log('top chances (aimed, any unit with any weapon):', best[:6])
    carried = []
    for u in range(200, 255):
        for k in range(4):
            o = d.m[d.rec(u) + 21 + 2 * k]
            if 146 <= o <= 152:
                carried.append((d.ob(o, 3) + d.ob(o, 4) * d.ub(u, 16), u, name(o), d.ub(u, 16)))
    carried.sort(reverse=True)
    log('top chances for weapons units really carry at the start:', carried[:8])
    log('units with a chance of 72 or more:', [c for c in carried if c[0] >= 72])
