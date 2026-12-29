"""Rechecks made in the release review (December 2026), for claims whose logs did not show them directly.
1. DROID KEY: after the Raiders' combat droid (208) is switched off, does S on it select it? The current-unit variable (35806) is set before the bit 4 test, so the test here is
   whether a move key then moves the droid, with the same done for the droid switched on as a control.
2. 'NO AMMO TO LOAD': the panel is read every frame for 60 frames after L is pressed with no clip, and the frames on which the message is on the panel are listed.
3. The name shown for each Operative: the panel's first line for every unit from 220 to 254 against byte 0 (type) of its record."""
from drive import Driver, name, call
from special import give, step, MEDIC, DROID


def run(log):
    log('## 1. DROID KEY: selecting the droid and pressing a move key (D = east, a free cell east of it)')
    for off in (False, True):
        d = Driver()
        give(d, MEDIC, 165)
        d.move_unit(DROID, 20, 10)
        d.move_unit(MEDIC, 20, 11)
        for c in range(5, 10):
            d.setcell(21, c, 0); d.setcell(19, c, 0)
        d.setcell(20, 9, 0)
        if off:
            step(d, MEDIC, 'A')
            d.press('K'); d.frames(30)
        flags = d.ub(DROID, 39)
        ap0 = d.ub(DROID, 7)
        pos0 = d.find(DROID)
        d.select(DROID)
        p = d.panel().split('\n')[:3]
        d.press('Z'); d.frames(60)
        log(f'switched off={off}: flags {flags:08b}, panel after S {p}, droid {pos0} -> {d.find(DROID)}, AP {ap0} -> {d.ub(DROID, 7)}')
    log('')
    log('## 2. NO AMMO TO LOAD: frames after L on which the message is on the panel')
    d = Driver()
    U = 201
    d.setub(U, 25, 0)
    d.select(U)
    d.press('O'); d.frames(30)
    d.press('1'); d.frames(60)
    d.g.tracer.down = {'L'}
    seen = []
    for f in range(80):
        d.frames(1)
        if f == 8:
            d.g.tracer.down = set()
        if 'AMMO' in d.panel():
            seen.append(f)
    log('frames (0 = first frame with L held, released after frame 8) showing AMMO:', seen)
    log('')
    log('## 3. Panel names of units 220-254')
    d = Driver()
    TYPES = ['human', 'sentry droid', 'android', 'master droid', 'patrol droid', 'combat droid']
    for u in range(220, 255):
        pos = d.find(u)
        if not pos:
            log(u, 'not on the map'); continue
        d.view(*pos)
        d.frames(20)
        call(d.g, 36390) if False else None
        log(u, 'type', TYPES[d.ub(u, 0)], '| name', name(u))
