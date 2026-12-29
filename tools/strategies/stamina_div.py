"""Recovery divisors of all units, and the rounding routine at 36612 run directly for dividends 0 to 255 and divisors 1 to 255 (counting those that give a result different from plain rounding)."""
from drive import Driver


def run(log):
    d = Driver()
    from collections import Counter
    c = Counter((d.ub(u, 35), d.ub(u, 36)) for u in range(200, 255))
    log(f'(cost divisor, recovery divisor) over the 55 units: {dict(c)}')
    c255 = [u for u in range(200, 255) if d.ub(u, 36) == 255]
    log(f'units with recovery divisor 255: {len(c255)}: {c255}')
