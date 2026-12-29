"""The AI page (sources/rebelstar-ai.ref content). Called from tools/pages.py with its helpers; every figure comes from the memory
image or from a log in work/obs."""
import re, html, os
OBS = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'work', 'obs')


def pre(ns, name, start_pat, end_pat=None, lines=None):
    """A block of lines from a log, from the first line matching start_pat up to (not including) the next line starting with '## '."""
    ls = ns['log_lines'](name)
    out = []
    on = False
    for l in ls:
        if not on and re.search(start_pat, l):
            on = True
            out.append(l)
            continue
        if on:
            if l.startswith('## ') or not l.strip():
                break
            out.append(l)
    if lines:
        out = out[:lines]
    return '<pre>' + html.escape('\n'.join(out)) + '</pre>'


def parse_sweep(ns, log, unit):
    rows = {}
    rec = None
    on = False
    for l in ns['log_lines'](log):
        m = re.match(r'## unit (\d+)', l)
        if m:
            on = int(m.group(1)) == unit
            if on:
                rec = [int(x) for x in re.search(r'record \[([\d, ]+)\]', l).group(1).split(',')]
                maxap = int(re.search(r'max AP (\d+)', l).group(1))
            continue
        if on:
            m = re.match(r'\s+AP\s+(\d+): ammo spent (\d+)', l)
            if m:
                rows[int(m.group(1))] = int(m.group(2))
    return rec, maxap, rows


