"""Builds the add-on's texture assets from the original icon.

  * skinning-marker.tga : the original pelt-and-blade marker with a black outline baked in.
                          The original drew its outline with eight offset copies of the icon per pin;
                          baking it turns nine textures per map icon into one. Since 2.6.2
                          make_marker.py then lightens it and widens the rim: this is the first step.
  * tier-ring.tga       : a plain white ring, tinted at run time to show the leather tier.
  * tier-dot.tga        : a white disc in a dark rim, for the small markers that stand for the
                          spots when the map is zoomed out to a continent or the world.

Usage: python -I build_assets.py <original-icon.tga> <assets-output-dir> <preview-output-dir>
"""
import math
import os
import struct
import sys
import zlib

INF = float('inf')
MARKER_SCALE = 0.90     # the artwork is shrunk slightly to make room for its outline
OUTLINE_RADIUS = 4.0    # texture pixels; the original outline was about one pixel at 28px display
RING_SIZE = 64
RING_INNER, RING_OUTER = 0.80, 0.985   # as a fraction of the ring texture's half size
DOT_SIZE = 32
DOT_DISC, DOT_EDGE = 0.58, 0.95        # as a fraction of the dot texture's half size


# ----------------------------------------------------------------------------------------------
# file formats
# ----------------------------------------------------------------------------------------------

def read_tga(path):
    header = open(path, 'rb').read(18)
    idlen, cmaptype, imgtype, _f, _l, _b, _x, _y, w, h, bpp, desc = struct.unpack('<BBBHHBHHHHBB', header)
    if imgtype != 2 or bpp != 32 or cmaptype != 0 or not desc & 0x20:
        raise ValueError('expected an uncompressed top-origin 32-bit TGA, got type %d, %d bpp, descriptor 0x%02x' % (imgtype, bpp, desc))
    raw = open(path, 'rb').read()[18 + idlen:18 + idlen + w * h * 4]
    pixels = [[None] * w for _ in range(h)]
    for y in range(h):
        row = pixels[y]
        base = y * w * 4
        for x in range(w):
            o = base + x * 4
            b, g, r, a = raw[o], raw[o + 1], raw[o + 2], raw[o + 3]
            row[x] = (r / 255.0, g / 255.0, b / 255.0, a / 255.0)
    return w, h, pixels


def write_tga(path, w, h, pixels):
    out = bytearray(struct.pack('<BBBHHBHHHHBB', 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 0x28))
    for row in pixels:
        for r, g, b, a in row:
            out += bytes((int(round(b * 255)), int(round(g * 255)), int(round(r * 255)), int(round(a * 255))))
    with open(path, 'wb') as handle:
        handle.write(out)


def write_png(path, w, h, pixels):
    def chunk(kind, payload):
        return struct.pack('>I', len(payload)) + kind + payload + struct.pack('>I', zlib.crc32(kind + payload) & 0xffffffff)
    scanlines = b''.join(b'\x00' + bytes(v for px in row for v in px) for row in pixels)
    with open(path, 'wb') as handle:
        handle.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
                     + chunk(b'IDAT', zlib.compress(scanlines, 9)) + chunk(b'IEND', b''))


# ----------------------------------------------------------------------------------------------
# image maths
# ----------------------------------------------------------------------------------------------

def _premultiply(pixels):
    return [[(r * a, g * a, b * a, a) for r, g, b, a in row] for row in pixels]


def _bilinear(pm, x, y):
    """Sample a premultiplied image at continuous coordinates (integer values sit on pixel edges)."""
    h, w = len(pm), len(pm[0])
    x = min(max(x, 0.0), w - 1.000001)
    y = min(max(y, 0.0), h - 1.000001)
    x0, y0 = int(x), int(y)
    tx, ty = x - x0, y - y0
    p00, p10, p01, p11 = pm[y0][x0], pm[y0][x0 + 1], pm[y0 + 1][x0], pm[y0 + 1][x0 + 1]
    top = [p00[i] + (p10[i] - p00[i]) * tx for i in range(4)]
    bottom = [p01[i] + (p11[i] - p01[i]) * tx for i in range(4)]
    return [top[i] + (bottom[i] - top[i]) * ty for i in range(4)]


