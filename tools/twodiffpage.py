"""The 'Two player differences' page (sources/rebelstar-twodiff.ref). Called from tools/pages.py. Every figure is computed from the two memory images
(work/loaded.z80 and work/two/r2.z80) or quoted from a log in work/obs (two_routines.txt from tools/compare2p.py, two_objtests.txt from tools/strategies/two_objtests.py)."""
import re, html, os
from two import A1, B2, N1, N2

WORDS = ['no', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten']
TYPES = ['human', 'sentry droid', 'android', 'master droid', 'patrol droid', 'combat droid']
TWO_TYPE_NAMES = {2: 'servo droid (android)', 3: 'miner droid (master droid)'}


def rec(M, u):
    return M[46600 + 40 * (u - 200):46640 + 40 * (u - 200)]


def build(ns):
    table, img, tile, nm, page, log_lines, grep = ns['table'], ns['img'], ns['tile'], ns['nm'], ns['page'], ns['log_lines'], ns['grep']

    def oname(c):
        return nm(c) if c else '-'

    def kind(M, u):
        t = rec(M, u)[0]
        return TWO_TYPE_NAMES.get(t, TYPES[t]) if M is B2 else TYPES[t]

    def arrival(v):
        if v == 0:
            return 'start'
        if v >= 100:
            return f'{v - 100} turns after the lasers fall'
        return f'turn {v}'

    def area(r):
        return f'rows {r[30]}-{r[30] + r[37] - 1}, columns {r[31]}-{r[31] + r[38] - 1}'

    def carried(r):
        out = []
        for k in (21, 23, 25, 27):
            if r[k]:
                s = oname(r[k])
                if r[k] == r[19]:
                    s += ' (in use)'
                out.append(s)
        return ', '.join(out) or '-'

    def unit_rows(M, units, names):
        rows = []
        for u in units:
            r = rec(M, u)
            name = names.get(u, '') if r[0] == 0 else ''
            off = ' (starts switched off)' if r[39] & 16 else ''
            rows.append([u, name or '-', kind(M, u) + off, r[8], r[6], r[13], r[16], r[17], carried(r), arrival(r[29]), area(r)])
        return rows

    head = ['Unit', 'Name', 'Kind', 'Constitution', 'Action points', 'Armour', 'Weapon skill', 'Strength', 'Carries', 'Arrives', 'Arrival area']

    # ---- units
    raiders2 = [u for u in range(200, 255) if rec(B2, u)[18] == 0]
    new_raiders = [u for u in raiders2 if rec(A1, u)[18] != 0]
    same_raiders = [u for u in raiders2 if u not in new_raiders]
    changed = [u for u in same_raiders if rec(A1, u) != rec(B2, u)]
    changed_bytes = sorted({k for u in changed for k in range(40) if rec(A1, u)[k] != rec(B2, u)[k]})
    chrows = [[u, N2.get(u, ''), carried(rec(A1, u)), carried(rec(B2, u))] for u in changed]
    ops2 = [u for u in range(200, 255) if rec(B2, u)[18] == 1]
    ops2_humans = [u for u in ops2 if rec(B2, u)[0] == 0]
    ops1 = [u for u in range(200, 255) if rec(A1, u)[18] == 1]

    # ---- map
    diff = [i for i in range(4000) if A1[50000 + i] != B2[50000 + i]]
    maprows = []
    for i in diff:
        r, c = divmod(i, 80)
        a, b = A1[50000 + i], B2[50000 + i]
        maprows.append([r, c, f'{tile(a)} {html.escape(nm(a))}', f'{tile(b)} {html.escape(nm(b))}'])

    # ---- objects
    obj_diff = []
    for c in range(146, 175):
        a, b = A1[61950 + 16 * (c - 146):61950 + 16 * (c - 145)], B2[61950 + 16 * (c - 146):61950 + 16 * (c - 145)]
        d = [k for k in range(16) if a[k] != b[k]]
        if d:
            obj_diff.append((c, d, a, b))
    pistol_rows = [[k, a[k], b[k]] for c, d, a, b in obj_diff for k in d]
    nobj = 174 - 146 + 1
    terr_diff = [t for t in range(146) if A1[62440 + 10 * t:62450 + 10 * t] != B2[62440 + 10 * t:62450 + 10 * t]]
    terr_bytes = sorted({k for t in terr_diff for k in range(10) if A1[62440 + 10 * t + k] != B2[62440 + 10 * t + k]})
    dmg = A1[45388:45388 + 8 * 14]
    dmg2 = B2.find(bytes(dmg))

    # routines that handle objects: found in the 2 Players image? (from the code comparison log)
    rl = log_lines('two_routines')
    found = {}
    for l in rl:
        m = re.match(r'(\d+) (\d+) (\d+|NOT FOUND)', l)
        if m:
            found[int(m.group(1))] = m.group(3)
    skool = open('sources/rebelstar.skool').read().split('\n')

    def title(a):
        for i, l in enumerate(skool):
            if l.startswith(f'c{a} '):
                k = i - 1
                while k > 0 and skool[k - 1].startswith(';'):
                    k -= 1
                return skool[k][2:]
        return '?'
    obj_routines = [37965, 37517, 37853, 37740, 37804, 37910, 37174, 37429, 36635, 40370, 41744, 42000, 42321, 38583, 30876, 31053, 38807, 39330, 39348, 31354, 31394, 33257, 40547, 31304]
    rrows = []
    for a in obj_routines:
        if a in found:
            rrows.append([f'#R{a}', html.escape(title(a)), found[a] if found[a] == 'NOT FOUND' else f'{found[a]} (moved by {int(found[a]) - a:+d})'])
    nfound = sum(1 for v in found.values() if v != 'NOT FOUND')

    # ---- tests of objects in both games
    tl = [l for l in log_lines('two_objtests') if l and not l.startswith('#')]
    load_lines = [l for l in tl if ' + ' in l]
    probe_lines = [l for l in tl if 'PROBE on' in l]

    def esc(s):
        return html.escape(re.sub(r' {2,}', ' ', s))

    content = f"""<p>Where the 2 Players tape differs from the 1 Player tape that the rest of this site documents: the map, the new Raiders and the Operatives, and whether the objects and rules are the same. Generated by <code>tools/twodiffpage.py</code> from the two memory images. The wider comparison (the code, the tapes, opportunity fire, the end of the game, leftovers) is on #LINK(Two)(the 2 Players tape page).</p>
<h2 id="rules">Are the objects and rules the same?</h2>
<p>Yes, apart from the PISTOL and the things that only the computer player used. This holds for the objects that never appear in the 1 Player game too, such as the DROID PROBE: their records and the code that handles them are in both tapes, the same.</p>
<ul>
<li><b>Object records.</b> Of the {nobj} object records (codes 146 to 174), {len(obj_diff)} differs: {', '.join(nm(c) for c, d, a, b in obj_diff)} (bytes {', '.join(str(k) for c, d, a, b in obj_diff for k in d)}). The DROID PROBE, DROID KEY, KEY, AUTO-RIFLE, the three clips, CRATES and the second DEAD BODY have the same records in both tapes, even though the 1 Player game never puts them in play.</li>
<li><b>The code.</b> {nfound} of the 145 routines of the 1 Player game were found in the 2 Players image, the same instructions moved to new addresses (log two_routines.txt). Among them are all the routines that handle objects; of the routines in the table below only the move routine and the snap shot routine were not found, and the differences in those two are the opportunity fire check and the computer player's flag (see #LINK(Two)(the 2 Players tape page)).</li>
<li><b>Terrain.</b> {len(terr_diff)} of the 146 terrain records differ, all in byte{'s' if len(terr_bytes) > 1 else ''} {', '.join(str(k) for k in terr_bytes)} only (the line of sight flag, which only the computer player read). Movement costs, damage class, toughness, value and protection are the same, so everything on #LINK(Terrain)(the terrain page) except the 'Sight' column holds for both games.</li>
<li><b>Damage.</b> The damage table is the same, byte for byte (at {dmg2} in the 2 Players image, #R45388 in this one), so the rules on #LINK(Combat)(the combat page) hold for both games.</li>
<li><b>Morale.</b> It makes no difference in either game (tested on both tapes: see #LINK(Units#morale)(the units page)). The Operatives' humans start anywhere from {min(rec(B2, u)[11] for u in ops2_humans)} to {max(rec(B2, u)[11] for u in ops2_humans)}, and every droid at 255. The android and the master droid are worth only 4 here, against 12 and 24 in the 1 Player game, so killing one moves morale by 1 on each side instead of 3 or 6.</li>
<li><b>What the 2 Players game drops or adds.</b> It has no computer player (#LINK(AI)(the AI page) is 1 Player only), and both sides can set opportunity fire, not only the Raiders.</li>
</ul>
<p>The routines that handle objects and the rules around them, and where they are in the 2 Players image:</p>
{table(['Routine (1 Player)', 'What it does', '2 Players address'], rrows)}
<p>Tested (log two_objtests.txt, the same tests run in both games with Leon Trotsky, a Raider in both): loading each weapon with its clip gave the same ammunition and cost in both games, and a wrong clip was refused in both (ammunition after L, action points spent, whether the clip was used up):</p>
<ul>
{''.join(f'<li>{esc(l)}</li>' for l in load_lines)}
</ul>
<p>The probes worked the same way in both games: the DROID PROBE repairs a droid of either side and does nothing to a human, the MEDI-PROBE heals a human, each for all the user's action points, and stepping into an enemy with a probe in use that does not work on it is an ordinary melee attack. The gains differ between the two columns only because the random numbers come out differently; each gain is one roll from 0 to 8 in both. One thing shows only in the 2 Players game, because the 1 Player game has no enemy humans: the MEDI-PROBE heals an enemy human as readily as a friend (constitution change in five tries, action points spent):</p>
<ul>
{''.join(f'<li>{esc(l)}</li>' for l in probe_lines)}
</ul>
<p>The one object that changed, the PISTOL (object 149), byte by byte (the #LINK(Objects)(objects page) describes the bytes):</p>
{table(['Byte', '1 Player', '2 Players'], pistol_rows)}
<h2 id="map">Where the map is different</h2>
<p>{len(diff)} of the 4,000 map cells differ. The red squares mark them on the 2 Players map, drawn with the 2 Players game's own tile routine:</p>
<p>{img('two_diff.png', 'The 2 Players map with the cells that differ from the 1 Player map marked', 'map')}</p>
<p>Every cell that differs (an object shown is the top object of the cell):</p>
{table(['Row', 'Column', '1 Player', '2 Players'], maprows)}
<h2 id="raiders">The new Raiders</h2>
<p>The {len(same_raiders)} Raiders of the 1 Player game ({same_raiders[0]} to {same_raiders[-1]}) are all in the 2 Players game, with the same figures, arrival turns and areas. {WORDS[len(changed)].capitalize()} of them carry more: their records differ only in the inventory bytes ({', '.join(str(k) for k in changed_bytes)}):</p>
{table(['Unit', 'Name', 'Carries (1 Player)', 'Carries (2 Players)'], chrows)}
<p>These {WORDS[len(new_raiders)]} Raiders are new; in the 1 Player game these unit codes are Operatives' droids. The Raiders' reinforcements arrive a number of turns after the third defence laser falls:</p>
{table(head, unit_rows(B2, new_raiders, N2))}
<p>How they shoot and fight was tested one by one: see #LINK(Two#newraiders)(the 2 Players tape page).</p>
<h2 id="operatives">The Operatives</h2>
<p>The 2 Players game has {len(ops2)} Operatives ({len(ops2_humans)} humans and {len(ops2) - len(ops2_humans)} droids), against {len(ops1)} droids in the 1 Player game (listed on #LINK(Units)(the units page)). The android and the master droid are called SERVO DROID and MINER DROID on the panel in this game. Bit 4 of byte 39 marks the droids that start switched off; only a DROID KEY changes that.</p>
{table(head, unit_rows(B2, ops2, N2))}
"""
    return page('TwoDiff', 'Two player differences', 'pages/twodiff.html', content)
