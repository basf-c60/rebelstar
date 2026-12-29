"""Release review: how long messages stay on the panel. 'WEAPON IS LOADED' (a LASER PACK-1 carried) against 'NO AMMO TO LOAD' (no clip; also in recheck1), read every frame
after L is pressed (held for 8 frames). Leon Trotsky (201) with his LASER GUN in use."""
from drive import Driver


def frames_showing(d, word, n=400):
    d.g.tracer.down = {'L'}
    seen = []
    for f in range(n):
        d.frames(1)
        if f == 8:
            d.g.tracer.down = set()
        if word in d.panel():
            seen.append(f)
    return seen


def run(log):
    for label, clip, word in (('clip carried', 167, 'LOADED'), ('no clip', 0, 'AMMO')):
        d = Driver()
        d.setub(201, 25, clip); d.setub(201, 26, 0)
        d.setub(201, 19, 146); d.setub(201, 1, 2); d.setub(201, 21, 146); d.setub(201, 22, 2)
        d.select(201)
        s = frames_showing(d, word)
        log(f'{label}: "{word}" on the panel on {len(s)} frames, from frame {s[0] if s else None} to {s[-1] if s else None}; ammunition now {d.ub(201, 1)}')