def _edt_1d(f):
    """Squared distance transform of a 1-D sampled function (Felzenszwalb & Huttenlocher)."""
    n = len(f)
    d, v, z = [0.0] * n, [0] * n, [0.0] * (n + 1)
    k = 0
    z[0], z[1] = -INF, INF
    for q in range(1, n):
        s = ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2.0 * q - 2.0 * v[k])
        while s <= z[k]:
            k -= 1
            s = ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2.0 * q - 2.0 * v[k])
        k += 1
        v[k], z[k], z[k + 1] = q, s, INF
    k = 0
    for q in range(n):
        while z[k + 1] < q:
            k += 1
        d[q] = (q - v[k]) ** 2 + f[v[k]]
    return d


def distance_to_solid(alpha):
    """Euclidean distance (in pixels) from each pixel to the nearest pixel with alpha >= 0.5."""
    h, w = len(alpha), len(alpha[0])
    big = 1e10
    grid = [[0.0 if a >= 0.5 else big for a in row] for row in alpha]
    for x in range(w):
        column = [grid[y][x] for y in range(h)]
        if all(value == big for value in column):
            continue
        transformed = _edt_1d(column)
        for y in range(h):
            grid[y][x] = transformed[y]
    for y in range(h):
        if any(value < big for value in grid[y]):
            grid[y] = _edt_1d(grid[y])
    return [[math.sqrt(value) for value in row] for row in grid]


def bake_outline(pixels, scale=MARKER_SCALE, radius=OUTLINE_RADIUS):
    w, h = len(pixels[0]), len(pixels)
    pm = _premultiply(pixels)
    icon, alpha = [], []
    for y in range(h):
        icon_row, alpha_row = [], []
        for x in range(w):
            acc = [0.0, 0.0, 0.0, 0.0]
            for dx in (0.25, 0.75):       # 2x2 supersampling keeps the minified edges smooth
                for dy in (0.25, 0.75):
                    tap = _bilinear(pm, (x + dx - w / 2.0) / scale + w / 2.0, (y + dy - h / 2.0) / scale + h / 2.0)
                    for i in range(4):
                        acc[i] += tap[i] * 0.25
            icon_row.append(acc)
            alpha_row.append(acc[3])
        icon.append(icon_row)
        alpha.append(alpha_row)
    distance = distance_to_solid(alpha)
    out = []
    for y in range(h):
        row = []
        for x in range(w):
            r, g, b, a = icon[y][x]
            outline = min(1.0, max(0.0, radius + 0.5 - distance[y][x])) * 0.94 * (1.0 - a)
            total = a + outline
            if total <= 0.0:
                row.append((0.0, 0.0, 0.0, 0.0))
            else:
                row.append((r / total, g / total, b / total, total))
        out.append(row)
    return w, h, out


def make_ring(size=RING_SIZE, inner=RING_INNER, outer=RING_OUTER):
    half = size / 2.0
    rows = []
    for y in range(size):
        row = []
        for x in range(size):
            r = math.hypot(x + 0.5 - half, y + 0.5 - half) / half
            coverage = min((r - inner) * half + 0.5, (outer - r) * half + 0.5)
            row.append((1.0, 1.0, 1.0, min(1.0, max(0.0, coverage))))
        rows.append(row)
    return size, size, rows


def make_dot(size=DOT_SIZE, disc=DOT_DISC, edge=DOT_EDGE):
    """A white disc inside a dark rim. The rim is baked in, so the dot is one texture."""
    half = size / 2.0
    rows = []
    for y in range(size):
        row = []
        for x in range(size):
            r = math.hypot(x + 0.5 - half, y + 0.5 - half) / half
            whole = min((edge - r) * half + 0.5, 1.0)   # how much of the pixel the dot covers
            core = min((disc - r) * half + 0.5, 1.0)    # and how much of the pixel the white core does
            share = max(0.0, core) / whole if whole > 0 else 0.0
            row.append((share, share, share, max(0.0, whole)))
        rows.append(row)
    return size, size, rows


# ----------------------------------------------------------------------------------------------
# preview
# ----------------------------------------------------------------------------------------------

TIERS = [('light', (0.91, 0.88, 0.82)), ('medium', (0.35, 0.77, 0.35)), ('heavy', (0.29, 0.61, 0.94)),
         ('thick', (0.94, 0.63, 0.16)), ('rugged', (0.88, 0.29, 0.29)), ('locked', (0.54, 0.54, 0.54))]


