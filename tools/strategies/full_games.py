"""Complete 1 Player games, from the level menu to the win or the loss, with every order given through the game's own keys (tools/commander.py; no byte is changed except the cursor and window
positions and, before a game starts, the frame counter). Two plans (tools/plans.py):
 - straight on: every human takes his best gun in hand, walks along the cheapest way from his landing place to the ISAAC computer with his squad, and fires snap shots at any Operative he has a line
   to; the combat droids open the doors on the way;
 - bait and rush: everybody first walks round the outside of the base to the bottom middle; combat droid 209 in the inner doorway of the bottom-left airlock draws the Operatives there and steps back
   outside the AI zones after at most 9 turns; then the party runs for the computer through the security door at (12,48), which droid 219 blasts.
A game ends when the game itself says so. A hang is reported if the game does not come back to the keyboard within 1 minute of game time (10 minutes for the Operatives' turn)."""
from plans import *


def run(log):
    for plan, levels, n in (('bait and rush', range(1, 9), 10), ('straight on', (1, 8), 8)):
        for level in levels:
            res = play_all([(plan, level, s) for s in range(n)], 'games_full.jsonl')
            wins = [r for r in res if r['end'] == 'win']
            lost = [r for r in res if r['end'] == 'lose']
            log(f'{plan}, level {level}: {len(wins)} won, {len(lost)} lost, {len(res) - len(wins) - len(lost)} hung, of {n} complete games; turns of the wins {sorted(r["turn"] for r in wins)}; '
                f'turns of the losses {sorted(r["turn"] for r in lost)}')
            log(f'{plan}, level {level}: mean Operatives destroyed {sum(r["hist"][0][2] - r["operatives"] for r in res) / n:.1f}, Raiders left at the end of the won games {sorted(r["raiders"] for r in wins)}, '
                f'keys pressed {sum(r["keys"] for r in res)}, shots fired by humans {sum(r["shots"] for r in res)}')
            if plan != 'straight on':
                rush = [r['notes']['rush'] for r in res if 'rush' in r['notes']]
                log(f'{plan}, level {level}: when the rush began (turn, Raiders, Operatives, of them in columns 0 to 30): {rush}; security door opened on turn {sorted(r["notes"]["door open"] for r in res if "door open" in r["notes"])}')
            for r in res:
                if r['end'].startswith('hang'):
                    log(f'  hung: {plan}, level {level}, seed {r["seed"]}, turn {r["turn"]}: {r["end"]}')
