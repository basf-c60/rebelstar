"""The bug of an Operative without ammunition, met in ordinary play: one of the complete games of full_games.py ('straight on', level 1, seed 6) hung. The same game is played again (it is the same game
every time) with the ammunition of the Operatives watched. Logged: from which turn each Operative that fires a lot has been firing, its ammunition every five turns, the Raiders left, and
where the program is when the game no longer comes back to the keyboard."""
import collections
from plans import *


def run(log):
    c = PLANS['straight on'](1, 6)
    full = {u: c.ub(u, 1) for u in range(220, 255)}
    try:
        while True:
            t = c.turn()
            c.play_turn()
            before = {u: (c.find(u), c.ub(u, 1)) for u, _ in c.operatives()}
            men = {u: (c.find(u), c.ub(u, 9)) for u in c.raiders()}
            c.end_turn()
            now = {u: c.ub(u, 1) for u, _ in c.operatives()}
            shots = {u: before[u][1] - now[u] for u in now if u in before and before[u][1] != now[u]}
            if t % 5 == 0 or t > 60:
                low = {u: a for u, a in now.items() if a < 200}
                log(f'turn {t}: Raiders left (place, constitution) {men}; shots fired by each Operative in its turn {shots}; Operatives with less than 200 shots left {low}')
    except GameOver:
        log(f'the game ended: {c.over}')
        return
    except Hang as e:
        u = (c.m[37802] + 256 * c.m[37803] - 46600) // 40 + 200
        log(f'turn {c.turn()}: hung ({e}); Raiders left {({v: (c.find(v), c.ub(v, 9)) for v in c.raiders()})}')
        log(f'the Operative whose turn it is: {u} at {c.find(u)}, ammunition in use {c.ub(u, 1)}, action points {c.ub(u, 7)} of {c.ub(u, 6)}, armour of the Raider in its sights {[c.ub(v, 13) for v in c.raiders()]}')
        c.g.exec_map.clear()
        c.g.frames(3000)
        log(f'after another minute of game time: action points {c.ub(u, 7)}, ammunition {c.ub(u, 1)}; the refusal at 39385 was run: {39385 in c.g.exec_map or 39396 in c.g.exec_map}; the AI shot loop at 26063 was run: {26063 in c.g.exec_map}; '
            f'the control loop at 30646 was reached: {30646 in c.g.exec_map}')
