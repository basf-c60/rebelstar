"""Cells holding many objects: the pickup menu, the ten-entry limit when choosing the object shown in the cell,
and a full object table."""
from drive import Driver, name, call
from objects import put_here, show, text, U


def shown(d, row, col):
    d.view(row, col)
    call(d.g, 35811)
    n = d.m[35810]
    call(d.g, 37049)
    return n, d.m[37048]


def run(log):
    d0 = Driver()
    obst = {o: d0.ob(o, 10) for o in range(146, 175)}
    log('obstruction (byte 10) of the objects:', {name(o): v for o, v in obst.items()})
    big = max(obst, key=obst.get)
    small = [o for o in obst if obst[o] == min(obst.values())][:12]
    log(f'largest obstruction: {name(big)} ({big}) = {obst[big]}; smallest = {min(obst.values())}')
    # 12 objects, the big one at position k (1..12) in the object table; which one does the game show?
    for pos in (1, 5, 10, 11, 12):
        d = Driver()
        row, col = 28, 12
        for r in range(26, 31):
            for c in range(10, 15):
                d.setcell(r, c, 0)
        objs = [o for o in small if o != big][:11]
        objs.insert(pos - 1, big)
        for o in objs:
            d.add_object(o, row, col, 0, 0)
        n, s = shown(d, row, col)
        log(f'  big object is number {pos} of 12 in the table: collected {n}, the cell would show {name(s)} ({s}); correct: {name(big)}')
    # 25 objects: the list stops at 20
    d = Driver()
    for o in range(25):
        d.add_object(146 + (o % 20), 28, 12, o, 0)
    n, s = shown(d, 28, 12)
    log(f'25 objects in the cell: collected {n}; table entries free afterwards: {sum(1 for i in range(200) if d.m[63900 + 5 * i] == 0)}')

    # a full table: put 200 objects on the map, then drop one from Leon's inventory
    d = Driver()
    used = sum(1 for i in range(200) if d.m[63900 + 5 * i])
    log(f'object table at the start: {used} of 200 entries in use')

    # death in a cell that already holds nine objects: 9 + the dead body + what the unit carried
    from combat import setup, FIRER, TARGET
    for floor_objs in (0, 9):
        for seed in range(3):
            d, f, t = setup(seed + 9000, gap=1, weapon=153, ammo=0)
            d.setub(TARGET, 9, 1)
            d.setub(TARGET, 13, 0)
            for k in range(4):
                d.setub(TARGET, 21 + 2 * k, 164 + k)    # carries MEDI-PROBE, DROID KEY, MEDI-PROBE?, ...
                d.setub(TARGET, 22 + 2 * k, 0)
            for i in range(floor_objs):
                d.add_object(169, t[0], t[1], 0, 0)
            d.select(FIRER)
            for attempt in range(6):
                d.press('D')
                d.frames(300)
                if d.find(TARGET) is None:
                    break
            at = d.objects_at(*t)
            log(f'  {floor_objs} objects on the floor, unit carried 4: after the unit died ({"dead" if d.find(TARGET) is None else "alive"}) the cell holds {len(at)} objects: {[name(o) for o, a in at][:14]}; map code shown {d.cell(*t)}')

    # a human dies (the routine at 31394 is called directly, the killer is Sentry droid 220): body + carried objects
    for floor_objs in (0, 6, 9):
        d = Driver()
        v = 202
        pos = d.find(v)
        for k in range(4):
            d.setub(v, 21 + 2 * k, 146 + k)
            d.setub(v, 22 + 2 * k, 0)
        d.setub(v, 13, 0)
        for i in range(floor_objs):
            d.add_object(169, pos[0], pos[1], 0, 0)
        d.setub(v, 20, d.ub(v, 20))
        rec = d.rec(220)
        d.m[37802], d.m[37803] = rec & 255, rec >> 8
        d.m[35806] = 220
        d.m[35933] = 1
        d.m[31388] = v
        d.m[35804], d.m[35805] = pos
        before = len(d.objects_at(*pos))
        call(d.g, 31394, A=250)
        d.frames(200)
        at = d.objects_at(*pos)
        free = sum(1 for i in range(200) if d.m[63900 + 5 * i] == 0)
        log(f'  human {v} killed with {before} objects on the floor and 4 carried: unit alive {d.find(v) is not None}, '
            f'the cell now holds {len(at)} objects {[name(o) for o, a in at][:14]}, shown code {d.cell(*pos)}, table entries free {free}')

    # a full object table: 200 entries in use, then Leon drops his LASER GUN, and then a human is killed
    for what in ('drop', 'kill'):
        d = Driver()
        for i in range(200):
            a = 63900 + 5 * i
            if d.m[a] == 0:
                d.m[a], d.m[a + 1], d.m[a + 2], d.m[a + 3], d.m[a + 4] = 169, 49, i % 80, 0, 0
        used = sum(1 for i in range(200) if d.m[63900 + 5 * i])
        if what == 'drop':
            d.select(U)
            d.press('O')
            d.frames(30)
            d.press('1')
            d.frames(60)
            carried0 = [name(o) for o, a in d.inventory(U) if o]
            d.press('M')
            d.frames(30)
            log(f'  table full ({used} used): Leon presses M to drop; panel: {text(d)[:120]}')
            d.frames(300)
            pos = d.find(U)
            log(f'    carries {[name(o) for o, a in d.inventory(U) if o]} (before {carried0}); objects in his cell: {[name(o) for o, a in d.objects_at(*pos)]}; in use {name(d.ub(U, 19)) if d.ub(U, 19) else "nothing"}')
        else:
            v = 202
            pos = d.find(v)
            for k in range(4):
                d.setub(v, 21 + 2 * k, 146 + k)
                d.setub(v, 22 + 2 * k, 0)
            rec = d.rec(220)
            d.m[37802], d.m[37803] = rec & 255, rec >> 8
            d.m[35806] = 220
            d.m[35933] = 1
            d.m[31388] = v
            d.m[35804], d.m[35805] = pos
            call(d.g, 31394, A=250)
            d.frames(200)
            log(f'  table full ({used} used): human {v} killed carrying 4 objects: alive {d.find(v) is not None}; objects in the cell {[name(o) for o, a in d.objects_at(*pos)]}')
