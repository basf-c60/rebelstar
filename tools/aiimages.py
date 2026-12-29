"""Pictures for the AI page: the route table's waypoints on the map, the zone-to-zone reach matrix, and two multi-turn walks."""
import os, sys, json, pickle
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'strategies'))
from PIL import Image, ImageDraw
import colorsys
import aimodel
from drive import Driver, ROOT

IMG = os.path.join(ROOT, 'sources', 'images')


def main():
    d = Driver()
    m = d.m
    lists = aimodel.route_table(m)
    rects = aimodel.rects_of(m)
    base = Image.open(os.path.join(IMG, 'map.png')).convert('RGB')
    routes = json.load(open(os.path.join(ROOT, 'work', 'airoutes.json')))
    blocked = {tuple(map(int, k.split(','))) for k in routes['blocked']}
    # centres of zones
    cen = {}
    for r0, r1, c0, c1, z in rects:
        if z < 40:
            cen.setdefault(z, []).append(((r0 + r1) / 2, (c0 + c1) / 2, (r1 - r0) * (c1 - c0)))
    centre = {z: (sum(a * w for a, b, w in v) / sum(w for *_, w in v), sum(b * w for a, b, w in v) / sum(w for *_, w in v)) for z, v in cen.items()}
    # 1. waypoints
    img = base.copy().convert('RGBA')
    over = Image.new('RGBA', img.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(over)
    for r0, r1, c0, c1, z in rects:
        if z < 40:
            dr.rectangle([c0 * 16, r0 * 16, c1 * 16 - 1, r1 * 16 - 1], outline=(255, 255, 255, 120))
    for z in range(40):
        for (r, c), zs in lists[z]:
            col = (255, 40, 40, 255) if (r, c) in blocked else (60, 255, 60, 255)
            if z in centre:
                cy, cx = centre[z]
                dr.line([cx * 16, cy * 16, c * 16 + 8, r * 16 + 8], fill=col[:3] + (110,), width=1)
            dr.ellipse([c * 16 + 2, r * 16 + 2, c * 16 + 14, r * 16 + 14], fill=col, outline=(0, 0, 0, 255))
    for z, (cy, cx) in centre.items():
        dr.text((cx * 16 - 6, cy * 16 - 5), str(z), fill=(255, 255, 0, 255))
    Image.alpha_composite(img, over).convert('RGB').save(os.path.join(IMG, 'ai_waypoints.png'))
    # 2. reach matrix
    reach = json.load(open(os.path.join(ROOT, 'work', 'aireach.json')))['1']
    S = 12
    mat = Image.new('RGB', (41 * S, 41 * S), (20, 20, 20))
    md = ImageDraw.Draw(mat)
    for A in range(40):
        for T in range(40):
            v = reach.get(f'{A}>{T}')
            if A == T:
                col = (60, 60, 60)
            elif not v:
                col = (20, 20, 20)
            else:
                arr = sum(1 for o, *_ in v if o == 'arrived')
                fail = sum(1 for o, t, s, p, rc in v if o == 'stuck' and rc is not None)
                nor = sum(1 for o, t, s, p, rc in v if o == 'stuck' and rc is None)
                col = (60, 170, 60) if arr == len(v) else ((200, 50, 50) if fail >= 2 else ((90, 90, 150) if nor >= 2 else (200, 170, 40)))
            md.rectangle([(T + 1) * S, (A + 1) * S, (T + 2) * S - 2, (A + 2) * S - 2], fill=col)
    for i in range(40):
        md.text(((i + 1) * S + 1, 1), str(i), fill=(220, 220, 220))
        md.text((0, (i + 1) * S), str(i), fill=(220, 220, 220))
    mat = mat.resize((41 * S * 2, 41 * S * 2), Image.NEAREST)
    mat.save(os.path.join(IMG, 'ai_reach.png'))
    # 3. two walks from the game logs (recomputed with the model, which matches the game)
    grids = pickle.load(open(os.path.join(ROOT, 'work', 'costgrids.pkl'), 'rb'))
    w = aimodel.Walker(grids, rects, lists, 1)

    def walk(start, rp, n, door=None):
        pos, wp, cells = start, (0, 0), [start]
        for t in range(n):
            path, wp = w.turn(pos, 12, aimodel.zone_of(rects, *rp), [rp], stale=wp)
            cells += path[1:]
            pos = path[-1]
        return cells

    img = base.copy().convert('RGBA')
    over = Image.new('RGBA', img.size, (0, 0, 0, 0))
    dr = ImageDraw.Draw(over)
    for cells, col in ((walk((30, 20), (13, 36), 14), (255, 80, 80, 255)), (walk((29, 40), (14, 75), 12), (80, 200, 255, 255))):
        for a, b in zip(cells, cells[1:]):
            dr.line([a[1] * 16 + 8, a[0] * 16 + 8, b[1] * 16 + 8, b[0] * 16 + 8], fill=col, width=3)
        dr.ellipse([cells[0][1] * 16 + 1, cells[0][0] * 16 + 1, cells[0][1] * 16 + 15, cells[0][0] * 16 + 15], outline=col, width=3)
    for p, col in (((13, 36), (255, 80, 80, 255)), ((14, 75), (80, 200, 255, 255))):
        dr.rectangle([p[1] * 16, p[0] * 16, p[1] * 16 + 15, p[0] * 16 + 15], outline=col, width=3)
    Image.alpha_composite(img, over).convert('RGB').save(os.path.join(IMG, 'ai_walks.png'))
    print('images written')


if __name__ == '__main__':
    main()
