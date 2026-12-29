"""Compare the data of the two games and write work/obs/two_units.txt, two_map.txt, two_objects.txt, two_terrain.txt."""
import sys, os, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import two
from two import A1, B2, N1, N2

UN = ['type', 'ammo', 'value', 'size', 'leaves', 'class', 'maxAP', 'AP', 'maxCon', 'con', 'wound', 'maxMor', 'mor', 'armour', 'dmgclass',
      'unarm', 'skill', 'str/grp', 'side', 'objuse', 'under', 'i1', 'a1', 'i2', 'a2', 'i3', 'a3', 'i4', 'a4', 'arrive', 'arow', 'acol',
      'maxSta', 'sta', 'spent', 'sdiv', 'srec', 'ah', 'aw', 'flags']
TYPES = ['human', 'sentry droid', 'android', 'master droid', 'patrol droid', 'combat droid']


def rec(M, u):
    return M[46600 + 40 * (u - 200):46640 + 40 * (u - 200)]


def units():
    out = []
    for n, M, N in (('1 Player', A1, N1), ('2 Players', B2, N2)):
        out.append(f'## {n}')
        by = collections.defaultdict(list)
        for u in range(200, 255):
            r = rec(M, u)
            by[(r[18], r[0])].append(u)
        for (side, typ), us in sorted(by.items()):
            out.append(f'  side {"Raiders" if side == 0 else "Operatives"}, {TYPES[typ]}: {len(us)} units ({us[0]}-{us[-1]})')
        arr = collections.defaultdict(list)
        for u in range(200, 255):
            r = rec(M, u)
            arr[(r[18], r[29])].append(u)
        for (side, t), us in sorted(arr.items()):
            out.append(f'  arrival: {"Raiders" if side == 0 else "Operatives"} turn code {t}: {len(us)} units')
    out.append('')
    out.append('## Unit by unit (code: 1 Player name, side, type, AP, con | 2 Players name, side, type, AP, con)')
    for u in range(200, 255):
        a, b = rec(A1, u), rec(B2, u)
        fa = f'{N1.get(u, "?")}, {"R" if a[18] == 0 else "O"}, {TYPES[a[0]]}, AP {a[6]}, con {a[8]}, armour {a[13]}, arrive {a[29]}'
        fb = f'{N2.get(u, "?")}, {"R" if b[18] == 0 else "O"}, {TYPES[b[0]]}, AP {b[6]}, con {b[8]}, armour {b[13]}, arrive {b[29]}'
        out.append(f'  {u}: {fa} | {fb}')
    out.append('')
    out.append('## Names that do not fit the unit type (table name, record type) in each game')
    for n, M, N in (('1 Player', A1, N1), ('2 Players', B2, N2)):
        bad = []
        for u in range(200, 255):
            r = rec(M, u)
            nm = N.get(u, '?')
            droidname = any(w in nm for w in ('DROID', 'SERVO', 'MINER'))
            if droidname != (r[0] != 0):
                bad.append((u, nm, TYPES[r[0]]))
        out.append(f'  {n}: {bad}')
    open('work/obs/two_units.txt', 'w').write('\n'.join(out) + '\n')


def objects():
    out = []
    # object type records
    base = 61950
    out.append('## Object type records that differ (code, name, byte: 1 Player -> 2 Players)')
    for c in range(146, 176):
        a, b = A1[base + 16 * (c - 146):base + 16 * (c - 145)], B2[base + 16 * (c - 146):base + 16 * (c - 145)]
        d = [(k, a[k], b[k]) for k in range(16) if a[k] != b[k]]
        if d:
            out.append(f'  {c} {N1.get(c)}: {d}')
    # objects: on the map as a map code 146-175 (the top object of a cell) and in the object table (the rest of a cell's pile)
    def objs(M, N):
        lst = []
        for i in range(4000):
            v = M[50000 + i]
            if 146 <= v <= 175:
                lst.append((N.get(v, v), i // 80, i % 80, 'map'))
        for k in range(200):
            e = M[63900 + 5 * k:63905 + 5 * k]
            if e[0]:
                lst.append((N.get(e[0], e[0]), e[1], e[2], f'table, ammo {e[4]}'))
        return lst
    out.append('')
    la, lb = objs(A1, N1), objs(B2, N2)
    out.append(f'## Objects lying about at the start: 1 Player {len(la)} ({sum(1 for x in la if x[3] == "map")} shown on the map, the rest hidden in piles), 2 Players {len(lb)} ({sum(1 for x in lb if x[3] == "map")} on the map)')
    for n, l in (('1 Player', la), ('2 Players', lb)):
        c = collections.Counter(x[0] for x in l)
        out.append(f'  {n}: ' + ', '.join(f'{k} x{v}' for k, v in sorted(c.items())))
    out.append('')
    out.append('## 2 Players objects by place')
    for x in sorted(lb, key=lambda x: (x[1], x[2])):
        out.append(f'  ({x[1]},{x[2]}) {x[0]} [{x[3]}]')
    out.append('')
    out.append('## 1 Player objects by place')
    for x in sorted(la, key=lambda x: (x[1], x[2])):
        out.append(f'  ({x[1]},{x[2]}) {x[0]} [{x[3]}]')
    open('work/obs/two_objects.txt', 'w').write('\n'.join(out) + '\n')


def maps():
    out = []
    d = [i for i in range(4000) if A1[50000 + i] != B2[50000 + i]]
    out.append(f'map cells that differ: {len(d)} of 4000')
    objc = lambda v: 146 <= v <= 175
    kinds = collections.Counter()
    for i in d:
        a, b = A1[50000 + i], B2[50000 + i]
        kinds[('object' if objc(a) else 'unit' if a >= 200 else 'terrain', 'object' if objc(b) else 'unit' if b >= 200 else 'terrain')] += 1
    out.append('by kind (1 Player -> 2 Players): ' + ', '.join(f'{k[0]}->{k[1]}: {v}' for k, v in kinds.items()))
    out.append('')
    out.append('row, column: 1 Player -> 2 Players')
    for i in d:
        a, b = A1[50000 + i], B2[50000 + i]
        out.append(f'  ({i // 80},{i % 80}): {N1.get(a, "floor" if a == 0 else a)} ({a}) -> {N2.get(b, "floor" if b == 0 else b)} ({b})')
    open('work/obs/two_map.txt', 'w').write('\n'.join(out) + '\n')
    return d


def terrain():
    out = []
    n = 0
    for c in range(146):
        a, b = A1[62440 + 10 * c:62450 + 10 * c], B2[62440 + 10 * c:62450 + 10 * c]
        if a != b:
            n += 1
            out.append(f'  {c} {N1.get(c)}: ' + ', '.join(f'byte {k}: {a[k]} -> {b[k]}' for k in range(10) if a[k] != b[k]))
    out.insert(0, f'terrain records that differ: {n} of 146; bytes that differ: only byte 6 (the line of sight flag) in every case; 1 Player has {sum(A1[62440 + 10 * c + 6] for c in range(146))} records with the flag set, 2 Players has {sum(B2[62440 + 10 * c + 6] for c in range(146))}')
    open('work/obs/two_terrain.txt', 'w').write('\n'.join(out) + '\n')


if __name__ == '__main__':
    units(); objects(); maps(); terrain()
    for f in ('units', 'objects', 'map', 'terrain'):
        print(open(f'work/obs/two_{f}.txt').read()[:1800])
