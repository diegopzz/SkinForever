"""Draws the add-on's icon and logo from scratch: nothing in them is taken from another add-on
or from the game's own art.

  <name>.tga    the icon the client shows in its list of add-ons: square, 256 pixels
  <name>-icon.png    the same emblem for the web
  <name>-logo.png    the emblem over the name, square: CurseForge's project logo
  <name>-banner.png  the emblem beside the name, for the head of a page

Usage: python -I make_branding.py <Cinzel.ttf> <addon-folder> <branding-folder>
"""
import math
import os
import struct
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

BIG = 2  # everything is drawn twice over and reduced, for smooth edges
SIZE = 1024  # the emblem's side, before BIG
# The ring is the add-on's own: the five leathers, in the order a character meets them.
TIERS = [(0.91, 0.88, 0.82), (0.35, 0.77, 0.35), (0.29, 0.61, 0.94), (0.94, 0.63, 0.16), (0.88, 0.29, 0.29)]
DARK = (24, 14, 8)
GOLD_TOP, GOLD_BOTTOM = (252, 226, 140), (166, 118, 32)


def scale(v):
    return int(round(v * BIG))


def rgba(c, a=255):
    return (int(round(c[0])), int(round(c[1])), int(round(c[2])), a)


def curve(points, steps=60):
    """Points along one cubic Bezier, or a line for two points."""
    if len(points) == 2:
        (x0, y0), (x1, y1) = points
        return [(x0 + (x1 - x0) * i / steps, y0 + (y1 - y0) * i / steps) for i in range(steps + 1)]
    (x0, y0), (x1, y1), (x2, y2), (x3, y3) = points
    out = []
    for i in range(steps + 1):
        t, u = i / steps, 1 - i / steps
        out.append((u ** 3 * x0 + 3 * u * u * t * x1 + 3 * u * t * t * x2 + t ** 3 * x3,
                    u ** 3 * y0 + 3 * u * u * t * y1 + 3 * u * t * t * y2 + t ** 3 * y3))
    return out


def smooth(values, steps=40):
    """One line through several points, rounded at each: what the eye reads as a drawn outline."""
    if len(values) < 3:
        return curve(values)
    out, last = [], None
    for index in range(len(values) - 1):
        p0 = values[max(0, index - 1)]
        p1, p2 = values[index], values[index + 1]
        p3 = values[min(len(values) - 1, index + 2)]
        piece = curve([p1, (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6),
                       (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6), p2])
        out.extend(piece if last is None else piece[1:])
        last = piece
    return out


def vertical(size, stops):
    """A picture `size` wide and high, shaded from top to bottom through `stops`: (place, colour)."""
    width, height = size
    column = Image.new("RGB", (1, height))
    put = column.load()
    for y in range(height):
        place = y / max(1, height - 1)
        for index in range(len(stops) - 1):
            (a, ca), (b, cb) = stops[index], stops[index + 1]
            if a <= place <= b:
                t = (place - a) / max(1e-9, b - a)
                put[0, y] = tuple(int(round(ca[k] + (cb[k] - ca[k]) * t)) for k in range(3))
                break
        else:
            put[0, y] = stops[-1][1]
    return column.resize((width, height), Image.BILINEAR)


def rounded(points, centre, radius):
    """A radial shade, light in the middle and `edge` at `radius` out and beyond."""
    width, height = points
    picture = Image.new("RGB", (width, height))
    draw = ImageDraw.Draw(picture)
    middle = (width / 2, height / 2)
    steps = 48
    for index in range(steps, 0, -1):
        r = radius * index / steps
        t = index / steps
        colour = tuple(int(round(centre[k] * (1 - t) + DARK[k] * t)) for k in range(3))
        draw.ellipse([middle[0] - r, middle[1] - r, middle[0] + r, middle[1] + r], fill=colour)
    return picture.filter(ImageFilter.GaussianBlur(scale(3)))


