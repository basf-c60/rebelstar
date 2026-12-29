"""Pictures for the 2 Players page: the 2 Players map drawn by its own tile routine (25676), and the cells that differ from the 1 Player map.
Writes sources/images/two_map.png and two_diff.png"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
os.chdir(ROOT)
from sim import Game, call
from render import screen_image, wpoke
from PIL import Image, ImageDraw
import two

OUT = os.path.join(ROOT, 'sources', 'images')


def tile(g, code):
    wpoke(g, 25674, 54000)
    wpoke(g, 28786, 0)
    call(g, 25676, A=code)
    return screen_image(g).crop((8, 8, 24, 24))


def main():
    g = Game(snapshot=os.path.join(ROOT, 'work', 'two', 'r2.z80'))
    call(g, 25158)    # clear the screen (the 2 Players routine at 25158)
    tiles = {}
    full = Image.new('RGB', (80 * 16, 50 * 16))
    for row in range(50):
        for col in range(80):
            code = g.mem[50000 + 80 * row + col]
            if code not in tiles:
                tiles[code] = tile(g, code)
            full.paste(tiles[code], (col * 16, row * 16))
    full.save(os.path.join(OUT, 'two_map.png'))
    dif = full.copy()
    dr = ImageDraw.Draw(dif)
    n = 0
    for i in range(4000):
        if two.A1[50000 + i] != two.B2[50000 + i]:
            r, c = divmod(i, 80)
            dr.rectangle((c * 16, r * 16, c * 16 + 15, r * 16 + 15), outline=(255, 40, 40), width=2)
            n += 1
    dif.resize((1280, 800)).save(os.path.join(OUT, 'two_diff.png'))
    print('cells marked', n)


main()
