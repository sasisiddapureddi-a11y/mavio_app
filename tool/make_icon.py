#!/usr/bin/env python3
"""Generates minimal valid PNG icons for Mavio app using only stdlib."""
import struct, zlib, os

def write_png(path, width, height, r, g, b):
    def chunk(tag, data):
        raw = tag + data
        return struct.pack('>I', len(data)) + raw + struct.pack('>I', zlib.crc32(raw) & 0xffffffff)

    sig = b'\x89PNG\r\n\x1a\n'
    ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0))
    rows = b''.join(b'\x00' + bytes([r, g, b] * width) for _ in range(height))
    idat = chunk(b'IDAT', zlib.compress(rows, 9))
    iend = chunk(b'IEND', b'')

    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(sig + ihdr + idat + iend)
    print(f'Written: {path}')

if __name__ == '__main__':
    write_png('assets/icon/app_icon.png', 1024, 1024, 0xFF, 0x6B, 0x00)
    write_png('assets/icon/app_icon_fg.png', 1024, 1024, 0xFF, 0xFF, 0xFF)
    print('Icons generated.')
