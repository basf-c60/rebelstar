"""Which way round are the two key-wait routines? 31155 and 31179 are each called with no key held and with a key (H) held all the time, for up to 100 frames. Logged: did the routine return?"""
from drive import Driver, call


def run(log):
    for addr in (31155, 31179):
        for held in (set(), {'H'}):
            d = Driver()
            d.g.tracer.down = held
            d.g.exec_map.clear()
            call(d.g, addr, max_frames=100)
            ret = 31178 if addr == 31155 else 31202
            r = 'returned' if ret in d.g.exec_map else 'was still waiting after 100 frames'
            log(f'{addr}, {"H held" if held else "no key held"}: {r}')
