"""2 Players game: how the game ends. The routine at 25058 (30002 in the 1 Player game) is run after each side's turn.
Reaching 25103 means the Raiders lose, reaching 25134 means the Raiders win (read from the code, then observed here)."""
from drive2 import Driver2, SIDE, TURN
from sim import FRAME
from two_flow import end_turn

LOSE, WIN, NEXT = 25103, 25134, 25715


def run_to_any(d, pcs, frames=3000):
    g = d.g
    g.exec_map.clear()
    for _ in range(frames * 10):
        g.run_tstates(FRAME // 10, -1)
        hit = [a for a in pcs if a in g.exec_map]
        if hit:
            return hit[0]
    return None


def case(log, label, setup, press_zero_times=1):
    d = Driver2()
    setup(d)
    d.press('K')
    d.frames(20)
    d.g.tracer.down = {'0'}
    r = run_to_any(d, [LOSE, WIN, NEXT])
    d.g.tracer.down = set()
    log(f'{label}: first reached {r} ({ {LOSE: "RAIDERS LOSE", WIN: "RAIDERS WIN", NEXT: "the next side plays"}.get(r) })')


def run(log):
    def t80(destroyed):
        def f(d):
            d.m[25701] = 80
            if destroyed:
                d.setcell(13, 38, 0)
        return f
    case(log, 'turn 80, computer standing, end of the Raiders\' turn', t80(False))
    case(log, 'turn 80, computer destroyed', t80(True))
    case(log, 'turn 1, computer destroyed', lambda d: d.setcell(13, 38, 0))
    case(log, 'turn 1, nothing changed', lambda d: None)

    def no_raiders(d):
        for u in range(200, 255):
            if d.ub(u, 18) == 0 and d.find(u):
                d.setcell(*d.find(u), 0)
    case(log, 'turn 1, no Raider on the map', no_raiders)

    def no_ops(d):
        for u in range(200, 255):
            if d.ub(u, 18) == 1 and d.find(u):
                d.setcell(*d.find(u), 0)
    case(log, 'turn 1, no Operative on the map (the game goes on?)', no_ops)

    # the Operatives' turn: does destroying the computer end it?
    d = Driver2()
    d.setcell(13, 38, 0)
    end_turn(d) if False else None
