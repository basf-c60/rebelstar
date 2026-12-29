"""2 Players game: units that start switched off (bit 4 of the flags), and the name the panel shows for the sentry droid 223."""
from drive2 import Driver2, N2


def run(log):
    d = Driver2()
    off = [u for u in range(200, 255) if d.find(u) and d.ub(u, 39) & 16]
    log('units on the map switched off at the start (flags bit 4):', off, '; in the 1 Player game: none (read from the records)')
    for u in (223, 238):
        d.view(*d.find(u))
        d.frames(3)
        words = ' / '.join(l.strip() for l in d.panel().split('\n') if l.strip())
        log(f'cursor on unit {u} (record type {d.ub(u, 0)} = sentry droid, weapon {N2.get(d.ub(u, 19))}): panel {words[:110]}; name table says {N2.get(u)}')
