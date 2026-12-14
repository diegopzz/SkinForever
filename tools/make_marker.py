"""Makes the add-on's map marker from the first one: the painted pelt with the skinning knife.

A map icon is a 14-pixel marker inside a 20-pixel ring (the size setting ranges from 9 to 32
pixels). At 14 pixels the painting's browns were the colour of the ground on most zone maps, and
its dark rim, a third of a pixel wide, was all that held it off a tan one. So this is the same
painting with its middle tones lifted and a rim half as wide again: lighter, and edged at every
size.

  * the file skinning-marker.tga: 128 by 128, uncompressed, 32 bits, rows from the top, as the
    first marker was written;
  * two sheets that show the first marker beside the new one as the client would draw it, at 9,
    14, 20 and 32 pixels, in the rings of all six colours, magnified and over map-like ground.

Usage:
  python -I tools/make_marker.py write <first skinning-marker.tga> <output skinning-marker.tga>
  python -I tools/make_marker.py compare <tier-ring.tga> <first skinning-marker.tga> <sheet png> <map png>
"""
import math
import os
import random
import struct
import sys

from PIL import Image, ImageDraw, ImageEnhance

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_assets import distance_to_solid  # noqa: E402

SIZE = 128
CROP = (0.06, 0.94)              # the part of the marker the add-on shows
LIFT = 0.60                      # the power the colours are raised to: under 1 lifts the middle tones
COLOUR = 1.25                    # how much stronger the colours are made, for what the lift washes out
RIM = 3.0                        # file pixels added to the dark rim, which was four wide
RIM_ALPHA = 0.94                 # as the rim of the first marker was made
TIERS = (('light', (0.91, 0.88, 0.82)), ('medium', (0.35, 0.77, 0.35)), ('heavy', (0.29, 0.61, 0.94)),
         ('thick', (0.94, 0.63, 0.16)), ('rugged', (0.88, 0.29, 0.29)), ('locked', (0.54, 0.54, 0.54)))
COLOURS = dict(TIERS)
SIZES = (9, 14, 20, 32)


# ----------------------------------------------------------------------------------------------
# the marker
# ----------------------------------------------------------------------------------------------

def lifted(painting):
    """The painting with its middle tones lifted and its colours kept strong. What was drawn is
    drawn still: the rim stays dark, only more of it."""
    curve = [int(255 * (value / 255.0) ** LIFT + 0.5) for value in range(256)]
    lifted_painting = painting.point(curve * 3 + list(range(256)))    # three colours, the alpha as it is
    return ImageEnhance.Color(lifted_painting).enhance(COLOUR)


def rimmed(painting):
    """A dark rim round everything that is drawn, `RIM` pixels wider than the one painted in."""
    pixels = painting.load()
    alpha = [[pixels[x, y][3] / 255.0 for x in range(SIZE)] for y in range(SIZE)]
    distance = distance_to_solid(alpha)
    out = Image.new('RGBA', painting.size, (0, 0, 0, 0))
    target = out.load()
    for y in range(SIZE):
        for x in range(SIZE):
            red, green, blue, a = pixels[x, y]
            drawn = a / 255.0
            added = min(1.0, max(0.0, RIM + 0.5 - distance[y][x])) * RIM_ALPHA * (1.0 - drawn)
            if drawn + added <= 0.0:
                continue
            # the added rim is black, as the first one's rim is; what was drawn keeps its colour
            total = drawn + added
            target[x, y] = (int(red * drawn / total + 0.5), int(green * drawn / total + 0.5),
                            int(blue * drawn / total + 0.5), int(total * 255 + 0.5))
    return out


def marker(first):
    return rimmed(lifted(first))


def write_tga(path, image):
    """Uncompressed 32-bit true colour, rows from the top: as the first marker was written."""
    w, h = image.size
    out = bytearray(struct.pack('<BBBHHBHHHHBB', 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 0x28))
    pixels = image.convert('RGBA').tobytes()
    for index in range(0, len(pixels), 4):
        red, green, blue, alpha = pixels[index:index + 4]
        out += bytes((blue, green, red, alpha))
    with open(path, 'wb') as handle:
        handle.write(out)


