"""2 Players game: the KEY (object 171) carried by Operatives 231, 232 and 234 opens a security door (terrain 66 or 67); the DROID KEY (165)
switches droids off and on; the dead Operative leaves a green DEAD BODY (174) and a dead Raider a red one (155)."""
from drive2 import Driver2, N2, MAP
from two_flow import end_turn
import sys

DIRS = {'A': (0, -1), 'D': (0, 1), 'W': (-1, 0), 'X': (1, 0)}


def door_spots(d):
    out = []
    for i in range(4000):
        v = d.m[MAP + i]
        if v in (66, 67):
            r, c = divmod(i, 80)
            for k, (dr, dc) in DIRS.items():
                rr, cc = r - dr, c - dc
                if d.cell(rr, cc) == 0:
                    out.append((r, c, v, rr, cc, k))
    return out


def run(log):
    d = Driver2()
    spots = door_spots(d)
    log(f'security doors with a free cell in front of them: {len(spots)} (first: {spots[:3]})')
    for key in (171, 0):
        d = Driver2()
        end_turn(d)                      # the Operatives' turn
        r, c, v, rr, cc, k = spots[0]
        d.clear_units({231})
        d.move_unit(231, rr, cc)
        d.setub(231, 19, key)
        d.select(231)
        ap0 = d.ub(231, 7)
        d.press(k)
        d.frames(60)
        log(f'unit 231 FRED holding {N2.get(key, "nothing") if key else "nothing"} in use, door at {(r, c)} (code {v}): door code after = {d.cell(r, c)}, '
            f'unit at {d.find(231)} (was {(rr, cc)}), AP {ap0} -> {d.ub(231, 7)}')
    # DROID KEY: a Raider with the key moves into a switched-off droid (226) and an active one (238)
    for target in (226, 238):
        d = Driver2()
        d.clear_units({201, target})
        r0, c0 = d.find(target)
        # put Leon next to the droid in a free cell
        for k, (dr, dc) in DIRS.items():
            rr, cc = r0 - dr, c0 - dc
            if d.cell(rr, cc) == 0:
                break
        d.move_unit(201, rr, cc)
        d.setub(201, 19, 165)
        d.select(201)
        fl0 = d.ub(target, 39)
        ap0 = d.ub(201, 7)
        d.press(k)
        d.frames(60)
        log(f'DROID KEY used by Leon on {N2.get(target)} ({target}): flags {fl0:08b} -> {d.ub(target, 39):08b}, Leon AP {ap0} -> {d.ub(201, 7)}')
    # bodies
    for u in (201, 227):
        d = Driver2()
        d.clear_units({u})
        p = d.find(u)
        d.setub(u, 9, 1)
        # remove its constitution by the game's own damage routine 31394-4680 is not used: kill by a shot from another unit
    log('bodies: object the record names as left when it dies (byte 4): Raiders ' + str({d_ for d_ in [Driver2().ub(u, 4) for u in range(200, 220)]}) + ', Operatives humans ' + str({Driver2().ub(u, 4) for u in (227, 228, 229)}))
