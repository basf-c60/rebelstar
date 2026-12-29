"""Complete 2 Players games played again and told turn by turn: who falls, which doors open, who lands, who is on the map after each side's turn. Which games: STORIES. Being the same scripts with the
same seeds, they must end as they did in the batch (two_games.txt); that is checked."""
import json, os
from plans2 import *
import two

STORIES = [('race', 'stand', 'win'), ('advance', 'guard', 'lose')]          # plan, defence, end: the game of the batch with the middle length; and the first game that a stray shot ended


def name(u):
    n = (two.N2.get(u) or '').strip().title()
    return f'{" ".join(n.split())} ({u})'


def story(log, a, was):
    seen = {}

    def look(c):
        return dict(units={u: c.find(u) for u in range(200, 255) if c.find(u)}, doors={(r, k) for r in range(50) for k in range(80) if c.cell(r, k) in SHUT}, lasers={q for q in LASERS if c.cell(*q) == 42},
                    awake={u for u in range(200, 255) if c.find(u) and not c.asleep(u)}, rifles=c.stat['rifles'], computer=c.cell(*ISAAC) == 114)

    def watch(c, t, side):
        now, old = look(c), seen.get('last')
        if old is None:
            old = dict(now, doors=seen.get('doors', now['doors']))
        out = []
        dead = [u for u in old['units'] if u not in now['units']]
        came = [u for u in now['units'] if u not in old['units']]
        for k, us in (('Raiders fell', [u for u in dead if c.ub(u, 18) == 0]), ('Operatives fell', [u for u in dead if c.ub(u, 18) == 1]), ('landed', came)):
            if us:
                out.append(f'{k}: {", ".join(name(u) for u in us)}')
        if old['doors'] - now['doors']:
            out.append(f'doors opened: {sorted(old["doors"] - now["doors"])}')
        if old['lasers'] - now['lasers']:
            out.append(f'defence lasers destroyed: {sorted(old["lasers"] - now["lasers"])}')
        woke = [u for u in now['awake'] - old['awake'] if u in old['units']]
        if woke:
            out.append(f'droids switched on: {", ".join(name(u) for u in sorted(woke))}')
        if now['rifles'] > old['rifles']:
            out.append(f'AUTO-RIFLEs taken: {now["rifles"] - old["rifles"]}')
        if old['computer'] and not now['computer']:
            out.append(f'the computer is destroyed by {name(c.notes["broken by"]) if c.notes.get("how") == "aimed at it" else f"a {c.notes.get('how')} while {name(c.notes['broken by'])} was being moved"}')
        seen['last'] = now
        r, o = sum(c.ub(u, 18) == 0 for u in now['units']), sum(c.ub(u, 18) == 1 for u in now['units'])
        log(f'turn {t}, {"Raiders" if side == 0 else "Operatives"}: {r} Raiders, {o} Operatives; {"; ".join(out) or "nothing"}')

    c = Match(*a)
    seen['last'] = look(c)
    r = json.loads(json.dumps(match(a, watch)))
    log(f'the same end as in the batch: {r == was} ({r["end"]}, turn {r["turn"]})')


def run(log):
    games = [json.loads(l) for l in open(os.path.join(os.path.dirname(HERE), 'work', 'games_two.jsonl'))]
    for raid, guard, end in STORIES:
        g = sorted((r for r in games if (r['plan'], r['level'], r['end']) == (raid, guard, end)), key=lambda r: (r['turn'], r['seed']))
        r = g[len(g) // 2]
        log(f'## {raid} against {guard}, seed {r["seed"]}, {end} on turn {r["turn"]} (the middle one of {len(g)} by length)')
        story(log, (raid, guard, r['seed']), r)
    g = sorted((r for r in games if 'stray' in r['notes'].get('how', '')), key=lambda r: (r['turn'], r['seed']))
    r = g[0]
    log(f'## {r["plan"]} against {r["level"]}, seed {r["seed"]}, {r["end"]} on turn {r["turn"]} (the shortest of {len(g)} games ended by a stray shot)')
    story(log, (r['plan'], r['level'], r['seed']), r)