def farthest(image):
    """How far what is drawn comes from the centre of the file, in file pixels."""
    pixels = image.load()
    best = 0.0
    for y in range(image.size[1]):
        for x in range(image.size[0]):
            if pixels[x, y][3] >= 128:
                best = max(best, math.hypot(x + 0.5 - image.size[0] / 2, y + 0.5 - image.size[1] / 2))
    return best


# ----------------------------------------------------------------------------------------------
# the sheets
# ----------------------------------------------------------------------------------------------

def tinted(image, colour, alpha=1.0):
    solid = Image.new('RGBA', image.size, tuple(int(c * 255 + 0.5) for c in colour) + (255,))
    out = Image.new('RGBA', image.size, (0, 0, 0, 0))
    out.paste(solid, (0, 0), image.split()[3])
    if alpha < 1:
        out.putalpha(out.split()[3].point(lambda value: int(value * alpha + 0.5)))
    return out


def shown(texture, size, crop=(0.0, 1.0)):
    """A texture as the client draws it `size` pixels wide: from the smaller of its stored copies,
    which are each the average of four, then blended. The part of the file outside `crop` is left
    out first, as the add-on's texture coordinates leave it out."""
    side = texture.size[0]
    part = texture.crop(tuple(int(round(edge * side)) for edge in (crop[0], crop[0], crop[1], crop[1])))
    while part.size[0] // 2 >= size:            # the stored copy nearest above the size shown
        part = part.reduce(2)
    return part.resize((size, size), Image.BILINEAR)


def icon(marker_image, ring, size, tier):
    """One map icon at a marker size of `size` pixels, in the ring of one colour."""
    ring_size = int(size * 1.45 + 0.5)
    canvas = Image.new('RGBA', (ring_size + 2, ring_size + 2), (0, 0, 0, 0))
    canvas.alpha_composite(tinted(shown(ring, ring_size + 2), (0, 0, 0), 0.85), (0, 0))
    canvas.alpha_composite(tinted(shown(ring, ring_size), COLOURS[tier]), (1, 1))
    one = shown(marker_image, size, CROP)
    if tier == 'locked':                        # a place entirely above the skill is dimmer
        one.putalpha(one.split()[3].point(lambda value: int(value * 0.55 + 0.5)))
    offset = 1 + (ring_size - size) // 2
    canvas.alpha_composite(one, (offset, offset))
    return canvas