def leather(size):
    """Dark leather: shaded towards the corners, with a fine grain and lighter blotches under it."""
    base = rounded(size, (86, 51, 28), math.hypot(*size) * 0.46)
    fine = Image.effect_noise(size, 34).convert("L").filter(ImageFilter.GaussianBlur(scale(0.9)))
    coarse = Image.effect_noise(size, 70).convert("L").filter(ImageFilter.GaussianBlur(scale(9)))
    for grain, strength in ((coarse, 0.34), (fine, 0.20)):
        flat = grain.point(lambda v: 128)
        # 128, and as much again of the grain's own difference from it
        delta = ImageChops.subtract(grain, flat, scale=1 / strength, offset=128)
        base = ImageChops.add(base.convert("RGB"), delta.convert("RGB"), offset=-128)
    return base.filter(ImageFilter.GaussianBlur(scale(1.5)))


def over(picture, layer, clip=None):
    '''Draws `layer` over `picture`, inside `clip` where it is given.'''
    mask = layer.getchannel("A")
    if clip is not None:
        mask = ImageChops.multiply(mask, clip)
    picture.paste(layer, (0, 0), mask)


def height_on(line, x):
    '''How far down the drawn outline `line` is at `x`.'''
    for (x0, y0), (x1, y1) in zip(line, line[1:]):
        if min(x0, x1) <= x <= max(x0, x1):
            return y0 if x1 == x0 else y0 + (y1 - y0) * (x - x0) / (x1 - x0)
    return line[0][1] if x < line[0][0] else line[-1][1]



def grown(mask, width):
    '''`mask` spread by `width` pixels all round, its corners a little rounded: an outline.'''
    return mask.filter(ImageFilter.GaussianBlur(2 * width)).point(lambda v: 255 if v >= 40 else 0)


