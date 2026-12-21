#!/usr/bin/env python3
"""Developer-only asset conversion. Uses the user's exact artwork, not generated replacements."""
from pathlib import Path
import subprocess
import sys
from PIL import Image, ImageDraw

root = Path(__file__).resolve().parent.parent
source = root / 'assets/brand/logo-original.jpeg'
if len(sys.argv) > 1:
    import shutil
    source.parent.mkdir(parents=True, exist_ok=True)
    if source.exists():
        raise SystemExit('Original artwork already exists; refusing to overwrite it.')
    shutil.copy2(sys.argv[1], source)
image = Image.open(source).convert('RGB')
assert abs(image.width / image.height - 2000 / 1116) < 0.01, 'Recheck the artwork crop if source composition changes.'
# The JPEG's checkerboard is a real background. Take the tile, then zoom on the notebook, pen and
# microphone so they fill the icon: the caption and the old edge fall outside, which keeps it clear at small sizes.
from PIL import ImageFilter, ImageEnhance
scale = image.width / 2000
tile = image.crop(tuple(round(v * scale) for v in (560, 112, 1440, 992)))
w = tile.width
art = tile.crop(tuple(round(w * v) for v in (0.1225, 0.0745, 0.9025, 0.8545))).resize((1024, 1024), Image.Resampling.LANCZOS)
art = ImageEnhance.Contrast(ImageEnhance.Color(art).enhance(1.08)).enhance(1.05)

def tile_icon(size):
    """The artwork on a rounded tile with a fresh silver edge, drawn 4x and scaled down for smooth corners."""
    big = size * 4
    mask = Image.new('L', (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, big - 1, big - 1), radius=round(big * 0.2237), fill=255)
    out = art.resize((big, big), Image.Resampling.LANCZOS).convert('RGBA')
    edge = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    stroke = max(4, round(big * 0.012))
    ImageDraw.Draw(edge).rounded_rectangle((stroke // 2, stroke // 2, big - 1 - stroke // 2, big - 1 - stroke // 2),
                                           radius=round(big * 0.2237) - stroke // 2, outline=(176, 188, 210, 150), width=stroke)
    out = Image.alpha_composite(out, edge)
    out.putalpha(mask)
    return out.resize((size, size), Image.Resampling.LANCZOS)

icon = tile_icon(1024)
# Mac icons sit on Apple's grid: an 824-point tile in a 1024 canvas with a soft shadow, so it matches its neighbours in the Dock.
mac = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
shadow = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
shadow.paste((0, 0, 0, 110), (100, 112), tile_icon(824).split()[3])
mac = Image.alpha_composite(mac, shadow.filter(ImageFilter.GaussianBlur(14)))
mac.alpha_composite(tile_icon(824), (100, 100))
brand = source.parent
icon.save(brand / 'app-icon.png', optimize=True)
icon.resize((512, 512), Image.Resampling.LANCZOS).save(root / 'docs/icon.png', optimize=True)
icon.save(root / 'windows/JustSayIt/AppIcon.ico', sizes=[(16, 16), (20, 20), (24, 24), (32, 32), (40, 40), (48, 48), (64, 64), (128, 128), (256, 256)])
iconset = root / 'build/Brand.iconset'
iconset.mkdir(parents=True, exist_ok=True)
for size in (16, 32, 128, 256, 512):
    for scale in (1, 2):
        suffix = '@2x' if scale == 2 else ''
        mac.resize((size * scale, size * scale), Image.Resampling.LANCZOS).save(iconset / f'icon_{size}x{size}{suffix}.png')
subprocess.run(['iconutil', '-c', 'icns', str(iconset), '-o', str(brand / 'AppIcon.icns')], check=True)
import shutil
shutil.rmtree(iconset)
assert icon.getpixel((0, 0))[3] == 0 and icon.getpixel((512, 512))[3] == 255 and mac.getpixel((40, 40))[3] == 0
print('Created PNG / ICO / ICNS from supplied artwork. Original retained in assets/brand/.')