def sheet(ring, markers, path):
    """Every marker magnified beside a copy of it at each size, on a dark map and a light one."""
    MAG, CELL, TOP, LABEL = 7, 214, 26, 190
    rows = list(markers.items())
    width, height = LABEL + len(TIERS) * CELL + 10, TOP + len(rows) * (CELL + 8)
    paper = Image.new('RGBA', (width, height), (236, 234, 230, 255))
    draw = ImageDraw.Draw(paper)
    for column, (name, _) in enumerate(TIERS):
        draw.text((LABEL + column * CELL + 8, 6), name, fill=(40, 40, 40, 255))
    for index, (name, image) in enumerate(rows):
        top = TOP + index * (CELL + 8)
        draw.text((8, top + 90), name, fill=(40, 40, 40, 255))
        for column, tier in enumerate(TIERS):
            field = Image.new('RGBA', (CELL - 6, CELL - 6), (56, 72, 54, 255))
            light = Image.new('RGBA', (CELL - 6, (CELL - 6) // 3), (198, 192, 178, 255))
            field.alpha_composite(light, (0, CELL - 6 - light.size[1]))
            big = icon(image, ring, 14, tier[0])
            field.alpha_composite(big.resize((big.size[0] * MAG, big.size[1] * MAG), Image.NEAREST),
                                  ((CELL - 6 - big.size[0] * MAG) // 2, 4))
            offset = 4
            for size in SIZES:
                one = icon(image, ring, size, tier[0])
                field.alpha_composite(one, (offset, CELL - 6 - one.size[1] - 5))
                offset += one.size[0] + 8
            paper.alpha_composite(field, (LABEL + column * CELL + 3, top + 3))
    paper.convert('RGB').save(path)
    print('wrote', path, paper.size)


PLACES = [(14, 12), (46, 30), (80, 10), (122, 34), (156, 12), (198, 40), (232, 14), (270, 34),
          (26, 58), (64, 70), (100, 56), (140, 72), (176, 58), (214, 70), (250, 60), (284, 74)]


def ground(width, height):
    """A stand-in for a zone map: green and brown in patches, lighter and darker."""
    random.seed(7)
    image = Image.new('RGB', (width // 8, height // 8))
    pixels = image.load()
    for y in range(image.size[1]):
        for x in range(image.size[0]):
            base = (62, 84, 52) if random.random() < 0.6 else (128, 104, 66)
            shade = 0.75 + random.random() * 0.5
            pixels[x, y] = tuple(min(255, int(c * shade)) for c in base)
    return image.resize((width, height), Image.BICUBIC).convert('RGBA')


def map_sheet(ring, markers, path):
    """Every marker as it would be seen: icons of 14 and 20 pixels scattered over ground the way a
    zone map has them, at their real size, the whole magnified four times without blending."""
    MAG, WIDTH, HEIGHT, TOP, LABEL = 4, 300, 96, 22, 190
    names = list(markers)
    paper = Image.new('RGBA', (LABEL + WIDTH, TOP + len(names) * (HEIGHT + 8)), (236, 234, 230, 255))
    draw = ImageDraw.Draw(paper)
    for index, name in enumerate(names):
        top = TOP + index * (HEIGHT + 8)
        field = ground(WIDTH, HEIGHT)
        for number, (x, y) in enumerate(PLACES):
            size = 20 if 8 <= number < 12 else 14
            field.alpha_composite(icon(markers[name], ring, size, TIERS[number % len(TIERS)][0]), (x, y))
        paper.alpha_composite(field, (LABEL, top))
        draw.text((6, top + 30), name, fill=(40, 40, 40, 255))
    paper = paper.resize((paper.size[0] * MAG, paper.size[1] * MAG), Image.NEAREST)
    paper.convert('RGB').save(path)
    print('wrote', path, paper.size)


def contrast(marker_image, ring):
    """How far the middle of a 14-pixel icon stands from the ground round it, on a dark map and on
    a tan one: the ratio of their lightnesses, as for text on a page, where 3 is held to be enough
    for a mark. What is measured is the marker alone: the ring is the same for every marker."""
    def lightness(colour):
        linear = [c / 12.92 if c / 255 <= 0.04045 else ((c / 255 + 0.055) / 1.055) ** 2.4 for c in colour]
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]

    def ratio(a, b):
        high, low = max(a, b), min(a, b)
        return (high + 0.05) / (low + 0.05)

    one = icon(marker_image, ring, 14, 'light')      # the white ring tints nothing it shows
    size = one.size[0]
    middle, pixels = [], one.load()
    centre = (size / 2, size / 2)
    for y in range(size):
        for x in range(size):
            red, green, blue, alpha = pixels[x, y]
            if math.hypot(x + 0.5 - centre[0], y + 0.5 - centre[1]) < 5 and alpha >= 250:
                middle.append((red, green, blue))
    mean = tuple(sum(colour[channel] for colour in middle) / len(middle) for channel in range(3))
    dark, tan = ratio(lightness(mean), lightness((62, 84, 52))), ratio(lightness(mean), lightness((128, 104, 66)))
    return 'middle %d,%d,%d: %.1f times the dark ground, %.1f times the tan' % (mean + (dark, tan))


# ----------------------------------------------------------------------------------------------

def main(action, *args):
    if action == 'write':
        first_path, output = args
        image = marker(Image.open(first_path).convert('RGBA'))
        write_tga(output, image)
        alpha = image.split()[3].tobytes()
        print('wrote %s: %s, %d bytes; %d pixels solid, %d on the edges; farthest drawn pixel %.1f from the centre' % (
            output, image.size, os.path.getsize(output), alpha.count(255),
            sum(1 for value in alpha if 0 < value < 255), farthest(image)))
    elif action == 'compare':
        ring_path, first_path, output, map_output = args
        ring, first = Image.open(ring_path).convert('RGBA'), Image.open(first_path).convert('RGBA')
        both = {'the first marker': first, 'the new marker': marker(first)}
        sheet(ring, both, output)
        map_sheet(ring, both, map_output)
        for name, image in both.items():
            print('%-18s %s' % (name, contrast(image, ring)))
    else:
        raise SystemExit(__doc__)


if __name__ == '__main__':
    main(*sys.argv[1:])