def knife(length):
    '''A skinning knife, lying level in a picture of its own: handle on the left, tip on the right.

    Drawn by thousandths of its length, then scaled. The blade has the belly a skinning knife
    has, and its edge side is ground bright.
    '''
    unit = length / 1000.0 * BIG
    pad = 46 * unit
    width, height = int(1092 * unit), int(430 * unit)

    def P(points):
        return [(pad + x * unit, height / 2 + y * unit) for x, y in points]

    def inside(line, x):
        return (height_on(line, pad + x * unit) - height / 2) / unit

    top = smooth([(80, -90), (242, -112), (402, -90)])
    bottom = smooth([(402, 90), (242, 112), (80, 90)])
    butt = curve([(80, 90), (-14, 66), (-14, -66), (80, -90)])
    handle = P(top + bottom + butt)
    spine = curve([(444, -84), (600, -126), (820, -130), (1000, -62)])
    edge = curve([(1000, -62), (900, 34), (820, 192), (444, 88)])
    back = curve([(444, 88), (820, 192), (900, 34), (1000, -62)])  # the same edge, bolster to tip
    grind = [(a[0] * 0.46 + b[0] * 0.54, a[1] * 0.46 + b[1] * 0.54) for a, b in zip(spine, back)]
    blade = P(spine + edge[1:])
    bevel = P(grind + edge[1:])
    line = max(1, int(round(17 * unit)))

    picture = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    dark = Image.new("RGBA", (width, height), rgba(DARK))

    def shape(points):
        '''The dark outline of a shape, and its own mask for what fills it.'''
        mask = Image.new("L", (width, height), 0)
        ImageDraw.Draw(mask).polygon(points, fill=255)
        picture.paste(dark, (0, 0), grown(mask, line))
        return mask

    # The blade: steel from the spine to the grind, brighter from there to the edge.
    steel = vertical((width, height), [(0.21, (240, 245, 249)), (0.45, (184, 195, 207)), (0.72, (150, 162, 176)), (1.0, (150, 162, 176))]).convert("RGBA")
    bright = vertical((width, height), [(0.40, (255, 255, 255)), (0.72, (244, 248, 251)), (0.96, (214, 224, 233))]).convert("RGBA")
    blade_mask = shape(blade)
    picture.paste(steel, (0, 0), blade_mask)
    bevel_mask = Image.new("L", (width, height), 0)
    ImageDraw.Draw(bevel_mask).polygon(bevel, fill=255)
    picture.paste(bright, (0, 0), bevel_mask)
    pen = ImageDraw.Draw(picture)
    pen.line(P(grind), fill=(104, 116, 130, 255), width=max(1, int(5 * unit)), joint="curve")
    pen.line(P([(x, y * 0.88) for x, y in back]), fill=(255, 255, 255, 255), width=max(1, int(10 * unit)), joint="curve")
    glare = Image.new("RGBA", (width, height), (255, 255, 255, 0))
    shine = Image.new("L", (width, height), 0)
    ImageDraw.Draw(shine).polygon(P([(520, -120), (596, -124), (540, 120), (470, 100)]), fill=255)
    glare.putalpha(shine.filter(ImageFilter.GaussianBlur(9 * unit)).point(lambda v: v * 0.3))
    over(picture, glare, blade_mask)

    # The handle: wood, darkened towards its underside, bound by three grooves.
    wood = vertical((width, height), [(0.22, (196, 126, 62)), (0.40, (170, 102, 48)), (0.60, (120, 66, 30)), (0.78, (78, 42, 18))]).convert("RGBA")
    handle_mask = shape(handle)
    picture.paste(wood, (0, 0), handle_mask)
    marks = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    pen = ImageDraw.Draw(marks)
    for x in (172, 262, 352):
        groove = P([(x + 10, inside(top, x + 10) + 14), (x - 7, 0), (x + 10, inside(bottom, x + 10) - 14)])
        pen.line(smooth(groove), fill=(58, 30, 12, 255), width=int(15 * unit), joint="curve")
        pen.line(smooth([(px + 11 * unit, py) for px, py in smooth(groove)]), fill=(255, 214, 160, 120), width=max(1, int(4 * unit)), joint="curve")
    shine = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    ImageDraw.Draw(shine).line(smooth(P([(104, -48), (242, -66), (386, -50)])), fill=(255, 236, 205, 255), width=int(15 * unit), joint="curve")
    glare = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    glare.paste((255, 236, 205, 110), (0, 0), shine.getchannel("A").filter(ImageFilter.GaussianBlur(7 * unit)))
    marks.alpha_composite(glare)
    over(picture, marks, handle_mask)

    # Brass at both ends of the wood: the cap on the butt and the band by the blade.
    brass = vertical((width, height), [(0.22, (252, 228, 146)), (0.40, (222, 172, 66)), (0.58, (240, 198, 104)), (0.78, (128, 84, 22))]).convert("RGBA")
    cap = Image.new("L", (width, height), 0)
    ImageDraw.Draw(cap).rectangle([0, 0, pad + 96 * unit, height], fill=255)
    picture.paste(brass, (0, 0), ImageChops.multiply(cap, handle_mask))
    band = [pad + 396 * unit, height / 2 - 100 * unit, pad + 448 * unit, height / 2 + 100 * unit]
    band_mask = Image.new("L", (width, height), 0)
    ImageDraw.Draw(band_mask).rounded_rectangle(band, radius=16 * unit, fill=255)
    picture.paste(dark, (0, 0), grown(band_mask, line))
    picture.paste(brass, (0, 0), band_mask)
    return picture, (pad + 504 * unit, height / 2)