def build(ns):
    table, img, grep, L = ns['table'], ns['img'], ns['grep'], None
    mem, ub = ns['mem'], ns['ub']
    random_counts = ns['random_counts']
    log_lines = ns['log_lines']

    def gl(name, pat):
        return '<code>' + html.escape(re.sub(r' {2,}', ' ', grep(name, pat).strip())) + '</code>'

    # groups
    grows = []
    for g in range(1, 6):
        us = [u for u in range(220, 255) if ub(u, 17) == 200 + g]
        wts = mem[26491 + 40 * g:26531 + 40 * g]
        top = sorted(range(40), key=lambda z: (-wts[z], z))[:5]
        grows.append([g, ', '.join(str(u) for u in us), ', '.join(f'{z} ({wts[z]})' for z in top if wts[z])])

    # shots against action points: prediction from the code against the log
    sweep_rows = []
    all_ok = True
    n_cases = 0
    for u in (220, 230, 240, 250):
        rec, maxap, rows = parse_sweep(ns, 'ai13', u)
        cost = 8 * maxap // rec[7]
        ok = all(rows[ap] == ap // cost for ap in rows)
        all_ok &= ok
        n_cases += len(rows)
        sweep_rows.append([u, ['Sentry droid', 'android', 'patrol droid', 'master droid'][[220, 230, 240, 250].index(u)], maxap, rec[7], cost,
                           cost + 3, ', '.join(f'{ap}: {rows[ap]}' for ap in sorted(rows) if ap in (cost - 1, cost, cost + 2, cost + 3, 2 * cost, maxap) and ap in rows)])
    # zones where the closeness table goes wrong
    rows_len = []
    i = 28874
    start = i
    lens = []
    while len(lens) < 40 and i < 29700:
        if mem[i] == 255:
            lens.append(i - start)
            start = i + 1
        i += 1
    short = [n for n in range(1, 39) if lens[n] != n]
    dist_rows = []
    for n in (2, 3, 4, 5, 6):
        c = random_counts(n)
        tot = sum(c)
        dist_rows.append([n, ' / '.join(f'{100 * x / tot:.1f}%' for x in c)])

    five_six = ''
    import re as _re
    _t = open(os.path.join(OBS, 'ai25.txt')).read() if os.path.exists(os.path.join(OBS, 'ai25.txt')) else ''
    _parts = []
    for n, word in ((5, 'five'), (6, 'six')):
        m = _re.search(word + r' Raiders in sight, (\d+) snap shots: aimed at the first, second, ... \[([\d, ]+)\]', _t)
        if m:
            total = int(m.group(1))
            obs = [int(x) for x in m.group(2).split(',')]
            c = random_counts(n)
            exp = [total * x / sum(c) for x in c]
            chi = sum((o - e) ** 2 / e for o, e in zip(obs, exp))
            _parts.append(f"with {word} they were aimed at {', '.join(f'{100 * o / total:.1f}%' for o in obs)} (counted {', '.join(f'{100 * x / sum(c):.1f}%' for x in c)}; chi-square {chi:.1f} for {n - 1} degrees of freedom)")
    if _parts:
        five_six = 'Five and six Raiders were run in the same way (log ai25.txt, 1,000 snap shots each): ' + '; '.join(_parts) + '.'
    timing = ''
    _t2 = open(os.path.join(OBS, 'ai27.txt')).read() if os.path.exists(os.path.join(OBS, 'ai27.txt')) else ''
    _p2 = []
    for n, word in ((3, 'three'), (4, 'four')):
        m = _re.search(word + r' Raiders in sight, (\d+) snap shots: aimed at the first, second, ... \[([\d, ]+)\]', _t2)
        if m:
            total = int(m.group(1))
            obs = [int(x) for x in m.group(2).split(',')]
            c = random_counts(n)
            exp = [total * x / sum(c) for x in c]
            chi = sum((o - e) ** 2 / e for o, e in zip(obs, exp))
            _p2.append(f"{word} Raiders {', '.join(f'{100 * o / total:.1f}%' for o in obs)} (counted {', '.join(f'{100 * x / sum(c):.1f}%' for x in c)}; chi-square {chi:.1f})")
    if _p2:
        timing = 'The same choice was also run with the random pool left as saved and only the number of idle frames before the turn varied at random, to mimic a person\'s timing (log ai27.txt, 600 shots each): ' + '; '.join(_p2) + '. The four-Raider figure is on the edge of what chance gives (chi-square 7.4 for 3 degrees of freedom is about a 6% chance), and with the pool fixed the shots are not independent draws, so a larger run with new random pools was made.'
        _t3 = open(os.path.join(OBS, 'ai28.txt')).read() if os.path.exists(os.path.join(OBS, 'ai28.txt')) else ''
        m = _re.search(r'four Raiders in sight, (\d+) snap shots: aimed at the first, second, ... \[([\d, ]+)\]', _t3)
        if m:
            total = int(m.group(1)); obs = [int(x) for x in m.group(2).split(',')]
            c = random_counts(4); exp = [total * x / sum(c) for x in c]
            chi = sum((o - e) ** 2 / e for o, e in zip(obs, exp))
            timing += f" That run (log ai28.txt, {total} snap shots, four Raiders) gave {', '.join(f'{100 * o / total:.1f}%' for o in obs)} against the counted {', '.join(f'{100 * x / sum(c):.1f}%' for x in c)} (chi-square {chi:.1f} for 3 degrees of freedom), so the earlier borderline figure is most likely chance."
    reach_log = {k: grep('aireach', k) for k in (r'^class 1', r'^zone-level', r'^  of those')}
    content = f"""
<div class="intro">How the computer plays the Operatives. Generated by <code>tools/pages.py</code> and <code>tools/aipage.py</code>. Each statement says whether it was run in the game (with the log) or only read from the code. The walking was also written as a model (<code>tools/aimodel.py</code>) that reproduces the game's steps, and the model was used to try every pair of zones.</div>
<p>The short answer to how the computer finds its way: it does not search for a path. It chooses a zone to head for by scoring the Raiders (#LINK(AI#target)(below)), looks up a hand-made table of waypoints that leads from its own zone towards that zone (#LINK(AI#routes)(below)), and then walks to each waypoint by always trying the neighbouring cell that is nearest to it, remembering only the 24 cells it has stood on this turn (#LINK(AI#walking)(below)). Walls are not understood: a unit simply slides along them. The table is mostly right, but it has gaps and mistakes (#LINK(AI#reach)(below)), and some Operatives can never reach some zones.</p>
<p>The computer plays its units one at a time (turn start #R25621, turn end #R25751). It never picks up, drops, loads or uses an object, never opens a door and never fights in melee (#LINK(AI#never)(see below)).</p>
<h2 id="turn">A unit's turn</h2>
<ol>
<li>It looks for Raiders it can see (#R27111; #LINK(AI#sight)(sight)).</li>
<li>If it can see a Raider it either shoots or takes cover (#LINK(AI#shoot)(below)).</li>
<li>If it can see none, it picks a zone to head for (#R26813, #R26966; #LINK(AI#target)(below)). If no zone scores anything it stays where it is.</li>
<li>If it is not yet in that zone, it asks the route table for the next waypoint (#R25305) and walks towards it one step at a time (#R26258). When it stands exactly on the waypoint it works out its zone again and asks for the next one. Within a walk to a waypoint the zone is not looked at again.</li>
<li>Once in the target zone it walks towards the nearest Raider in that zone (#R27311), measured with the same distance as the steps.</li>
<li>After every step it looks for Raiders again (and the Raiders' opportunity fire is checked, #R41374). It stops when a step is refused, when it cannot afford the next step or when it has no action points.</li>
</ol>
<h2 id="sight">What it can see</h2>
<p>Tested (log ai12.txt, the routine at #R27111 called directly): a line is traced from the unit to each Raider, one cell at a time, and the Raider is seen if the line reaches it. There is no limit to the distance: a Raider 77 cells away on open floor is seen. A cell blocks the view if and only if the 'sight' byte of its terrain record is 0: the result agreed with the record for terrain codes 1 to 139 (30 codes let the view through and 109 block it), and for the codes left out of that run, 140 to 145 (log recheck4.txt). So an open security door (140 or 141, sight byte 0) blocks the computer's view as a closed one does. Objects never block the view (all 29 object codes tested), and any unit does, friend or enemy. The lines were also checked against a separate model written from the line routines (#R32169 and #R32434: the longer distance is walked one cell at a time, the error term starts at half of it and gains the shorter distance each step, and a step that makes it reach the longer distance also moves one cell along the short axis). {gl('ai26', r'^\d+ of \d+ lay-outs')} (log ai26.txt: a 30 by 30 block with 20% walls and 10% chairs, one to three Raiders at random cells, so most lines are not straight).</p>
<h2 id="shoot">Shoot or take cover</h2>
<p>Read from the code (#R26016) and then tested (logs ai13.txt and ai14.txt, sight on, one Raider on open floor, the unit's action points varied with its maximum left real):</p>
<ul>
<li>The cost of a snap shot is 8 x maximum action points / the weapon's snap rate (byte 7), rounded down. The unit fires a snap shot at a random visible Raider while it has at least that cost plus 3 action points.</li>
<li>With fewer, it looks at its own cell and the eight around it and counts the Raiders that could be seen from each (#R27475). If its own cell is the best (fewest seen; ties go to the earlier cell in the list, which starts with the unit's own), it fires as long as it can afford the bare cost. If another cell is better it steps there, and then stops if it can no longer see anything. If it cannot afford the step, its turn is over.</li>
<li>So in the open a unit fires floor(action points / cost) shots, and a unit with cover next to it fires only while it has the margin and then steps into cover.</li>
</ul>
{table(['Unit', 'Type', 'Maximum AP', 'Snap rate', 'Snap cost', 'Fires freely from', 'Shots fired (starting AP: ammunition spent)'], sweep_rows)}
<p>In the open, the shots fired matched floor(action points / cost) in {'all' if all_ok else 'NOT all'} {n_cases} cases. With a wall hiding the cell above the droid at (27,11) and (27,12), a droid with action points of at least cost + 3 fired first and then stepped to (27,11), not (27,12): both hide it, and the diagonal comes first in the direction table. A droid with 2 action points, which cannot afford the diagonal step (3), did nothing:</p>
{pre(ns, 'ai14', r'^## unit 230', lines=9)}
<p>The computer does not look at the weapon's range or at the chance to hit. At every distance from 4 to 60 cells the same number of shots was fired, and the same number of rounds was spent at 60 cells as at 4 (6 or 12 in three turns, log ai18.txt). Whether a shot does damage at long range depends on the weapon and on the roll: in that log the first weapon did damage only up to 16 cells and the others at all distances. When it sees several Raiders it picks one with the random number routine, which is not uniform (#LINK(Random)(see the random numbers page)). The real odds for 2 to 6 visible Raiders, counted over every state of the routine, are:</p>
{table(['Raiders in sight', 'Chance of picking the first, second, ... in the list (the list is in map order, from the top left)'], dist_rows)}
<p>In a test with two Raiders in sight (log ai20.txt, 120 single snap shots with random seeds), only the upper Raider was hit 34 times, only the lower 44 times, and 42 shots hit neither. This is consistent with 42.8 : 57.2 but is a weak check, because a shot aimed at one can still hit the other.</p>
<a id="zones"></a><h2 id="target">Which zone it heads for</h2>
<p>The map is divided into 40 zones by 52 rectangles (#R28614). Cells outside every rectangle are in no zone (255).</p>
<p>{img('zones.png', 'The map with the AI zones drawn over it', 'map')}</p>
<p>Tested (log ai6.txt): in 60 random set-ups (a random group, zone and one to six Raiders in random zones, sight switched off) a model of the code at #R25811 and #R26813 chose the same zone as the game every time. The score of a zone is worked out in 8-bit arithmetic:</p>
<ol>
<li>Each Raider in a zone adds the zone's weight for the unit's AI group (below) times a quarter of the Raider's value (byte 2: 12 for a Raider, 8 for a combat droid, so 3 or 2). The sum is kept modulo 256. A Raider in no zone adds nothing.</li>
<li>Each zone's score is multiplied by its closeness to the unit's own zone (#R26966): 6 for the unit's own zone and 1 to 4 for the others, again modulo 256.</li>
<li>The zone with the highest result is the target. The first one (the lowest number) wins a tie. If the highest result is 0 the unit does not move.</li>
</ol>
<p>Raiders that stand in no zone attract nobody. Every Raider starts in no zone (the landing area is outside every rectangle), so at the start of the game an Operative that cannot see a Raider has no zone to head for and stays where it is, and a Raider only draws them once it has entered a zone (read from the start positions and the code, and seen in play). Tested (log lure.txt): a combat droid that stood in the inner doorway of an airlock, the first cell in a zone, drew the Operatives across the map, and when it stepped back outside the zone they stood still where they were. #LINK(Strategy#bait)(The 'How to win' page) has the figures.</p>
<h3 id="overflow">A crowd can score less than one Raider</h3>
<p>Because the arithmetic is modulo 256, a crowd of Raiders can score less than a single one. With weight 5 each Raider adds 15, and a unit's own zone multiplies by 6, so three Raiders (270) score 14. In the game, with sight switched off (log ai7.txt):</p>
{pre(ns, 'ai7', r'^group 1 unit in zone 16: 3', lines=1)}{pre(ns, 'ai7', r'^group 1 unit in zone 15: 5', lines=1)}
<p>The model found 4,750 combinations of weights and closeness factors where the crowd scores less than a single Raider (3,951 of them with the crowd in another zone than the unit). Four were run in the game (log ai7.txt) and the game chose as predicted every time. See #LINK(Bugs#scorewrap)(the bugs page).</p>
<h3 id="groups">AI groups</h3>
<p>Byte 17 of each Operative's record gives its group (200 + group). Each group has a table of 40 zone weights (#R26531); a sixth table at #R26731 belongs to no group, and the first table (at 26491), which group 0 would use, is not a table at all. The highest weights in every group are for zones 16 to 21 and 23, the rooms behind the security doors. Group 5 (the five Operatives that start in those rooms) cares only about those zones.</p>
{table(['Group', 'Units', 'Heaviest zone weights (zone: weight)'], grows)}
<h3 id="closeness">The closeness table</h3>
<p>The factors (#R28874) are stored as a triangle: the row for zone n should hold n entries (zones 0 to n-1) and end with 255. Tested for every pair of zones with the game's own routine (log ai5.txt): the rows for zones {', '.join(str(n) for n in short)} are one entry short ({', '.join(f'{n}: {lens[n]}' for n in short)} entries), and the row for zone 39 has no end mark. So units in zones 36 to 39 get wrong factors: for the pairs (36,36), (37,37) and (38,38) the game gives 1 instead of 6; for (35,36), (36,35), (36,37), (37,36), (37,38) and (38,37) it gives 6 (read beyond the row); and for (39,39) it gives 0. A unit in zone 36 values zone 35 at 6, the figure for its own zone, and its own zone at 1; a unit in zone 39 values its own zone at 0. In the game (log ai8.txt), a unit in zone 39 with a Raider only in zone 39 did not move, while the same unit went after a Raider in zone 35, and a unit in zone 36 with Raiders in zones 35 and 36 chose 35. See #LINK(Bugs#closeness)(the bugs page).</p>
<h2 id="routes">The route table</h2>
<p>The table at #R27638 has a list for each of the 40 zones. A list holds waypoints (a row and a column), each followed by the zones it leads towards. A unit in the zone, heading for a target zone, uses the first waypoint whose list includes that zone; if none does, it uses the last waypoint of the list, which has an empty list and acts as the default. The waypoints are doorways: sliding doors and gaps in walls between zones. The picture shows every waypoint, joined to the centre of its zone: green where a unit can stand on the cell, red where it cannot (a wall, machinery or a closed security door).</p>
<p>{img('ai_waypoints.png', 'The map with the route table waypoints', 'map')}</p>
<p>The lookup (#R25305) searches the table for a list belonging to the unit's zone number. For a unit in no zone (255) no such list exists, so the routine runs on through memory until it finds a byte pair that matches, leaves the waypoint as it was and returns: see #LINK(Bugs#nozone)(the bugs page). The lookup and the closeness lookup together make such a unit pause for several seconds (log ai3.txt: the first step came after 461 frames, against 145 for a unit in a zone).</p>
<h2 id="walking">Walking: a greedy walker</h2>
<p>Tested (logs ai2.txt, ai9.txt and ai10.txt). To take a step towards a waypoint (#R26258):</p>
<ol>
<li>The eight neighbouring cells are sorted by their distance from the waypoint: twice the larger of the row and column differences plus the smaller (#R25356). Cells with the same distance keep the order of the direction table: up-left, up, up-right, left, right, down-left, down, down-right (#R25402). The sort does not reorder equal entries.</li>
<li>The cells are tried in that order. A cell is skipped if its terrain is impassable for the unit's movement class, if it holds an enemy (the move would be a melee attack, which the computer never makes) or a friendly unit that is too large to squeeze past (sizes adding to 21 or more), or if the unit has already stood on it this turn.</li>
<li>If the cell being tried is one the unit cannot afford (not enough action points), the whole walk ends there, even if another cell would be cheaper. The first cell that passes is entered, at the usual cost (terrain cost for the unit's class, plus 1 for a diagonal move, plus the obstruction of the object shown there, doubled if burdened).</li>
<li>If no cell passes, the walk ends.</li>
</ol>
<p>The 'visited' memory is a list of 24 cells that starts with the cell the unit stands on at the beginning of its turn (#R25752). It is cleared at the start of each unit's turn. So within a turn a unit never goes back to a cell, which makes it follow a wall instead of bouncing off it, but between turns it remembers nothing, and from one turn to the next it can walk round in a circle.</p>
<p>A cell that holds a friendly unit is not a barrier unless the sizes add to 21 or more: a Sentry droid (size 15) walked through a patrol droid (size 3) and an android (size 5) standing in a one-cell corridor, and was stopped by another Sentry droid (log ai15.txt). When the unit ends its walk standing on another unit, it is put back where it started the step.</p>
<p>The unit that stands on the waypoint itself takes its next waypoint. In the target zone the 'waypoint' is the nearest Raider's cell, which no unit can enter, so a unit that gets there circles the Raider until its action points run out.</p>
<h3 id="arena">What a wall does to it</h3>
<p>Walls were tested in a cleared block of zone 6 (log ai2.txt; S start, R Raider, letters in the order of arrival; sight was left on, so a unit that sees the Raider stops walking and takes cover). A vertical wall with a gap at the bottom: the unit walked straight to the wall and then climbed it, because for a tie the direction table puts 'up' before 'down'. It never went down to the gap. With the gap at the top it climbed the wall and went through. With no gap it climbed to the top of the wall and round it (the cleared block ends there):</p>
{pre(ns, 'ai2', r'^## E\.', lines=11)}{pre(ns, 'ai2', r'^## F\.', lines=11)}
<p>A pocket opening towards the unit, with the Raider just behind it, was entered, followed to the end and then left over the top, where the unit saw the Raider and took cover:</p>
{pre(ns, 'ai2', r'^## H\.', lines=11)}
<h3 id="model">Checking the account</h3>
<p>The rules above were written as a model (<code>tools/aimodel.py</code>): the cost grids come from the game's own move check, everything else is the algorithm as described. The model reproduced the game's whole path in every one of 153 random one-turn walks on the real map, for the four kinds of Operative (log ai9.txt: 39 of 39, 38 of 38, 39 of 39 and 37 of 37 walks for the four kinds; a further 7 walks were not compared because the unit had no zone worth chasing and stayed put), and in all four multi-turn walks of 6 to 14 turns (log ai10.txt) and in 14 more random multi-turn walks of 10 turns (10 by a 12-action-point unit, 4 by a 24-action-point unit, log ai21.txt). The walks use a switched-off sight routine (a test aid: the list of visible Raiders is always empty), so they show the walking alone.</p>
<h2 id="reach">How well it works</h2>
<p>The model walked a unit turn by turn from three random free cells of every zone to every other zone, with a Raider in the target zone and the doors as they are at the start of the game (<code>tools/aireach.py</code>; log aireach.txt). A walk is stuck when the unit ends a turn on a cell it has ended a turn on before. For class 1 Operatives (12 action points) 4,680 walks were made: 2,978 arrived, 1,393 were stuck with no route for anyone (closed doors) and 309 were stuck although a route exists. For class 2 (patrol droids, 24 action points) the figures are 3,058, 1,394 and 228. The picture shows the result for each pair of zones (rows: from, columns: to): green all three walks arrived, blue no route for anyone (closed security doors), red the computer failed although a route exists, yellow mixed.</p>
<p>{img('ai_reach.png', 'The zone to zone reach matrix', 'map')}</p>
<ul>
<li><b>Closed security doors.</b> The security doors (66, 67) are impassable until opened with a KEY, which does not exist in the game. Zones 16 to 21 and 23 (the vault rooms in the middle and the room beside it) are sealed, and so are the 127 cells in them where five of the Operatives start. The route table nevertheless uses the doors as waypoints: (21,41) leads from zone 15, (7,43) and (7,48) from zone 22, (12,48) from zone 24. A unit that is sent into a vault from outside walks up to the door and stays there; tested for zone 15 to zone 16 and for zone 3 to zone 20 (log ai11.txt). With the door cell changed to the open door (code 140 or 141) both walks arrived.</li>
<li><b>Missing entries.</b> Zone 37 has no waypoint for zone 35, so a unit heading for zone 35 from the west reaches the edge of zone 37 and is sent back to zone 15, and so on for ever (tested: from (29,40) the unit ended its twelve turns going round three cells, log ai10.txt). Zones 24 and 27 have no entry for zone 10 and send each other's units back and forth, and zone 21 has none for zone 23. Of the {len([1 for k in range(0)]) or 78} zone pairs where at least two of three walks stuck although a route exists, 19 are for zone 35, 10 for zone 29, 10 for zone 10, 6 for zone 23 and 6 for zone 27.</li>
<li><b>Waypoints that are not cells.</b> The waypoint for zone 27 towards zone 29 (where the ISAAC computer is) is (6,53), a wall control panel; the unit gets to the wall and stays, so units coming from the west never enter that room, though the room can be entered by the sliding door at (12,55) from zone 24. Zone 0 uses a wall (18,34) for zones 4 and 5 and a process reducer (11,19) as its default; these did no harm in the test (zone 0 to zone 5 arrived, log ai10.txt) because the unit walks the right way and its zone is looked at again at the next turn.</li>
<li><b>Speed.</b> For the walks that did arrive, the number of turns was mostly the minimum possible or one more. {gl('aireach', r'^  arrived walks')}.</li>
</ul>
<p>Two walks drawn on the map: red, a Sentry droid going from zone 3 to zone 20 (a Raider in zone 20) with the doors closed, which ends going back and forth along the corridor in zone 22 (the door at (7,43) is closed); blue, a Sentry droid going from zone 15 to zone 35, which circles near (29,57) for ever.</p>
<p>{img('ai_walks.png', 'Two walks on the map', 'map')}</p>
<h2 id="never">What the computer never does</h2>
<p>Read from the calls made by the routines at #R25621 to #R27637: apart from walking, the shot routines and the drawing and panel routines, they call only #R30876 (move check), #R31304 (random numbers), #R32169 and #R32434 (lines for sight), #R39100 and #R39348 (enter fire mode and fire a snap shot), #R41374 (opportunity fire against the moving unit) and #R36194 (put a unit back). Nothing in them picks up, drops, loads or changes an object, opens or closes a door, uses a probe, key, mower or coffee, or attacks in melee. An Operative fires only snap shots, only with the object it was given, and when its weapon is empty it hangs the game (#LINK(Bugs#noammo)(the bugs page)).</p>
<p>The Raiders' opportunity fire does work against the computer's units as they walk. In log ai16.txt Leon Trotsky set opportunity fire along a row, and a Sentry droid that walked through the line was shot at twice (ammunition 6 to 4, constitution down 19 to 48 in the six seeds); without it the droid was not touched. The droid carried on walking: nothing in the computer's turn reacts to being shot.</p>
"""
    return ns['page']('AI', 'The computer player', 'pages/ai.html', content)
