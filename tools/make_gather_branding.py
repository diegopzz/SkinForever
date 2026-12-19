"""Draws the icon, the logo, the banner and the map marker of a gathering add-on from scratch:
nothing in them is taken from another add-on or from the game's own art.

  <addon>/assets/icon.tga      the icon the client shows in its list of add-ons: square, 256 pixels
  <addon>/assets/marker.tga    the map icon's marker: the emblem alone, outlined, 128 pixels
  branding/<Addon>-icon.png    the same emblem for the web
  branding/<Addon>-logo.png    the emblem over the name, square: CurseForge's project logo
  branding/<Addon>-banner.png  the emblem beside the name, for the head of a page
  <preview png>                the marker as the map draws it, at its four sizes, magnified

The emblem of Herb Forever is a leaf and that of Ore Forever a cluster of crystals, each in a
gold ring let into with the four colours of the bands of skill, on a ground of its own.

Usage: python -I tools/make_gather_branding.py <Cinzel.ttf> <addon-folder> <branding-folder> <preview png>
"""
import math
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_branding as base  # noqa: E402

BIG, SIZE, DARK = base.BIG, base.SIZE, base.DARK
STEEL, GILDED = base.STEEL, base.GILDED
scale, rgba, curve, vertical = base.scale, base.rgba, base.curve, base.vertical
write_tga, lettering, lay, framed, face_of, set_width = base.write_tga, base.lettering, base.lay, base.framed, base.face_of, base.set_width
smooth = base.smooth

# The bands of skill in the order a character meets them, as the add-on's Core.lua has them.
BANDS = ((0.91, 0.88, 0.82), (0.35, 0.77, 0.35), (0.29, 0.61, 0.94), (0.94, 0.63, 0.16))
MARKER = 128
SIZES = (9, 14, 20, 32)

ADDONS = {
    'HerbForever': dict(word='HERB', art='leaf', ground=(44, 76, 34), face=(38, 64, 30)),
    'OreForever': dict(word='ORE', art='crystal', ground=(58, 54, 50), face=(44, 42, 40)),
}


def ground(size, colour):
    """A shaded ground, dark towards the corners, with a fine grain and lighter blotches under it."""
    picture = base.rounded(size, colour, math.hypot(*size) * 0.46)
    fine = Image.effect_noise(size, 34).convert('L').filter(ImageFilter.GaussianBlur(scale(0.9)))
    coarse = Image.effect_noise(size, 70).convert('L').filter(ImageFilter.GaussianBlur(scale(9)))
    for grain, strength in ((coarse, 0.34), (fine, 0.20)):
        flat = grain.point(lambda v: 128)
        delta = ImageChops.subtract(grain, flat, scale=1 / strength, offset=128)
        picture = ImageChops.add(picture.convert('RGB'), delta.convert('RGB'), offset=-128)
    return picture.filter(ImageFilter.GaussianBlur(scale(1.5)))


def grown(mask, width):
    """`mask` spread by `width` pixels all round, its corners a little rounded: an outline."""
    return mask.filter(ImageFilter.GaussianBlur(2 * width)).point(lambda v: 255 if v >= 40 else 0)


def shape(picture, points, fill, line):
    """A shape with a dark outline `line` wide, filled with the picture `fill`. Its own mask."""
    size = picture.size
    mask = Image.new('L', size, 0)
    ImageDraw.Draw(mask).polygon(points, fill=255)
    picture.paste(Image.new('RGBA', size, rgba(DARK)), (0, 0), grown(mask, line))
    picture.paste(fill, (0, 0), mask)
    return mask


def put(picture, layer, centre=(0, 0)):
    """Draws `layer` on `picture` with its own middle at `centre`, counted from the picture's middle."""
    picture.alpha_composite(layer, (int(round(picture.width / 2 + centre[0] - layer.width / 2)),
                                    int(round(picture.height / 2 + centre[1] - layer.height / 2))))


