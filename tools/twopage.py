"""The 2 Players page (sources/rebelstar-two.ref). Called from tools/pages.py. Every figure is computed from the two memory images
(work/loaded.z80 and work/two/r2.z80) or quoted from a log in work/obs written by tools/compare2p.py, tools/twodata.py,
tools/twosyms.py or an experiment in tools/strategies (two_*.py)."""
import re, html, collections, os, sys
import two
from two import A1, B2, N1, N2

TYPES = ['human', 'sentry droid', 'android', 'master droid', 'patrol droid', 'combat droid']


def rec(M, u):
    return M[46600 + 40 * (u - 200):46640 + 40 * (u - 200)]


def build(ns):
    table, img, grep, page, log_lines = ns['table'], ns['img'], ns['grep'], ns['page'], ns['log_lines']
    import twodata, twosyms
    twodata.units(); twodata.objects(); twodata.maps(); twodata.terrain()

    def gl(name, pat):
        return html.escape(re.sub(r' {2,}', ' ', grep(name, pat).strip()))

    # routines
    rl = log_lines('two_routines')
    head = rl[0]
    m = re.search(r': (\d+), (\d+) bytes\. Found.*?: (\d+) routines, (\d+) bytes \(([\d.]+)%\)', head)
    nr, nbytes, nf, nfb, pct = m.groups()
    reloc = rl[1]
    notfound = [(int(l.split()[0]), int(l.split()[1])) for l in rl if re.match(r'\d+ \d+ NOT FOUND', l)]
    skool = open('sources/rebelstar.skool').read().split('\n')

    def title(a):
        for i, l in enumerate(skool):
            if re.match(r'^c%d ' % a, l):
                k = i - 1
                while k > 0 and skool[k - 1].startswith(';'):
                    k -= 1
                return skool[k][2:]
        return '?'
    nfrows = [[f'#R{a}', n, title(a)] for a, n in notfound]

    # units
    def counts(M):
        c = collections.Counter()
        for u in range(200, 255):
            r = rec(M, u)
            c[(r[18], r[0])] += 1
        return c
    c1, c2 = counts(A1), counts(B2)
    urows = []
    for side in (0, 1):
        for t in range(6):
            if c1[(side, t)] or c2[(side, t)]:
                urows.append(['Raiders' if side == 0 else 'Operatives', TYPES[t], c1[(side, t)], c2[(side, t)]])
    urows.append(['', 'Total', sum(c1.values()), sum(c2.values())])

    def stats(M, N, ty, side):
        us = [u for u in range(200, 255) if rec(M, u)[0] == ty and rec(M, u)[18] == side]
        if not us:
            return '-'
        r = rec(M, us[0])
        return f'AP {r[6]}, con {r[8]}, armour {r[13]}, size {r[3]}, morale {r[11]}'
    srows = []
    for side, ty, label in ((0, 5, 'combat droid'), (1, 1, 'sentry droid'), (1, 2, 'android / servo droid'), (1, 3, 'master droid / miner droid'), (1, 4, 'patrol droid')):
        srows.append([label, stats(A1, N1, ty, side), stats(B2, N2, ty, side)])

    # every unit of the 2 Players game
    KIND2 = {**dict(enumerate(TYPES)), 2: 'servo droid', 3: 'miner droid'}

    def all_units(side):
        rows = []
        for u in range(200, 255):
            r = rec(B2, u)
            if r[18] != side:
                continue
            kind = KIND2[r[0]]
            carries = ', '.join(N2[r[k]].replace('- ', '-') + (f' ({r[k + 1]})' if r[k + 1] else '') for k in (21, 23, 25, 27) if r[k])
            arrives = 'start' if r[29] == 0 else f'turn {r[29]}' if r[29] < 100 else f'{r[29] - 100} turns after the defence lasers fall'
            rows.append([u, img(f'two/{("raider", "operative")[side]}_{r[0]}.png', kind), N2[u], kind + (' (switched off)' if r[39] & 16 else ''),
                         r[6], r[8], r[10], r[11], r[13], r[16], r[17], r[32], r[3], r[2], carries or '-', arrives,
                         f'rows {r[30]}-{r[30] + r[37] - 1}, cols {r[31]}-{r[31] + r[38] - 1}'])
        return rows
    uhead = ['Code', 'Tile', 'Name', 'Type', 'AP', 'Con.', 'Wound', 'Morale', 'Armour', 'Skill', 'Strength', 'Stamina', 'Size', 'Value',
             'Carries (ammunition)', 'Arrives', 'Arrival area']
    raiders, operatives = all_units(0), all_units(1)
    assert len(raiders) + len(operatives) == 55
    nhum = [sum(1 for u in range(200, 255) if rec(B2, u)[18] == s and rec(B2, u)[0] == 0) for s in (0, 1)]
    divs = {(rec(B2, u)[0] == 0, rec(B2, u)[35], rec(B2, u)[36]) for u in range(200, 255)}
    assert divs == {(True, 2, 1), (False, 4, 255)}, divs

    # objects used in 2 Players but never in 1 Player
    def used(M):
        s = collections.defaultdict(set)
        for u in range(200, 255):
            r = rec(M, u)
            for k in (4, 19, 21, 23, 25, 27):
                if 146 <= r[k] <= 175:
                    s[r[k]].add(f'unit {u}')
        for i in range(4000):
            if 146 <= M[50000 + i] <= 175:
                s[M[50000 + i]].add('map')
        for k in range(200):
            if M[63900 + 5 * k]:
                s[M[63900 + 5 * k]].add('table')
        return s
    u1, u2 = used(A1), used(B2)
    newobj = [c for c in range(146, 176) if c in u2 and c not in u1]
    orows = []
    for c in newobj:
        carriers = sorted(x for x in u2[c] if x.startswith('unit'))
        carried_by = [int(x.split()[1]) for x in carriers if any(rec(B2, int(x.split()[1]))[k] == c for k in (19, 21, 23, 25, 27))]
        left_by = [int(x.split()[1]) for x in carriers if rec(B2, int(x.split()[1]))[4] == c]
        onfloor = [(B2[63901 + 5 * k], B2[63902 + 5 * k]) for k in range(200) if B2[63900 + 5 * k] == c]
        parts = []
        if carried_by:
            parts.append('carried by ' + ', '.join(N2[u].title() if N2.get(u) else str(u) for u in carried_by[:5]) + (f' and {len(carried_by) - 5} more' if len(carried_by) > 5 else ''))
        if left_by:
            parts.append(f'left by {len(left_by)} units when they die')
        if onfloor:
            parts.append(f'{len(onfloor)} lying about, from ({onfloor[0][0]},{onfloor[0][1]})')
        orows.append([ns['tile'](c), N1[c].replace('- ', '-'), '; '.join(parts)])

    terr = log_lines('two_terrain')[0]
    mapl = log_lines('two_map')
    mapsum = mapl[0] + '. ' + mapl[1]
    covn = f"{int(re.search(r'executed: (\d+)', grep('two_coverage', r'^distinct')).group(1)):,}"
    syms = log_lines('two_symbols')
    sym_head = syms[0] + '. ' + syms[1]

    # data blocks identical
    dl = [l for l in log_lines('two_data') if '| shift' in l]
    ident = []
    for l in dl:
        mm = re.match(r'(\d+) (\d+) (.*) \| shift (-?\d+) \| (\d+)/(\d+) equal', l)
        a, n, t, sh, eq, tot = mm.groups()
        if eq == tot and int(n) >= 30 and not any(w in t for w in ('Unused', 'AI ', 'Leftover bytes')) and int(sh) != -5200:
            ident.append(t)
    ident_s = ', '.join(sorted(ident, key=str.lower))

    # the new Raiders' shots and blows
    shot, blow = {}, {}
    for l in log_lines('two_new_raiders'):
        m = re.match(r'unit (\d+) .*panel chance \[(\d+)\] \(record: (\d+)\), aimed cost \[(\d+)\] \(record: (\d+)\); (\d+) of 20 shots did damage, largest (\d+)', l)
        if m:
            assert m[2] == m[3] and m[4] == m[5]
            shot[int(m[1])] = [m[2] + '%', m[4], m[6] + ' of 20', m[7]]
    for l in log_lines('two_new_melee'):
        m = re.match(r'unit (\d+) \((own record weapon|light sabre);.*largest (\d+)', l)
        if m:
            blow.setdefault(int(m[1]), []).append(m[3])
    frows = [[u, N2[u]] + shot.get(u, ['-'] * 4) + blow[u] for u in (220, 221, 222, 224, 225, 201)]
    assert len(shot) == 5 and all(len(b) == 2 for b in blow.values())

    # the miner droid (logs two_miner.txt and two_crates.txt)
    blows, walls = {}, {}
    for l in log_lines('two_miner'):
        m = re.match(r'(MINER|SERVO) DROID against (BILLY BRAGG|COMBAT DROID), holding (.+?): chance \[(\d+)\], .*?, (\d+) of 60 blows did damage, largest (\d+)', l)
        if m:
            blows[(m[1], m[2], m[3])] = (m[4], int(m[5]), int(m[6]))
        m = re.match(r'(MINER|SERVO) DROID holding (.+?) against terrain (\d+) \(toughness \d+\): destroyed (\d+) of 60 times', l)
        if m:
            walls[(m[1], m[2], int(m[3]))] = m[4]

    def blow_cell(who, target, what):
        chance, n, most = blows[(who, target, what)]
        return f'{n} of 60, up to {most}' if n else 'none of 60'
    mrows = [[('nothing' if w == 'nothing' else w), *[blow_cell(who, t, w) for who in ('MINER', 'SERVO') for t in ('BILLY BRAGG', 'COMBAT DROID')]]
             for w in ('nothing', 'LASER GUN', 'AUTO-RIFLE', 'LIGHT SABRE')]
    assert all(walls[('MINER', 'nothing', t)] == '0' for t in (42, 66)) and len(blows) == 16
    shots = []
    for l in log_lines('two_crates'):
        m = re.match(r'(.+?) between them: chance on the panel (\d+), (\d+) of 40 shots did damage', l)
        if m:
            shots.append([{'nothing': 'nothing'}.get(m[1], m[1] if m[1] == 'CRATES' else m[1] + ' (wreck)'), f'{m[3]} of 40'])
    assert dict(shots)['CRATES'] == '0 of 40' and len(shots) == 4
    heavy = [(o, B2[61950 + 16 * (o - 146) + 8]) for o in range(146, 175)]
    hands = [u for u in range(200, 255) if not rec(B2, u)[39] & 2]
    alone = [(N2[o].replace('- ', '-'), w) for o, w in heavy if [u for u in hands if w < 2 * rec(B2, u)[17]] == [235]]
    fetch = [int(re.search(r'in turn (\d+)', l).group(1)) for l in log_lines('two_crates') if l.startswith('from (')]
    assert [a for a, w in alone] == ['BLAST TORCH', 'SENTRY DROID', 'SERVO DROID', 'MINER DROID', 'COMBAT DROID', 'CRATES'] and len(fetch) == 6
    others = max(rec(B2, u)[17] for u in hands if u != 235)

    content = f"""
<div class="intro">The second tape, <i>Rebelstar - 2 Players</i>, compared with the 1 Player tape that the rest of this site documents. Generated by <code>tools/twopage.py</code>. The 2 Players tape was loaded into its own snapshot, compared with the 1 Player memory image by program (<code>tools/compare2p.py</code>, <code>tools/twodata.py</code>) and run in the simulator (<code>tools/drive2.py</code>, <code>tools/strategies/two_*.py</code>). Each statement says whether it was run in the game, with the log, or only read from the memory image. The 2 Players game has not been given a disassembly of its own; addresses in this page that are links are those of the 1 Player game; a plain number is an address in the 2 Players image when the text says so.</div>
<h2 id="summary">The short answer</h2>
<p>Both tapes hold the same game, built from the same source: a Raiders' side that lands on Moonbase Delta to destroy the ISAAC computer, an Operatives' side that defends it, and the same rules for movement, shooting, melee, objects and the end of the game. The 1 Player tape plays the Operatives with a computer player. The 2 Players tape has no computer player: the second person plays the Operatives by hand, and everything the computer needed has been cut out. The 2 Players tape also uses a larger set of objects, units and map details, and so explains why nine kinds of object in the 1 Player game are never used.</p>
{table(['', '1 Player', '2 Players'], [
    ['Who plays the Operatives', 'the computer (#LINK(AI)(the AI page))', 'a second person, by hand (log two_flow.txt)'],
    ['Difficulty level prompt', 'yes: 1 to 8, removes groups of units', 'none: the game starts straight on turn 1 of the Raiders'],
    ['Loader', 'BASIC loader, then <code>RANDOMIZE USR 24700</code> once and <code>RANDOMIZE USR 24900: GO TO 5</code> for each turn', 'BASIC loader, then <code>RANDOMIZE USR 25000: GO TO 30</code> for each turn'],
    ['Code block', '40,835 bytes at 24700', '40,535 bytes at 25000'],
    ['Units', f'{sum(c1.values())}: {sum(v for (s, t), v in c1.items() if s == 0)} Raiders, {sum(v for (s, t), v in c1.items() if s == 1)} Operatives', f'{sum(c2.values())}: {sum(v for (s, t), v in c2.items() if s == 0)} Raiders, {sum(v for (s, t), v in c2.items() if s == 1)} Operatives'],
    ['Raiders arriving later', '3', '8'],
    ['Operatives arriving later', '0', '6 (on turns 9 and 16)'],
    ['Opportunity fire', 'Raiders only', 'both sides (log two_oppfire.txt)'],
    ['Objects never used', '9 kinds', 'none of those 9'],
    ['Loading screen', 'same picture', 'same picture (6,912 bytes, identical)'],
])}
<h2 id="tape">The tapes</h2>
<p>The 2 Players zip also holds the 1 Player tape, and it is byte-identical to the one already documented (same MD5 sum). The two BASIC loaders differ in three lines: the CLEAR address (24999 instead of 24699), line 4 (which in the 2 Players loader only loads the code, with no start-up call), and the turn loop, which is line 30 (<code>RANDOMIZE USR 25000: GO TO 30</code>) instead of line 5. Both load the same screen with <code>LOAD ""SCREEN$</code>, and the two screens are identical.</p>
<h2 id="code">The code</h2>
<p>Each routine of the 1 Player disassembly was turned into a byte pattern with every address that points into the game left open, and the pattern was searched for in the 2 Players image (<code>tools/compare2p.py</code>, log two_routines.txt). {nf} of the {nr} routines were found, which is {int(nfb):,} of {int(nbytes):,} bytes ({pct} per cent of the code). A routine that is found is the same code in a different place. The relocation (2 Players address minus 1 Player address) is {html.escape(', '.join(reloc.split(': ', 1)[1].split(', ')[:3]).replace('1 routines', '1 routine'))}; a handful of short routines were moved by other amounts. In other words, almost everything after the computer player was moved down by 4,680 bytes, and the ending routines by 4,944.</p>
<p>The routines that were not found are these {len(notfound)}:</p>
{table(['Routine', 'Bytes', 'What it does in the 1 Player game'], nfrows)}
<p>Thirteen of them are the computer player. The other four are the start-up routine (the difficulty prompt), the turn loop, the routine that moves a unit and the snap shot routine. Read from the code, the differences in the last two are small. The move routine has three NOP bytes twice (at #R31124 and #R31144) where the 2 Players routine has a call to a new opportunity fire check (at 36684 in the 2 Players image), and the snap shot routine in the 1 Player game tests a 'computer is firing' flag (#R39974) that the 2 Players routine does not have. The turn loop clears an opportunity fire buffer for each side, not only for the Raiders, and plays both sides with the same routine that lets a person control units (#R30646 in the 1 Player game, at 25966 in the 2 Players image).</p>
<p>The data tables that were identical in the two games include: {html.escape(ident_s)}.</p>
<h3 id="removed">What the 2 Players tape removed</h3>
<ul>
<li>All of the computer player: its zone rectangles, the route table, the closeness table, the weights of the AI groups and the routines of #LINK(AI)(the AI page). None of its routines was found in the 2 Players image, and its tables (#R26527 to #R29690) have no counterpart there.</li>
<li>The difficulty level table (#R24785).</li>
<li>The sight flag of the terrain. In the 1 Player game byte 6 of a terrain record is 1 for the {sum(A1[62440 + 10 * c + 6] for c in range(146))} kinds of terrain that let a unit see through (floor and 30 others); in the 2 Players game it is 0 in all 146 records ({html.escape(terr)}). Only the computer's sight routine ever read it.</li>
<li>The names of the droid types: the message that names the android reads SERVO DROID, and the master droid reads MINER DROID. These two and the two difficulty prompts are the only messages that differ in a table of 123 messages (see below).</li>
</ul>
<h2 id="flow">How a turn plays</h2>
<p>Tested (logs two_flow.txt and recheck3.txt): the game starts on the Raiders' turn 1 (the panel says THE RAIDERS for about a second before the cursor panel appears). Ending a turn (K to finish with a unit, then 0) hands over to the Operatives (the panel says THE OPERA-TIVES, still turn 1), and ending that turn starts turn 2 with the Raiders again. The turn number goes up when the Raiders start, as in the 1 Player game, and a side can only select its own units: pressing S on an Operative in the Raiders' turn selected nothing. {gl('two_flow', r'^after each press')}.</p>
<p>The routine that adds reinforcements for the Raiders when all three defence lasers are down is the same as in the 1 Player game (byte for byte apart from addresses). The routine that puts arrivals on the map runs at the start of each side's turn, so that the Operatives' arrivals work in the same way.</p>
<h2 id="opp">Opportunity fire for both sides</h2>
<p>In the 1 Player game only the Raiders set opportunity fire, and their buffer is at #R46100 (the buffers are at 45600 + 500 x (side + 1), so the 500 bytes at #R45600 are never used). In the 2 Players game both sides do. Tested (log two_oppfire.txt): an Operative with a laser gun set opportunity fire along a row with U in fire mode, and a Raider walked along the row in the next turn; and the other way round. Each side's buffer held the cells of the line ({gl('two_oppfire', r'setter side 1')}). In five of five runs with the line set, two shots were fired at the walker (damage in some of them), and with no line none were fired. Note that the buffers are the other way round: in the 2 Players game the Raiders' buffer is at 45600 and the Operatives' at 46100, while in the 1 Player game the Raiders' buffer is at 46100. The Operatives' buffer is only cleared at the start of their turn, so in the Raiders' first turn it still holds bytes from the tape, and a Raider stepping into one of the cells they name hangs the game (log two_junkbuf.txt; see #LINK(Bugs#twojunk)(the bugs page)).</p>
<h2 id="units">The units</h2>
<p>How many of each kind there are is shown here; #LINK(Two#allunits)(All the units), further down, lists every one.</p>
{table(['Side', 'Kind', '1 Player', '2 Players'], urows)}
<p>The two games have the same 17 Raiders at the start, in the same arrival areas (landing zones in the lower left, the upper left and the lower middle) and with the same figures, and the same three Raider reinforcements; six of the original Raiders (Leeder Krenon, Kurt Levine, Topper Henley, Obiwan Kenobi, Jasper Prune and Nelson Smith) carry extra objects, listed on #LINK(TwoDiff#raiders)(the two player differences page). Five Raider reinforcements are new: units 220 to 222 and 224 and 225, humans who land in the lower middle area after the lasers fall. The Operatives are completely different: the 35 computer-controlled droids become 30 units, 18 of them humans with first names, who start spread over six large areas. The stats of the droid kinds that remain:</p>
{table(['Kind', '1 Player', '2 Players'], srows)}
<p>The android is renamed SERVO DROID with 40 constitution instead of 36 and 18 action points; the master droid is renamed MINER DROID with 170 constitution instead of 120, 12 action points instead of 10, and armour 5 instead of 8. The sentry droids, patrol droids and combat droids keep their figures. The record of the PISTOL (object 149) was rewritten for human hands: in the 1 Player game it weighs 30, has a base accuracy of 55 and a snap rate of 40, while in the 2 Players game it weighs 1, has a base accuracy of 8 plus 2 per point of weapon skill, uses fire damage row 5 and loses one point of damage per 40 units of distance (see #LINK(Objects)(the objects page)); it is the only object whose record differs.</p>
<p>The changed records behave as they read. Tested in melee (log two_droid_fight.txt, 40 LIGHT SABRE blows at each): the largest damage to a servo droid (armour 0) was 28 and to a miner droid (armour 5) 23, which are the most that two rolls of 0 to 14 less the armour allow. Tested at the next cell (log two_pistol_max.txt, 300 aimed shots): the PISTOL did up to 35 points of damage, more than the 32 that its row in the 1 Player game allows.</p>
<h3 id="newraiders">The new Raiders in action</h3>
<p>The five new Raiders fight like the original ones. Each was tested on its own (logs two_new_raiders.txt and two_new_melee.txt): 20 aimed shots with its LASER GUN at an Operative four cells away, then 40 blows with bare hands and 40 with a LIGHT SABRE at an Operative in the next cell. The chance to hit and the cost on the panel always agreed with the records. Leon Trotsky, an original Raider, struck the same blows for comparison:</p>
{table(['Unit', 'Name', 'Chance (aimed)', 'Cost', 'Shots that did damage', 'Most damage by a shot', 'Most damage, bare hands', 'Most damage, LIGHT SABRE'], frows)}
<p>Other weapons were tried too. Units 220 and 225 and Leon Trotsky each fired 20 aimed shots with the LASER PISTOL, PISTOL, AUTO-RIFLE and PHOTON (log two_new_weapons.txt): the chances and costs agreed with the records in all 12 cases, and no shot did more damage than two rolls of 0 to the base damage allow. Used as clubs by Leon and unit 220, 60 blows each, the guns did at most 6 to 9 points of damage. How often a blow landed varied a good deal from unit to unit, from 4 to 32 of the 60, and the reason was not found.</p>
<p>Four of the Operatives' droids (units 223, 226, 239 and 245) start switched off (bit 4 of byte 39), and none do in the 1 Player game (log two_names.txt). Only a DROID KEY changes that. No unit carries one; the only one lies on the map at (19,32). The other droids can be selected by hand (log two_droids.txt).</p>
<p>Two slips in the unit tables (read from the data; the first was also confirmed by putting the cursor on the unit, log two_names.txt): unit 223 is a sentry droid with a laser head but carries the name RATFACE FLANIGAN, and units 237 and 254 both use the name ERIC.</p>
<h3 id="names">Ten unused names in the 1 Player game</h3>
<p>The 1 Player message table has ten names that no unit uses: NED NARKEY, ZAC DOLITTLE, LUKE SOLO, RATFACE FLANIGAN, BASIL MCNEE, SHONA SPARK, DICK TURVEY, CRIMSON PLUCK, STIKE VOMIT and SID VICIOUS (messages 100 to 109). All ten belong to units of the 2 Players game. The 2 Players table adds thirteen more messages (110 to 122), the first names TIM to ERIC, which replace the two difficulty prompts in slots 110 and 111.</p>
<h2 id="miner">What the miner droid is for</h2>
<p>There is one miner droid, unit 235. It cannot shoot, and it cannot hurt anything with its bare hands. It is a carrier: the only unit that can move CRATES, and CRATES are the only objects that stop a shot.</p>
<h3 id="minerfire">It cannot shoot</h3>
<p>Its weapon skill is 255, and the routine that enters fire mode returns at once for a unit with that value (#R39196 in the 1 Player game; the routine is the same). Tested (log two_miner.txt): with each of six loaded weapons in use, F did nothing. A servo droid (unit 241, weapon skill 0) with the same weapons entered fire mode every time. As opportunity fire is set in fire mode, the miner droid cannot do that either. The same check is in the 1 Player game, where no unit has a weapon skill of 255.</p>
<h3 id="minermelee">It can only fight with something in its hands</h3>
<p>Unarmed, it uses row 9 of the damage table, which is 0 against humans, droids and terrain. It may still attack, for 2 action points a blow, but nothing happens. But the droid is allowed to pick things up and to change the object in use (bits 1 and 2 of its flags are clear), and an object that can be used in melee gives it that object's damage, like any other unit. Its chance to hit is almost the same as that of a servo droid, because 255 counts as -1 in the 8-bit sum: 18 against 20 unarmed. Blows that did damage, and the most damage by one, in 60 blows at a Raider with its armour set to 0:</p>
{table(['Holding', 'Miner droid at a human', 'Miner droid at a combat droid', 'Servo droid at a human', 'Servo droid at a combat droid'], mrows)}
<p>Against a defence laser its bare hands failed 60 times out of 60, and a LIGHT SABRE destroyed it {walls[('MINER', 'LIGHT SABRE', 42)]} times. The droid starts with nothing. The AUTO-RIFLES are behind doors that it cannot open without a KEY, and no LIGHT SABRE lies on the map at the start: only Raiders carry them.</p>
<h3 id="minercarry">It can lift what nobody else can</h3>
<p>A unit can pick up an object if the weight it carries stays below twice its strength (see #LINK(Objects#carrying)(the objects page)). The miner droid's strength is 120; the next strongest units that can pick things up have {others}. So of the {len(hands)} units that can, it alone can lift {', '.join(f'{a} ({w})' for a, w in alone[:-1])} and {alone[-1][0]} ({alone[-1][1]}); the figures are the weights, and all but the first and the last are wrecks. Tested (log two_crates.txt): it picked up CRATES and all four kinds of wreck, while Obiwan Kenobi, Tim and a servo droid were refused the CRATES. It can hold four CRATES at once. With two it still walks at the normal cost, and with three or four it is burdened and every step costs double. Only one lot of CRATES fits in a cell (bulk 20).</p>
<h3 id="crates">CRATES stop shots</h3>
<p>In fire mode every other object is drawn blank, so shots pass over it, but CRATES keep their picture (see #LINK(Graphics#fire)(the graphics page)). Tested (log two_crates.txt): Billy Bragg fired 40 aimed shots at an Operative four cells away in a row, with different things half way between them:</p>
{table(['Between them', 'Shots that did damage'], shots)}
<p>The CRATES were still there after every shot. They are cover and not a wall: a unit can climb over them, for 8 action points instead of 2. In the 1 Player game there are no CRATES, so this never shows.</p>
<p>Seven lots of CRATES stand in rows 32 and 33, columns 33 to 37, in the part of the base where the miner droid starts. Tested from six starting cells, walking by the shortest way while nobody else moved: it picked up its first CRATES between turn {min(fetch)} and turn {max(fetch)}.</p>
<h3 id="minerother">Other things it does</h3>
<ul>
<li>It blocks corridors. Two units can pass through each other only if their sizes add up to less than 21, and its size is 20, so nothing can. Tested: Crimson Pluck and a patrol droid were both stopped by it in a corridor one cell wide, and both passed a servo droid.</li>
<li>It can use the KEY and the DROID KEY. Tested with each put in its hands: it opened a security door for 3 action points and switched on a sentry droid for 2.</li>
<li>What it carries stays behind when it dies. Tested: it left its wreck, an AUTO-RIFLE and a KEY, while a sentry droid given the same two things left only its wreck.</li>
</ul>
<h2 id="allunits">All the units</h2>
<p>The {len(raiders) + len(operatives)} units of the 2 Players game, as they are when the tape has loaded. #LINK(Units)(The units page) explains the figures and lists the units of the 1 Player game in the same way. AP = maximum action points, Con. = maximum constitution, Wound = the constitution below which the unit is wounded. The stamina divisors are left out because they depend only on the type: 2 for cost and 1 for recovery for every human, 4 and 255 for every droid. The weapon skill of 255 of unit 235 means that it cannot fire: see #LINK(Two#miner)(what the miner droid is for).</p>
<h3 id="allraiders">The Raiders: {nhum[0]} humans and {len(raiders) - nhum[0]} combat droids</h3>
{table(uhead, raiders, 'data wide')}
<h3 id="alloperatives">The Operatives: {nhum[1]} humans and {len(operatives) - nhum[1]} droids</h3>
<p>'Switched off' marks the droids that need a DROID KEY before they can be used.</p>
{table(uhead, operatives, 'data wide')}
<h2 id="arrivals">Reinforcements</h2>
<p>Tested (log two_arrivals.txt, with the defence lasers standing and then with all three set to floor at the start):</p>
<ul>
<li>With the lasers standing, nothing arrives until the Operatives' own reinforcements: units 249 to 251 (DICK, JOHN, MIKE) come onto the map at the start of the Operatives' turn 9, and units 252 to 254 (SAL, JANE, ERIC) at the start of their turn 16, in an area of the lower left (rows 34 to 48, columns 0 to 8) next to where the Raiders land.</li>
<li>With the lasers down at the start, the Raiders' arrivals are two turns after the lasers fall (units 210 and 211, as in the 1 Player game), four turns (unit 215, as in the 1 Player game), five turns (units 220 to 222: new) and nine turns (units 224 and 225: new). In the log these show as turns 3, 5, 6 and 10.</li>
</ul>
<h2 id="objects">Objects</h2>
<p>The 1 Player game never uses nine kinds of object (#LINK(Trivia#neverused)(the trivia page)). All nine appear in the 2 Players game (counting the objects on the map, in the object table, carried by units and left by dead units):</p>
{table(['', 'Object', 'Where in the 2 Players game'], orows)}
<p>So the DROID PROBE is carried by Crimson Pluck, and the three Operatives FRED, BURT and SMITHY carry a KEY each. The armoury rows at (18,35) to (19,39) hold AUTO-RIFLES, RIFLE CLIPS, PISTOL CLIPS and LASER PACK-2s, with a second pile of the same at (33,39) to (34,40); CRATES stand in a block at (32,33) to (33,37), and stop shots (see #LINK(Two#crates)(above)). Counted from the object table, {sum(1 for k in range(200) if B2[63900 + 5 * k])} objects lie about at the start against {sum(1 for k in range(200) if A1[63900 + 5 * k])} in the 1 Player game. The 2 Players game also has a second DEAD BODY: the Operatives' humans leave the green one (code 174) when they die, and the Raiders' the red one (code 155) (read from byte 4 of the records; see log two_key.txt).</p>
<p>Tested (log two_key.txt): Fred (unit 231) holding the KEY moved into a closed security door (map code 67) and the door became an open door (code 140), for 4 action points; without the KEY the same move was a melee attack on the door for 3 action points and the door stayed. A Raider holding the DROID KEY who moved into the switched-off patrol droid 226 switched it on (flags 00011111 to 00001111), and moved into the active sentry droid 238 and switched it off, each for 4 action points. In the 1 Player game these two keys can never be used; here the security doors can be opened and the droids switched off and on as the code intends (see #LINK(Bugs#droidkey)(the bugs page)).</p>
<h2 id="map">The map</h2>
<p>The map has the same size and layout; {html.escape(mapsum)} (log two_map.txt). The red squares in the picture mark the cells that differ, drawn with the 2 Players game's own tile routine:</p>
<p>{img('two_diff.png', 'The 2 Players map with the cells that differ from the 1 Player map marked', 'map')}</p>
<p>The changes are local. In several rooms the droid bays, chairs and desks of the 1 Player game give way to beds, lockers and walls, and security doors and sliding doors have been added or moved (for example (9,44) is a security door in the 2 Players game and floor in the 1 Player game, and (12,32) is a sliding door where there was a wall). The armoury of rifles, clips and crates appears at rows 18 to 19 and 32 to 34. A number of coffee tokens have moved, and objects have been put on the map where the 1 Player game had floor. Counting the spaces closed off by walls and doors (log two_rooms.txt, made by <code>tools/rooms2.py</code> from the map and the object table; 22 spaces of 6 cells or more, two of them the outdoors and the corridors), the rooms that hold something that names them are: a medical room (rows 5 to 7, columns 69 to 73: two MEDI-BEDs, a DESK and a COFFEE TOKEN); two bedrooms of six BEDs each (rows 15 to 19, columns 45 to 48 and 55 to 58); an armoury (rows 18 to 19, columns 35 to 39: five AUTO-RIFLEs, seven RIFLE CLIPs, three PISTOL CLIPs and a LASER PACK-2); a room with the DROID KEY, two DESKs, three CHAIRs and a COFFEE TOKEN (rows 16 to 19, columns 31 to 33); a canteen-like room with a TABLE, three CHAIRs and a COFFEE TOKEN (rows 17 to 19, columns 50 to 53); a room of 18 CHAIRS (rows 21 to 25, columns 29 to 34); a garden of GRASS, FLOWERs and a FOUNTAIN (rows 15 to 27, columns 60 to 72); and several offices with DESKs and CHAIRs (for example rows 8 to 11, columns 45 to 50, and rows 10 to 15, columns 35 to 41). The remaining rooms are empty of furniture and objects, so nothing in the data says what they are for.</p>
<p>31 of the 146 terrain records differ in byte 6 only (the sight flag, see above), one object record differs (the pistol), and {sum(1 for i in range(768) if A1[54000 + i] != B2[54000 + i])} bytes of the tile graphic table, 30 bytes of the fire-mode tile table and 161 bytes of the tile graphics differ: these are the tiles of the unit codes 220 to 254, which are different kinds of unit in the two games.</p>
<h2 id="end">The end of the game</h2>
<p>Tested (log two_endgame.txt, with the end-of-turn check at 25058 in the 2 Players image): the rules are those of the 1 Player game. The Raiders lose at turn 80 even if the computer was destroyed on that turn; they win if the ISAAC computer at (13,38) is gone at the end of a turn before that; they lose if no Raider is on the map; and nothing happens if no Operative is on the map. So the turn 80 bug (#LINK(Bugs#turn80)(the bugs page)) is in both games.</p>
<h2 id="leftovers">Leftovers in the 2 Players tape</h2>
<p><b>A symbol table.</b> From 44474 to 46599 the 2 Players image still holds part of the symbol table of the author's assembler: 194 of Julian Gollop's own labels, each with its value (log two_symbols.txt). Their values belong to an older build of this game; each has been matched with its place in both finished games on #LINK(Labels)(the page of his own names). The 1 Player tape has no such table.</p>
<p><b>The end of an older build.</b> From 40861 to 44473, just before the table, the image holds the end of the program as it was when that table was made: the object display and inventory code, message table B with its last texts, opportunity fire, the probes, the unit details and the coffee, all without sound effects (log two_oldbuild.txt; see #LINK(Labels#older)(the same page)). Nothing calls it: in a play session in which {covn} distinct instruction addresses were executed (log two_coverage.txt) none was between 41000 and 44600, while the live copies at 31872 and up were run. The 1 Player tape has no such copy.</p>
"""
    return page('Two', 'The 2 Players tape', 'pages/two.html', content)
