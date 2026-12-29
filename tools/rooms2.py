"""What each room of the 2 Players map holds. Writes work/obs/two_rooms.txt.
A room here is a connected block of cells (4-way) that let the view through (sight byte 6 of the terrain record, read from the 1 Player image because the 2 Players records have a different byte 6 -- see the log header -- is not 0), found by flood fill on the 2 Players map; walls have sight 0 and every kind of door (open, closed or sliding) is counted as a boundary, so rooms are the spaces between doors. For each room with at least 6 cells: the box it fits in, the cells, the kinds of terrain in it, the objects lying in it at the
start and The log gives contents, which is all that can be read from the data; the purpose of a room is an inference."""
import os, sys, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from two import A1, B2, N2
from z80 import load_mem
from build import decode_messages

MAP, TERR, OBJT = 50000, 62440, 63900
names = decode_messages(load_mem())[1]
names[0] = 'floor'
ONAME = {146: 'LASER GUN', 147: 'LASER PISTOL', 148: 'LASER HEAD', 149: 'PISTOL', 150: 'AUTO-RIFLE', 151: 'ZEEKER', 152: 'BLAST TORCH', 153: 'LIGHT SABRE', 154: 'PHOTON', 155: 'DEAD BODY',
         156: 'SENTRY DROID', 157: 'ANDROID', 158: 'MASTER DROID', 159: 'PATROL DROID', 160: 'COMBAT DROID', 161: 'COFFEE TOKEN', 162: 'CRATES', 163: 'DROID PROBE', 164: 'MEDI-PROBE',
         165: 'DROID KEY', 166: 'LAWN MOWER', 167: 'LASER PACK-1', 168: 'LASER PACK-2', 169: 'PISTOL CLIP', 170: 'RIFLE CLIP', 171: 'KEY', 172: 'LASER PACK-3', 173: 'COFFEE', 174: 'DEAD BODY'}


def cell(r, c):
    return B2[MAP + 80 * r + c]


def run():
    objs = collections.defaultdict(list)
    for k in range(200):
        e = B2[OBJT + 5 * k: OBJT + 5 * k + 5]
        if e[0]:
            objs[(e[1], e[2])].append(e[0])
    rows, cols = 50, 80
    terr = lambda code: code if code < 146 else None
    # what is underneath an object or unit cell is not stored in the map, so the object table's "terrain underneath" byte is used for objects; units count as floor
    under = {}
    for k in range(200):
        e = B2[OBJT + 5 * k: OBJT + 5 * k + 5]
        if e[0]:
            under[(e[1], e[2])] = e[3]

    def tcode(r, c):
        v = cell(r, c)
        if v < 146:
            return v
        if v >= 200:
            return 0
        return under.get((r, c), 0)

    open_ = lambda r, c: 'DOOR' not in names.get(tcode(r, c), '') and A1[TERR + 10 * tcode(r, c) + 6] != 0
    seen = {}
    rooms = []
    for r in range(rows):
        for c in range(cols):
            if (r, c) in seen or not open_(r, c):
                continue
            stack = [(r, c)]
            seen[(r, c)] = len(rooms)
            cells = []
            while stack:
                a, b = stack.pop()
                cells.append((a, b))
                for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    x, y = a + da, b + db
                    if 0 <= x < rows and 0 <= y < cols and (x, y) not in seen and open_(x, y):
                        seen[(x, y)] = len(rooms)
                        stack.append((x, y))
            rooms.append(cells)
    out = []
    for cells in sorted(rooms, key=lambda x: (min(a for a, b in x), min(b for a, b in x))):
        if len(cells) < 6:
            continue
        r0, r1 = min(a for a, b in cells), max(a for a, b in cells)
        c0, c1 = min(b for a, b in cells), max(b for a, b in cells)
        tc = collections.Counter(names.get(tcode(a, b), '?') for a, b in cells if tcode(a, b) != 0)
        oc = collections.Counter(ONAME.get(o, o) for cl in cells for o in objs.get(cl, []))
        us = [N2.get(cell(a, b), cell(a, b)) for a, b in cells if cell(a, b) >= 200]
        out.append(f'room rows {r0}-{r1}, columns {c0}-{c1}: {len(cells)} cells; terrain {dict(tc)}; objects {dict(oc)}')
    os.makedirs('work/obs', exist_ok=True)
    open('work/obs/two_rooms.txt', 'w').write('# ' + __doc__.replace('\n', '\n# ') + '\n' + '\n'.join(out) + '\n')
    print(len(out), 'rooms')


run()
