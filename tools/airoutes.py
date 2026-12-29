"""Follow the route table zone by zone (a waypoint's own zone is where the unit is taken next) for every pair of zones,
and note where the chain loops, ends in no zone, or runs through a blocked waypoint cell. Writes work/airoutes.json."""
import os, sys, json, pickle
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'strategies'))
import aimodel
from drive import Driver, ROOT
from aireach import reach_cost


def main():
    d = Driver()
    from aitest import clear_units
    clear_units(d, set())
    grids = pickle.load(open(os.path.join(ROOT, 'work', 'costgrids.pkl'), 'rb'))
    rects = aimodel.rects_of(d.m)
    lists = aimodel.route_table(d.m)
    blocked = {}
    for z in range(40):
        for (r, c), zs in lists[z]:
            if grids[(1, 0)][r][c] is None:
                blocked[(r, c)] = d.cell(r, c)
    res = {}
    for T in range(40):
        for A in range(40):
            if A == T:
                continue
            chain = [A]
            z = A
            verdict = None
            for _ in range(45):
                wp = aimodel.waypoint(lists, z, T, None)
                nz = aimodel.zone_of(rects, *wp)
                chain.append(nz)
                if nz == T:
                    verdict = 'ok'
                    break
                if nz == 255:
                    verdict = 'no zone'
                    break
                if nz in chain[:-1]:
                    verdict = 'loop'
                    break
                z = nz
            res[f'{A}>{T}'] = (verdict or 'long', chain)
    json.dump({'blocked': {f'{k[0]},{k[1]}': v for k, v in blocked.items()}, 'res': res}, open(os.path.join(ROOT, 'work', 'airoutes.json'), 'w'))
    import collections
    print(collections.Counter(v[0] for v in res.values()))
    print('blocked waypoint cells:', blocked)
    return res


if __name__ == '__main__':
    main()
