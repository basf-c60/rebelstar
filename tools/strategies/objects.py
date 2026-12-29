"""Picking up, dropping, changing and loading objects: the normal path and
the refusals (full inventory, too heavy, no room, not enough action points)."""
from drive import Driver, name

U = 201  # Leon Trotsky: strength 20, 19 action points


def fresh(log, title):
    d = Driver()
    log('')
    log('## ' + title)
    return d


def show(d, log, label):
    log(f'{label}: {d.unit_summary(U)}')
    pos = d.find(U)
    log(f'{label}: objects in cell {pos}: {[(name(o), a) for o, a in d.objects_at(*pos)]}')


def put_here(d, *objs):
    row, col = d.find(U)
    terrain = d.ub(U, 20)
    for o, ammo in objs:
        d.add_object(o, row, col, ammo, terrain)
    # the cell shows the object with the highest obstruction; let the game work it out
    d.setub(U, 20, max(objs, key=lambda x: d.ob(x[0], 10))[0])


def text(d):
    return ' / '.join(l for l in d.panel().split('\n') if l)


def run(log):
    global U
    # 1. Pick up an object
    d = fresh(log, 'Pick up an AUTO-RIFLE (ammunition 7)')
    put_here(d, (150, 7))
    show(d, log, 'before')
    d.select(U)
    d.press('P')
    d.frames(30)
    log('panel after P:', text(d))
    d.press('1')
    d.frames(60)
    show(d, log, 'after')
    log('expected cost: round(19/4) = 5')

    # 2. Pick up the last object in a list of three
    d = fresh(log, 'Pick up the third (last) of three objects')
    put_here(d, (164, 0), (166, 0), (163, 0))
    show(d, log, 'before')
    d.select(U)
    d.press('P')
    d.frames(30)
    log('panel after P:', text(d))
    d.press('3')
    d.frames(60)
    show(d, log, 'after')

    # 3. Inventory full
    d = fresh(log, 'Pick up with four things already carried')
    d.setub(U, 27, 164)  # fourth slot: MEDI-PROBE
    put_here(d, (165, 0))
    show(d, log, 'before')
    d.select(U)
    d.press('P')
    d.frames(30)
    d.press('1')
    d.frames(20)
    log('panel:', text(d))
    d.frames(400)
    show(d, log, 'after')

    # 4. Too heavy: total 9 + DEAD BODY 35 = 44, twice the strength is 40
    d = fresh(log, 'Pick up a DEAD BODY (weight 35) with 9 carried and strength 20')
    put_here(d, (155, 0))
    show(d, log, 'before')
    d.select(U)
    d.press('P')
    d.frames(30)
    d.press('1')
    d.frames(20)
    log('panel:', text(d))
    d.frames(400)
    show(d, log, 'after')

    # 5. Heavy but allowed: LASER HEAD (24) -> total 33 (< 40), burdened (>= 20)
    d = fresh(log, 'Pick up a LASER HEAD (weight 24): allowed, but burdened')
    put_here(d, (148, 255))
    d.select(U)
    d.press('P')
    d.frames(30)
    d.press('1')
    d.frames(60)
    show(d, log, 'after')
    log('panel:', text(d))
    log('burdened flag (37887):', d.m[37887])

    # 6. Not enough action points to pick up (cost 5)
    d = fresh(log, 'Pick up with only 4 action points')
    put_here(d, (150, 7))
    d.setub(U, 7, 4)
    d.select(U)
    d.press('P')
    d.frames(30)
    d.press('1')
    d.frames(20)
    log('panel:', text(d))
    d.frames(400)
    show(d, log, 'after')

    # 7. Change object: nothing in use (cost 1/10), then with something in use (cost 1/5)
    d = fresh(log, 'Change object: 1 with nothing in use, then 2')
    d.select(U)
    d.press('O')
    d.frames(30)
    log('panel after O:', text(d))
    d.press('1')
    d.frames(60)
    show(d, log, 'after 1')
    d.press('O')
    d.frames(30)
    d.press('2')
    d.frames(60)
    show(d, log, 'after 2')
    d.press('O')
    d.frames(30)
    d.press('0')
    d.frames(60)
    show(d, log, 'after 0')
    log('expected costs: round(19/10)=2, round(19/5)=4, round(19/10)=2')

    # 8. Drop the object in use
    d = fresh(log, 'Drop the LASER GUN')
    d.select(U)
    d.press('O')
    d.frames(30)
    d.press('1')
    d.frames(60)
    show(d, log, 'before drop')
    d.press('M')
    d.frames(60)
    show(d, log, 'after drop')
    log('map code under the unit:', d.ub(U, 20))

    # 9. No room: two DEAD BODIES (bulk 10 each) + LASER GUN (bulk 2) = 22
    d = fresh(log, 'Drop the LASER GUN where two DEAD BODIES lie (bulk 10+10+2)')
    put_here(d, (155, 0), (155, 0))
    d.select(U)
    d.press('O')
    d.frames(30)
    d.press('1')
    d.frames(60)
    show(d, log, 'before drop')
    d.press('M')
    d.frames(20)
    log('panel:', text(d))
    d.frames(400)
    show(d, log, 'after drop')

    # 10. Ten objects already there (bulk 0 each: PISTOL CLIP)
    d = fresh(log, 'Drop the LASER GUN where ten PISTOL CLIPs lie')
    put_here(d, *[(169, 0)] * 10)
    d.select(U)
    d.press('O')
    d.frames(30)
    d.press('1')
    d.frames(60)
    d.press('M')
    d.frames(20)
    log('panel:', text(d))
    d.frames(400)
    show(d, log, 'after drop')

    # 11. Nine objects: the drop is allowed
    d = fresh(log, 'Drop the LASER GUN where nine PISTOL CLIPs lie')
    put_here(d, *[(169, 0)] * 9)
    d.select(U)
    d.press('O')
    d.frames(30)
    d.press('1')
    d.frames(60)
    d.press('M')
    d.frames(60)
    show(d, log, 'after drop')

    # 12. Load: LASER GUN with 2 shots left, LASER PACK-1 carried
    d = fresh(log, 'Load the LASER GUN (2 shots left) from a LASER PACK-1')
    d.setub(U, 22, 2)
    d.select(U)
    d.press('O')
    d.frames(30)
    d.press('1')
    d.frames(60)
    show(d, log, 'before load')
    d.press('L')
    d.frames(60)
    log('panel:', text(d))
    d.frames(400)
    show(d, log, 'after load')
    log('expected cost: round(19/2) = 10; clip size (byte 1 of LASER PACK-1) =', d.ob(167, 1))

    # 13. Load with no clip
    d = fresh(log, 'Load with no clip carried')
    d.setub(U, 25, 0)
    d.select(U)
    d.press('O')
    d.frames(30)
    d.press('1')
    d.frames(60)
    d.press('L')
    d.frames(20)
    log('panel:', text(d))
    d.frames(400)
    show(d, log, 'after')

    # 14. A droid cannot pick up, drop or change
    d = fresh(log, 'Combat droid 208 tries O, M and P')
    saved = U
    U = 208
    put_here(d, (150, 7))
    show(d, log, 'before')
    d.select(U)
    for k in 'OMP':
        d.press(k)
        d.frames(40)
        d.press('1')
        d.frames(40)
    show(d, log, 'after')
    U = saved
