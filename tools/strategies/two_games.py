"""Complete 2 Players games, from the banner of the first turn to the win or the loss, with a script for each side and every order given through the game's own keys (tools/commander2.py; no byte is
changed except the cursor and window positions and, before the program starts, the frame counter and the R register, so that the units land in different cells in every game). The plans are described in tools/plans2.py:
 Raiders     advance (everybody walks to the computer and shoots at whoever comes into sight), race (four of them do not stop to shoot), lasers (first the three defence lasers, so that the late Raiders
             land, then the computer);
 Operatives  stand (nobody walks; opportunity fire), guard (armoury, DROID KEY, posts round the computer), hunt (everybody goes for the nearest Raider).
A game ends when the game itself says so. A hang is reported if the game does not come back to the keyboard within 1 minute of game time."""
from plans2 import *

N = 30
RAIDS, GUARDS = ('advance', 'race', 'lasers'), ('stand', 'guard', 'hunt')


def mean(x):
    x = list(x)
    return sum(x) / len(x) if x else 0


def run(log):
    every = []
    for raid in RAIDS:
        for guard in GUARDS:
            res = play_all([(raid, guard, s) for s in range(N)], 'games_two.jsonl', match)
            every += res
            wins, lost = [r for r in res if r['end'] == 'win'], [r for r in res if r['end'] == 'lose']
            dead = [r for r in lost if r['raiders'] == 0]
            log(f'{raid} against {guard}: Raiders won {len(wins)}, Operatives won {len(lost)} ({len(dead)} with no Raider left, {len(lost) - len(dead)} at turn 80), hung {len(res) - len(wins) - len(lost)}, '
                f'of {len(res)} complete games')
            log(f'{raid} against {guard}: turns of the Raiders\' wins {sorted(r["turn"] for r in wins)}; turns of their losses {sorted(r["turn"] for r in lost)}')
            log(f'{raid} against {guard}: at the end on average {mean(r["raiders"] for r in res):.1f} Raiders and {mean(r["operatives"] for r in res):.1f} Operatives on the map; late Raiders landed '
                f'{mean(sum(1 for u in r["landed"] if int(u) in LATE) for r in res):.1f}; doors blasted {mean(r["stat"]["doors"] for r in res):.1f}, cut {mean(r["stat"].get("cut", 0) for r in res):.1f}, '
                f'opened with a KEY by Raiders {mean(r["stat"].get("keydoors", 0) for r in res):.1f}; droids woken {mean(r["stat"]["woken"] for r in res):.1f}')
            for r in res:
                if r['end'] not in ('win', 'lose'):
                    log(f'  hung: {raid} against {guard}, seed {r["seed"]}, turn {r["turn"]}, side {r["side"]}: {r["end"]}')
    how = {}
    for r in every:
        if r['end'] == 'win':
            u, h = r['notes'].get('broken by'), r['notes'].get('how')
            who = 'nobody known' if u is None else 'combat droid' if u in DROIDS else 'human Raider' if h == 'aimed at it' or u < 226 and u != 223 else 'Operative'
            key = f'{h} by a {who}' if h == 'aimed at it' else ('stray shot of an Operative' if who == 'Operative' or h == 'stray shot of opportunity fire' else f'stray shot of a {who}')
            how[key] = how.get(key, 0) + 1
    log(f'all games: {len(every)} played, {sum(r["keys"] for r in every)} keys pressed, {sum(r["shots"] for r in every)} shots fired in the shooters\' own turns, {sum(r["stat"]["oppfire"] for r in every)} times '
        f'opportunity fire set, Raiders won {sum(r["end"] == "win" for r in every)}, Operatives won {sum(r["end"] == "lose" for r in every)}')
    log(f'how the computer was broken in the {sum(how.values())} games the Raiders won: {dict(sorted(how.items(), key=lambda q: -q[1]))}')
    log(f'quickest win: turn {min(r["turn"] for r in every if r["end"] == "win")}; quickest loss: turn {min(r["turn"] for r in every if r["end"] == "lose")}')
    for n in ('none', 'some', 'all eight'):
        g = [r for r in every if r['plan'] == 'lasers' and {0: 'none', 8: 'all eight'}.get(sum(1 for u in r['landed'] if int(u) in LATE), 'some') == n]
        log(f'lasers, games in which {n} of the late Raiders landed: {len(g)}, of which the Raiders won {sum(r["end"] == "win" for r in g)}')
    for guard in GUARDS:
        g = [r for r in every if r['plan'] == 'lasers' and r['level'] == guard]
        log(f'lasers against {guard}: all three lasers destroyed and all eight late Raiders landed in {sum(1 for r in g if sum(1 for u in r["landed"] if int(u) in LATE) == 8)} of {len(g)} games')
    g = [r for r in every if r['end'] == 'lose' and r['raiders'] > 0]
    log(f'games lost at turn 80: {len(g)}; Raiders left in them {sorted(r["raiders"] for r in g)}')


LATE = (210, 211, 215, 220, 221, 222, 224, 225)
