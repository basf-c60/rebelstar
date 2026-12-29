"""Zone closeness factors: every pair of zones, by running the game's own routine at 26966,
compared with the triangle in the table at 28874 (row n = factors for zones 0..n-1)."""
from drive import Driver, call


def run(log):
    d = Driver()
    m = d.m
    # decode the triangle the way the data layout says it should read
    rows = [[]]
    i = 28874
    while len(rows) < 41:
        if m[i] == 255:
            rows.append([])
        else:
            rows[-1].append(m[i])
        i += 1
    log('row lengths (zone 1..39 expect n entries):', [len(rows[n]) for n in range(1, 40)])
    bad = []
    table = {}
    for a in range(40):
        for b in range(40):
            m[26962], m[26963] = a, b
            call(d.g, 26966)
            f = d.g.reg[0]
            table[(a, b)] = f
            if a == b:
                exp = 6 if a else None
            else:
                big, small = max(a, b), min(a, b)
                row = rows[big]
                exp = row[small] if small < len(row) else 'beyond row'
            if f != exp:
                bad.append((a, b, f, exp))
    log('pairs where the game result differs from the table reading:', bad)
    # symmetric?
    asym = [(a, b, table[(a, b)], table[(b, a)]) for a in range(40) for b in range(a)
            if table[(a, b)] != table[(b, a)]]
    log('asymmetric pairs:', asym)
    log('factor histogram:', {v: sum(1 for k, x in table.items() if x == v and k[0] != k[1]) for v in sorted(set(table.values()))})
    log('factors of zone 0 as the unit zone:', [table[(0, b)] for b in range(40)])
    log('factors of zone 6 as the unit zone:', [table[(6, b)] for b in range(40)])
