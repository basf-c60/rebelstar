"""A cell with more than ten objects, and a full object table (200 entries)."""
from drive import Driver, name
from objects import put_here, show, text, U


def run(log):
    # 1. twelve PISTOL CLIPs (code 168? looked up by name) in one cell: how many can be picked up?
    clip = [o for o in range(140, 180) if name(o) == "PISTOL CLIP"]
    log('PISTOL CLIP code(s):', clip)
    clip = clip[0]
    d = Driver()
    put_here(d, *[(clip, k) for k in range(12)])
    show(d, log, 'twelve clips, before')
    d.select(U)
    d.press('P'); d.frames(30)
    log('panel after P:', text(d))
    d.press('K'); d.frames(30)
    picked = []
    for n in range(12):
        pos = d.find(U)
        before = len(d.objects_at(*pos))
        d.select(U)
        d.press('P'); d.frames(30)
        d.press('1'); d.frames(60)
        after = len(d.objects_at(*pos))
        picked.append((before, after, d.inventory(U)))
        d.setub(U, 7, 19)
        # empty the inventory so that there is room
        for k in range(4):
            d.setub(U, 21 + 2 * k, 0); d.setub(U, 22 + 2 * k, 0)
        d.setub(U, 19, 0)
    log('pick-ups, (objects in the cell before, after):', [(b, a) for b, a, i in picked])
    # 2. full object table
    d = Driver()
    free = sum(1 for i in range(200) if d.m[63900 + 5 * i] == 0)
    for i in range(200):
        a = 63900 + 5 * i
        if d.m[a] == 0:
            d.m[a] = clip; d.m[a + 1] = 0; d.m[a + 2] = 0; d.m[a + 3] = 0; d.m[a + 4] = 0
    log(f'object table: {free} free entries filled with clips at (0,0); now full')
    show(d, log, 'before drop')
    d.select(U)
    d.press('O'); d.frames(30); d.press('1'); d.frames(60)
    d.press('M'); d.frames(60)
    log('panel after M:', text(d))
    show(d, log, 'after drop (full table)')
    log('objects in table with code 0 afterwards:', sum(1 for i in range(200) if d.m[63900 + 5 * i] == 0))
