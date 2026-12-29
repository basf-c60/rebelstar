"""Render the game's graphics by running its own drawing routines in the
simulator, and save them as PNG files under sources/images.

python3 -I tools/render.py

Tiles are drawn with the routine at 30620 (map code -> tile), the unit
pictures and other four-character graphics with the routine at 33782, the
end-of-game pictures with 30167, characters with 33522. The pictures are
cropped from the simulated screen."""
import os, sys, pickle
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from sim import Game, call
from PIL import Image

OUT = os.path.join(ROOT, 'sources', 'images')
PAL = [(0, 0, 0), (0, 0, 205), (205, 0, 0), (205, 0, 205), (0, 205, 0), (0, 205, 205), (205, 205, 0), (205, 205, 205),
       (0, 0, 0), (0, 0, 255), (255, 0, 0), (255, 0, 255), (0, 255, 0), (0, 255, 255), (255, 255, 0), (255, 255, 255)]


def screen_image(g, flash=False):
    img = Image.new('RGB', (256, 192))
    px = img.load()
    m = g.mem
    for y in range(192):
        base = 16384 + ((y & 0xC0) << 5) + ((y & 7) << 8) + ((y & 0x38) << 2)
        for cx in range(32):
            b = m[base + cx]
            at = m[22528 + (y >> 3) * 32 + cx]
            br = 8 if at & 64 else 0
            ink = PAL[(at & 7) + br]
            paper = PAL[((at >> 3) & 7) + br]
            if flash and at & 128:
                ink, paper = paper, ink
            for bit in range(8):
                px[cx * 8 + bit, y] = ink if b & (128 >> bit) else paper
    return img


def wpoke(g, a, v):
    g.mem[a] = v & 255
    g.mem[a + 1] = v >> 8


def fresh():
    g = Game()
    g.load_state(pickle.load(open(os.path.join(ROOT, 'work', 'loaded_state.pkl'), 'rb')))
    return g


def tile(g, code, table=54000):
    wpoke(g, 30618, table)
    wpoke(g, 33466, 0)
    call(g, 30620, A=code)
    return screen_image(g).crop((8, 8, 24, 24))


def graphic(g, addr, attr):
    wpoke(g, 23606, addr)
    g.mem[33471] = attr
    wpoke(g, 33466, 0)
    call(g, 33782)
    return screen_image(g).crop((8, 8, 24, 24))


def save(img, name, scale=3):
    path = os.path.join(OUT, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if scale != 1:
        img = img.resize((img.width * scale, img.height * scale), Image.NEAREST)
    img.save(path)


def strip(imgs, gap=4, scale=3):
    w = sum(i.width for i in imgs) + gap * (len(imgs) - 1)
    h = max(i.height for i in imgs)
    out = Image.new('RGB', (w, h), (0, 0, 0))
    x = 0
    for i in imgs:
        out.paste(i, (x, 0))
        x += i.width + gap
    return out


def main():
    # a state just after loading, with the game's tables untouched
    g0 = Game()
    if not os.path.exists(os.path.join(ROOT, 'work', 'loaded_state.pkl')):
        pickle.dump(g0.save_state(), open(os.path.join(ROOT, 'work', 'loaded_state.pkl'), 'wb'))
    g = fresh()
    call(g, 30102)  # clear the screen
    m = g.mem
    # tiles, both tables
    for code in range(256):
        save(tile(g, code), f'tiles/{code:03d}.png')
        save(tile(g, code, 54768), f'fire/{code:03d}.png')
    # human unit pictures for each object in use (entry 0 = nothing)
    attr = m[54002 + 3 * 200]
    for i in range(30):
        a = m[45132 + 2 * i] + 256 * m[45133 + 2 * i]
        save(graphic(g, a, attr), f'units/human_{i:02d}.png')
    # the units of the 2 Players game: its tile graphics and tile graphic table, drawn by the same routine
    two = os.path.join(ROOT, 'work', 'two', 'r2.z80')
    if os.path.exists(two):
        from skoolkit.snapshot import get_snapshot
        m2 = get_snapshot(two)
        g2 = fresh()
        call(g2, 30102)
        for a in range(54000, 61950):
            g2.mem[a] = m2[a]
        done = {}
        for u in range(200, 255):
            r = 46600 + 40 * (u - 200)
            key = f'{"raider" if m2[r + 18] == 0 else "operative"}_{m2[r]}'
            pic = tuple(m2[54000 + 3 * u:54003 + 3 * u])
            if key not in done:
                save(tile(g2, u), f'two/{key}.png')
                done[key] = pic
            assert done[key] == pic, (u, key)
    # explosion, hit animation, border, cursor
    save(strip([graphic(g, 31741, 70), graphic(g, 31773, 70)]), 'explosion.png')
    save(strip([graphic(g, a, 71) for a in (39975, 40007, 40039, 40071, 40103, 40135)]), 'hit.png')
    save(strip([graphic(g, 60431 + 32 * k, 71) for k in range(4)]), 'terrainhit.png')
    save(graphic(g, 33981, 71), 'cursor.png')
    # border characters: draw them one by one with the character printer
    chars = []
    for k in range(8):
        call(g, 30102)
        wpoke(g, 23606, 33584)
        g.mem[33471] = 65
        wpoke(g, 33468, 0)
        call(g, 33522, A=k)
        chars.append(screen_image(g).crop((0, 0, 8, 8)))
    save(strip(chars, 2), 'border.png', 4)
    # font
    call(g, 30102)
    wpoke(g, 23606, 48944)
    g.mem[33471] = 71
    for c in range(32, 128):
        r, col = divmod(c - 32, 16)
        wpoke(g, 33468, (col << 8) | r)
        call(g, 33522, A=c)
    save(screen_image(g).crop((0, 0, 128, 48)), 'font.png', 3)
    # end-of-game pictures
    for addr, name in ((30211, 'pic_win.png'), (30376, 'pic_lose.png')):
        g = fresh()
        call(g, 30102)
        wpoke(g, 30165, addr)
        call(g, 30167)
        save(screen_image(g), name, 2)
    # the whole map at load time, one tile at a time
    g = fresh()
    call(g, 30102)
    tiles = {}
    full = Image.new('RGB', (80 * 16, 50 * 16))
    for row in range(50):
        for col in range(80):
            code = g.mem[50000 + 80 * row + col]
            if code not in tiles:
                tiles[code] = tile(g, code)
            full.paste(tiles[code], (col * 16, row * 16))
    full.save(os.path.join(OUT, 'map.png'))
    full.resize((640, 400), Image.LANCZOS).save(os.path.join(OUT, 'map_small.png'))
    print('done')


if __name__ == '__main__':
    main()
