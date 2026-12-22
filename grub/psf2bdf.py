"""Convert a Linux console font (PSF1/PSF2, optionally gzipped) to BDF.

grub-mkfont reads fonts through FreeType, which does not understand PSF, so
grub-theme.sh turns the Terminus console fonts into BDF first. Only the glyphs
listed in the font's Unicode table are kept.

Usage: python3 psf2bdf.py FONT.psf.gz OUT.bdf FAMILY WEIGHT
"""
import gzip
import struct
import sys


def read_psf(data):
    """Return (width, height, glyphs, {codepoint: glyph index})."""
    cmap = {}
    if data[:2] == b'\x36\x04':  # PSF1: 8 px wide, 256 or 512 glyphs, UCS-2 table
        mode, height = data[2], data[3]
        width, count = 8, 512 if mode & 1 else 256
        glyphs = [data[4 + i * height:4 + (i + 1) * height] for i in range(count)]
        p = 4 + count * height
        for i in range(count):
            in_sequence = False  # after 0xFFFE come combining sequences: skip them
            while True:
                (u,) = struct.unpack('<H', data[p:p + 2])
                p += 2
                if u == 0xFFFF:
                    break
                if u == 0xFFFE:
                    in_sequence = True
                elif not in_sequence:
                    cmap.setdefault(u, i)
        return width, height, glyphs, cmap

    magic, _, header, _, count, size, height, width = struct.unpack('<8I', data[:32])
    if magic != 0x864AB572:
        sys.exit('error: not a PSF font')
    glyphs = [data[header + i * size:header + (i + 1) * size] for i in range(count)]
    p = header + count * size
    for i in range(count):  # UTF-8 table: 0xFE starts sequences, 0xFF ends the entry
        end = data.index(b'\xff', p)
        for ch in data[p:end].split(b'\xfe')[0].decode('utf-8', 'ignore'):
            cmap.setdefault(ord(ch), i)
        p = end + 1
    return width, height, glyphs, cmap


def main():
    src, dst, family, weight = sys.argv[1:5]
    with gzip.open(src) if src.endswith('.gz') else open(src, 'rb') as f:
        width, height, glyphs, cmap = read_psf(f.read())
    row = (width + 7) // 8
    descent = height // 5
    # SIZE at 72 dpi and PIXEL_SIZE make FreeType report the strike as `height`
    # pixels, so grub-mkfont -s HEIGHT finds it.
    out = ['STARTFONT 2.1', f'FONT -{family}-{weight}-{height}',
           f'SIZE {height} 72 72', f'FONTBOUNDINGBOX {width} {height} 0 {-descent}',
           'STARTPROPERTIES 5', f'PIXEL_SIZE {height}', f'FAMILY_NAME "{family}"',
           f'WEIGHT_NAME "{weight}"', f'FONT_ASCENT {height - descent}',
           f'FONT_DESCENT {descent}', 'ENDPROPERTIES', f'CHARS {len(cmap)}']
    for cp, gi in sorted(cmap.items()):
        g = glyphs[gi]
        out += [f'STARTCHAR U+{cp:04X}', f'ENCODING {cp}',
                f'SWIDTH {width * 1000 // height} 0', f'DWIDTH {width} 0',
                f'BBX {width} {height} 0 {-descent}', 'BITMAP']
        out += [g[r * row:(r + 1) * row].hex().upper() for r in range(height)]
        out.append('ENDCHAR')
    out.append('ENDFONT')
    with open(dst, 'w') as f:
        f.write('\n'.join(out) + '\n')


if __name__ == '__main__':
    main()
