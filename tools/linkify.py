"""Turn bare addresses in skool comments into #R macros.

Only comment text is touched (instruction comments after ';' and header
comment lines). Skipped: HTML tags, <code>...</code>, #HTML[...], text in
double quotes, arithmetic next to the number (26863+7*A, = 53456), BASIC
(USR 24576, CODE 32768,6912), numbers already inside a macro, and an
address that is the line's own address."""
import re

NUM = re.compile(r'(?<![\w#$&+*/=(-])(\d{5})(?![\w+*/=-])')


def instruction_addresses(text):
    addrs = set()
    for line in text.split('\n'):
        m = re.match(r'^[@*a-z ]?(\d{5}) ', line)
        if m and line[0] in ' cbtwsuig*':
            addrs.add(int(m.group(1)))
    return addrs


def protect_spans(s):
    """Return a list of (start, end) spans that must not be changed."""
    spans = []
    for pat in (r'<[^>]*>', r'<code>.*?</code>', r'#HTML\[.*?\]', r'"[^"]*"', r'#[A-Z]+\([^)]*\)(\([^)]*\))?',
                r'#R\d+(\([^)]*\))?', r'#[A-Z]+\d+(,\d+)*', r'(USR|CODE|LOAD|CLEAR|POKE|PEEK|GO TO|GO SUB|RANDOMIZE)\s+[\d,]+',
                r'\d+\s*[-+*/x]\s*\d+', r'=\s*\d+', r'\d+\s*='):
        for m in re.finditer(pat, s):
            spans.append((m.start(), m.end()))
    return spans


def link_text(s, addrs, own=None):
    spans = protect_spans(s)
    out = []
    pos = 0
    n = 0
    for m in NUM.finditer(s):
        a = int(m.group(1))
        if a not in addrs or a == own:
            continue
        if any(st <= m.start() < en for st, en in spans):
            continue
        out.append(s[pos:m.start()])
        out.append(f'#R{a}')
        pos = m.end()
        n += 1
    out.append(s[pos:])
    return ''.join(out), n


def linkify_skool(text):
    addrs = instruction_addresses(text)
    lines = text.split('\n')
    total = 0
    for i, line in enumerate(lines):
        if line.startswith(';'):
            body = line[1:]
            new, n = link_text(body, addrs)
            lines[i] = ';' + new
            total += n
        elif re.match(r'^[ *a-z]\d{5} ', line) and ';' in line:
            own = int(line[1:6])
            k = line.index(';')
            new, n = link_text(line[k + 1:], addrs, own)
            lines[i] = line[:k + 1] + new
            total += n
    return '\n'.join(lines), total
