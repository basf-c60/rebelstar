"""The 'Two player games' page (sources/rebelstar-twogames.ref). Called from tools/pages.py. Every figure comes from a log in work/obs: two_games, two_replay, two_stray and two_owngoal (tools/strategies)."""
import re, html

RAIDS = [('advance', 'Advance', 'Everybody walks the cheapest way to the computer and shoots at whoever comes into sight. The combat droids go ahead and blast the doors.'),
         ('race', 'Race', 'The same, but combat droid 219 and the humans who land with it do not stop to shoot.'),
         ('lasers', 'Lasers first', 'The two parties in the south destroy the three defence lasers while the others hold their airlocks. Then everybody advances, with the late Raiders who have landed.')]
GUARDS = [('stand', 'Stand', 'Nobody walks. Everybody shoots at whoever comes into sight and sets opportunity fire.'),
          ('guard', 'Guard', 'Burt opens the armoury with his KEY and three humans fetch AUTO-RIFLEs. Stike Vomit fetches the DROID KEY and switches the sleeping droids on. Whoever can reach the computer stands round it; the '
           'others hunt.'),
          ('hunt', 'Hunt', 'Everybody goes for the nearest Raider. Those without a weapon fight hand to hand.')]


def median(x):
    x = sorted(x)
    n = len(x)
    return '-' if not n else (x[n // 2] if n % 2 else (x[n // 2 - 1] + x[n // 2]) / 2)


def build(ns):
    table, page, log_lines, grep = (ns[k] for k in ('table', 'page', 'log_lines', 'grep'))
    esc = lambda s: html.escape(s, quote=False)
    G = {}
    for l in log_lines('two_games'):
        m = re.match(r'(\w+) against (\w+): (.*)', l)
        if not m:
            continue
        d, t = G.setdefault(m.groups()[:2], {}), m.group(3)
        q = re.match(r"Raiders won (\d+), Operatives won (\d+) \((\d+) with no Raider left, (\d+) at turn 80\), hung (\d+), of (\d+)", t)
        if q:
            d.update(zip(('won', 'lost', 'dead', 'late', 'hung', 'n'), map(int, q.groups())))
        q = re.match(r"turns of the Raiders' wins (\[.*?\]); turns of their losses (\[.*?\])", t)
        if q:
            d.update(wins=eval(q.group(1)), losses=eval(q.group(2)))
        q = re.match(r'at the end on average ([\d.]+) Raiders and ([\d.]+) Operatives on the map; late Raiders landed ([\d.]+); doors blasted ([\d.]+), cut ([\d.]+), opened with a KEY by Raiders ([\d.]+); droids woken ([\d.]+)', t)
        if q:
            d.update(zip(('r', 'o', 'landed', 'blasted', 'cut', 'key', 'woken'), map(float, q.groups())))
    tot = {k: sum(d[k] for d in G.values()) for k in ('won', 'lost', 'dead', 'late', 'hung', 'n')}
    assert len(G) == 9 and tot['won'] + tot['lost'] + tot['hung'] == tot['n']
    n = next(iter(G.values()))['n']
    keys, shots, opp = (int(x) for x in re.search(r'(\d+) keys pressed, (\d+) shots fired in .* (\d+) times opportunity fire', grep('two_games', r'^all games:')).groups())
    how = eval(re.search(r'(\{.*\})', grep('two_games', r'^how the computer was broken')).group(1))
    quick, qloss = (int(x) for x in re.search(r'turn (\d+); quickest loss: turn (\d+)', grep('two_games', r'^quickest win')).groups())
    num = lambda x: str(int(x)) if x != '-' and x == int(x) else str(x)

    rows = [[f'<b>{name}</b>'] + [f'{G[(r, g)]["won"]} of {n}' for g, _, _ in GUARDS] + [f'{sum(G[(r, g)]["won"] for g, _, _ in GUARDS)} of {3 * n}'] for r, name, _ in RAIDS]
    rows.append(['All'] + [f'{sum(G[(r, g)]["won"] for r, _, _ in RAIDS)} of {3 * n}' for g, _, _ in GUARDS] + [f'{tot["won"]} of {tot["n"]}'])
    detail = [[rn, gn, G[(r, g)]['won'], num(median(G[(r, g)]['wins'])), G[(r, g)]['dead'], num(median([t for t in G[(r, g)]['losses'] if t < 80])), G[(r, g)]['late'], G[(r, g)]['r'], G[(r, g)]['o']]
              for r, rn, _ in RAIDS for g, gn, _ in GUARDS]
    own = how.get('stray shot of an Operative', 0)

    # ---- the own goal test
    og2, og1 = [], []
    gun = {'149': 'PISTOL', '150': 'AUTO-RIFLE', '147': 'LASER PISTOL'}
    for l in log_lines('two_owngoal'):
        m = re.match(r'2 Players, (\d+) at (\(.*?\)), Raider at (\(.*?\)): of 100 snap shots (\d+) hurt the Raider and (\d+) destroyed the computer; the game then ended with RAIDERS WIN in (\d+) of', l)
        if m:
            og2.append([gun[m.group(1)], m.group(2), m.group(3), int(m.group(4)), int(m.group(5)), int(m.group(6))])
        m = re.match(r'1 Player, Sentry droid at (\(.*?\)), Raider at (\(.*?\)): it fired in (\d+) of 100 turns, hurt the Raider in (\d+) and destroyed the computer in (\d+); the game then ended with RAIDERS WIN in (\d+)', l)
        if m:
            og1.append([m.group(1), m.group(2), int(m.group(3)), int(m.group(4)), int(m.group(5)), int(m.group(6))])

    # ---- the games told turn by turn
    stories = []
    for l in log_lines('two_replay'):
        m = re.match(r'## (\w+) against (\w+), seed (\d+), (\w+) on turn (\d+) \((.*)\)', l)
        if m:
            stories.append([m.groups(), [], None])
            continue
        m = re.match(r'turn (\d+), (Raiders|Operatives): (\d+) Raiders, (\d+) Operatives; (.*)', l)
        if m and stories:
            stories[-1][1].append(m.groups())
        if l.startswith('the same end as in the batch') and stories:
            stories[-1][2] = 'True' in l

    def told(st):
        (r, g, seed, end, turn, _), lines, same = st
        assert same
        rn, gn = dict((a, b) for a, b, _ in RAIDS)[r], dict((a, b) for a, b, _ in GUARDS)[g]
        out = []
        for t, side, a, b, what in lines:
            if what != 'nothing':
                out.append([t, side, a, b, '<br>'.join(esc(x[0].upper() + x[1:].replace('[', '').replace(']', '')) for x in what.split('; '))])
        return (f'<h3>{rn} against {gn}: the {"Raiders" if end == "win" else "Operatives"} win on turn {turn}</h3>\n'
                f'<p>Turns in which nobody fell, landed or opened anything are left out.</p>\n{table(["Turn", "Side", "Raiders", "Operatives", "What happened"], out)}')

    by = lambda i, k: sum(G[(r, g)]['won'] for r, _, _ in RAIDS for g, _, _ in GUARDS if (r, g)[i] == k)
    between = {'(14, 39)|(12, 37)', '(12, 37)|(14, 39)', '(12, 39)|(14, 37)'}                         # Operative | Raider, with the computer between them
    og2 = [x[:3] + ['between them' if f'{x[1]}|{x[2]}' in between else 'behind the Raider'] + x[3:] for x in og2]
    through, front = ([x for x in og2 if x[3] == k] for k in ('between them', 'behind the Raider'))
    assert all(x[5] == x[6] for x in og2) and all(x[4] == x[5] for x in og1) and not any(x[5] for x in front) and not any(x[4] for x in through)
    hit2, n2, nfront = sum(x[5] for x in through), 100 * len(through), 100 * len(front)
    one_gone, one_n = sum(x[4] for x in og1), 100 * len(og1)
    down = {m.group(1): int(m.group(2)) for m in (re.match(r'lasers against (\w+): all three lasers destroyed and all eight late Raiders landed in (\d+)', l) for l in log_lines('two_games')) if m}
    moving = lambda r: G[(r, 'guard')]['won'] + G[(r, 'hunt')]['won']
    lone = eval(re.search(r'Raiders left in them (\[.*\])', grep('two_games', r'^games lost at turn 80')).group(1))
    stray = [l for l in log_lines('two_stray') if 'the computer fell to:' in l]
    opps, raids = [l for l in stray if 'opportunity fire of the other side' in l and 'side 0' in l], [l for l in stray if ': shot of LEEDER KRENON (200)' in l]
    assert len(opps) == own and len(opps) + len(raids) == len(stray) == sum(v for k, v in how.items() if k.startswith('stray'))
    human = how.get('aimed at it by a human Raider', 0)
    droid = how.get('aimed at it by a combat droid', 0)
    hung = (f'None of the {tot["n"]} games hung.' if not tot['hung'] else f'{tot["hung"]} of the {tot["n"]} games hung.')

    content = f"""
<div class="intro">The 2 Players game played from start to finish, {tot['n']} times, with a script for each side. Every order goes through the game's own keyboard routines, from the first banner to RAIDERS WIN or RAIDERS LOSE.</div>

<h2 id="short">In short</h2>
<ul>
<li>The Raiders won {tot['won']} of the {tot['n']} games and the Operatives {tot['lost']}. {hung}</li>
<li>Operatives who stand still lose: the Raiders won {by(1, 'stand')} of {3 * n} games against that defence, against {by(1, 'guard')} and {by(1, 'hunt')} of {3 * n} when the Operatives moved.</li>
<li>The combat droids win most of the Raiders' games. In {droid} games a droid broke the computer with a BLAST TORCH shot it had saved, in {human} a human did.</li>
<li>The Operatives can shoot their own computer. Their opportunity fire ended {own} of the games that way, and that counts as a win for the Raiders.</li>
</ul>

<h2 id="plans">The plans</h2>
<p>The scripts see the whole map but do not think ahead. They were written to play sensibly and to use what the tape offers, not to be the best.</p>
{table(['Side', 'Plan', 'What it does'], [['Raiders', f'<b>{b}</b>', c] for _, b, c in RAIDS] + [['Operatives', f'<b>{b}</b>', c] for _, b, c in GUARDS])}
<p>Humans fire snap shots, reload when they can and set opportunity fire with what is left of their turn. A human Raider who finds a KEY picks it up and opens security doors with it. A droid whose way is blocked uses its torch on whoever blocks it.</p>

<h2 id="results">The results</h2>
<p>Games won by the Raiders, {n} for each pairing (log two_games.txt). The units land in different cells of their arrival areas in every game of a pairing, as they do after a real load. The first game of every pairing starts from the same cells, and so on.</p>
{table(['Raiders', 'against Stand', 'against Guard', 'against Hunt', 'All'], rows)}
<p>With {n} games a pairing, a difference of up to about six games between two cells may be luck. The gap between Stand and the other two defences is not.</p>
<p>The Operatives win either when no Raider is left on the map or when turn 80 comes (#R30002):</p>
{table(['Raiders', 'Operatives', 'Raiders won', 'on turn (middle)', 'No Raider left', 'on turn (middle)', 'Lost at turn 80', 'Raiders left (mean)', 'Operatives left (mean)'], detail)}
<p>The quickest win came on turn {quick} and the quickest loss on turn {qloss}. In all, the scripts pressed {keys:,} keys, fired {shots:,} gun shots in their own turns and set opportunity fire {opp:,} times.</p>

<h2 id="lessons">What the games show</h2>
<ul>
<li><b>Opportunity fire alone does not hold the base.</b> It is most of what the Stand defence has, and the Raiders usually reach the computer by turn {num(median(G[('race', 'stand')]['wins']))} or so.</li>
<li><b>Going for the defence lasers first did not pay.</b> The eight late Raiders land only when all three are gone. That worked in {down['stand']} of {n} games against Stand, which loses anyway, but only in {down['guard']} of {n} against Guard and {down['hunt']} of {n} against Hunt: the parties sent south were usually shot first. Against those two defences the plan won {moving('lasers')} of {2 * n} games, and simply advancing won {moving('advance')}.</li>
<li><b>The doors do not stop the Raiders.</b> They blasted {min(G[k]['blasted'] for k in G):.0f} to {max(G[k]['blasted'] for k in G):.0f} doors a game with their 16 torch shots and cut {min(G[k]['cut'] for k in G):.0f} to {max(G[k]['cut'] for k in G):.0f} with sabres. Operatives who carry a KEY drop it when they die, and it opens a security door without a shot.</li>
<li><b>A KEY left in use is a trap.</b> Walking into an open security door with the KEY still in use shuts it again (#LINK(Objects#keys)(the objects page)).</li>
<li><b>Some games stick.</b> {tot['late']} games ran to turn 80, {sum(x == 1 for x in lone)} of them with a single Raider left. A combat droid whose torch is empty cannot hurt the computer with its hands (log computer_break.txt), so it can stand beside it and still lose.</li>
</ul>

<h2 id="own">Shooting their own computer</h2>
<p>A shot hits what stands in its way, and that includes the ISAAC computer. Tested (log two_owngoal.txt): the Operative Smithy fired snap shots at Leon Trotsky, who stood on one of the four cells from which the computer can be reached. With the computer between them, {hit2} of {n2} shots destroyed it, and none reached Leon. With Leon in front of it, none of {nfront:,} did. Every time the computer was gone, the game ended with RAIDERS WIN as soon as the Operatives ended their turn.</p>
<p>In the complete games it happened {own} times, always through opportunity fire at a Raider who stepped close to the computer. In {len(raids)} more games Leeder Krenon destroyed it with a PHOTON shot meant for an Operative. Each of these games was played again to see which shot did it (log two_stray.txt).</p>
{table(['Gun', 'Operative at', 'Raider at', 'The computer is', 'Shots of 100 that hurt the Raider', 'Shots of 100 that destroyed the computer'], [x[:6] for x in og2])}
<p>It can happen in the 1 Player game too. A Sentry droid moved by the computer player destroyed the computer in {one_gone} of {one_n} turns, and the Raiders won:</p>
{table(['Sentry droid at', 'Raider at', 'Turns of 100 in which it fired', 'Turns in which it hurt the Raider', 'Turns in which it destroyed the computer'], [x[:5] for x in og1])}

<h2 id="games">Games told turn by turn</h2>
<p>These games were played again and logged after each side's turn (log two_replay.txt). They ended exactly as they had the first time. The first two are the ones of middle length for their pairing and result; the third is the shortest that a stray shot ended.</p>
{''.join(told(st) for st in stories)}

"""
    return page('TwoGames', 'Two player games', 'pages/twogames.html', content)
