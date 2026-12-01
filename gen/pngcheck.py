"""KM1 pngcheck — 部品の見本の画像（components/*/preview*.png）が空（1 色だけ）になっていないか調べる。
Checks that no component preview PNG is blank (a single colour). The PDF catalogue is built from these images,
so a blank shot would silently ship an empty page (2026-12-01: CompareTable was shot without its scripts)."""
import glob, os, sys
from PIL import Image, ImageChops
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
bad = []
files = sorted(glob.glob(os.path.join(ROOT, 'components', '*', 'preview*.png')))
for f in files:
    im = Image.open(f).convert('RGB')
    if ImageChops.difference(im, Image.new('RGB', im.size, im.getpixel((0, 0)))).getbbox() is None:
        bad.append(os.path.relpath(f, ROOT))
for b in bad: print('FAIL KM1-BLANK', b, '— 見本の画像が空 / blank preview image')
print(f'pngcheck: {len(files)} 枚、FAIL {len(bad)} / {len(files)} images, FAIL {len(bad)}')
sys.exit(1 if bad else 0)
