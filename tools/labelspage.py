"""The 'Gollop's own names' page (sources/rebelstar-labels.ref). Called from tools/pages.py. The labels, their addresses and what stands there come from tools/twosyms.py and its logs
(two_symbols.txt, two_oldbuild.txt); only the column 'Probably short for' (READ) is written by hand."""
import re, html
import twosyms

READ = {
    'UNITS': 'units', 'OBJECT': 'objects', 'TERAIN': 'terrain', 'LOCOBJ': 'location of objects', 'MAP': 'map', 'CHARS': 'the ROM\'s own name for this system variable',
    'NAMDAT': 'name data', 'QQ_OBJ': 'the objects\' part of the table', 'QQ_CHR': 'the characters\' part of the table', 'PUTDAT': 'data for putting units on the map', 'MDATA2': 'message data 2',
    'B_ATTR': 'border attribute', 'P_DATA': 'print data', 'FPRINT': 'fast print, or font print', 'PR_LOO': 'print loop', 'B_DATA': 'border data', 'BP_L1': 'border print, loop 1', 'BP_L2': 'border print, loop 2',
    'LOO_1': 'loop 1', 'OUTL': 'outer loop', 'INL': 'inner loop', 'P2SCRN': 'print to screen, or the second routine that prints the screen', 'OUTL2': 'outer loop 2', 'INL2': 'inner loop 2',
    'C1_DAT': 'cursor 1 data', 'K_STAT': 'key state', 'CURDAT': 'cursor data', 'CURTEM': 'cursor, temporary', 'COUNT': 'count', 'CURTYP': 'cursor type', 'CURLOO': 'cursor loop', 'CONT13': 'continue 13',
    'UNDO': 'undo (the cursor)', 'BAKKY': 'back', 'P_CURS': 'print cursor', 'UNPRIN': 'unprint', 'PRE_K': 'press key', 'KS_CHK': 'key state check', 'PRESSD': 'pressed', 'QUARK': '-', 'LOO_6': 'loop 6', 'NOGGY': '-',
    'LOO_4': 'loop 4', 'LR_SCR': 'left/right scroll', 'REPRIN': 'reprint', 'NORMAL': 'normal', 'NOT_SC': 'not scrolled', 'LOO_11': 'loop 11', 'UP2': 'up 2',
    'RIGHT': 'right', 'LEFT': 'left', 'UP': 'up', 'DOWN': 'down', 'NOT_R': 'not right', 'NOT_L': 'not left', 'NOT_U': 'not up', 'NOT_D': 'not down', 'NOT_UR': 'not up and right', 'NOT_UL': 'not up and left',
    'NOT_DL': 'not down and left', 'NO_RSC': 'no right scroll', 'NO_LSC': 'no left scroll', 'NO_USC': 'no up scroll', 'NO_DSC': 'no down scroll',
    'CHR_DO': 'do a character', 'OBJ_DO': 'do an object', 'NOT_OB': 'not an object', 'MESPOS': 'message position', 'MESLEN': 'message length', 'MPRINT': 'message print', 'CONT7': 'continue 7', 'LOO_7': 'loop 7',
    'NONEW': 'no new line', 'LOOBAK': 'loop back'}
