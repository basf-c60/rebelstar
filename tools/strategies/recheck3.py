"""Release review: what the 2 Players game shows when it starts. The 2 Players snapshot is run with no key pressed, and the side panel is read every 10 frames for 400 frames;
then K is pressed (as the 2 Players driver does) and the panel read again."""
import os
from sim import Game
from drive2 import Driver2, SIDE, TURN, ROOT


def run(log):
    d = Driver2.__new__(Driver2)
    d.g = Game(snapshot=os.path.join(ROOT, 'work', 'two', 'r2.z80'))
    d.m = d.g.mem
    last = None
    for f in range(0, 400, 10):
        d.g.frames(10)
        p = ' / '.join(x.strip() for x in d.panel().split('\n') if x.strip())[:90]
        if p != last:
            log(f'frame {f + 10}: side {d.m[SIDE]}, turn {d.m[TURN]}, panel: {p}')
            last = p
    d.g.press('K', 8, 20)
    d.g.frames(30)
    log('after K: panel:', ' / '.join(x.strip() for x in d.panel().split('\n') if x.strip())[:90])
    log('ending the Raiders\' turn (K, then 0 held), panel read every 10 frames:')
    d.g.tracer.down = {'0'}
    d.g.frames(15)
    d.g.tracer.down = set()
    last = None
    for f in range(0, 200, 10):
        d.g.frames(10)
        p = ' / '.join(x.strip() for x in d.panel().split('\n') if x.strip())[:90]
        if p != last:
            log(f'  frame {f + 10}: side {d.m[SIDE]}, turn {d.m[TURN]}, panel: {p}')
            last = p