def _blit(canvas, texture, cx, cy, size, tint, alpha=1.0, crop=(0.06, 0.94)):
    """Draw `texture` centred at (cx, cy) with a display size of `size` canvas pixels.

    Samples with a bilinear filter, the way the client draws a texture at a size other than its own.
    """
    th, tw = len(texture), len(texture[0])
    x0, y0 = int(cx - size / 2), int(cy - size / 2)
    x1, y1 = x0 + int(size), y0 + int(size)
    ch, cw = len(canvas), len(canvas[0])
    span = crop[1] - crop[0]
    for cy_i in range(max(0, y0), min(ch, y1)):
        sy = (crop[0] + span * (cy_i + 0.5 - y0) / size) * th - 0.5
        for cx_i in range(max(0, x0), min(cw, x1)):
            sx = (crop[0] + span * (cx_i + 0.5 - x0) / size) * tw - 0.5
            r, g, b, a = _bilinear(texture, sx, sy)
            a *= alpha
            if a <= 0.0:
                continue
            dst = canvas[cy_i][cx_i]
            for i, value in enumerate((r * tint[0], g * tint[1], b * tint[2])):
                dst[i] = value * a + dst[i] * (1.0 - a)


def preview(marker, ring, path, scale=5, icon_px=28):
    """Map icons on two backgrounds (tan and snow), plus a minimap-size row."""
    size = icon_px * scale
    ring_size, shadow_size = size * 1.55, size * 1.55 + 2 * scale
    cell, margin, mini_h = int(shadow_size) + 24, 20, 70
    w, h = margin + len(TIERS) * cell, 2 * cell + mini_h
    canvas = [[[0.55, 0.50, 0.34, 1.0] for _ in range(w)] for _ in range(h)]   # tan map
    for y in range(cell, h):
        for x in range(w):
            canvas[y][x] = [0.93, 0.93, 0.95, 1.0]                            # snow map
    for base_y in (cell // 2, cell + cell // 2):
        for index, (_, colour) in enumerate(TIERS):
            cx = margin + index * cell + cell // 2
            # the ring is drawn whole; only the marker keeps the original 6% border crop
            _blit(canvas, ring, cx, base_y, shadow_size, (0.0, 0.0, 0.0), alpha=0.85, crop=(0.0, 1.0))
            _blit(canvas, ring, cx, base_y, ring_size, colour, crop=(0.0, 1.0))
            dimmed = 0.55 if colour == TIERS[-1][1] else 1.0
            _blit(canvas, marker, cx, base_y, size, (1.0, 1.0, 1.0), alpha=dimmed)
    for index in range(len(TIERS)):                                         # minimap size, no ring
        _blit(canvas, marker, margin + 60 + index * 80, 2 * cell + mini_h // 2, 18 * scale, (1.0, 1.0, 1.0))
    write_png(path, w, h, [[tuple(int(round(c * 255)) for c in px) for px in row] for row in canvas])


# ----------------------------------------------------------------------------------------------

def main(source, assets_dir, preview_dir):
    w, h, pixels = read_tga(source)
    marker = bake_outline(pixels)
    ring = make_ring()
    dot = make_dot()
    os.makedirs(assets_dir, exist_ok=True)
    os.makedirs(preview_dir, exist_ok=True)
    write_tga(os.path.join(assets_dir, 'skinning-marker.tga'), *marker)
    write_tga(os.path.join(assets_dir, 'tier-ring.tga'), *ring)
    write_tga(os.path.join(assets_dir, 'tier-dot.tga'), *dot)
    preview(marker[2], ring[2], os.path.join(preview_dir, 'assets_preview.png'))
    for name, (mw, mh, data) in (('skinning-marker.tga', marker), ('tier-ring.tga', ring), ('tier-dot.tga', dot)):
        opaque = sum(1 for row in data for px in row if px[3] >= 0.99)
        partial = sum(1 for row in data for px in row if 0.01 < px[3] < 0.99)
        print('%-22s %dx%d, %6d bytes | opaque px %5d, edge px %5d' % (
            name, mw, mh, os.path.getsize(os.path.join(assets_dir, name)), opaque, partial))
    print('preview: %s' % os.path.join(preview_dir, 'assets_preview.png'))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1], sys.argv[2], sys.argv[3]))
