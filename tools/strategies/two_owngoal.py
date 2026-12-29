"""Can the Operatives destroy their own computer? A Raider stands on one of the four cells from which the ISAAC computer (13,38) can be reached, an Operative in front of him or on the other side of the
computer, and only these two are on the map. The Raider is given 250 points of constitution, so that he survives.
2 Players game: the Operative Smithy (234) is ordered by hand to fire one snap shot at the Raider Leon Trotsky (201), 100 games for each place and gun; then the turn is ended and the game's own end of
game check runs. 1 Player game: a Sentry droid (239) has the same places and the computer player's own turn runs. Logged: how often the computer was gone afterwards and what the game then did."""
import random
from drive import Driver, call
from commander import Commander, GameOver, Hang, ISAAC
from commander2 import Commander2

PLACES = [((12, 37), (11, 36)), ((12, 37), (10, 35)), ((14, 39), (15, 40)), ((14, 37), (15, 36)), ((12, 39), (10, 41)),      # Raider, Operative: the computer is behind the Raider
          ((12, 37), (14, 39)), ((14, 39), (12, 37)), ((14, 37), (12, 39))]                                              # the computer is between them


def only(c, keep):
    for u in range(200, 255):
        p = c.find(u)
        if u not in keep and p:
            c.setcell(*p, c.ub(u, 20))


def stir(c, seed):
    r = random.Random(seed)
    for k in range(32):
        c.m[c.POOL + k] = r.randrange(256)
    c.m[23672] = r.randrange(256)
    c.g.reg[15] = r.randrange(128)


def run(log):
    # by hand on the 2 Players tape
    c = Commander2(1, 0)
    c.POOL = 26543                                          # the random pool of this tape (31223 in the 1 Player game)
    c.end_turn()
    start = c.g.save_state()
    for gun, clip in ((149, 8), (150, 14), (147, 10)):
        for raider, op in PLACES:
            gone = ends = hit = 0
            for seed in range(100):
                c.g.load_state(start)
                c.over = None
                only(c, (201, 234))
                c.move_unit(201, *raider)
                c.move_unit(234, *op)
                c.setub(234, 19, gun)
                c.setub(234, 1, clip)
                c.setub(234, 21, gun)
                c.setub(234, 22, clip)
                c.setub(201, 9, 250)
                stir(c, seed)
                if not c.choose(234):
                    continue
                c.fire(raider, '2')
                c.leave()
                hit += c.ub(201, 9) < 250
                if c.cell(*ISAAC) != 114:
                    gone += 1
                    try:
                        c.end_turn()
                    except GameOver:
                        ends += c.over == 'win'
            log(f'2 Players, {gun} at {op}, Raider at {raider}: of 100 snap shots {hit} hurt the Raider and {gone} destroyed the computer; the game then ended with RAIDERS WIN in {ends} of {gone}')
    # the computer player on the 1 Player tape
    c = Commander(8, 0)
    start = c.g.save_state()
    for raider, op in PLACES:
        gone = ends = shots = hit = 0
        for seed in range(100):
            c.g.load_state(start)
            c.over = None
            only(c, (201, 239))
            c.move_unit(201, *raider)
            c.move_unit(239, *op)
            c.setub(201, 9, 250)
            c.POOL = 31223
            stir(c, seed)
            ammo = c.ub(239, 1)
            try:
                c.end_turn()
            except GameOver:
                ends += c.over == 'win'
            shots += c.ub(239, 1) != ammo
            hit += c.ub(201, 9) < 250
            gone += c.cell(*ISAAC) != 114
        log(f'1 Player, Sentry droid at {op}, Raider at {raider}: it fired in {shots} of 100 turns, hurt the Raider in {hit} and destroyed the computer in {gone}; the game then ended with RAIDERS WIN in {ends}')
