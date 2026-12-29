"""The race for the ISAAC computer from the first turn, played in the real game against the computer's Operatives. Plan ('dash' in tools/plans.py): the Raiders' combat droid 219 lands in the
bottom middle, blasts the two airlock doors at (37,56) and (35,56) and the security door at (12,48) with snap shots of its BLAST TORCH; the humans who land with it (Rita Rumpole, Don Caloni,
Slarty Bartfast) follow no further than they must, in the least exposed cells, and break the ISAAC computer at (13,38), or the droid does it if it still has a shot. The three other droids step into
the inner doorways of the western airlocks as bait. Every order goes through the game's own keys (tools/commander.py) from the level menu on; no byte is changed except the cursor positions and,
before the game starts, the frame counter. A game is given up when no torch is left for a shut door, when nobody is left who can win, or after turn 14.
300 games at level 1, 100 at each of the others. Level 1 has the fewest Operatives (14); of the three humans only Don is there, Rita takes part from level 3 and Slarty from level 5."""
import collections
from plans import *

SHOW = (219, 217, 218, 216, 214, 208, 209)


def replay(log, level, seed):
    log(f'## level {level}, seed {seed}, turn by turn (positions after the orders of the turn)')

    def watch(c, t):
        log(f'turn {t}: ' + ', '.join(f'{u} {c.find(u)} constitution {c.ub(u, 9)}' for u in SHOW if c.find(u)) + f'; doors shut {[q for q in ((37, 56), (35, 56), SEC) if c.cell(*q) in SHUT]}; computer {"stands" if c.cell(*ISAAC) == 114 else "destroyed"}; '
            f'{len(c.raiders())} Raiders, {len(c.operatives())} Operatives')
    r = game(('dash', level, seed), watch)
    log(f'result: {r["end"]}, turn {r["turn"]}, notes {r["notes"]}, keys pressed {r["keys"]}')


def run(log):
    best = {}
    for level in range(1, 9):
        n = 300 if level == 1 else 100
        res = play_all([('dash', level, s) for s in range(n)], 'games_dash.jsonl')
        wins = [r for r in res if r['end'] == 'win']
        log(f'level {level}: {len(wins)} of {n} games won; turn of the win: {dict(sorted(collections.Counter(r["turn"] for r in wins).items()))}; '
            f'computer broken by {dict(collections.Counter(r["notes"].get("broken by") for r in wins))}')
        log(f'level {level}: the rest: {dict(collections.Counter(r["end"] for r in res if r["end"] != "win"))}')
        for d in ('(37, 56) open', '(35, 56) open', '(12, 48) open'):
            log(f'level {level}: {d} on turn: {dict(sorted(collections.Counter(r["notes"][d] for r in res if d in r["notes"]).items()))}')
        if wins:
            best[level] = min(wins, key=lambda r: (r['turn'], r['keys']))
        log(f'level {level}: wins (seed, turn): {sorted((r["seed"], r["turn"]) for r in wins)}')
        log(f'level {level}: hung games: {[(r["seed"], r["turn"], r["end"]) for r in res if r["end"].startswith("hang")]}')
    b = min(best.values(), key=lambda r: (r['turn'], r['keys']))
    replay(log, b['level'], b['seed'])
