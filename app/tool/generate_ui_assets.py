"""Generate AmolNama decorative UI assets (transparent PNGs) into assets/images/.

Original flat illustrations drawn with PIL at 3x supersampling:
emerald/sage mosque silhouettes, gold arch outlines, low-contrast pattern,
crescent + lantern, botanical corner leaves, subtle paper texture and three
onboarding illustrations. Re-run:  python tool/generate_ui_assets.py
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "images"
S = 3  # supersampling factor

EMERALD = (21, 93, 66, 255)
DEEP = (13, 59, 46, 255)
GREEN2 = (40, 122, 85, 255)
SAGE = (169, 194, 169, 255)
SAGE_LIGHT = (213, 228, 213, 255)
SAGE_FAINT = (229, 238, 229, 255)
GOLD = (198, 161, 91, 255)
GOLD_LIGHT = (232, 217, 181, 255)
CREAM = (251, 244, 223, 255)
PAPER = (250, 249, 245, 255)
WHITE = (255, 255, 255, 255)


def canvas(w, h, color=(0, 0, 0, 0)):
    return Image.new("RGBA", (w * S, h * S), color)


def save(img, name, size):
    img = img.resize((size[0], size[1]), Image.LANCZOS)
    OUT.mkdir(parents=True, exist_ok=True)
    img.save(OUT / name)
    print(name, size)


def crescent(d, cx, cy, r, color):
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
    # cut an offset circle by drawing transparent via a mask trick on the layer
    # handled by caller compositing; here simply draw bg-colored overlay circle
    # is not possible on transparency, so crescent is drawn on its own layer.
    layer = Image.new("RGBA", d.im.size if hasattr(d, "im") else (10, 10))


def draw_crescent(img, cx, cy, r, color):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    ld.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
    cut = Image.new("L", img.size, 0)
    cd = ImageDraw.Draw(cut)
    cd.ellipse([cx + r * 0.45 - r * 0.82, cy - r * 0.82, cx + r * 0.45 + r * 0.82, cy + r * 0.82], fill=255)
    alpha = layer.split()[3]
    from PIL import ImageChops

    alpha = ImageChops.subtract(alpha, cut)
    layer.putalpha(alpha)
    img.alpha_composite(layer)


def dome(d, cx, cy, w, h, color):
    d.ellipse([cx - w / 2, cy - h, cx + w / 2, cy + h * 0.4], fill=color)
    d.polygon([(cx - 6 * S, cy - h - 10 * S), (cx, cy - h - 30 * S), (cx + 6 * S, cy - h - 10 * S)], fill=color)


def minaret(d, x, base_y, height, color, win):
    w = 16 * S
    d.rectangle([x - w / 2, base_y - height, x + w / 2, base_y], fill=color)
    balcony_y = base_y - height + 55 * S
    d.rectangle([x - w * 0.9, balcony_y, x + w * 0.9, balcony_y + 10 * S], fill=color)
    d.polygon([(x - w * 0.8, base_y - height), (x, base_y - height - 38 * S), (x + w * 0.8, base_y - height)], fill=color)
    d.line([(x, base_y - height - 38 * S), (x, base_y - height - 52 * S)], fill=color, width=max(2, 2 * S))
    for yy in (balcony_y + 22 * S, balcony_y + 45 * S):
        d.ellipse([x - 3 * S, yy, x + 3 * S, yy + 10 * S], fill=win)


def mosque(img, cx, base_y, scale, color, win=CREAM):
    d = ImageDraw.Draw(img)
    u = S * scale  # unit px for this mosque
    # side wings
    d.rectangle([cx - 150 * u, base_y - 62 * u, cx + 150 * u, base_y], fill=color)
    # side domes
    dome(d, cx - 105 * u, base_y - 55 * u, 78 * u, 52 * u, color)
    dome(d, cx + 105 * u, base_y - 55 * u, 78 * u, 52 * u, color)
    # central block + main dome
    d.rectangle([cx - 72 * u, base_y - 95 * u, cx + 72 * u, base_y], fill=color)
    dome(d, cx, base_y - 88 * u, 128 * u, 105 * u, color)
    d.ellipse([cx - 7 * u, base_y - 205 * u, cx + 7 * u, base_y - 191 * u], fill=GOLD)
    # minarets
    minaret(d, cx - 185 * u, base_y, 210 * u, color, win)
    minaret(d, cx + 185 * u, base_y, 210 * u, color, win)
    # arched windows row
    for dx in (-120, -85, -45, 0, 45, 85, 120):
        wx, wy = cx + dx * u, base_y - 30 * u
        d.pieslice([wx - 8 * u, wy - 22 * u, wx + 8 * u, wy + 6 * u], 180, 360, fill=win)
        d.rectangle([wx - 8 * u, wy, wx + 8 * u, wy + 16 * u], fill=win)


def birds(d, points, color):
    for (x, y, r) in points:
        d.arc([x - r, y - r * 0.5, x, y + r * 0.5], 300, 540, fill=color, width=max(2, 2 * S))
        d.arc([x, y - r * 0.5, x + r, y + r * 0.5], 540, 780 - 540, fill=color, width=max(2, 2 * S)) if False else None
        d.arc([x, y - r * 0.5, x + r, y + r * 0.5], 0, 240, fill=color, width=max(2, 2 * S))


def leaf(d, x, y, length, angle_deg, color):
    a = math.radians(angle_deg)
    ux, uy = math.cos(a), math.sin(a)
    px, py = -uy, ux
    pts = []
    for t in [i / 12 for i in range(13)]:
        wdt = math.sin(math.pi * t) * length * 0.22
        pts.append((x + ux * length * t + px * wdt, y + uy * length * t + py * wdt))
    for t in [i / 12 for i in range(12, -1, -1)]:
        wdt = math.sin(math.pi * t) * length * 0.22
        pts.append((x + ux * length * t - px * wdt, y + uy * length * t - py * wdt))
    d.polygon(pts, fill=color)


def mosque_hero():
    img = canvas(900, 700)
    d = ImageDraw.Draw(img)
    mosque(img, 450 * S, 520 * S, 0.62, SAGE_LIGHT, win=PAPER)
    mosque(img, 450 * S, 600 * S, 0.95, EMERALD)
    draw_crescent(img, 450 * S, 175 * S, 34 * S, GOLD)
    birds(d, [(250 * S, 200 * S, 14 * S), (660 * S, 160 * S, 11 * S), (590 * S, 230 * S, 9 * S)], GREEN2)
    # ground wave
    d.polygon([(0, 600 * S), (220 * S, 640 * S), (480 * S, 610 * S), (900 * S, 655 * S), (900 * S, 700 * S), (0, 700 * S)], fill=SAGE_FAINT)
    save(img, "mosque_hero.png", (900, 700))


def mosque_landscape():
    img = canvas(1200, 520)
    d = ImageDraw.Draw(img)
    d.ellipse([880 * S, 60 * S, 980 * S, 160 * S], fill=GOLD_LIGHT)
    d.polygon([(0, 330 * S), (260 * S, 250 * S), (560 * S, 320 * S), (900 * S, 260 * S), (1200 * S, 330 * S), (1200 * S, 520 * S), (0, 520 * S)], fill=SAGE_LIGHT)
    mosque(img, 600 * S, 402 * S, 0.72, EMERALD)
    d.polygon([(0, 420 * S), (320 * S, 360 * S), (700 * S, 425 * S), (1200 * S, 380 * S), (1200 * S, 520 * S), (0, 520 * S)], fill=SAGE)
    for (x, y) in [(140, 430), (1020, 420), (300, 460), (880, 460)]:
        d.rectangle([(x - 3) * S, (y - 16) * S, (x + 3) * S, y * S], fill=DEEP)
        d.ellipse([(x - 20) * S, (y - 48) * S, (x + 20) * S, (y - 8) * S], fill=GREEN2)
    save(img, "mosque_landscape.png", (1200, 520))


def islamic_arch():
    img = canvas(800, 1000)
    d = ImageDraw.Draw(img)
    cx = 400 * S

    def arch_path(inset, color, width):
        top = 90 * S + inset
        pts = []
        for i in range(41):
            t = i / 40
            x = cx - (300 * S - inset) + t * 2 * (300 * S - inset)
            y = top + (abs(x - cx) / (300 * S - inset)) ** 2 * 190 * S
            pts.append((x, y))
        pts += [(cx + 300 * S - inset, 920 * S), (cx - 300 * S + inset, 920 * S)]
        d.line(pts + [pts[0]], fill=color, width=width, joint="curve")

    arch_path(0, GOLD, 4 * S)
    arch_path(26 * S, GOLD_LIGHT, 3 * S)
    arch_path(52 * S, GOLD, 2 * S)
    d.ellipse([cx - 10 * S, 46 * S, cx + 10 * S, 66 * S], outline=GOLD, width=3 * S)
    for sx in (-1, 1):
        for i, ang in enumerate((-70, -35, 0)):
            leaf(d, cx + sx * 290 * S, (880 - i * 34) * S, 52 * S, 180 + sx * 0 + (ang if sx < 0 else -ang) - (90 if sx > 0 else -90), GREEN2 if i % 2 == 0 else SAGE)
    save(img, "islamic_arch.png", (800, 1000))


def islamic_pattern():
    img = canvas(600, 600)
    d = ImageDraw.Draw(img)
    col = (21, 93, 66, 26)
    step = 100 * S
    for gy in range(-1, 7):
        for gx in range(-1, 7):
            cx, cy = gx * step + (50 * S if gy % 2 else 0), gy * step
            r = 38 * S
            # rotated square (diamond) + inner square, eight-point feel
            d.polygon([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], outline=col, width=2 * S)
            r2 = int(r * 0.55)
            d.rectangle([cx - r2, cy - r2, cx + r2, cy + r2], outline=col, width=2 * S)
            d.ellipse([cx - 4 * S, cy - 4 * S, cx + 4 * S, cy + 4 * S], fill=(198, 161, 91, 40))
    save(img, "islamic_pattern.png", (600, 600))


def crescent_lantern():
    img = canvas(600, 800)
    d = ImageDraw.Draw(img)
    draw_crescent(img, 300 * S, 150 * S, 62 * S, GOLD)
    x = 300 * S
    d.line([(x, 215 * S), (x, 300 * S)], fill=GOLD, width=4 * S)
    d.ellipse([x - 12 * S, 300 * S, x + 12 * S, 324 * S], outline=GOLD, width=4 * S)
    d.polygon([(x - 72 * S, 372 * S), (x - 34 * S, 330 * S), (x + 34 * S, 330 * S), (x + 72 * S, 372 * S)], fill=EMERALD)
    d.rectangle([x - 58 * S, 372 * S, x + 58 * S, 540 * S], outline=EMERALD, width=6 * S)
    d.rectangle([x - 42 * S, 392 * S, x + 42 * S, 520 * S], fill=CREAM)
    d.ellipse([x - 16 * S, 430 * S, x + 16 * S, 482 * S], fill=GOLD_LIGHT)
    d.line([(x, 482 * S), (x, 520 * S)], fill=GOLD, width=4 * S)
    d.polygon([(x - 58 * S, 540 * S), (x + 58 * S, 540 * S), (x, 600 * S)], fill=EMERALD)
    d.line([(x, 600 * S), (x, 640 * S)], fill=GOLD, width=4 * S)
    d.ellipse([x - 9 * S, 640 * S, x + 9 * S, 658 * S], fill=GOLD)
    for sx in (-1, 1):
        leaf(d, x + sx * 80 * S, 700 * S, 90 * S, -90 + sx * 35, SAGE)
    save(img, "crescent_lantern.png", (600, 800))


def botanical_corner():
    img = canvas(600, 600)
    d = ImageDraw.Draw(img)
    # stems sweeping from bottom-left corner
    for k, (reach, lift) in enumerate([(420, 320), (340, 420), (470, 190)]):
        pts = []
        for i in range(31):
            t = i / 30
            x = t * reach
            y = 600 - t * lift - math.sin(t * math.pi) * 40
            pts.append((x * S, y * S))
        d.line(pts, fill=GREEN2, width=4 * S)
        for t in (0.25, 0.5, 0.75, 0.95):
            x, y = t * reach, 600 - t * lift - math.sin(t * math.pi) * 40
            leaf(d, x * S, y * S, 78 * S, -115 - k * 12, SAGE if k % 2 else GREEN2)
    save(img, "botanical_corner.png", (600, 600))


def paper_texture():
    random.seed(7)
    base = Image.new("RGBA", (800 * S, 800 * S), (250, 247, 239, 255))
    noise = Image.new("L", (800, 800))
    noise.putdata([random.randint(118, 138) for _ in range(800 * 800)])
    noise = noise.resize((800 * S, 800 * S), Image.BILINEAR).filter(ImageFilter.GaussianBlur(1 * S))
    tint = Image.merge("RGBA", (noise, noise, noise, Image.new("L", noise.size, 255)))
    img = Image.blend(base, tint.convert("RGBA"), 0.03)
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(80):
        x, y = random.uniform(0, 800 * S), random.uniform(0, 800 * S)
        a = random.uniform(-0.5, 0.5)
        ln = random.uniform(8, 26) * S
        d.line([(x, y), (x + ln * math.cos(a), y + ln * math.sin(a))], fill=(210, 198, 168, 18), width=max(1, S // 2))
    save(img, "paper_texture.png", (800, 800))


def card(img, box, fill=WHITE, outline=(232, 233, 225, 255), radius=28):
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(box, radius=radius * S, fill=fill, outline=outline, width=3 * S)
    return d


def onboarding_amol():
    img = canvas(800, 600)
    mosque(img, 250 * S, 470 * S, 0.62, SAGE)
    d = card(img, [400 * S, 110 * S, 730 * S, 510 * S])
    for i in range(4):
        y = (180 + i * 78) * S
        d.ellipse([435 * S, y, 475 * S, y + 40 * S], outline=EMERALD, width=5 * S)
        if i < 2:
            d.line([(447 * S, y + 21 * S), (456 * S, y + 30 * S), (468 * S, y + 10 * S)], fill=EMERALD, width=6 * S)
        d.line([(495 * S, y + 20 * S), (690 * S, y + 20 * S)], fill=SAGE_LIGHT, width=10 * S)
    save(img, "onboarding_amol.png", (800, 600))


def onboarding_progress():
    img = canvas(800, 600)
    d = card(img, [170 * S, 90 * S, 640 * S, 510 * S])
    bars = [(230, 400, EMERALD), (320, 320, GREEN2), (410, 360, GOLD), (500, 240, EMERALD)]
    for x, top, col in bars:
        d.rounded_rectangle([x * S, top * S, (x + 58) * S, 440 * S], radius=14 * S, fill=col)
    pts = [(245 * S, 370 * S), (345 * S, 290 * S), (435 * S, 325 * S), (530 * S, 205 * S)]
    d.line(pts, fill=GOLD, width=8 * S)
    for (x, y) in pts:
        d.ellipse([x - 10 * S, y - 10 * S, x + 10 * S, y + 10 * S], fill=WHITE, outline=GOLD, width=5 * S)
    for i in range(6):
        x = (210 + i * 68) * S
        d.ellipse([x, 462 * S, x + 34 * S, 496 * S], fill=EMERALD if i < 4 else SAGE_FAINT)
    save(img, "onboarding_progress.png", (800, 600))


def onboarding_group():
    img = canvas(800, 600)
    mosque(img, 400 * S, 500 * S, 0.55, SAGE_LIGHT)
    d = ImageDraw.Draw(img)
    people = [(250, EMERALD), (400, GOLD), (550, GREEN2)]
    for (x, col) in people:
        d.ellipse([(x - 34) * S, 300 * S, (x + 34) * S, 368 * S], fill=col)
        d.pieslice([(x - 58) * S, 380 * S, (x + 58) * S, 500 * S], 180, 360, fill=col)
    d.line([(300 * S, 400 * S), (345 * S, 400 * S)], fill=EMERALD, width=8 * S)
    d.line([(455 * S, 400 * S), (500 * S, 400 * S)], fill=GOLD, width=8 * S)
    save(img, "onboarding_group.png", (800, 600))


if __name__ == "__main__":
    mosque_hero()
    mosque_landscape()
    islamic_arch()
    islamic_pattern()
    crescent_lantern()
    botanical_corner()
    paper_texture()
    onboarding_amol()
    onboarding_progress()
    onboarding_group()
