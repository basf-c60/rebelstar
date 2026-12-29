"""Helpers for reading the 2 Players memory image (work/two/r2.z80). Tables that follow the code are 4,680 to 4,690 bytes lower than in
the 1 Player game; the unit, map, object and terrain tables are at the same addresses."""
from skoolkit.snapshot import get_snapshot

A1 = bytes(get_snapshot('work/loaded.z80'))
B2 = bytes(get_snapshot('work/two/r2.z80'))


def decode(mem, taba, tabb, names_at=44876, na=112):
    msgs = {}
    for tab, key, n in ((taba, 'A', na), (tabb, 'B', 47)):
        for i in range(n):
            a = tab + 4 * i
            addr = mem[a] + 256 * mem[a + 1]
            ln = mem[a + 2]
            if ln and 24700 <= addr < 65536:
                msgs[(key, i)] = bytes(mem[addr:addr + ln]).decode('latin1').replace('/', ' ').replace('  ', ' ').strip()
    names = {}
    for c in range(256):
        n = mem[names_at + c]
        if c > 0 and ('A', n) in msgs and n:
            names[c] = msgs[('A', n)]
    return msgs, names


M1, N1 = decode(A1, 42923, 40667)
M2, N2 = decode(B2, 38233, 35977, 40237, 123)
