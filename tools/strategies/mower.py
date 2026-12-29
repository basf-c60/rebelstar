"""LAWN MOWER details: carried but not in use, a move that fails, and each kind of flower."""
from drive import Driver, name
from special import give, step

U = 203


def run(log):
    grass = (16, 64)
    for label, setup_fn, key in (
            ('in use, step right onto grass', lambda d: give(d, U, 166), 'D'),
            ('carried but not in use', lambda d: (give(d, U, 166), d.setub(U, 19, 0)), 'D'),
            ('in use, step into a wall (move fails)', lambda d: (give(d, U, 166), d.setcell(16, 65, 1)), 'D'),
    ):
        d = Driver()
        setup_fn(d)
        d.move_unit(U, *grass)
        ap0 = d.ub(U, 7)
        step(d, U, key)
        log(f'{label}: cell {grass} now {d.cell(*grass)} ({name(d.cell(*grass))}); unit at {d.find(U)}, '
            f'under it {d.ub(U, 20)}, AP {ap0}->{d.ub(U, 7)}')
    for code in (121, 122, 123, 124, 0, 115):
        d = Driver()
        give(d, U, 166)
        d.setcell(20, 10, code)
        d.move_unit(U, 20, 10)
        step(d, U, 'D')
        log(f'standing on {code} ({name(code)}) and stepping right: old cell now {d.cell(20, 10)} ({name(d.cell(20, 10))})')
    # standing on grass with an object lying on it
    d = Driver()
    give(d, U, 166)
    d.setcell(20, 10, 124)
    d.move_unit(U, 20, 10)
    d.add_object(169, 20, 10, 0, 124)       # a PISTOL CLIP lying on the grass
    d.setub(U, 20, 169)                     # the cell shows the object, as the game would set it
    step(d, U, 'D')
    log(f'standing on grass with a PISTOL CLIP lying there and stepping right: cell now {d.cell(20, 10)} ({name(d.cell(20, 10))}); '
        f'object table says the terrain under the clip is {[d.m[63900 + 5 * i + 3] for i in range(200) if d.m[63900 + 5 * i] == 169 and d.m[63900 + 5 * i + 1] == 20 and d.m[63900 + 5 * i + 2] == 10]}')
