"""Summaries of the walking model's results (work/aireach.json, work/airoutes.json) for the AI page and the bug entries.
Writes work/obs/aireach.txt."""
import os, sys, json, pickle, collections
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'strategies'))
import aimodel
from drive import Driver, ROOT
from aireach import reach_cost
from ai6 import zone_cells


def main():
    d = Driver()
    from aitest import clear_units
    clear_units(d, set())
    rects = aimodel.rects_of(d.m)
    lists = aimodel.route_table(d.m)
    grids = pickle.load(open(os.path.join(ROOT, 'work', 'costgrids.pkl'), 'rb'))
    cells, _ = zone_cells(d)
    reach = json.load(open(os.path.join(ROOT, 'work', 'aireach.json')))
    routes = json.load(open(os.path.join(ROOT, 'work', 'airoutes.json')))
    out = []
    log = out.append
    log('# AI reach statistics: the walking model (tools/aimodel.py, checked against the game in ai9.txt and ai10.txt) walked units')
    log('# turn by turn with sight switched off. Zone pairs are ordered (from, to).')
    for cls, ap in (('1', 12), ('2', 24)):
        tot = arr = stuck_noroute = stuck_route = 0
        extra = collections.Counter()
        for k, v in reach[cls].items():
            for o, t, s, p, rc in v:
                tot += 1
                if o == 'arrived':
                    arr += 1
                    if rc:
                        extra[t - (-(-rc // ap))] += 1
                elif rc is None:
                    stuck_noroute += 1
                else:
                    stuck_route += 1
        log(f'class {cls} ({ap} action points): {tot} walks (3 random start cells for each of 1,560 zone pairs, fewer where a zone has no free cell): '
            f'arrived {arr}; stuck with no route for anyone {stuck_noroute}; stuck although a route exists {stuck_route}')
        n = sum(extra.values())
        log(f'  arrived walks that had a route: {n}; turns over the minimum possible (cheapest route cost / action points, rounded up): '
            + ', '.join(f'+{k}: {v}' for k, v in sorted(extra.items())))
    res = routes['res']
    loops = [k for k, v in res.items() if v[0] == 'loop']
    log(f'zone-level table check: of {len(res)} ordered zone pairs, {len(res) - len(loops)} reach the target zone by following the route table and {len(loops)} run in a circle')
    # which loops can be walked physically (any cell of A to any cell of T, class 1)
    phys = []
    for k in loops:
        A, T = map(int, k.split('>'))
        if cells[A] and cells[T]:
            if any(reach_cost(grids, 1, rects, s, T) is not None for s in cells[A][:6]):
                phys.append(k)
    log(f'  of those, {len(phys)} pairs have a walkable route between them (class 1, checked from up to six cells of the zone, closed doors closed)')
    targets = collections.Counter(int(k.split('>')[1]) for k in phys)
    log('  target zones most often unreachable by table although walkable: ' + ', '.join(f'{z} ({n})' for z, n in targets.most_common(8)))
    log(f"  example: zone 15 to zone 35 -> zones visited {res['15>35'][1]}; zone 37 has no entry for 35")
    blocked = routes['blocked']
    byT = collections.defaultdict(list)
    for k, v in reach['1'].items():
        A, T = map(int, k.split('>'))
        if sum(1 for o, t, s_, p_, rc in v if o == 'stuck' and rc is not None) >= 2:
            byT[T].append(A)
    log(f'walks (class 1): {sum(len(v) for v in byT.values())} zone pairs where at least two of the three walks got stuck although a route exists; by target zone: '
        + '; '.join(f'zone {T} from {len(As)} zones' for T, As in sorted(byT.items(), key=lambda x: -len(x[1]))[:6]))
    log('route table waypoints in cells no unit can enter: ' + '; '.join(f'({k}) = {name_of(d, v)}' for k, v in blocked.items()))
    open(os.path.join(ROOT, 'work', 'obs', 'aireach.txt'), 'w').write('\n'.join(out) + '\n')
    print('\n'.join(out))


def name_of(d, v):
    from drive import name
    return name(v)


if __name__ == '__main__':
    main()
