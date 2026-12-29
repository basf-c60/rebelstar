"""Assemble the skool2asm output with an independent assembler (pyz80) and
compare the result with the original bytes.

pyz80 differs from SkoolKit's output in a few points of syntax (comment
handling, DEFM quoting, DEFS), so the listing is lightly converted first:
comments are stripped and DEFM strings are turned into DEFB lists.
"""
import os, re, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def convert(src, dst):
    out = []
    for line in open(src, encoding='utf-8'):
        line = line.rstrip('\n')
        # strip comments (no ';' appears inside the game's strings)
        if ';' in line:
            line = line[:line.index(';')]
        if not line.strip():
            continue
        m = re.match(r'^(\s+)DEFM\s+(.*)$', line)
        if m:
            vals = []
            for part in re.findall(r'"((?:[^"\\]|\\.)*)"|(\d+)', m.group(2)):
                if part[0] or part[0] == '' and not part[1]:
                    vals += [str(ord(c)) for c in part[0].replace('\\"', '"').replace('\\\\', '\\')]
                if part[1]:
                    vals.append(part[1])
            line = f'{m.group(1)}DEFB {",".join(vals)}'
        m = re.match(r'^(\s+)DEFS\s+(\d+)(?:,(\d+))?\s*$', line)
        if m:
            n, v = int(m.group(2)), m.group(3) or '0'
            line = f'{m.group(1)}DEFB ' + ','.join([v] * n)
        out.append(line)
        if re.match(r'^\s+ORG\s+\d+', line):
            out.append(line.replace('ORG', 'DUMP'))  # pyz80 writes only code placed with DUMP
    open(dst, 'w').write('\n'.join(out) + '\n')


def main():
    src = os.path.join(ROOT, 'work', 'rebelstar-dec.asm')
    conv = os.path.join(ROOT, 'work', 'pyz80.asm')
    obj = os.path.join(ROOT, 'work', 'pyz80.bin')
    convert(src, conv)
    if os.path.exists(obj):
        os.remove(obj)
    r = subprocess.run(['pyz80', '--nozip', '-o', os.path.join(ROOT, 'work', 'pyz80.dsk'), f'--obj={obj}', conv],
                       capture_output=True, text=True)
    if not os.path.exists(obj):
        print('pyz80 failed:', (r.stdout + r.stderr)[-2000:])
        sys.exit(1)
    a = open(obj, 'rb').read()
    m = open(os.path.join(ROOT, 'work', 'mem.bin'), 'rb').read()
    same = a == m[24700:24700 + len(a)] and len(a) == 40835
    print('pyz80 assembly identical:', same, len(a))
    if not same:
        for i, (x, y) in enumerate(zip(a, m[24700:])):
            if x != y:
                print('first difference at', 24700 + i, x, y)
                break


if __name__ == '__main__':
    main()