def leaf(side, plain=False):
    """A leaf lying level in a picture of its own, `side` wide: stalk on the left, tip on the right.

    Drawn by thousandths of the picture's side, then scaled. With `plain`, its colours are the
    lighter ones of the map's marker, and its outline the thinner.
    """
    unit = side / 1000.0
    picture = Image.new('RGBA', (side, side), (0, 0, 0, 0))

    def P(points):
        return [(side / 2 + x * unit, side / 2 + y * unit) for x, y in points]

    line = max(1, int(round((8 if plain else 15) * unit)))
    shades = ([(0.28, (226, 252, 186)), (0.44, (140, 226, 130)), (0.56, (86, 190, 100)), (0.72, (54, 152, 80))] if plain
              else [(0.28, (206, 242, 160)), (0.44, (112, 202, 104)), (0.56, (52, 150, 70)), (0.72, (22, 96, 46))])
    green = vertical((side, side), shades).convert('RGBA')
    top = curve([(0, 0), (150, -255), (520, -250), (770, 0)])
    bottom = curve([(770, 0), (520, 250), (150, 255), (0, 0)])
    mask = shape(picture, P(top + bottom[1:]), green, line)
    # The stalk, on past the leaf's foot.
    stalk = Image.new('L', (side, side), 0)
    ImageDraw.Draw(stalk).line(P([(-10, 0), (-70, 8), (-130, 40)]), fill=255, width=int(26 * unit))
    picture.paste(Image.new('RGBA', (side, side), rgba(DARK)), (0, 0), grown(stalk, line * 0.6))
    picture.paste(vertical((side, side), [(0.4, (120, 190, 100)), (0.6, (60, 130, 60))]).convert('RGBA'), (0, 0), stalk)
    # The veins: one down the middle, and pairs rising from it to the edge.
    veins = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    pen = ImageDraw.Draw(veins)
    pen.line(P([(20, 0), (735, 0)]), fill=(228, 248, 200, 235), width=int(13 * unit))
    for x, y in ((170, -236), (330, -228), (480, -200), (610, -128)):
        for sign in (-1, 1):
            vein = smooth([(x - 120, 0), (x - 50, y * 0.42 * sign), (x, y * 0.86 * sign)])
            pen.line(P(vein), fill=(214, 242, 186, 170), width=int(7 * unit))
    picture.paste(veins, (0, 0), mask)
    # A shine along the upper half.
    shine = Image.new('L', (side, side), 0)
    ImageDraw.Draw(shine).polygon(P([(110, -150), (420, -205), (690, -50), (420, -70), (160, -40)]), fill=255)
    glare = Image.new('RGBA', (side, side), (255, 255, 255, 0))
    glare.putalpha(shine.filter(ImageFilter.GaussianBlur(18 * unit)).point(lambda v: int(v * (0.16 if plain else 0.34))))
    glare.putalpha(ImageChops.multiply(glare.getchannel('A'), mask))
    picture.alpha_composite(glare)
    return picture


