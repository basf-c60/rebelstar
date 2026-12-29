"""Do Raiders taken out by the difficulty level come back? The level sets their arrival turn (byte 29) to 255, and the reinforcement check (30541, called at the start of every game turn once the
three defence lasers are gone) turns any Raider's arrival turn of 100 or more into (arrival turn - 100 + current turn), again and again while the result is still 100 or more.
1. The game's own two routines (30541 and then, with the turn number one higher, 40547 for the Raiders) are called turn by turn, for every turn on which the last laser could fall
   (1 to 78), with the seven Raiders of level 1 set to 255. Logged: the turn on which each lands, against a sum done outside the game.
2. In play: a new game is started from the tape image at level 7 and level 1 through the game's own menu, the three lasers are removed on turn 1 or later, and the turns are ended with 0 with every
   Operative switched off the map, until the turn after the one predicted. Logged: which Raiders are on the map each turn when that changes."""
import random
from drive import Driver, name, call
from sim import Game

REMOVED = [213, 201, 204, 216, 202, 218, 211]
LASERS = (53627, 53646, 53661)


def predict(fall, a=255):
    """fall: the turn during which the last laser is destroyed; the first check that sees it runs at the end of that turn, with the turn number still at fall."""
    for t in range(fall, 80):
        if a >= 100:
            a = (a - 100 + t) & 255
        if a == t + 1:
            return t + 1
    return None


def run(log):
    log('## 1. The game\'s own routines, turn by turn')
    agree = 0
    table = {}
    for fall in range(1, 79):
        d = Driver()
        for u in range(200, 255):
            p = d.find(u)
            if p and (u in REMOVED or u >= 220):
                d.setcell(*p, d.ub(u, 20))
        for u in REMOVED:
            d.setub(u, 29, 255)
        for a in LASERS:
            d.m[a] = 0
        landed = {}
        for t in range(fall, 80):
            d.m[30645] = t
            call(d.g, 30541)
            d.m[30645] = t + 1
            d.m[35933] = 0
            call(d.g, 40547)
            for u in REMOVED:
                if u not in landed and d.find(u):
                    landed[u] = t + 1
            if landed:
                break
        got = sorted(set(landed.values()))
        want = predict(fall)
        agree += (got == ([want] if want else [])) and (len(landed) in (0, len(REMOVED)))
        table[fall] = (got[0] if got else None, len(landed))
    log(f'{agree} of 78 cases agree with the sum')
    log('last laser destroyed on turn: turn on which the removed Raiders land (None: not before the game ends on turn 80):', {k: v[0] for k, v in table.items()})
    log('')
    log('## 2. In play')
    for level, fall in (('7', 22), ('1', 22), ('1', 3), ('8', 22)):
        d = Driver.__new__(Driver)
        d.g = Game(); d.m = d.g.mem
        d.g.frames(100)
        start_game(d, level)
        first = [u for u in range(200, 220) if d.find(u)]
        log(f'level {level}: Raiders on the map at the start: {first}; arrival turn 255: {[u for u in range(200, 220) if d.ub(u, 29) == 255]}')
        for u in range(220, 255):
            p = d.find(u)
            if p:
                d.setcell(*p, d.ub(u, 20))
        d.m[30645] = fall
        for a in LASERS:
            d.m[a] = 0
        last = first
        want = predict(fall)
        for k in range(min(80, (want or 40) + 2) - fall):
            d.g.tracer.down = {'0'}
            d.frames(12)
            d.g.tracer.down = set()
            if not d.g.run_until(30646, 4000):
                log('  the turn loop was not reached again'); break
            now = [u for u in range(200, 220) if d.find(u)]
            if now != last:
                log(f'  lasers gone on turn {fall}: on turn {d.m[30645]} new Raiders on the map: {[(u, name(u)) for u in now if u not in last]}')
                last = now
        log(f'  predicted for the removed Raiders: turn {want}; the game was played to turn {d.m[30645]}')


def start_game(d, level):
    """The menu: levels 1 to 8."""
    for _ in range(40):
        d.press(level, 8, 20)
        if d.g.run_until(30646, 100):
            return
    raise SystemExit('the game did not start')
