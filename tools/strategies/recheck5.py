"""Release review: why the first twelve-clip run (objects_full) lost two pick-ups. The same steps as objects_full (P then 1 after selecting, no K in between), with Leon's
position, action points, the objects in his cell and the panel logged after every step."""
from drive import Driver, name
from objects import put_here, text, U


def run(log):
    clip = 169
    d = Driver()
    put_here(d, *[(clip, k) for k in range(12)])
    d.select(U)
    d.press('P'); d.frames(30)
    d.press('K'); d.frames(30)
    start = d.find(U)
    for n in range(12):
        pos = d.find(U)
        before = len(d.objects_at(*start))
        d.select(U)
        p1 = text(d)[:60]
        d.press('P'); d.frames(30)
        p2 = text(d)[:60]
        d.press('1'); d.frames(60)
        log(f'pick {n + 1}: Leon at {pos} -> {d.find(U)}; clips in the start cell {before} -> {len(d.objects_at(*start))}; AP {d.ub(U, 7)}; panel after select: {p1} | after P: {p2}')
        d.setub(U, 7, 19)
        for k in range(4):
            d.setub(U, 21 + 2 * k, 0); d.setub(U, 22 + 2 * k, 0)
        d.setub(U, 19, 0)
