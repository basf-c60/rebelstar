"""Library for AI path-finding tests: put one Operative and chosen Raiders on the map,
remove every other unit, end the Raiders' turn and record what the Operative does."""
from drive import Driver, name, call, MAP


def pos_of(d, u):
    i = bytes(d.m[MAP:MAP + 4000]).find(bytes([u]))
    return divmod(i, 80) if i >= 0 else None


def clear_units(d, keep):
    for u in range(200, 255):
        if u in keep:
            continue
        p = pos_of(d, u)
        if p:
            d.setcell(*p, d.ub(u, 20))


def show(d, r0, r1, c0, c1, marks=None):
    marks = marks or {}
    lines = []
    for r in range(r0, r1):
        s = ''
        for c in range(c0, c1):
            v = d.cell(r, c)
            s += marks.get((r, c)) or ('.' if v == 0 else ('U' if v >= 200 else ('o' if 146 <= v <= 174 else '#')))
        lines.append(f'{r:2d} {s}')
    return '\n'.join(lines)


def blind(d):
    """Patch the 'find visible enemies' routine to report none (test aid: LD A,255; LD (27030),A; RET)."""
    for i, b in enumerate([0x3E, 0xFF, 0x32, 0x96, 0x69, 0xC9]):
        d.m[27111 + i] = b


def ai_turn(d, unit, start, raiders, ap=200, limit=6000, edit=None, ap_now=None):
    """raiders: list of (code, (row, col)). Returns (path, info)."""
    keep = {unit} | {c for c, _ in raiders}
    clear_units(d, keep)
    d.move_unit(unit, *start)
    for c, p in raiders:
        d.move_unit(c, *p)
    d.setub(unit, 6, ap)
    d.setub(unit, 7, ap)
    if edit:
        edit(d)
    d.g.exec_map.clear()
    if ap_now is None:
        d.press('0')
    else:
        # keep the real maximum, but start the unit's turn with ap_now action points
        d.g.hold(['0'], 8)
        d.g.run_until(25652, 3000)
        d.setub(unit, 7, ap_now)
    path = []
    last = None
    for k in range(limit):
        d.frames(1)
        p = pos_of(d, unit)
        if p != last:
            path.append((k, p, d.m[25301], d.m[25302], d.m[25303], d.m[25304], d.ub(unit, 7)))
            last = p
        if 25751 in d.g.exec_map:
            break
    info = dict(done=25751 in d.g.exec_map, frames=k, ap=d.ub(unit, 7), final=pos_of(d, unit))
    return path, info


def summarize(path):
    out = []
    for k, p, wr, wc, z, tz, ap in path:
        out.append(f'  f{k:4d} at {p} waypoint ({wr},{wc}) zone {z} target {tz}')
    return '\n'.join(out)


def arena(d, r0, r1, c0, c1, walls=()):
    """Floor over a block of the map, then single-cell walls (code 1) at the given cells."""
    for r in range(r0, r1):
        for c in range(c0, c1):
            d.setcell(r, c, 0)
    for r, c in walls:
        d.setcell(r, c, 1)


def wall_line(r0, r1, c0, c1, gaps=()):
    return [(r, c) for r in range(r0, r1) for c in range(c0, c1) if (r, c) not in gaps]


def drawpath(d, r0, r1, c0, c1, path, start, rp):
    marks = {}
    n = 0
    seen = set()
    for k, p, *_ in path:
        if p and p not in seen:
            seen.add(p)
            marks[p] = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ'[n % 52]
            n += 1
    marks[start] = 'S'
    marks[rp] = 'R'
    # draw wall cells as '#', floor '.'
    return show(d, r0, r1, c0, c1, marks)


def ai_turns(d, unit, start, raiders, n, ap=None, limit=6000, edit=None):
    """Play n Operative turns in the game (sight switched off by the caller). Returns, for each turn, the unit's cell at
    the end and the cells it passed. The key that ends the Raiders' turn is pressed again until the Operatives start."""
    ends = []
    path, info = ai_turn(d, unit, start, raiders, ap=ap or d.ub(unit, 6), limit=limit, edit=edit)
    ends.append((info['final'], [p for _, p, *_ in path if p]))
    for t in range(1, n):
        d.frames(100)
        started = False
        for attempt in range(8):
            d.g.exec_map.clear()
            d.press('0')
            for k in range(60):
                d.frames(5)
                if 25621 in d.g.exec_map:
                    started = True
                    break
            if started:
                break
        cells, last = [], None
        for k in range(limit):
            d.frames(1)
            p = pos_of(d, unit)
            if p != last:
                if p:
                    cells.append(p)
                last = p
            if 25751 in d.g.exec_map:
                break
        ends.append((pos_of(d, unit), cells))
    return ends
