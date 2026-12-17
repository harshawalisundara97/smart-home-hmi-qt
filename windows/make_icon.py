"""Build windows/app.ico from the dark Compass mark (run by the Windows CI build)."""
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parent.parent
src = Image.open(root / "assets/brand/compass-mark-dark.jpg").convert("RGBA")
w, h = src.size
side = int(min(w, h) * 0.69)          # tight square around the disc
left, top = (w - side) // 2, (h - side) // 2
icon = src.crop((left, top, left + side, top + side))
icon.save(root / "windows/app.ico", sizes=[(s, s) for s in (16, 24, 32, 48, 64, 128, 256)])
print("wrote windows/app.ico")
