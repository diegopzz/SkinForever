"""Decodes the add-on's TGA icon (uncompressed or RLE, 24/32 bpp) and prints shape/colour facts.

Usage: python -I inspect_tga.py <icon.tga>
"""
import os
import struct
import sys


def decode(path):
    data = open(path, 'rb').read()
    idlen, _cmaptype, imgtype, _first, _len, _cmapbpp, _xo, _yo, w, h, bpp, desc = struct.unpack('<BBBHHBHHHHBB', data[:18])
    step = bpp // 8
    pixels = bytearray(w * h * step)
    pos = 18 + idlen
    if imgtype == 10:  # RLE true-color
        out = 0
        while out < len(pixels):
            packet = data[pos]
            pos += 1
            if packet & 0x80:
                count = (packet & 0x7F) + 1
                run = data[pos:pos + step]
                pos += step
                for _ in range(count):
                    pixels[out:out + step] = run
                    out += step
            else:
                count = (packet + 1) * step
                pixels[out:out + count] = data[pos:pos + count]
                pos += count
                out += count
    else:
        pixels[:] = data[pos:pos + len(pixels)]
    return w, h, step, pixels, imgtype, bpp, bool(desc & 32)


def main(path):
    w, h, step, px, imgtype, bpp, top_origin = decode(path)
    print('%s: %d bytes | image type %s | %dx%d | %d bpp | top-origin=%s' % (
        os.path.basename(path), os.path.getsize(path), imgtype, w, h, bpp, top_origin))
    alpha = [px[k + step - 1] for k in range(0, len(px), step)]
    visible = [(px[k + 2], px[k + 1], px[k]) for k in range(0, len(px), step) if px[k + step - 1] > 32]
    count = max(1, len(visible))
    average = tuple(sum(c[j] for c in visible) // count for j in range(3))
    saturation = sum(max(c) - min(c) for c in visible) // count
    print('alpha min %d max %d | fully opaque px %d/%d | visible px %d | average visible RGB %s | avg saturation %d' % (
        min(alpha), max(alpha), sum(a == 255 for a in alpha), w * h, len(visible), average, saturation))
    for row_y in range(0, h, max(1, h // 34)):
        row = ''
        for col_x in range(0, w, max(1, w // 68)):
            k = (row_y * w + col_x) * step
            if px[k + step - 1] < 40:
                row += ' '
                continue
            r, g, b = px[k + 2], px[k + 1], px[k]
            lum = (r * 299 + g * 587 + b * 114) // 1000
            row += '.' if lum < 70 else ('+' if lum < 170 else '#')
        print(row)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
