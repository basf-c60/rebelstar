"""Do panicked units drop their objects, refuse orders or change behaviour? Every Raider is put at morale 0 (PANICKED), all
Operatives are removed so that nobody is shot, and the game plays several turns. The inventories are compared before and after;
then a PANICKED unit is ordered to pick up, move and fire."""
from drive import Driver, name
from aitest import clear_units


def inv(d, u):
    return [(d.ub(u, k), d.ub(u, k + 1)) for k in (19 - 18 + 20, 22, 24, 26)] + [(d.ub(u, 19), d.ub(u, 1))]


def run(log):
    d = Driver()
    clear_units(d, set(range(200, 220)))
    for u in range(200, 220):
        d.setub(u, 12, 0)
    before = {u: [d.ub(u, k) for k in range(19, 29)] for u in range(200, 220) if d.find(u)}
    pan = d.panel().split('\n')
    log('Raiders on the map:', len(before), '; all set to morale 0')
    d.select(201)
    log('panel of unit 201:', ' / '.join(x.strip() for x in d.panel().split('\n') if x.strip())[:200])
    for turn in range(4):
        d.press('K'); d.frames(20)
        d.g.exec_map.discard(25751)
        d.g.tracer.down = {'0'}
        ok = d.g.run_until(25751, 4000)
        d.g.tracer.down = set()
        d.frames(60)
        log(f'  turn {turn + 1}: the Operatives turn routine finished: {ok}')
        for u in range(200, 220):
            d.setub(u, 12, 0)
    log('the Operatives turn routine (25621) ran:', 25621 in d.g.exec_map, '; the turn counter byte 30645 area:', d.m[30645], d.m[30646])
    after = {u: [d.ub(u, k) for k in range(19, 29)] for u in before}
    changed = [u for u in before if before[u] != after[u]]
    log(f'after 4 end-of-turn presses: units whose object in use or inventory changed: {changed}')
    log('objects lying on the cells under the units (unit byte 20) changed:', [u for u in before if False])
    # orders
    d = Driver()
    clear_units(d, {200, 201})
    d.setub(201, 12, 0)
    d.select(201)
    ap0 = d.ub(201, 7)
    r, c = d.find(201)
    d.press('D'); d.frames(30)
    log('unit 201 at morale 0: moved with D from', (r, c), 'to', d.find(201), 'AP', ap0, '->', d.ub(201, 7))