def stone(side, tip, shoulder, foot, light, dark, line_units=13):
    """One crystal in a picture of its own: pointed at `tip`, two faces, the left one in shadow.

    The points are in thousandths of the picture's side, counted from its middle.
    """
    unit = side / 1000.0

    def P(points):
        return [(side / 2 + x * unit, side / 2 + y * unit) for x, y in points]

    line = max(1, int(round(line_units * unit)))
    picture = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    tx, ty = tip
    lx, ly = shoulder
    fx, fy = foot
    outline = P([tip, shoulder, foot, (-foot[0], foot[1]), (-shoulder[0], shoulder[1])])
    mask = Image.new('L', (side, side), 0)
    ImageDraw.Draw(mask).polygon(outline, fill=255)
    picture.paste(Image.new('RGBA', (side, side), rgba(DARK)), (0, 0), grown(mask, line))
    faces = {'L': Image.new('L', (side, side), 0), 'R': Image.new('L', (side, side), 0)}
    ImageDraw.Draw(faces['L']).polygon(P([tip, shoulder, foot, (0, fy)]), fill=255)
    ImageDraw.Draw(faces['R']).polygon(P([tip, (0, fy), (-foot[0], foot[1]), (-shoulder[0], shoulder[1])]), fill=255)
    picture.paste(vertical((side, side), dark).convert('RGBA'), (0, 0), ImageChops.multiply(faces['L'], mask))
    picture.paste(vertical((side, side), light).convert('RGBA'), (0, 0), ImageChops.multiply(faces['R'], mask))
    # The ridge down the middle, and a lit streak near the right-hand edge.
    pen = ImageDraw.Draw(picture)
    pen.line(P([tip, (0, fy)]), fill=(255, 236, 200, 150), width=max(1, int(4 * unit)), joint='curve')
    rx, ry = -lx, ly
    streak = smooth([(tx * 0.52 + rx * 0.30, ty * 0.52 + ry * 0.30), (tx * 0.40 + rx * 0.62, ty * 0.40 + ry * 0.62), (tx * 0.22 + rx * 0.70, ty * 0.22 + ry * 0.70)])
    pen.line(P(streak), fill=(255, 255, 255, 150), width=int(9 * unit), joint='curve')
    return picture


AMBER_LIGHT = [(0.20, (255, 238, 196)), (0.46, (250, 196, 116)), (0.66, (226, 142, 58)), (0.86, (166, 90, 30))]
AMBER_DARK = [(0.20, (238, 176, 96)), (0.46, (204, 120, 46)), (0.66, (158, 86, 30)), (0.86, (112, 58, 20))]


def crystal(side, plain=False):
    """A cluster of three crystals in a picture of its own, `side` wide: a tall one and two leaning
    out from behind its foot, the colour of amber. With `plain`, the thinner outline of the marker.
    """
    line = 7 if plain else 13
    picture = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    small = stone(int(side * 0.60), (0, -430), (-170, -150), (140, 400), AMBER_LIGHT, AMBER_DARK, line)
    left = small.rotate(-24, resample=Image.BICUBIC, expand=True)
    right = small.rotate(24, resample=Image.BICUBIC, expand=True)
    put(picture, left, (-side * 0.19, side * 0.15))
    put(picture, right, (side * 0.19, side * 0.15))
    tall = stone(int(side * 0.90), (0, -450), (-215, -140), (160, 380), AMBER_LIGHT, AMBER_DARK, line)
    put(picture, tall, (0, side * 0.04))
    return picture


def emblem_art(art, side, turn, plain=False):
    """The add-on's emblem, turned as the icon and the marker show it."""
    picture = {'leaf': leaf, 'crystal': crystal}[art](side, plain)
    return picture.rotate(turn, resample=Image.BICUBIC, expand=True)


TURN = {'leaf': 38, 'crystal': 0}


def badge(spec, side=scale(SIZE)):
    """The ring in the bands' colours, the emblem inside it, on nothing: the part of the icon that
    is set on the ground by `emblem`, and over the name in the logo."""
    middle = side / 2
    picture = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    pen = ImageDraw.Draw(picture)

    def circle(r, colour=None, image=None):
        box = [middle - r, middle - r, middle + r, middle + r]
        if image is None:
            pen.ellipse(box, fill=rgba(colour))
            return None
        mask = Image.new('L', (side, side), 0)
        ImageDraw.Draw(mask).ellipse(box, fill=255)
        picture.paste(image, (0, 0), mask)
        return mask

    # The ring: gold all through, with four arcs of the bands let into it.
    circle(middle * 0.975, DARK)
    gold = vertical((side, side), [(0.065, base.GOLD_TOP), (0.5, (234, 192, 98)), (0.936, base.GOLD_BOTTOM)]).convert('RGBA')
    circle(middle * 0.958, image=gold)
    circle(middle * 0.818, DARK)
    for index, colour in enumerate(BANDS):
        start = -90 + 7 + index * 90
        pen.arc([middle - middle * 0.942, middle - middle * 0.942, middle + middle * 0.942, middle + middle * 0.942],
                start, start + 76, fill=rgba([c * 255 for c in colour]), width=int(middle * 0.052))
    # The dark the emblem stands on, edged as the ring itself is.
    face = circle(middle * 0.80, image=base.rounded((side, side), spec['face'], scale(1100)).convert('RGBA'))

    art = emblem_art(spec['art'], int(side * 0.72), TURN[spec['art']])
    # Trimmed to what is drawn, so that it is centred and fills the face.
    box = art.getchannel('A').point(lambda v: 255 if v > 24 else 0).getbbox()
    art = art.crop(box)
    art = art.resize((int(art.width * side * 0.60 / art.height), int(side * 0.60)), Image.LANCZOS)
    shadow = Image.new('RGBA', art.size, rgba(DARK))
    shadow.putalpha(art.getchannel('A').filter(ImageFilter.GaussianBlur(scale(14))).point(lambda v: int(v * 0.7)))
    picture.paste(shadow, (int(middle - art.width / 2 + scale(5)), int(middle - art.height / 2 + scale(12))), ImageChops.multiply(shadow.getchannel('A'), face))
    lay(picture, art, middle, middle)
    return picture


