"""The special objects (MEDI-PROBE, DROID PROBE, DROID KEY, LAWN MOWER,
COFFEE TOKEN and COFFEE) and the KEY and security doors. Units are moved to
the right places by hand, and objects are put in use by hand, so each test
shows one rule."""
from drive import Driver, name, call
import random

MEDIC = 203   # Elane Freuyh, carries a MEDI-PROBE
PATIENT = 200
DROID = 208   # the Raiders' combat droid


def give(d, u, o, ammo=0, slot=3):
    """Put object o in slot (0-3) of unit u and make it the object in use."""
    d.setub(u, 21 + 2 * slot, o)
    d.setub(u, 22 + 2 * slot, ammo)
    d.setub(u, 19, o)
    d.setub(u, 1, ammo)


def step(d, u, key):
    d.select(u)
    d.press(key)
    d.frames(80)


def run(log):
    # 1. Heal with a MEDI-PROBE, full action points, several random states
    log('## MEDI-PROBE on a wounded Raider (needs all action points)')
    gains = []
    for seed in range(12):
        d = Driver()
        give(d, MEDIC, 164)
        d.setub(PATIENT, 9, 10)
        d.move_unit(PATIENT, 20, 10)
        d.move_unit(MEDIC, 20, 11)
        d.m[31223 + seed % 32] = seed * 37 & 255  # stir the random pool differently each time
        d.m[23672] = seed * 11 & 255
        before = d.ub(PATIENT, 9)
        step(d, MEDIC, 'A')  # move left into the patient
        gains.append(d.ub(PATIENT, 9) - before)
        if seed == 0:
            log('medic after:', d.unit_summary(MEDIC))
            log('patient after:', d.unit_summary(PATIENT))
    log('constitution gained in 12 tries:', gains)
    d = Driver()
    give(d, MEDIC, 164)
    d.setub(PATIENT, 9, 10)
    d.move_unit(PATIENT, 20, 10)
    d.move_unit(MEDIC, 20, 11)
    d.setub(MEDIC, 7, d.ub(MEDIC, 6) - 1)
    step(d, MEDIC, 'A')
    log('with one action point short:', d.unit_summary(MEDIC), '| patient con', d.ub(PATIENT, 9))

    # 2. MEDI-PROBE into a droid: an ordinary move (here a friendly droid: blocked or squeezed past)
    log('')
    log('## MEDI-PROBE into the friendly combat droid')
    d = Driver()
    give(d, MEDIC, 164)
    d.setub(DROID, 9, 20)
    d.move_unit(DROID, 20, 10)
    d.move_unit(MEDIC, 20, 11)
    step(d, MEDIC, 'A')
    log('medic:', d.unit_summary(MEDIC))
    log('droid:', d.unit_summary(DROID))

    # 3. DROID PROBE repairs the droid
    log('')
    log('## DROID PROBE on the damaged combat droid')
    gains = []
    for seed in range(8):
        d = Driver()
        give(d, MEDIC, 163)
        d.setub(DROID, 9, 20)
        d.move_unit(DROID, 20, 10)
        d.move_unit(MEDIC, 20, 11)
        d.m[23672] = seed * 29 & 255
        step(d, MEDIC, 'A')
        gains.append(d.ub(DROID, 9) - 20)
    log('constitution gained:', gains, '| medic AP after last try:', d.ub(MEDIC, 7))

    # 4. DROID KEY: switch the friendly droid off and on again
    log('')
    log('## DROID KEY on the friendly combat droid, twice')
    d = Driver()
    give(d, MEDIC, 165)
    d.move_unit(DROID, 20, 10)
    d.move_unit(MEDIC, 20, 11)
    step(d, MEDIC, 'A')
    log('after first use: droid flags', format(d.ub(DROID, 39), '08b'), 'medic AP', d.ub(MEDIC, 7))
    d.press('K')
    d.frames(30)
    # try to select the switched-off droid
    d.select(DROID)
    log('selecting the switched-off droid: current unit =', d.m[35806])
    d.press('K')
    d.frames(30)
    step(d, MEDIC, 'A')
    log('after second use: droid flags', format(d.ub(DROID, 39), '08b'), 'medic AP', d.ub(MEDIC, 7))

    # 5. DROID KEY on an enemy droid, then let the computer play
    log('')
    log('## DROID KEY on an enemy Sentry droid, then the Operatives\' turn')
    for switched in (False, True):
        d = Driver()
        enemy = 220
        row, col = d.find(enemy)
        give(d, MEDIC, 165)
        d.move_unit(MEDIC, row, col + 1) if d.cell(row, col + 1) == 0 else d.move_unit(MEDIC, row + 1, col)
        mpos = d.find(MEDIC)
        if switched:
            d.select(MEDIC)
            key = 'A' if mpos[1] == col + 1 else 'W'
            d.press(key)
            d.frames(80)
            d.press('K')
            d.frames(30)
        log(f'switched off={switched}: enemy flags {d.ub(enemy, 39):08b}, enemy pos {d.find(enemy)}, AP {d.ub(enemy, 7)}')
        # move the medic far away so it does not interfere, then end the Raiders' turn
        d.move_unit(MEDIC, 33, 3)
        d.press('0')
        # run until the Raiders' next turn starts (side 0 again)
        for _ in range(6000):
            d.frames(10)
            if d.m[35933] == 0 and d.m[30645] == 2:
                break
        log(f'  after the Operatives\' turn: enemy pos {d.find(enemy)}, AP spent last turn {d.ub(enemy, 34)}, turn {d.m[30645]}')

    # 6. LAWN MOWER on grass
    log('')
    log('## LAWN MOWER on grass')
    d = Driver()
    give(d, MEDIC, 166)
    d.move_unit(MEDIC, 16, 64)
    log('before: under', d.ub(MEDIC, 20), name(d.ub(MEDIC, 20)), 'AP', d.ub(MEDIC, 7))
    step(d, MEDIC, 'D')
    log('after one step right: cell (16,64) =', d.cell(16, 64), '| medic at', d.find(MEDIC), 'under', d.ub(MEDIC, 20), 'AP', d.ub(MEDIC, 7))

    # 7. COFFEE TOKEN and the coffee machine at (17,50), then drinking
    log('')
    log('## COFFEE TOKEN into the coffee machine at row 17, column 50')
    d = Driver()
    give(d, MEDIC, 161)
    d.move_unit(MEDIC, 17, 49)
    log('before:', d.unit_summary(MEDIC))
    step(d, MEDIC, 'D')
    log('after:', d.unit_summary(MEDIC))
    d.press('K')
    d.frames(30)
    log('')
    log('## Drinking the COFFEE (all action points, morale and stamina lowered first)')
    for answer in 'NY':
        d2 = Driver()
        give(d2, MEDIC, 173)
        d2.setub(MEDIC, 12, 100)
        d2.setub(MEDIC, 33, 100)
        d2.select(MEDIC)
        log('panel:', ' / '.join(l for l in d2.panel().split('\n') if l))
        d2.press(answer)
        d2.frames(80)
        log(f'answer {answer}:', d2.unit_summary(MEDIC))

    # 8. KEY and security door at (19,40): open it, then walk into the open door with the KEY in use
    log('')
    log('## KEY and the security door at row 19, column 40')
    d = Driver()
    give(d, MEDIC, 171)
    d.move_unit(MEDIC, 19, 39)
    log('door cell before:', d.cell(19, 40), name(d.cell(19, 40)), '| AP', d.ub(MEDIC, 7))
    step(d, MEDIC, 'D')
    log('door cell after D:', d.cell(19, 40), name(d.cell(19, 40)), '| medic at', d.find(MEDIC), 'AP', d.ub(MEDIC, 7))
    d.press('D')
    d.frames(80)
    log('door cell after D again:', d.cell(19, 40), name(d.cell(19, 40)), '| medic at', d.find(MEDIC), 'AP', d.ub(MEDIC, 7))
    d = Driver()
    d.move_unit(MEDIC, 19, 39)
    d.setub(MEDIC, 19, 0)
    step(d, MEDIC, 'D')
    log('without the key: door cell', d.cell(19, 40), '| medic at', d.find(MEDIC), 'AP', d.ub(MEDIC, 7))
