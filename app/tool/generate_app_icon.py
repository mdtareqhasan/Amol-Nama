"""Generate the AmolNama app icon (every platform size) and the native
launch/splash artwork from one master drawing.

Design: deep-forest -> emerald background, double antique-gold pointed arch,
cream mosque silhouette with gold crescent, small gold ornaments.

Outputs:
  assets/icon/app_icon.png                 (1024 master)
  android/**/mipmap-*/ic_launcher*.png     (+ adaptive-icon foreground)
  ios/**/AppIcon.appiconset/*.png          (per Contents.json)
  ios/**/LaunchImage.imageset/*.png        (portrait splash)
  web/icons/Icon-*.png, web/favicon.png
  android/**/drawable*/splash_bg.png       (native launch portrait)

Re-run:  python tool/generate_app_icon.py
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
S = 2  # supersample

DEEP = (13, 59, 46)
EMERALD = (21, 93, 66)
CREAM = (251, 244, 223)
PAPER = (250, 249, 245)
GOLD = (198, 161, 91)
GOLD_LIGHT = (232, 217, 181)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def vertical_gradient(size, top, bottom):
    img = Image.new("RGB", size)
    d = ImageDraw.Draw(img)
    for y in range(size[1]):
        d.line([(0, y), (size[0], y)], fill=lerp(top, bottom, y / max(1, size[1] - 1)))
    return img


def arch_points(cx, top, half_w, bottom, curve):
    pts = []
    for i in range(61):
        t = i / 60
        x = cx - half_w + t * 2 * half_w
        y = top + (abs(x - cx) / half_w) ** 2 * curve
        pts.append((x, y))
    pts += [(cx + half_w, bottom), (cx - half_w, bottom)]
    return pts


def crescent(img, cx, cy, r, color):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    ld.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color + (255,))
    cut = Image.new("L", img.size, 0)
    cd = ImageDraw.Draw(cut)
    cd.ellipse([cx + r * 0.42 - r * 0.8, cy - r * 0.8, cx + r * 0.42 + r * 0.8, cy + r * 0.8], fill=255)
    from PIL import ImageChops

    layer.putalpha(ImageChops.subtract(layer.split()[3], cut))
    img.alpha_composite(layer)


def mosque(d, cx, base_y, total_w, color, win):
    """Mosque centred at cx; total_w = minaret-to-minaret width (design units)."""
    u = total_w / 460.0

    def dome(bx, by, w, h):
        d.ellipse([bx - w / 2, by - h, bx + w / 2, by + h * 0.55], fill=color)
        d.rectangle([bx - w * 0.42, by - h * 0.25, bx + w * 0.42, by + h * 0.55], fill=color)
        d.polygon([(bx - 4 * u, by - h - 4 * u), (bx, by - h - 18 * u), (bx + 4 * u, by - h - 4 * u)], fill=color)

    def minaret(x, by, h):
        w = 15 * u
        d.rectangle([x - w / 2, by - h, x + w / 2, by], fill=color)
        d.rectangle([x - w * 0.95, by - h * 0.70, x + w * 0.95, by - h * 0.65], fill=color)
        d.polygon([(x - w * 0.85, by - h), (x, by - h * 1.15), (x + w * 0.85, by - h)], fill=color)
        for f in (0.52, 0.30):
            d.ellipse([x - 2.4 * u, by - h * f, x + 2.4 * u, by - h * f + 7 * u], fill=win)

    minaret(cx - 215 * u, base_y, 255 * u)
    minaret(cx + 215 * u, base_y, 255 * u)
    # wings + side domes
    d.rectangle([cx - 150 * u, base_y - 62 * u, cx + 150 * u, base_y], fill=color)
    dome(cx - 102 * u, base_y - 54 * u, 84 * u, 62 * u)
    dome(cx + 102 * u, base_y - 54 * u, 84 * u, 62 * u)
    # central block + main dome
    d.rectangle([cx - 74 * u, base_y - 96 * u, cx + 74 * u, base_y], fill=color)
    dome(cx, base_y - 88 * u, 132 * u, 112 * u)
    # windows
    for dx in (-122, -86, -44, 0, 44, 86, 122):
        wx, wy = cx + dx * u, base_y - 32 * u
        d.pieslice([wx - 7.5 * u, wy - 19 * u, wx + 7.5 * u, wy + 5 * u], 180, 360, fill=win)
        d.rectangle([wx - 7.5 * u, wy, wx + 7.5 * u, wy + 17 * u], fill=win)


def icon_master():
    """1024 design drawn at 2x then downscaled. Coordinates in 1024 units."""
    W = 1024 * S
    img = vertical_gradient((W, W), DEEP, EMERALD).convert("RGBA")
    d = ImageDraw.Draw(img)
    cx = W / 2

    def P(x, y):
        return x * S, y * S

    # faint corner dots
    for gx in range(1, 10):
        for gy in range(1, 10):
            x, y = gx * W / 10, gy * W / 10
            if abs(x - cx) < W * 0.26 and W * 0.06 < y < W * 0.88:
                continue
            d.ellipse([x - 2.5 * S, y - 2.5 * S, x + 2.5 * S, y + 2.5 * S], fill=(255, 255, 255, 16))
    # double gold arch (whole motif scaled 0.84 about the centre = zoomed out)
    for half, top, curve, col, wd in [
        (259, 159, 148, GOLD, 8),
        (237, 179, 136, GOLD_LIGHT, 4),
    ]:
        pts = [(x * S, y * S) for (x, y) in arch_points(512, top, half, 835, curve)]
        d.line(pts + [pts[0]], fill=col + (255,), width=wd * S, joint="curve")
    # apex diamond
    ax, ay = P(512, 159)
    d.polygon([(ax, ay - 11 * S), (ax + 9 * S, ay), (ax, ay + 11 * S), (ax - 9 * S, ay)], fill=GOLD + (255,))
    # crescent above the dome, inside the arch
    crescent(img, *P(512, 324), 34 * S, GOLD)
    d = ImageDraw.Draw(img)
    # mosque: baseline 683, minarets span ~319..705
    mosque(d, cx, 683 * S, 386 * S, CREAM + (255,), EMERALD + (255,))
    # small gold stars
    for (sx, sy, sr) in [(359, 359, 7), (670, 334, 5), (636, 418, 4), (384, 444, 4)]:
        x, y = P(sx, sy)
        d.polygon(
            [(x, y - sr * S * 2), (x + sr * S * 0.55, y), (x, y + sr * S * 2), (x - sr * S * 0.55, y)],
            fill=GOLD + (255,),
        )
    # ground line + base ornament
    by = 690 * S
    d.line([(334 * S, by), (690 * S, by)], fill=GOLD + (255,), width=3 * S)
    oy = 777 * S
    d.line([(cx - 99 * S, oy), (cx - 20 * S, oy)], fill=GOLD + (255,), width=3 * S)
    d.line([(cx + 20 * S, oy), (cx + 99 * S, oy)], fill=GOLD + (255,), width=3 * S)
    d.polygon([(cx, oy - 8 * S), (cx + 8 * S, oy), (cx, oy + 8 * S), (cx - 8 * S, oy)], fill=GOLD + (255,))
    return img.resize((1024, 1024), Image.LANCZOS).convert("RGB")


def save(img, path, size=None):
    path.parent.mkdir(parents=True, exist_ok=True)
    out = img.resize(size, Image.LANCZOS) if size else img
    out.save(path)
    print(path.relative_to(ROOT), out.size)


def font(size):
    for cand in [r"C:\Windows\Fonts\georgia.ttf", r"C:\Windows\Fonts\arialbd.ttf", r"C:\Windows\Fonts\segoeui.ttf"]:
        p = Path(cand)
        if p.exists():
            return ImageFont.truetype(str(p), size)
    return ImageFont.load_default()


def splash_portrait(w=720, h=1280):
    W, H = w * S, h * S
    img = Image.new("RGBA", (W, H), PAPER + (255,))
    # very subtle pattern on its own overlay (alpha ~14)
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    step = 72 * S
    for gy in range(-1, int(H / step) + 2):
        for gx in range(-1, int(W / step) + 2):
            x, y = gx * step + (step // 2 if gy % 2 else 0), gy * step
            r = step * 0.30
            od.polygon([(x, y - r), (x + r, y), (x, y + r), (x - r, y)], outline=(21, 93, 66, 16), width=max(1, S // 2))
    img.alpha_composite(overlay)
    d = ImageDraw.Draw(img)
    cx = W / 2
    # double gold arch centred, generous margins
    for half, top, curve, col, wd in [
        (W * 0.35, H * 0.075, H * 0.12, GOLD, 4),
        (W * 0.325, H * 0.092, H * 0.115, GOLD_LIGHT, 3),
    ]:
        pts = arch_points(cx, top, half, H * 0.645, curve)
        d.line(pts + [pts[0]], fill=col + (255,), width=wd * S, joint="curve")
    # mosque drawn directly (emerald on paper) + crescent
    base_y = H * 0.565
    mosque(d, cx, base_y, W * 0.66, EMERALD + (255,), CREAM + (255,))
    crescent(img, cx, base_y - W * 0.66 / 460 * 285, W * 0.055, GOLD)
    d = ImageDraw.Draw(img)
    # wordmark + tagline below the arch
    f1 = font(54 * S)
    text = "AmolNama"
    bbox = d.textbbox((0, 0), text, font=f1)
    ty = H * 0.695
    d.text((cx - (bbox[2] - bbox[0]) / 2, ty), text, font=f1, fill=DEEP + (255,))
    f2 = font(21 * S)
    tag = "Track Your Deeds, Live a Better Life"
    bbox = d.textbbox((0, 0), tag, font=f2)
    d.text((cx - (bbox[2] - bbox[0]) / 2, ty + 70 * S), tag, font=f2, fill=(104, 115, 106, 255))
    by = ty + 126 * S
    d.line([(cx - 92 * S, by), (cx - 18 * S, by)], fill=GOLD + (255,), width=3 * S)
    d.line([(cx + 18 * S, by), (cx + 92 * S, by)], fill=GOLD + (255,), width=3 * S)
    d.polygon([(cx, by - 8 * S), (cx + 8 * S, by), (cx, by + 8 * S), (cx - 8 * S, by)], fill=GOLD + (255,))
    return img.resize((w, h), Image.LANCZOS).convert("RGB")


def crop_fill(img, size):
    target_ratio = size[0] / size[1]
    src_ratio = img.width / img.height
    if src_ratio > target_ratio:
        nw = int(img.height * target_ratio)
        x = (img.width - nw) // 2
        return img.crop((x, 0, x + nw, img.height)).resize(size, Image.LANCZOS)
    nh = int(img.width / target_ratio)
    y = (img.height - nh) // 2
    return img.crop((0, y, img.width, y + nh)).resize(size, Image.LANCZOS)


def main():
    master = icon_master()
    save(master, ROOT / "assets/icon/app_icon.png")

    android_sizes = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    base = ROOT / "android/app/src/main/res"
    for density, px in android_sizes.items():
        save(master, base / f"mipmap-{density}" / "ic_launcher.png", (px, px))
        save(master, base / f"mipmap-{density}" / "ic_launcher_round.png", (px, px))

    # Android adaptive foreground: mosque art on transparency (safe zone)
    fg = Image.new("RGBA", (432 * S, 432 * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(fg)
    mosque(d, fg.width / 2, fg.height * 0.62, fg.width * 0.52, CREAM + (255,), DEEP + (255,))
    crescent(fg, fg.width / 2, fg.height * 0.24, fg.width * 0.045, GOLD)
    fg = fg.resize((432, 432), Image.LANCZOS)
    anydpi = base / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    for name in ("ic_launcher.xml", "ic_launcher_round.xml"):
        (anydpi / name).write_text(
            '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <background android:drawable="@color/ic_launcher_background"/>\n'
            '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
            '</adaptive-icon>\n',
            encoding="utf-8",
        )
        print("wrote", name)
    save(fg, base / "drawable/ic_launcher_foreground.png", (432, 432))
    (base / "values/ic_launcher_background.xml").write_text(
        '<resources>\n'
        '    <color name="ic_launcher_background">#0D3B2E</color>\n'
        '    <color name="splash_background">#FAF9F5</color>\n'
        '</resources>\n',
        encoding="utf-8",
    )

    # iOS app icons per Contents.json
    ios_dir = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    contents = json.loads((ios_dir / "Contents.json").read_text(encoding="utf-8"))
    for entry in contents["images"]:
        size_pt = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        px = int(size_pt * scale)
        if px <= 0:
            continue
        save(master, ios_dir / entry["filename"], (px, px))

    # Splash artwork (native launch portrait in every density bucket)
    splash = splash_portrait()
    splash_buckets = {"mdpi": (360, 640), "hdpi": (540, 960), "xhdpi": (720, 1280), "xxhdpi": (1080, 1920), "xxxhdpi": (1440, 2560)}
    for density, px in splash_buckets.items():
        save(splash, base / f"drawable-{density}/splash_bg.png", px)
    save(splash, ROOT / "assets/images/splash_portrait.png", (720, 1280))
    save(master, base / "drawable/splash_icon.png", (512, 512))

    # iOS launch images (replace Flutter logo artwork, keep filenames/sizes)
    launch_dir = ROOT / "ios/Runner/Assets.xcassets/LaunchImage.imageset"
    for name, px in [("LaunchImage.png", (375, 667)), ("LaunchImage@2x.png", (750, 1334)), ("LaunchImage@3x.png", (1125, 2001))]:
        save(crop_fill(splash, px), launch_dir / name)

    # Web icons + favicon; maskable version shrinks the whole art into the safe zone
    web = ROOT / "web"
    save(master, web / "icons/Icon-192.png", (192, 192))
    save(master, web / "icons/Icon-512.png", (512, 512))
    maskable = vertical_gradient((512, 512), DEEP, EMERALD)
    inner = master.resize((430, 430), Image.LANCZOS)
    maskable.paste(inner, (41, 41))
    save(maskable, web / "icons/Icon-maskable-192.png", (192, 192))
    save(maskable, web / "icons/Icon-maskable-512.png", (512, 512))
    save(master, web / "favicon.png", (64, 64))
    print("done")


if __name__ == "__main__":
    main()