def emblem(spec):
    """The icon itself: the badge on the ground."""
    picture = ground((scale(SIZE), scale(SIZE)), spec['ground']).convert('RGBA')
    picture.alpha_composite(badge(spec))
    return picture


def marker(spec):
    """The marker of a map icon: the emblem alone, outlined, on nothing, 128 pixels.

    Its colours are the emblem's, lighter and stronger: at 14 pixels over a zone map only the
    outline and the main colour are seen. The outline is baked in, as the pelt's is.
    """
    side = MARKER * 4
    art = emblem_art(spec['art'], int(side * 1.2), TURN[spec['art']], plain=True)
    alpha = art.getchannel('A')
    # The emblem fills the part of the texture the add-on shows (MapPins.lua: 0.06 to 0.94).
    box = alpha.point(lambda v: 255 if v > 24 else 0).getbbox()
    art = art.crop(box)
    art = art.resize((int(art.width * side * 0.80 / art.height), int(side * 0.80)), Image.LANCZOS)
    picture = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    at = (int((side - art.width) / 2), int((side - art.height) / 2))
    mask = Image.new('L', (side, side), 0)
    mask.paste(art.getchannel('A').point(lambda v: 255 if v > 90 else 0), at)
    picture.paste(Image.new('RGBA', (side, side), rgba((18, 12, 8))), (0, 0), grown(mask, side / MARKER * 1.7))
    picture.alpha_composite(art, at)
    return picture.resize((MARKER, MARKER), Image.LANCZOS)


def logo(spec, font_path, name, side=800):
    """The badge over the name, square: the project's logo."""
    picture = ground((scale(side), scale(side)), spec['ground']).convert('RGBA')
    framed(picture, scale(22), scale(4))
    lay(picture, badge(spec).resize((scale(396), scale(396)), Image.LANCZOS), scale(400), scale(246))
    lay(picture, lettering(font_path, spec['word'], scale(452), STEEL), scale(400), scale(548))
    lay(picture, lettering(font_path, 'FOREVER', scale(568), GILDED), scale(400), scale(692))
    return picture.resize((side, side), Image.LANCZOS).convert('RGB')


def banner(spec, font_path, width=1600, height=500):
    """The badge beside the name, wide: for the head of a page."""
    picture = ground((scale(width), scale(height)), spec['ground']).convert('RGBA')
    framed(picture, scale(22), scale(4))
    lay(picture, badge(spec).resize((scale(404), scale(404)), Image.LANCZOS), scale(264), scale(250))
    text = spec['word'] + ' FOREVER'
    face = face_of(font_path, set_width(font_path, text, scale(1020)))
    x = scale(526)
    for word, gap, stops in ((spec['word'], ' ', STEEL), ('FOREVER', '', GILDED)):
        wide = face.getlength(word)
        lay(picture, lettering(font_path, word, wide, stops), x + wide / 2, scale(250))
        x += wide + face.getlength(gap)
    return picture.resize((width, height), Image.LANCZOS).convert('RGB')


