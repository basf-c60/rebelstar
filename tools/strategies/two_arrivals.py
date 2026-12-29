"""2 Players game: when the reinforcements arrive. A turn is a Raiders' turn then an Operatives' turn, both ended by hand.
Part 1: with the defence lasers standing. Part 2: the three defence lasers are destroyed (map cells set to floor) at the start."""
from drive2 import Driver2, SIDE, TURN, N2, MAP
from two_flow import end_turn


def on_map(d):
    return {u for u in range(200, 255) if d.find(u)}


def play(d, turns, log, label):
    seen = on_map(d)
    d0 = {u: d.ub(u, 29) for u in range(200, 255)}
    for i in range(turns * 2):
        end_turn(d)
        now = on_map(d)
        new = sorted(now - seen)
        if new:
            log(f'{label}: when the game shows turn {d.m[TURN]}, side {d.m[SIDE]} to play: new on the map: '
                + ', '.join(f'{u} {N2.get(u)} ({"R" if d.ub(u, 18) == 0 else "O"}, arrival code {d0[u]}) at {d.find(u)}' for u in new))
        gone = sorted(seen - now)
        if gone:
            log(f'{label}: turn {d.m[TURN]}: gone from the map: {gone}')
        seen = now


def run(log):
    d = Driver2()
    play(d, 20, log, 'lasers standing')
    d = Driver2()
    for c in (27, 46, 61):
        d.setcell(45, c, 0)
    play(d, 14, log, 'lasers destroyed at the start')
