"""2 Players game: can each kind of unit be selected and ordered by hand in its own side's turn? (flags: bit 4 switched off.)"""
from drive2 import Driver2, SIDE, N2
from two_flow import end_turn

TYPES = ['human', 'sentry droid', 'android', 'master droid', 'patrol droid', 'combat droid']


def run(log):
    d0 = Driver2()
    st = d0.g.save_state()
    for side in (0, 1):
        d = Driver2()
        if side == 1:
            end_turn(d)
        seen = {}
        for u in range(200, 255):
            if d.ub(u, 18) != side or not d.find(u):
                continue
            d.press('K')
            d.frames(10)
            d.select(u)
            sel = 'K=CANCEL' in d.panel()
            seen.setdefault((d.ub(u, 0), sel), []).append(u)
            d.press('K')
            d.frames(10)
        for (t, sel), us in sorted(seen.items()):
            log(f'side {side} ({"Raiders" if side == 0 else "Operatives"}), {TYPES[t]}: selectable by hand = {sel}: units {us}')