def badge():
    '''The ring in the five leathers' colours, a skinning knife inside it, on nothing: the part of
    the icon that is set on leather by `emblem`, and over the name in the logo.'''
    side = scale(SIZE)
    middle = side / 2
    picture = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    pen = ImageDraw.Draw(picture)

    def circle(r, colour=None, image=None):
        box = [middle - scale(r), middle - scale(r), middle + scale(r), middle + scale(r)]
        if image is None:
            pen.ellipse(box, fill=rgba(colour))
            return None
        mask = Image.new("L", (side, side), 0)
        ImageDraw.Draw(mask).ellipse(box, fill=255)
        picture.paste(image, (0, 0), mask)
        return mask

    # The ring: gold all through, with five arcs of the leathers let into it.
    circle(454, DARK)
    gold = vertical((side, side), [(0.065, GOLD_TOP), (0.5, (234, 192, 98)), (0.936, GOLD_BOTTOM)]).convert("RGBA")
    circle(446, image=gold)
    circle(380, DARK)
    for index, colour in enumerate(TIERS):
        start = -90 + 6 + index * 72
        pen.arc([middle - scale(438), middle - scale(438), middle + scale(438), middle + scale(438)],
                start, start + 60, fill=rgba([c * 255 for c in colour]), width=scale(48))
    # The dark the knife lies on, edged as the ring itself is.
    face = circle(372, image=rounded((side, side), (70, 44, 26), scale(1100)).convert("RGBA"))

    # The knife, tip up to the right, over its shadow.
    held, midpoint = knife(672)
    angle = math.radians(40)
    turned = held.rotate(math.degrees(angle), resample=Image.BICUBIC, expand=True)
    dx, dy = midpoint[0] - held.width / 2, midpoint[1] - held.height / 2
    at = (int(round(middle - turned.width / 2 - (dx * math.cos(angle) + dy * math.sin(angle)))),
          int(round(middle - turned.height / 2 - (-dx * math.sin(angle) + dy * math.cos(angle)))))
    shadow = Image.new("RGBA", turned.size, rgba(DARK))
    shadow.putalpha(turned.getchannel("A").filter(ImageFilter.GaussianBlur(scale(14))).point(lambda v: v * 0.7))
    picture.paste(shadow, (at[0] + scale(5), at[1] + scale(12)), ImageChops.multiply(shadow.getchannel("A"), face))
    picture.alpha_composite(turned, at)
    return picture


def emblem():
    '''The icon itself: the badge on leather.'''
    picture = leather((scale(SIZE), scale(SIZE))).convert("RGBA")
    picture.alpha_composite(badge())
    return picture


def write_tga(path, picture):
    '''An uncompressed 32-bit TGA the way the client reads it: rows from the bottom up, blue first.'''
    w, h = picture.size
    raw = picture.convert("RGBA").tobytes()
    bgra = bytearray(len(raw))
    bgra[0::4], bgra[1::4], bgra[2::4], bgra[3::4] = raw[2::4], raw[1::4], raw[0::4], raw[3::4]
    rows = [bytes(bgra[y * w * 4:(y + 1) * w * 4]) for y in range(h)]
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 8)
    with open(path, "wb") as handle:
        handle.write(header)
        handle.write(b"".join(reversed(rows)))


STEEL = [(0, (255, 255, 255)), (0.42, (216, 224, 232)), (0.62, (152, 162, 174)), (1, (106, 116, 128))]
GILDED = [(0, (255, 240, 176)), (0.45, (241, 197, 93)), (0.60, (215, 159, 53)), (1, (140, 92, 23))]


def face_of(font_path, size, weight=900):
    '''Cinzel at `size`, as heavy as it comes: a plain Cinzel keeps the weight it was built with.'''
    face = ImageFont.truetype(font_path, size)
    try:
        face.set_variation_by_axes([weight])
    except (AttributeError, OSError):
        pass
    return face


def set_width(font_path, text, width, weight=900):
    '''The size at which Cinzel sets `text` `width` pixels wide.'''
    return max(8, int(round(200 * width / face_of(font_path, 200, weight).getlength(text))))


