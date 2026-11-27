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
# The JPEG's checkerboard is a real background. Crop to the icon, then mask its outside corners.
scale = image.width / 2000
icon = image.crop(tuple(round(v * scale) for v in (560, 112, 1440, 992))).resize((1024, 1024), Image.Resampling.LANCZOS).convert('RGBA')
mask = Image.new('L', (1024, 1024), 0)
ImageDraw.Draw(mask).rounded_rectangle((0, 0, 1023, 1023), radius=202, fill=255)
icon.putalpha(mask)
brand = source.parent
icon.save(brand / 'app-icon.png', optimize=True)
icon.resize((512, 512), Image.Resampling.LANCZOS).save(root / 'docs/icon.png', optimize=True)
icon.save(root / 'windows/JustSayIt/AppIcon.ico', sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
iconset = root / 'build/Brand.iconset'
iconset.mkdir(parents=True, exist_ok=True)
for size in (16, 32, 128, 256, 512):
    for scale in (1, 2):
        suffix = '@2x' if scale == 2 else ''
        icon.resize((size * scale, size * scale), Image.Resampling.LANCZOS).save(iconset / f'icon_{size}x{size}{suffix}.png')
subprocess.run(['iconutil', '-c', 'icns', str(iconset), '-o', str(brand / 'AppIcon.icns')], check=True)
assert icon.getpixel((0, 0))[3] == 0 and icon.getpixel((512, 512))[3] == 255
print('Created PNG / ICO / ICNS from supplied artwork. Original retained in assets/brand/.')
