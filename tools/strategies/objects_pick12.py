"""Why did the eleventh pick-up from twelve PISTOL CLIPs in one cell do nothing? Each pick-up is logged with the panel, action points and the unit's carried objects."""
from drive import Driver, name
from objects import put_here, text, U


def run(log):
    d = Driver()
    put_here(d, *[(169, k) for k in range(12)])
    pos = d.find(U)
    for n in range(12):
        for k in range(4):
            d.setub(U, 21 + 2 * k, 0); d.setub(U, 22 + 2 * k, 0)
        d.setub(U, 19, 0)
        d.setub(U, 7, 19)
        d.select(U)
        d.press('P'); d.frames(30)
        menu = text(d)
        d.press('1'); d.frames(60)
        d.press('K'); d.frames(20)
        pos2 = d.find(U)
        log(f'pick {n + 1}: unit at {pos2} (was {pos}); menu: {menu[:150]}; objects left here {len(d.objects_at(*pos))}; carried {[(name(o), a) for o, a in d.inventory(U) if o]}; AP {d.ub(U, 7)}')