GROUPS = [('Tables', ('UNITS', 'OBJECT', 'TERAIN', 'LOCOBJ', 'MAP', 'NAMDAT', 'QQ_OBJ', 'QQ_CHR', 'PUTDAT', 'MDATA2', 'P_DATA', 'B_DATA', 'C1_DAT', 'CHARS')),
          ('Printing and drawing', ('FPRINT', 'PR_LOO', 'B_ATTR', 'BP_L1', 'BP_L2', 'LOO_1', 'OUTL', 'INL', 'P2SCRN', 'OUTL2', 'INL2')),
          ('The cursor', ('CURLOO', 'UNDO', 'CONT13', 'BAKKY', 'P_CURS', 'UNPRIN', 'UP2', 'CURDAT', 'CURTEM', 'COUNT', 'CURTYP')),
          ('Moving the cursor and scrolling', ('PRE_K', 'NOT_R', 'NOT_L', 'NOT_U', 'NOT_D', 'NOT_UR', 'NOT_UL', 'NOT_DL', 'RIGHT', 'NO_RSC', 'LEFT', 'NO_LSC', 'UP', 'NO_USC', 'DOWN', 'NO_DSC', 'LR_SCR', 'REPRIN', 'NORMAL', 'NOT_SC', 'LOO_11')),
          ('Showing what is under the cursor', ('K_STAT', 'KS_CHK', 'PRESSD', 'QUARK', 'LOO_6', 'NOGGY', 'LOO_4', 'CHR_DO', 'NOT_OB', 'OBJ_DO')),
          ('Printing messages', ('MPRINT', 'CONT7', 'LOO_7', 'NONEW', 'LOOBAK', 'MESPOS', 'MESLEN'))]


