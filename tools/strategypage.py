"""The 'How to win' page (sources/rebelstar-strategy.ref). Called from tools/pages.py. Every figure comes from the memory image or from a log in work/obs: winroute (tools/winroute.py),
torch_doors, computer_break, weapon_value, sabre_value, lure, fast_win, full_games (tools/strategies)."""
import re, html
from two import A1, N1

WEAPONS = ['PHOTON', 'LASER PISTOL', 'LASER GUN', 'AUTO-RIFLE', 'PISTOL (2 Players)', 'BLAST TORCH']
CODES = {'PHOTON': 154, 'LASER PISTOL': 147, 'LASER GUN': 146, 'AUTO-RIFLE': 150, 'PISTOL (2 Players)': 149, 'BLAST TORCH': 152}
RANGES = (1, 3, 6, 9)
KINDS = ['human', 'Sentry droid', 'android', 'master droid', 'patrol droid', 'combat droid']


def build(ns):
    table, page, log_lines, grep, nm, img, tile = (ns[k] for k in ('table', 'page', 'log_lines', 'grep', 'nm', 'img', 'tile'))
    esc = lambda s: html.escape(s, quote=False)

    # ---- the computer
    brk = {}
    for l in log_lines('computer_break'):
        m = re.match(r'(.+?): (\d+) of (\d+) broke it \((\d+)%\), cost (\d+), tries a turn (\d+), chance in a full turn ([\d.]+)%', l)
        if m:
            brk[m.group(1)] = [int(x) for x in m.groups()[1:6]] + [float(m.group(7))]
    brows = [[w, f'{b[0]} of {b[1]} ({b[2]}%)', b[3], b[4], f'{b[5]:.0f}%'] for w, b in sorted(brk.items(), key=lambda q: -q[1][5])]

    # ---- ways in
    ways = []
    for l in log_lines('winroute'):
        m = re.match(r'(\w[\w ]*), (human|combat droid), fewest things broken first: (\d+) action points of walking over (\d+) steps from \((\d+), (\d+)\); broken on the way \[(.*?)\]; path', l)
        if m and m.group(2) == 'human':
            br = re.findall(r"\(\((\d+), (\d+)\), '([^']+)', (\d+)\)", m.group(7))
            ways.append([m.group(1).capitalize(), m.group(3), m.group(4), '; '.join(f'{n.lower()} ({r},{c}), toughness {t}' for r, c, n, t in br)])
    by = lambda pat: [int(x) for x in re.search(r'on turn (\d+), with (\d+)', grep('winroute', pat)).groups()]
    d1, d2, d3, d4 = (by(p)[0] for p in (r'^droid 219: door \(37,56\)', r'^droid 219: door \(35,56\)', r'^droid 219: door \(12,48\)', r'^droid 219: the ISAAC'))
    don, rita = by(r'^Don Caloni \(217, 23 a turn\), behind')[0], by(r'^Rita Rumpole \(218, 24 a turn\), behind')[0]
    other = int(re.search(r'through any door but \(12, 48\): (\d+)', grep('winroute', r'^earliest turn')).group(1))
    assert don == rita <= other and d3 == don - 1
    earliest = don
    west = sum(1 for u in range(220, 255) if A1[46600 + 40 * (u - 200) + 31] + A1[46600 + 40 * (u - 200) + 38] / 2 < 42)

    # ---- torches
    good, bad, far = [], [], []
    for l in log_lines('torch_doors'):
        m = re.match(r'door \((\d+), (\d+)\) from \((\d+), (\d+)\), (aimed|snap): opened by (\d+) of (\d+)', l)
        if not m:
            continue
        r, c, r2, c2 = (int(x) for x in m.groups()[:4])
        dr, dc, k, n = abs(r - r2), abs(c - c2), int(m.group(6)), int(m.group(7))
        if (r2, c2) == (14, 48):
            continue                                       # a wall cell: nobody can stand there
        straight = dr == 0 or dc == 0
        if max(dr, dc) == 1 or straight and max(dr, dc) == 2:
            good.append((m.group(5), k / n))
        elif max(dr, dc) == 2:
            bad.append(k / n)
        else:
            far.append((k, n))
    pct = lambda x: f'{100 * x:.0f}%'
    span = lambda xs: f'{pct(min(xs))} and {pct(max(xs))}'
    gs, ga = [x for k, x in good if k == 'snap'], [x for k, x in good if k == 'aimed']

    # ---- weapons
    W = {}
    for name in ('weapon_value',):
        for l in log_lines(name):
            m = re.match(r'([^|]+?) \| (.+?) \| (\d) cells \| (aimed|snap) \| skill (\w+): chance (\d+), cost (\d+), shots a turn (\d+), (\d+) of (\d+) did damage, mean damage a shot ([\d.]+), a turn ([\d.]+), largest (\d+), turns to kill ([\d.]+)', l)
            if m:
                g = m.groups()
                W[(g[0], g[1], int(g[2]), g[3], g[4])] = dict(chance=int(g[5]), cost=int(g[6]), shots=int(g[7]), hits=int(g[8]), n=int(g[9]), shot=float(g[10]), turn=float(g[11]), kill=float(g[13]))
    S = {}
    for l in log_lines('sabre_value'):
        m = re.match(r'(.+?) \| (.+?) \| 1 cells \| melee \| skill (\w+): cost (\d+), blows a turn (\d+), (\d+) of (\d+) did damage, mean damage a blow ([\d.]+), a turn ([\d.]+), largest (\d+), turns to kill ([\d.]+)', l)
        if m:
            g = m.groups()
            S[(g[0], g[1], g[2])] = dict(cost=int(g[3]), blows=int(g[4]), hits=int(g[5]), n=int(g[6]), blow=float(g[7]), turn=float(g[8]), kill=float(g[10]))

    def weapon_rows(target):
        rows = []
        for w in WEAPONS:
            x = [W[(w, target, g, 'snap', 'own')] for g in RANGES]
            rows.append([w, x[0]['cost'], x[0]['shots']] + [f'{q["turn"]:.0f}' for q in x] + [f'{x[1]["kill"]:.1f}' if x[1]['turn'] else '-'])
        if ('LIGHT SABRE', target, 'own') in S:
            q = S[('LIGHT SABRE', target, 'own')]
            rows.append(['LIGHT SABRE (blows)', q['cost'], q['blows'], f'{q["turn"]:.0f}', '-', '-', '-', '-'])
        return rows
    head = ['Weapon', 'Cost of a snap shot', 'Shots a turn', 'Damage a turn at 1 cell', '3 cells', '6 cells', '9 cells', 'Turns to kill at 3 cells']
    pairs = [(v, W[k[:3] + ('aimed',) + k[4:]]) for k, v in W.items() if k[3] == 'snap']
    pairs = [(s, a) for s, a in pairs if s['turn'] or a['turn']]
    better = sum(s['turn'] > a['turn'] for s, a in pairs)
    ratio = {}
    for g in RANGES:
        q = [W[(w, t, g, 'aimed', 'own')]['shot'] / v['shot'] for (w, t, g2, k, s), v in W.items() if k == 'snap' and g2 == g and s == 'own' and v['shot'] > 0.5]
        ratio[g] = sum(q) / len(q)
    ph, lg = W[('PHOTON', 'Sentry droid', 3, 'snap', 'own')], W[('LASER GUN', 'Sentry droid', 3, 'snap', 'own')]
    lp = W[('LASER PISTOL', 'Sentry droid', 3, 'snap', 'own')]
    skill = [[f'{w}, skill {s}'] + [f'{W[(w, "Sentry droid", 6, k, str(s))]["shot"]:.1f}' for k in ('aimed', 'snap')] + [f'{W[(w, "Sentry droid", 6, "snap", str(s))]["turn"]:.0f}'] for w in ('LASER GUN', 'PHOTON') for s in (0, 4, 7)]
    holders = lambda o: [u for u in range(200, 220) if o in (A1[46600 + 40 * (u - 200) + k] for k in (21, 23, 25, 27))]
    clip = lambda o: A1[46600 + 40 * (holders(o)[0] - 200) + 22 + 2 * [A1[46600 + 40 * (holders(o)[0] - 200) + k] for k in (21, 23, 25, 27)].index(o)]
    def names(us):
        x = [N1.get(u, str(u)).title() for u in us]
        return ' and '.join([', '.join(x[:-1])] * (len(x) > 1) + x[-1:])
    share9 = [W[(w, t, 9, 'snap', 'own')]['turn'] / W[(w, t, 1, 'snap', 'own')]['turn'] for w in WEAPONS if w != 'BLAST TORCH' for t in ('Sentry droid', 'android', 'patrol droid', 'master droid')]

    # ---- bait
    lure = {}
    for l in log_lines('lure'):
        m = re.match(r'(\d+) mean after turn (\d+): (\d+) games, within 15 cells ([\d.]+), in the east ([\d.]+), of group 2 ([\d.]+), of group 5 ([\d.]+)', l)
        if m:
            lure.setdefault(int(m.group(1)), []).append([int(m.group(2)), int(m.group(3))] + [float(x) for x in m.groups()[3:]])
    out = {int(b): (o, int(k), int(n)) for b, o, k, n in re.findall(r"(\d+): outcomes (\{.*?\}); Operatives that moved after the droid had stepped back: (\d+) in (\d+) turns", '\n'.join(log_lines('lure')))}
    lrows = [[t, f'{near:.1f}', f'{east:.1f}', f'{g2:.1f}', n] for t, n, near, east, g2, g5 in lure[209]]
    seen = [l.endswith('True') for l in log_lines('lure') if l.startswith('sight:')]
    movers = [l for l in log_lines('lure') if l.startswith('  after it stepped back') and re.search(r'2\d\d', l)]
    assert seen == [True, False] and out[208][1] == 2 == len(movers) and all('turns: [[2' in l for l in movers)
    sights = "Both were at the left airlock, on the first turn after the step: from (24,15) an Operative can still see the droid at (30,8) through the open doorway, and it stepped out of its sight to (25,15), as Operatives do (#LINK(AI#shoot)(the AI page))."
    back = lambda b: (re.search(r"'stepped back': (\d+)", out[b][0]) or [0, 0])[1]

    # ---- the race
    race = {}
    for l in log_lines('fast_win'):
        m = re.match(r"level (\d): (\d+) of (\d+) games won; turn of the win: (\{.*?\}); computer broken by (\{.*\})", l)
        if m:
            race[int(m.group(1))] = dict(won=int(m.group(2)), n=int(m.group(3)), turns=eval(m.group(4)), by=eval(m.group(5)))
        m = re.match(r"level (\d): \(12, 48\) open on turn: (\{.*\})", l)
        if m:
            race[int(m.group(1))]['door'] = eval(m.group(2))
    rrows = [[l, r['n'], sum(r['door'].values()), min(r['door']) if r['door'] else '-', r['won'], f'{100 * r["won"] / r["n"]:.1f}%', ', '.join(f'turn {t}: {k}' for t, k in r['turns'].items()) or '-'] for l, r in race.items()]
    lines, take, replays = [], False, {}
    for l in log_lines('fast_win'):
        m = re.match(r'## level (\d), seed (\d+), turn by turn', l)
        if m:
            cur = replays[int(m.group(1))] = []
        elif l.startswith('turn ') and replays:
            cur.append(l)
    quick = (min(min(r['turns']) for r in race.values() if r['turns']), *replays)            # (turn, level of the game that was played again)
    same = sum(r['turns'].get(quick[0], 0) for r in race.values())
    best = []
    for l in replays[quick[1]]:
        m = re.match(r'turn (\d+): (.*?); doors shut (\[.*?\]); computer (\w+); (\d+) Raiders, (\d+) Operatives', l)
        pos = dict(re.findall(r'(\d{3}) (\(\d+, \d+\)) constitution', m.group(2)))
        best = [b for b in best if b[0] != m.group(1)]
        best.append([m.group(1), pos.get('219', 'dead'), pos.get('217', 'dead'), pos.get('218', 'dead') if quick[1] >= 3 else '-', m.group(3).strip('[]') or 'none', m.group(4), m.group(5), m.group(6)])

    # ---- complete games
    full = {}
    for l in log_lines('full_games'):
        m = re.match(r'(.+?), level (\d): (\d+) won, (\d+) lost, (\d+) hung, of (\d+) complete games; turns of the wins (\[.*?\]); turns of the losses (\[.*\])', l)
        if m:
            full[(m.group(1), int(m.group(2)))] = dict(won=int(m.group(3)), lost=int(m.group(4)), hung=int(m.group(5)), n=int(m.group(6)), wins=eval(m.group(7)), losses=eval(m.group(8)))
        m = re.match(r'(.+?), level (\d): mean Operatives destroyed ([\d.]+), Raiders left at the end of the won games (\[.*?\])', l)
        if m:
            full[(m.group(1), int(m.group(2)))].update(killed=float(m.group(3)), left=eval(m.group(4)))
    rush = {}
    for l in log_lines('full_games'):
        m = re.match(r'bait and rush, level (\d): when the rush began \(.*?\): (\[.*?\]); security door', l)
        if m:
            rush[int(m.group(1))] = eval(m.group(2))
    lost = [(20 - (8 - l)) - (3 if l > 1 else 2) - r for l, x in rush.items() for _, r, _, _ in x]
    lev = lambda x: f'{min(x)} to {max(x)}' if x and min(x) != max(x) else (str(x[0]) if x else '-')

    # ---- levels
    T = [[(A1[24785 + 8 * k + 2 * j] + 256 * A1[24786 + 8 * k + 2 * j] - 46600 - 29) // 40 + 200 for j in range(4)] for k in range(7)]
    kind = lambda u: KINDS[A1[46600 + 40 * (u - 200)]]
    lrs, raiders, ops = [], 20, 35
    lrs.append([8, '-', '-', raiders, ops])
    for k, g in enumerate(T):
        rs, os_ = [u for u in g if u < 220], [u for u in g if u >= 220]
        raiders -= len(rs)
        ops -= len(os_)
        lrs.append([7 - k, ', '.join(f'{N1.get(u, u).title()} ({u})' for u in rs), ', '.join(f'{kind(u)} {u}' for u in os_), raiders, ops])
    full_rows = []
    for l in range(8, 0, -1):
        f = full[('bait and rush', l)]
        full_rows.append([l, lrs[8 - l][3], lrs[8 - l][4], f['n'], f['won'], f['lost'], f['hung'], lev(f['wins']), lev(f['left']), f'{f["killed"]:.1f}'])
    so = [full[('straight on', l)] for l in (1, 8)]
    low, high = ([sum(race[l][k] for l in ls) for k in ('won', 'n')] for ls in ((1, 2, 3), (6, 7, 8)))
    flow, fhigh = ([sum(full[('bait and rush', l)][k] for l in ls) for k in ('won', 'n')] for ls in ((1, 2, 3), (6, 7, 8)))
    tot = sum(f['n'] for f in full.values())
    won = sum(f['won'] for f in full.values())
    hung = sum(f['hung'] for f in full.values())
    assert hung == full[('straight on', 1)]['hung'] == 1 and 'turn 65' in grep('full_games', r'^  hung:')

    content = f"""
<div class="intro">What it takes to beat the 1 Player game, worked out from the rules and then played. All the games on this page were played by a script through the game's own keyboard routines, from the level menu on.</div>

<h2 id="short">In short</h2>
<ul>
<li>Only the ISAAC computer matters. Destroying it wins at once, however many Operatives are left.</li>
<li>Fire snap shots. They did more damage a turn than aimed shots in {better} of {len(pairs)} cases tried.</li>
<li>The PHOTON is by far the best gun, and the LASER PISTOL beats the LASER GUN.</li>
<li>Walk round the outside of the base: the Operatives take no notice of a Raider there unless one of them can see him.</li>
<li>Draw the Operatives to one side with a combat droid in an airlock, step it back outside, and run for the computer from the other side.</li>
<li>For speed, gamble on combat droid 219 alone: its four BLAST TORCH shots are just enough for three doors and the computer. That won on turn {quick[0]} at the earliest, and in {100 * race[1]['won'] / race[1]['n']:.0f}% of the races at level 1 but {100 * race[8]['won'] / race[8]['n']:.0f}% at level 8.</li>
<li>Keep a BLAST TORCH shot for the security door: nothing else the Raiders carry opens one in reasonable time.</li>
</ul>

<h2 id="target">The computer</h2>
<p>The ISAAC computer is the map cell at row 13, column 38 (map code 114, toughness {ns['tb'](114, 4)}). The cells beside, above and below it are its CONTROL SYSTEM, which nobody can walk on, so it is reached from the four diagonal cells (12,37), (12,39), (14,37) and (14,39). Tested (log computer_break.txt): {list(brk.values())[0][1]} tries with each weapon from (12,37), by Leon Trotsky (weapon skill 2, 20 action points) and, for the BLAST TORCH, a combat droid:</p>
{table(['Weapon', 'Tries that destroyed it', 'Action points a try', 'Tries a turn', 'Chance in a full turn'], brows)}
<p>So a Raider who gets there with a LIGHT SABRE and a few action points left has as good as won. One with only a LASER GUN needs luck.</p>

<h2 id="ways">The ways in</h2>
<p>The computer stands in a sealed part of the base. Four security doors lead into it: (7,43), (7,48), (12,48) and (21,41). Every landing area is cut off from it by two airlock doors and one of these. The cheapest way from each landing area that breaks as few things as possible, for a human (log winroute.txt, worked out with the game's own movement costs, doors counted as open and no Operatives in the way):</p>
{table(['Landing area', 'Action points', 'Steps', 'To be broken'], ways)}
<p>The bottom middle is the shortest way by a few points, and it is the only one that does not cross the west of the base, where {west} of the 35 Operatives start (counted by the middle of each one's starting area, columns 0 to 41).</p>
<p>The four landing areas are joined by the open ground outside the base. No AI zone lies there (#LINK(AI)(the AI page)), so a Raider walking round it draws nobody.</p>

<h2 id="doors">Opening the doors</h2>
<p>Security doors and the horizontal airlock doors have a toughness of 40, the upright airlock doors 30. Tested with 300 real shots a case (log torch_doors.txt): from the next cell, or two cells away in a straight line, a combat droid's BLAST TORCH opened a door with between {span(gs)} of its snap shots (10 action points) and between {span(ga)} of its aimed shots (14 action points). Aiming is a waste, and it can hang the game (#LINK(Bugs#deviation)(the bugs page)). Two cells away but not in a straight line it depends on the place: between {span(bad)} worked in the three places tried. From three cells away or more none of {sum(n for k, n in far):,} did. A combat droid has four shots and no way to reload.</p>
<p>A LIGHT SABRE cuts the upright airlock doors but hardly ever the others; see #LINK(Trivia#airlocks)(the airlock doors fact).</p>

<h2 id="weapons">Which weapon is best?</h2>
<p>Tested (logs weapon_value.txt and sabre_value.txt): {next(iter(W.values()))['n']} real shots for every case, at a target on open floor, by Leon Trotsky (weapon skill 2) with 20 action points and no moving. The BLAST TORCH was fired by a combat droid. Against a Sentry droid, snap shots:</p>
{table(head, weapon_rows('Sentry droid'))}
<p>Against a master droid:</p>
{table(head, weapon_rows('master droid'))}
<ul>
<li><b>Snap or aimed?</b> A snap shot costs about half as much and halves the chance on the panel, but most 'missed' shots still hit something (#LINK(Objects#chance)(the objects page)). Snap shots did more damage a turn in {better} of the {len(pairs)} cases where either did any. An aimed shot does more damage for each round fired: {ratio[1]:.2f} times as much at 1 cell, {ratio[3]:.2f} at 3, {ratio[6]:.2f} at 6 and {ratio[9]:.2f} at 9 cells. It pays only when ammunition is short and time is not.</li>
<li><b>The PHOTON</b> shows a chance of only {ph['chance']}% on the panel for a snap shot here, but the shot costs {ph['cost']} action points, so {ph['shots']} can be fired in a turn. At 3 cells that is {ph['turn']:.0f} points of damage a turn against {lg['turn']:.0f} for the LASER GUN. Its {clip(154)} rounds are gone in two turns. {names(holders(154))} carry one; the last two of them arrive only after the defence lasers have fallen, and only they bring a spare clip.</li>
<li><b>The LASER PISTOL</b> does {lp['turn']:.0f} a turn at 3 cells, more than the LASER GUN, because it fires {lp['shots']} snap shots to the gun's {lg['shots']}. {names(holders(147))} carry one, in second place behind the LASER GUN, and cannot reload it.</li>
<li><b>The LIGHT SABRE</b> is the weakest way to fight a droid: {S[('LIGHT SABRE', 'Sentry droid', 'own')]['hits']} of {S[('LIGHT SABRE', 'Sentry droid', 'own')]['n']} blows did any damage to a Sentry droid. Its uses are the upright airlock doors and the computer, where a blow cannot miss. Bare hands did nothing at all to a Sentry droid or a master droid.</li>
<li><b>Distance</b> matters for every gun: from 9 cells a snap shot did between {pct(min(share9))} and {pct(max(share9))} of the damage it did at 1 cell, depending on the gun and the target.</li>
<li><b>Weapon skill</b> matters little. Mean damage a shot at 6 cells against a Sentry droid:</li>
</ul>
{table(['Weapon and skill', 'Aimed', 'Snap', 'Snap, a turn'], skill)}

<h2 id="bait">Making the Operatives look the wrong way</h2>
<p>An Operative that sees no Raider heads for the zone that scores best for its AI group, and does nothing if no zone scores (#LINK(AI#target)(the AI page)). Only Raiders inside a zone count. The doorway at the inner end of each western airlock is the first cell of the way in that lies in a zone, and the airlock behind it lies in none. So a combat droid in the doorway calls the Operatives, and by stepping back one or two cells it switches them off again wherever they happen to be.</p>
<p>Tested (log lure.txt): eight games at level 8 for each of the three western airlocks, with nobody else in the base. With droid 209 in the doorway of the bottom-left airlock at (42,12), averages over the games still running:</p>
{table(['Turns after it stepped in', 'Operatives within 15 cells', 'Operatives in the eastern half (columns 42 to 79)', 'of them in AI group 2', 'Games'], lrows)}
<ul>
<li>After the droid had stepped back, {sum(o[1] for o in out.values())} Operatives moved in {sum(o[2] for o in out.values())} turns of all 24 games. {sights}</li>
<li>The bottom-left airlock is the best place for it. The droid there was still alive when it stepped back in {back(209)} of 8 games, and it had held out for up to {len(lure[209])} turns; at the left airlock it survived in {back(208)} of 8, at the top left in {back(214)} of 8 but for {len(lure[214])} turns at most.</li>
<li>AI group 2 (units 224, 225, 235, 236, 244 and 251) never comes: its weights for the western zones are all 0. Neither does group 5, which guards the sealed part.</li>
</ul>

<h2 id="complete">Complete games</h2>
<p>The plan built on this ('bait and rush', <code>tools/plans.py</code>): everybody but the three western droids walks round the outside to the bottom middle. Droid 209 plays the bait for at most nine turns while the party forms up in and in front of the airlock there. When the droid steps back, combat droid 219 leads the way to (13,47) and blasts the security door at (12,48), the fastest Raiders run after it without stopping to shoot, and the others fight whoever comes. The western droids step into their doorways again to hold the Operatives there. Up to the start of the rush the Raiders lost {sum(lost) / len(lost):.1f} units a game on average. Log full_games.txt:</p>
{table(['Level', 'Raiders', 'Operatives', 'Games', 'Won', 'Lost', 'Hung', 'Turn of the wins', 'Raiders left after a win', 'Mean Operatives destroyed'], full_rows)}
<p>For comparison, the plain way: everybody walks straight for the computer from where he landed, shooting at whoever comes into sight. It won {so[0]['won']} of {so[0]['n']} games at level 1 and {so[1]['won']} of {so[1]['n']} at level 8.</p>
<p>These {tot} games were all played to the 'RAIDERS WIN' or 'RAIDERS LOSE' screen{'' if not hung else f' except {["", "one", "two", "three"][hung]}: the plain way at level 1 hung on turn 65, when a patrol droid ran out of ammunition (#LINK(Bugs#noammo)(the bugs page))'}. These rates say how well the script plays, not how hard the game is for a person: it cannot pick up objects, does not take cover and plays every game by the same plan.</p>

<h2 id="race">The race: how soon can the computer fall?</h2>
<p>On paper, turn {earliest}. Worked out in whole turns, with every torch shot working, the best landing places and nobody in the way (log winroute.txt), droid 219 can blast the airlock doors on turns {d1} and {d2} and the security door at (12,48) on turn {d3}. Don Caloni or Rita Rumpole, right behind it, can then strike the computer on turn {don}, and the droid can do it with its fourth and last shot on turn {d4}. No other way is quicker: through any other door even the bare sum of the action points needed, with none wasted anywhere, gives turn {other} at the earliest.</p>
<p>Played (log fast_win.txt): droid 219 and the humans who land beside it set off on turn 1, the other three droids step into the western doorways as bait, and nobody waits. A race was given up as lost when a door was still shut and no torch was left for it, when nobody was left who could win, or after turn 14. Of those humans, Don Caloni takes part at every level, Rita Rumpole from level 3 and Slarty Bartfast from level 5:</p>
{table(['Level', 'Games', 'Security door opened', 'Soonest', 'Won', 'Share', 'Turn of the win'], rrows)}
<p>Combat droid 219 broke the computer itself in {sum(r['by'].get(219, 0) for r in race.values())} of the {sum(r['won'] for r in race.values())} wins, with its last shot. The quickest wins, {same} of them, came on turn {quick[0]}. One, at level {quick[1]}, turn by turn (positions after the turn's orders):</p>
{table(['Turn', 'Droid 219', 'Don Caloni (217)', 'Rita Rumpole (218)', 'Doors still shut', 'Computer', 'Raiders', 'Operatives'], best)}

<h2 id="levels">What each difficulty level takes away</h2>
<p>Each level below 8 leaves out one more group of four units, three Operatives and one Raider (#R24785). Nothing else changes.</p>
<p>Does that make the lower levels easier, although the Raiders are fewer too? In play it does. The race above was won in {low[0]} of {low[1]} games ({100 * low[0] / low[1]:.0f}%) at levels 1 to 3 and in {high[0]} of {high[1]} ({100 * high[0] / high[1]:.0f}%) at levels 6 to 8, and the 'bait and rush' games in {flow[0]} of {flow[1]} and {fhigh[0]} of {fhigh[1]}.</p>
{table(['Level', 'Raider left out', 'Operatives left out', 'Raiders in all', 'Operatives in all'], lrs)}
<p>The counts include the three reinforcements (Topper Henley, Obiwan Kenobi and Zeera Camay). The Raiders left out can come back once all three defence lasers are destroyed, on a turn that depends only on when the last one falls: if it falls on turn 23, they all land on turn 27. See #LINK(Bugs#comeback)(the bugs page).</p>

"""
    return page('Strategy', 'How to win', 'pages/strategy.html', content)
