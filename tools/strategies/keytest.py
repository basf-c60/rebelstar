"""Find key timings that the ROM KEYBOARD routine accepts in the game's menus."""
from drive import Driver


def run(log):
    for down, up in ((4, 8), (8, 20), (15, 30), (30, 30)):
        d = Driver()
        d.select(201)
        d.press('O', down, up)
        d.frames(30)
        d.press('1', down, up)
        d.frames(60)
        log(down, up, 'in use', d.ub(201, 19), 'AP', d.ub(201, 7))