def lettering(font_path, text, width, stops, weight=900):
    '''A word set in Cinzel, `width` pixels wide: shaded from top to bottom through `stops`, edged
    in the dark, lit along its upper edges and darkened along its lower ones, over a shadow.'''
    size = set_width(font_path, text, width, weight)
    face = face_of(font_path, size, weight)
    stroke = max(1, int(round(size * 0.05)))
    left, top, right, bottom = face.getbbox(text, stroke_width=stroke)
    margin = stroke + size // 5
    w, h = right - left + 2 * margin, bottom - top + 2 * margin
    at = (margin - left, margin - top)
    inner = Image.new("L", (w, h), 0)
    ImageDraw.Draw(inner).text(at, text, font=face, fill=255)
    shape = Image.new("L", (w, h), 0)
    ImageDraw.Draw(shape).text(at, text, font=face, fill=255, stroke_width=stroke, stroke_fill=255)
    picture = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    shadow = shape.filter(ImageFilter.GaussianBlur(stroke * 1.5)).point(lambda v: v * 0.6)
    picture.paste(Image.new("RGBA", (w, h), rgba(DARK)), (0, 0), ImageChops.offset(shadow, 0, stroke))
    picture.paste(Image.new("RGBA", (w, h), rgba(DARK)), (0, 0), shape)
    picture.paste(vertical((w, h), stops).convert("RGBA"), (0, 0), inner)
    reach = max(1, size // 40)
    soft = inner.filter(ImageFilter.GaussianBlur(reach))
    up, down = ImageChops.offset(soft, 0, -reach), ImageChops.offset(soft, 0, reach)
    lit = ImageChops.multiply(ImageChops.subtract(up, soft), inner).point(lambda v: v * 0.75)
    dim = ImageChops.multiply(ImageChops.subtract(down, soft), inner).point(lambda v: v * 0.55)
    picture = Image.composite(Image.new("RGBA", (w, h), (255, 255, 255, 255)), picture, lit)
    return Image.composite(Image.new("RGBA", (w, h), rgba(DARK)), picture, dim)


def lay(picture, layer, x, y):
    '''Puts `layer` on `picture` with its middle at (x, y).'''
    picture.alpha_composite(layer, (int(round(x - layer.width / 2)), int(round(y - layer.height / 2))))


def framed(picture, inset, weight):
    '''A gold rule inside the edge, with a thinner one inside it.'''
    pen = ImageDraw.Draw(picture)
    pen.rectangle([inset, inset, picture.width - 1 - inset, picture.height - 1 - inset], outline=rgba((220, 180, 92)), width=weight)
    inset += weight * 3
    pen.rectangle([inset, inset, picture.width - 1 - inset, picture.height - 1 - inset], outline=rgba((150, 108, 44)), width=max(1, weight // 2))


def logo(font_path, side=800):
    '''The badge over the name, square: the project's logo.'''
    picture = leather((scale(side), scale(side))).convert("RGBA")
    framed(picture, scale(22), scale(4))
    lay(picture, badge().resize((scale(396), scale(396)), Image.LANCZOS), scale(400), scale(246))
    lay(picture, lettering(font_path, "SKIN", scale(452), STEEL), scale(400), scale(548))
    lay(picture, lettering(font_path, "FOREVER", scale(568), GILDED), scale(400), scale(692))
    return picture.resize((side, side), Image.LANCZOS).convert("RGB")


def banner(font_path, width=1600, height=500):
    '''The badge beside the name, wide: for the head of a page.'''
    picture = leather((scale(width), scale(height))).convert("RGBA")
    framed(picture, scale(22), scale(4))
    lay(picture, badge().resize((scale(404), scale(404)), Image.LANCZOS), scale(264), scale(250))
    face = face_of(font_path, set_width(font_path, "SKIN FOREVER", scale(1020)))
    x = scale(526)
    for word, gap, stops in (("SKIN", " ", STEEL), ("FOREVER", "", GILDED)):
        wide = face.getlength(word)
        lay(picture, lettering(font_path, word, wide, stops), x + wide / 2, scale(250))
        x += wide + face.getlength(gap)
    return picture.resize((width, height), Image.LANCZOS).convert("RGB")


def main(font_path, addon, branding):
    os.makedirs(branding, exist_ok=True)
    mark = emblem()
    write_tga(os.path.join(addon, "assets", "icon.tga"), mark.resize((256, 256), Image.LANCZOS))
    mark.resize((512, 512), Image.LANCZOS).convert("RGB").save(os.path.join(branding, "SkinForever-icon.png"))
    logo(font_path).save(os.path.join(branding, "SkinForever-logo.png"))
    banner(font_path).save(os.path.join(branding, "SkinForever-banner.png"))
    for name in sorted(os.listdir(branding)):
        path = os.path.join(branding, name)
        print("  %-28s %7d bytes" % (name, os.path.getsize(path)))
    print("  assets/icon.tga              %7d bytes" % os.path.getsize(os.path.join(addon, "assets", "icon.tga")))


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    sys.exit(main(sys.argv[1], sys.argv[2], sys.argv[3]))