def preview(spec, mark, path):
    """The marker as the map draws it, at its four sizes, in the ring of each band, magnified, over
    ground the colour of a zone map; to look at, not to ship."""
    zoom, gap = 6, 10
    colours = BANDS + ((0.54, 0.54, 0.54), (0.78, 0.50, 0.88))
    rings = {size: max(1, int(round(size * 1.45))) for size in SIZES}
    blocks = [(rings[size] * zoom + gap) * len(colours) + gap for size in SIZES]
    top, height = 30, rings[max(SIZES)] * zoom + 3 * gap
    sheet = Image.new('RGB', (sum(blocks) + 2 * gap, top + height + 60), (196, 168, 118))
    # Something of a zone map under it: blotches of green and brown.
    blotches = Image.effect_noise(sheet.size, 60).convert('L').filter(ImageFilter.GaussianBlur(6))
    tint = Image.new('RGB', sheet.size, (150, 160, 96))
    sheet = Image.composite(tint, sheet, blotches.point(lambda v: 255 if v > 150 else 0))
    draw = ImageDraw.Draw(sheet)
    at = gap
    for size, block in zip(SIZES, blocks):
        draw.text((at, top - 18), '%d px' % size, fill=(30, 20, 10))
        for colour in colours:
            ring_size = rings[size]
            halo = Image.new('RGBA', (ring_size * zoom, ring_size * zoom), (0, 0, 0, 0))
            pen = ImageDraw.Draw(halo)
            pen.ellipse([0, 0, ring_size * zoom - 1, ring_size * zoom - 1], outline=(0, 0, 0, 216), width=int(2 * zoom))
            pen.ellipse([zoom, zoom, ring_size * zoom - 1 - zoom, ring_size * zoom - 1 - zoom], outline=rgba([c * 255 for c in colour]), width=int(2.6 * zoom))
            icon = mark.resize((size * zoom, size * zoom), Image.LANCZOS)
            icon = icon.crop((int(icon.width * 0.06), int(icon.height * 0.06), int(icon.width * 0.94), int(icon.height * 0.94)))
            offset = (ring_size * zoom - icon.width) // 2
            halo.alpha_composite(icon, (offset, offset))
            sheet.paste(halo, (at, top + gap), halo)
            at += ring_size * zoom + gap
        at += gap
    # And once at its true size, a row of them.
    x = gap
    for size in SIZES:
        icon = mark.resize((size, size), Image.LANCZOS)
        sheet.paste(icon, (x, top + height + 10), icon)
        x += size + 14
    sheet.save(path)


def main(font_path, addon, branding, preview_path):
    name = os.path.basename(os.path.normpath(addon))
    if name not in ADDONS:
        raise SystemExit('not a gathering add-on of this repository: %s' % name)
    spec = ADDONS[name]
    os.makedirs(branding, exist_ok=True)
    mark = emblem(spec)
    write_tga(os.path.join(addon, 'assets', 'icon.tga'), mark.resize((256, 256), Image.LANCZOS))
    write_tga(os.path.join(addon, 'assets', 'marker.tga'), marker(spec))
    mark.resize((512, 512), Image.LANCZOS).convert('RGB').save(os.path.join(branding, name + '-icon.png'))
    logo(spec, font_path, name).save(os.path.join(branding, name + '-logo.png'))
    banner(spec, font_path).save(os.path.join(branding, name + '-banner.png'))
    preview(spec, marker(spec), preview_path)
    for path in (os.path.join(addon, 'assets', 'icon.tga'), os.path.join(addon, 'assets', 'marker.tga'),
                 os.path.join(branding, name + '-icon.png'), os.path.join(branding, name + '-logo.png'), os.path.join(branding, name + '-banner.png')):
        print('  %-52s %8d bytes' % (os.path.relpath(path), os.path.getsize(path)))


if __name__ == '__main__':
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    sys.exit(main(*sys.argv[1:]))
