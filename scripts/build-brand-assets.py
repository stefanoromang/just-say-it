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
# The icon is the notebook, pen and microphone alone, with a clear background (no tile).
# Apple's on-device Vision lifts them off the artwork's dark tile; see scripts/cutout.swift.
import shutil
import tempfile
from PIL import ImageFilter
scale = image.width / 2000
tile = image.crop(tuple(round(v * scale) for v in (560, 112, 1440, 992)))
w = tile.width
with tempfile.TemporaryDirectory() as work:
    tile.crop(tuple(round(w * v) for v in (0.06, 0.03, 0.96, 0.86))).save(work + '/art.png')
    subprocess.run(['swift', str(root / 'scripts/cutout.swift'), work + '/art.png', work + '/cut.png'], check=True)
    cut = Image.open(work + '/cut.png').convert('RGBA')
cut = cut.crop(cut.getchannel('A').getbbox())

def subject_icon(size, fill):
    """The cut-out centered on a clear square, `fill` of its width, over a soft shadow so it reads on any background."""
    big = size * 2
    ratio = big * fill / max(cut.size)
    art = cut.resize((round(cut.width * ratio), round(cut.height * ratio)), Image.Resampling.LANCZOS)
    at = ((big - art.width) // 2, (big - art.height) // 2)
    shadow = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    shadow.paste((8, 12, 24, 120), (at[0], at[1] + round(big * 0.012)), art.getchannel('A'))
    out = shadow.filter(ImageFilter.GaussianBlur(big * 0.012))
    out.alpha_composite(art, at)
    return out.resize((size, size), Image.Resampling.LANCZOS)

icon = subject_icon(1024, 0.96)
mac = subject_icon(1024, 0.90)   # a little air around it, like other Mac icons without a tile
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
shutil.rmtree(iconset)
# Clear corners (no tile left) and a solid subject in the middle.
assert all(icon.getpixel(p)[3] == 0 for p in ((0, 0), (1023, 0), (0, 1023), (1023, 1023), (60, 60))) and icon.getpixel((512, 512))[3] == 255
print('Created PNG / ICO / ICNS from supplied artwork. Original retained in assets/brand/.')