def build(ns):
    table, page, log_lines, grep = (ns[k] for k in ('table', 'page', 'log_lines', 'grep'))
    esc = lambda s: html.escape(s, quote=False)
    pl = {n: (v, p, q) for n, v, p, q in twosyms.place()}
    blk = twosyms.listing()
    word = twosyms.word

    named = [n for _, g in GROUPS for n in g]
    others = [n for n in pl if not re.match(r'[MR]\d+$', n)]
    assert sorted(named) == sorted(others) == sorted(READ)

    def what(n):
        v, p, q = pl[n]
        if n == 'CHARS':
            return 'Address of the character set, less 256'
        b = blk[p]
        if p == b[0]:
            return b[1]
        c = b[3]
        c = re.sub(r'^(Map code \d+): message \d+ \((.*)\)$', r'\1, \2', c)
        if c.count('(') > c.count(')'):                # a comment that runs on to the next line of the listing
            c = c[:c.rindex(' (')]
        return f'{b[1]}: {c[0].lower() + c[1:] if c[1:2].islower() else c}'
    secs = []
    for title, g in GROUPS:
        rows = []
        for n in g:
            v, p, q = pl[n]
            rows.append([f'<code>{n}</code>', READ[n], what(n), f'#R{p}' if p in blk else p, f'<code>{q}</code>', f'<code>{v}</code>'])
        secs.append(f'<h3>{title}</h3>\n' + table(['Label', 'Probably short for', 'What stands there', '1 Player', '2 Players', 'Value in the table'], rows))

    head = log_lines('two_symbols')
    total = int(re.search(r'table: (\d+),', head[0]).group(1))
    nm, nr, no = (int(x) for x in re.search(r'M<n>: (\d+) .*R<n>: (\d+) .*other labels: (\d+)', head[1]).groups())
    good, wrong, up, top = (int(x) for x in re.search(r'tree: (\d+) pointers .* alphabet, (\d+) to one .*; (\d+) lead beyond \d+, up to (\d+)', grep('two_symbols', '^tree')).groups())
    assert wrong == 0 and 'True' in grep('two_symbols', '^every record')
    nprog, hit, shift, shift2, hit2 = (int(x) for x in re.search(r'of the (\d+) of them .*: (\d+) with the shift (\d+); the next best shift \((\d+)\) gives (\d+)', grep('two_symbols', '^of the')).groups())
    order = re.search(r'each of the (\d+) labels .*: (\w+)$', grep('two_symbols', '^order'))
    assert order.group(2) == 'True' and grep('two_symbols', r'^M labels: ').count(f'{{2917: {nm}}}') == 1
    lost_n = sum(l.startswith('lost record') for l in head)
    size = (twosyms.END - 44478) / total
    more = round((top - twosyms.END) / size)
    only2 = re.search(r'\((\d+)\): (.*)', grep('two_symbols', '^M labels whose')).groups()

    # the older build
    ob = log_lines('two_oldbuild')
    cnt = [[int(x) for x in re.search(r'^(\d+) of the (\d+) instructions .* has (\d+), with (\d+) calls', l).groups()] for l in ob if re.match(r'^\d+ of the \d+ instructions', l)]
    one, two = cnt[0::2], cnt[1::2]
    assert one == two
    same, old, new, sounds = (sum(x[k] for x in one) for k in range(4))
    seen = [eval(l.rsplit(': ', 1)[1]) for l in ob if 'calls of the sound routine' in l]
    calls1 = seen[0] + seen[2]
    assert len(calls1) == sounds
    crows = []
    for a in calls1:
        b = blk[a]
        prev = max(x for x in blk if x < a)
        crows.append([f'#R{a}', b[1], blk[prev][3]])
    grow = [re.match(r'longer: (\d+) \((\d+)\) to (\d+) \((\d+)\): ([+-]\d+) bytes', l).groups() for l in ob if l.startswith('longer:')]
    gsum = sum(int(g[4]) for g in grow)
    grows = [[f'#R{g[1]} to #R{g[3]}', f'<code>{g[0]}</code> to <code>{g[2]}</code>', g[4].replace('-', '&minus;')] for g in grow]
    i = ob.index('## the end of the older build')
    j = ob.index('## the same place in the finished 2 Players game')
    draft = [l.split(' ', 1) for l in ob[i + 1:j]]
    k = ob.index('', j)
    stub = [l.split(' ', 1) for l in ob[j + 1:k]]
    ex = {40400: 'set the target cell from the cursor', 40283: 'the target cell: row', 40284: 'the target cell: column', 31790: 'column where the line starts', 31792: 'row where the line starts', 31794: 'column where the line ends',
          31796: 'row where the line ends', 31798: 'current column', 31800: 'current row', 30537: 'into the middle of the unit selection routine', 44432: 'its own address', 44453: 'its own address', 44438: 'the next instruction'}
    n1 = {40400: 35921, 40283: 35804, 40284: 35805, 31790: 32112, 31792: 32114, 31794: 32116, 31796: 32118, 31798: 32120, 31800: 32122}
    drows = []
    for a, op in draft:
        x = [int(y) for y in re.findall(r'\d{5}', op)]
        drows.append([f'<code>{a}</code>', f'<code>{op}</code>', (ex[x[0]][0].upper() + ex[x[0]][1:] + (f' (#R{n1[x[0]]} in the 1 Player game)' if x[0] in n1 else '')) if x else ''])
    scrap = [eval(grep('two_oldbuild', f'^{a} on').split(': ', 1)[1]) for a in (48821, 25105)]
    assert 'True; the byte before' in grep('two_oldbuild', '^the same instructions')

    msg = f"""{table(['Labels', 'What they are', 'Values in the table', '1 Player', '2 Players'], [
        [f'<code>M29</code> to <code>M122</code>', 'Messages 29 to 122 of table A: names of terrain, objects and units, and the side panel texts', f'{pl["M29"][0]} to {pl["M122"][0]}', f'#R{pl["M29"][1]} on', f'{pl["M29"][2]} to {pl["M122"][2]}'],
        [f'<code>R0</code> to <code>R25</code>', 'Messages 0 to 25 of table B: what the game says to the player', f'{pl["R0"][0]} to {pl["R25"][0]}', f'#R{pl["R0"][1]} on', f'{pl["R0"][2]} to {pl["R25"][2]}']])}"""

    content = f"""
<div class="intro">{total} of the names Julian Gollop gave to routines, loops, variables and tables, recovered from a leftover on the 2 Players tape, and what each of them stands for. The same leftover holds part of an older build of the game, from before it had its sound effects.</div>

<h2 id="short">In short</h2>
<ul>
<li>When the 2 Players game was saved, part of the memory between its tables and its unit records still held the output of the assembler: the end of an older build of the program, and straight after it the assembler's symbol table.</li>
<li>Every one of the {total} labels left in the table can be placed. They name things in the finished 2 Players game, and all but {only2[0]} of them in the 1 Player game too.</li>
<li>They cover the tables, the drawing, cursor and message routines, and the texts. The labels of the computer player, the combat routines and the turn loop are not among them.</li>
<li>In the listing of this site the labels are shown in square brackets, for example [PR_LOO] at #R33560, or in the description of the routine or table they name.</li>
</ul>

<h2 id="names">The names</h2>
<p>The addresses are worked out by <code>tools/twosyms.py</code>; how, and how it was checked, is <a href="#how">below</a>. The column 'Probably short for' is a reading of the name in the light of what the code does, no more. No label is longer than six letters, because the assembler kept only six: <code>UNPRIN</code> and <code>REPRIN</code> were probably longer in the source.</p>
{chr(10).join(secs)}
<h3>Texts</h3>
{msg}
<p>The texts of {only2[0]} of the <code>M</code> labels are only in the 2 Players game: {esc(only2[1].replace('=', ' ').replace('/', ' '))}.</p>
<p>Some things the names show:</p>
<ul>
<li>He called a unit a character: <code>QQ_CHR</code> is where the names of the units begin and <code>CHR_DO</code> shows the unit under the cursor.</li>
<li>Loops and places to jump to were numbered: <code>LOO_1</code>, <code>LOO_4</code>, <code>LOO_6</code>, <code>LOO_7</code>, <code>LOO_11</code>, <code>CONT7</code>, <code>CONT13</code>. The numbers in between are not in the surviving part.</li>
<li><code>QUARK</code> and <code>NOGGY</code> do not seem to stand for anything. Nothing in the finished game jumps to <code>NOGGY</code>.</li>
<li><code>MDATA2</code> implies a first table of messages with a similar name; its own label is lost.</li>
</ul>

<h2 id="how">How the table was read</h2>
<p>The table runs from {twosyms.FIRST} to {twosyms.END - 1} in the 2 Players image. Each record holds two pointers, a byte that is always 1, the name with bit 7 set on its last letter, and the value. The pointers lead to the names of two other records, one earlier and one later in the alphabet, so the table is a binary tree. That is how the manual of HiSoft's GENS3 assembler for the Spectrum describes its symbol table (section 2.4): a binary tree with two pointers a record, 8 to 13 bytes each, only six letters of a name kept, and names entered in the order in which they first appear. The records here are 8 to 13 bytes long, so the assembler was probably GENS3 or a relative of it.</p>
<p>Checks (log two_symbols.txt):</p>
<ul>
<li><b>The tree.</b> {good} pointers lead to another surviving record, and every one of them leads to the correct side of the alphabet.</li>
<li><b>The place.</b> Of the {nprog} labels for code and variables, {hit} fall on an address that some instruction of the 1 Player game names, if {shift:,} is taken from their values. The next best number gives {hit2}. The other two are <code>C1_DAT</code>, which is named in a table, and <code>NOGGY</code>.</li>
<li><b>The sense.</b> <code>UP</code>, <code>DOWN</code>, <code>LEFT</code> and <code>RIGHT</code> fall on the four routines that move the cursor that way (#R34440, #R34471, #R34404 and #R34368), and each of the seven labels from <code>NOT_R</code> to <code>NOT_DL</code> on the place where the program goes on if the key for that direction is not pressed (#R34209).</li>
<li><b>The order.</b> Reading the 1 Player listing from the screen variables to the end of the messages, and noting each of {order.group(1)} labels where it is first defined or used, gives the order of the table without one exception.</li>
<li><b>The texts.</b> All {nm} <code>M</code> labels lie 2,917 bytes below the message of the same number in the 2 Players game, and the <code>R</code> labels are the first {nr} entries of the older build's own message table.</li>
<li><b>The name table.</b> <code>QQ_OBJ</code> is 146 bytes after <code>NAMDAT</code> and <code>QQ_CHR</code> 200 bytes: 146 is the first object code and 200 the first unit code.</li>
</ul>
<p><b>What is lost.</b> The end of the program has been written over the beginning of the table, up to the pointers of <code>M29</code>. At the other end the unit records begin where the next record would have been, and {up} pointers lead further on, up to {top}. At the average length of a record that is room for roughly {more} more labels. The first five of them were <code>R26</code> to <code>R30</code>: the pointers of <code>R25</code> and <code>R3</code> lead to two records exactly four such records apart. Of the others only the place in the alphabet is known (the log lists them).</p>

<h2 id="older">The older build</h2>
<p>From {twosyms.OLD} to {twosyms.FIRST - 1} the 2 Players image holds the end of the program as it was when that table was made, still at the address it was assembled for. It was compared instruction by instruction with both finished games (log two_oldbuild.txt). It is not a second copy but an earlier version: {same:,} of its {old:,} instructions are in the finished games in the same order, and the rest show what was changed afterwards.</p>
<ul>
<li><b>There were no sound effects.</b> The finished games call the sound routine {sounds} times in this part of the program; the older build calls it nowhere.</li>
<li><b>Coffee took a pause.</b> Where the finished games play the sound of drinking (#R42454), the older build waits: 255 times round a loop with four calls of the pause routine.</li>
<li><b>The offer of coffee</b> (#R42321) did not redraw the map window first, and the display of a unit's details did not wait for the key that closes it to be let go (#R42308).</li>
<li><b>One jump had to be made longer</b> (#R41852, <code>JR</code> to <code>JP</code>), because the added calls moved its target out of reach.</li>
<li>All 47 lengths in message table B and the five texts that can be compared are the same.</li>
</ul>
<p>The {sounds} calls that were added:</p>
{table(['At', 'Routine', 'Sound'], crows)}
<p>The surviving part also calls routines and uses variables in the first half of the program, which is lost. Their addresses then and now show how much was added between them. In all, the first half is {gsum} bytes longer in the finished 2 Players game:</p>
{table(['Between (1 Player addresses)', '2 Players addresses', 'Bytes added'], grows)}
<p>As far as these addresses show, the two halves lay one after the other in the older build. In the finished games most of the second half stands inside the first, before the combat routines, and the texts of table A and the name and picture tables come after both.</p>

<h2 id="draft">The unfinished routine</h2>
<p>Both finished games hold 16 bytes of code that nothing uses (#R42467). The older build has the same instructions and then goes on for longer:</p>
{table(['Address', 'Instruction', 'What it refers to'], drows)}
<p>It breaks off there, in the middle, where the surviving part of the symbol table begins. The part from 44438 on clears the variables that hold the start and the end of a line, and starts the line at the target cell. Two finished routines begin in the same way: the one that sets opportunity fire (#R41132) and the one with which the computer's Operatives look for Raiders (#R27111). So it looks like the beginning of one more routine that follows a line across the map. Opportunity fire is already complete in the older build, so it may have been the first attempt at the computer player's sight, but that is a guess. Two of its instructions store HL at their own address, as if the variable had not been given a place yet.</p>
<p>In the finished games the routine has been cut down to a single <code>RET</code>: <code>{'; '.join(o for a, o in stub)}</code>.</p>

<h2 id="scrap">A scrap of a third version</h2>
<p>In both images 20 bytes of code stand at 48820, after the unit records (#R48800). They are part of the routine that works out stamina at the start of a turn (#R25105), assembled for yet another layout of the program:</p>
{table(['At 48821', 'At 25105 in the 1 Player game'], [[f'<code>{x}</code>', f'<code>{y}</code>'] for x, y in zip(*scrap)])}
<p>The division routine was at 62962 then, where the terrain records are now.</p>

"""
    return page('Labels', "Gollop's own names", 'pages/labels.html', content)
