"""Generate the unified Khata brand assets (logo, app icons, favicons).

Run from the repo root:  python assets/branding/generate_branding.py

One master mark is drawn here and every launcher icon, favicon, and web
icon is derived from it, so all surfaces stay visually consistent.
"""

import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BRAND = os.path.join(ROOT, "assets", "branding")

DARK = (16, 59, 49)          # #103b31
DARK_MID = (35, 100, 81)     # #236451
LIGHT = (211, 239, 182)      # #d3efb6
CREAM = (247, 246, 241)      # #f7f6f1


def _find_font():
    candidates = [
        r"C:\Windows\Fonts\bahnschrift.ttf",
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\segoeuib.ttf",
        r"C:\Windows\Fonts\DejaVuSans-Bold.ttf",
    ]
    for path in candidates:
        if os.path.exists(path):
            return path
    raise FileNotFoundError("No suitable bold sans-serif font found")


FONT_PATH = _find_font()


def _diagonal_gradient(size, c1, c2):
    w, h = size
    x = np.linspace(0.0, 1.0, w, dtype=np.float32)[None, :]
    y = np.linspace(0.0, 1.0, h, dtype=np.float32)[:, None]
    t = ((x + y) / 2.0)[..., None]
    a = np.array(c1, dtype=np.float32)
    b = np.array(c2, dtype=np.float32)
    grad = a * (1.0 - t) + b * t
    return Image.fromarray(grad.astype(np.uint8), "RGB")


def _rounded_mask(size, radius):
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return mask


def _hex(color, alpha_hex):
    """Return an RGBA tuple for a base RGB tuple and 2-char hex alpha."""
    return color + (int(alpha_hex, 16),)


def draw_mark(size=1024, bleed=False):
    """Draw the core mark: dark-green square with a light 'K' and ledger lines."""
    base = _diagonal_gradient((size, size), DARK, DARK_MID)
    mask = Image.new("L", (size, size), 255) if bleed else _rounded_mask((size, size), int(size * 0.22))
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    img.paste(base, (0, 0), mask)
    d = ImageDraw.Draw(img)

    if not bleed:
        inset = int(size * 0.055)
        ring_radius = max(0, int(size * 0.22) - inset)
        d.rounded_rectangle(
            [inset, inset, size - 1 - inset, size - 1 - inset],
            radius=ring_radius,
            outline=_hex(LIGHT, "38"),
            width=max(2, int(size * 0.007)),
        )

    # The "K"
    font = ImageFont.truetype(FONT_PATH, int(size * 0.50))
    d.text((size * 0.5, size * 0.44), "K", font=font, fill=LIGHT, anchor="mm")

    # Ledger rows — three account-book lines under the letter.
    bar_w = size * 0.30
    bar_h = size * 0.020
    gap = size * 0.052
    x0 = size * 0.5 - bar_w / 2
    x1 = size * 0.5 + bar_w / 2
    y0 = size * 0.70
    for i in range(3):
        y = y0 + i * (bar_h + gap)
        d.rounded_rectangle([x0, y, x1, y + bar_h], radius=bar_h / 2, fill=_hex(LIGHT, "66"))

    return img


def draw_lockup(mark_size=140, text="Khata", tagline="Shop dues, made clear", width=1200, height=630):
    """Horizontal lockup for open-graph / header use."""
    img = Image.new("RGBA", (width, height), _hex(DARK, "FF"))
    # subtle diagonal wash
    wash = _diagonal_gradient((width, height), DARK, DARK_MID)
    img.paste(wash, (0, 0))

    mark = draw_mark(mark_size).resize((mark_size, mark_size), Image.LANCZOS)
    mark = mark.convert("RGBA")

    padding_x = int(width * 0.07)
    mark_y = (height - mark_size) // 2
    img.alpha_composite(mark, (padding_x, mark_y))

    d = ImageDraw.Draw(img)
    text_x = padding_x + mark_size + int(width * 0.04)
    title_font = ImageFont.truetype(FONT_PATH, int(height * 0.19))
    tag_font = ImageFont.truetype(FONT_PATH, int(height * 0.062))

    d.text((text_x, int(height * 0.36)), text, font=title_font, fill=LIGHT, anchor="lm")
    d.text((text_x, int(height * 0.36) + int(height * 0.22)), tagline, font=tag_font, fill=_hex(LIGHT, "C8"), anchor="lm")
    return img


def _save_scaled(master, path, size):
    master.resize((size, size), Image.LANCZOS).save(path)


def main():
    os.makedirs(BRAND, exist_ok=True)

    mark = draw_mark(1024)
    maskable = draw_mark(1024, bleed=True)

    # Master source assets
    mark.save(os.path.join(BRAND, "logo.png"))
    maskable.save(os.path.join(BRAND, "logo-maskable.png"))
    lockup = draw_lockup()
    lockup.save(os.path.join(BRAND, "logo-lockup.png"))

    # Android launcher icons (legacy mipmap densities)
    android_densities = {
        "mdpi": 48,
        "hdpi": 72,
        "xhdpi": 96,
        "xxhdpi": 144,
        "xxxhdpi": 192,
    }
    for density, px in android_densities.items():
        dst = os.path.join(ROOT, "android", "app", "src", "main", "res", f"mipmap-{density}", "ic_launcher.png")
        _save_scaled(mark, dst, px)

    # Flutter web icons
    web_icons = os.path.join(ROOT, "web", "icons")
    os.makedirs(web_icons, exist_ok=True)
    _save_scaled(mark, os.path.join(web_icons, "Icon-192.png"), 192)
    _save_scaled(mark, os.path.join(web_icons, "Icon-512.png"), 512)
    _save_scaled(maskable, os.path.join(web_icons, "Icon-maskable-192.png"), 192)
    _save_scaled(maskable, os.path.join(web_icons, "Icon-maskable-512.png"), 512)

    # Favicon for the Flutter web scaffold
    fav = os.path.join(ROOT, "web", "favicon.png")
    _save_scaled(mark, fav, 48)

    # Download site assets
    site = os.path.join(ROOT, "download-site", "public")
    os.makedirs(site, exist_ok=True)
    _save_scaled(mark, os.path.join(site, "favicon.png"), 48)
    _save_scaled(mark, os.path.join(site, "apple-touch-icon.png"), 180)
    _save_scaled(mark, os.path.join(site, "icon-192.png"), 192)
    _save_scaled(mark, os.path.join(site, "icon-512.png"), 512)
    mark.save(os.path.join(site, "favicon.ico"), sizes=[(16, 16), (32, 32), (48, 48)])

    # Open-graph share image
    _save_scaled(lockup, os.path.join(site, "og-image.png"), 1200)
    lockup.save(os.path.join(site, "og-image.png"))

    print("Brand assets generated under", BRAND)


if __name__ == "__main__":
    main()
