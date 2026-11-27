"""Generate PNG assets (icons, 9-slice panels, vinyl disc, placeholders) for the Vinyl BB10 app.
Run:  python tools/make_assets.py   (needs Pillow)"""
import math, os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..", "assets", "images")
os.makedirs(ROOT, exist_ok=True)
SS = 4  # supersampling


def save(img, name):
    img.save(os.path.join(ROOT, name))


def amd(name, png, l, t, r, b):
    with open(os.path.join(ROOT, name), "w", newline="\n") as f:
        f.write("#RimCascadesAssetMetaData version=1.0\n")
        f.write(f'source: "{png}"\n')
        # BB10 wants four separate keys; a single "nineSliceMargins: l,r,t,b" line is rejected on device
        f.write(f"nineSliceMarginLeft: {l}\nnineSliceMarginTop: {t}\nnineSliceMarginRight: {r}\nnineSliceMarginBottom: {b}\n")


def rrect(w, h, r, fill, outline=None, corners=(1, 1, 1, 1), owidth=2):
    """corners = (tl, tr, br, bl) rounded flags"""
    im = Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    R = r * SS
    box = [0, 0, w * SS - 1, h * SS - 1]
    d.rounded_rectangle(box, R, fill=fill, outline=outline, width=owidth * SS if outline else 0,
                        corners=tuple(bool(c) for c in corners))
    return im.resize((w, h), Image.LANCZOS)


# ---------- 9-slice panels ----------
W8 = (255, 255, 255, 22)
EDGE = (255, 255, 255, 26)
save(rrect(64, 64, 22, W8, EDGE), "panel.png"); amd("panel.amd", "panel.png", 26, 26, 26, 26)
save(rrect(64, 64, 22, W8, None, (1, 1, 0, 0)), "panel_top.png"); amd("panel_top.amd", "panel_top.png", 26, 26, 26, 4)
save(rrect(64, 64, 0, W8), "panel_mid.png"); amd("panel_mid.amd", "panel_mid.png", 4, 4, 4, 4)
save(rrect(64, 64, 22, W8, None, (0, 0, 1, 1)), "panel_bot.png"); amd("panel_bot.amd", "panel_bot.png", 26, 4, 26, 26)
save(rrect(64, 64, 22, W8), "panel_single.png"); amd("panel_single.amd", "panel_single.png", 26, 26, 26, 26)
save(rrect(64, 64, 16, (255, 255, 255, 34)), "row_sel.png"); amd("row_sel.amd", "row_sel.png", 18, 18, 18, 18)

save(rrect(72, 72, 36, (255, 255, 255, 255)), "pill_white.png"); amd("pill_white.amd", "pill_white.png", 36, 35, 36, 35)
save(rrect(72, 72, 36, (255, 255, 255, 40)), "pill_glass.png"); amd("pill_glass.amd", "pill_glass.png", 36, 35, 36, 35)
save(rrect(72, 72, 36, (255, 255, 255, 46)), "pill_sel.png"); amd("pill_sel.amd", "pill_sel.png", 36, 35, 36, 35)
save(rrect(96, 96, 42, (24, 16, 17, 225), (255, 255, 255, 24)), "mini_bg.png"); amd("mini_bg.amd", "mini_bg.png", 44, 44, 44, 44)
save(rrect(64, 64, 22, (20, 14, 15, 150)), "dark_panel.png"); amd("dark_panel.amd", "dark_panel.png", 26, 26, 26, 26)


def circle(size, fill):
    im = Image.new("RGBA", (size * SS, size * SS), (0, 0, 0, 0))
    ImageDraw.Draw(im).ellipse([0, 0, size * SS - 1, size * SS - 1], fill=fill)
    return im.resize((size, size), Image.LANCZOS)


save(circle(72, (255, 255, 255, 34)), "circle_glass.png")
save(circle(112, (255, 255, 255, 255)), "circle_white.png")
save(circle(72, (255, 255, 255, 255)), "circle_white_s.png")

# ---------- icons (white, 48px) ----------
N = 48 * SS
WHITE = (255, 255, 255, 255)
BLACK = (20, 14, 15, 255)


def canvas():
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def P(x, y):  # 48-grid -> supersampled pixels
    return (x * SS, y * SS)


def done(im, name, size=48):
    save(im.resize((size, size), Image.LANCZOS), name)


def tri(d, pts, fill):
    d.polygon([P(*p) for p in pts], fill=fill)


def line(d, pts, w=3.2, fill=WHITE):
    d.line([P(*p) for p in pts], fill=fill, width=int(w * SS), joint="curve")
    for p in (pts[0], pts[-1]):
        r = w * SS / 2
        d.ellipse([p[0] * SS - r, p[1] * SS - r, p[0] * SS + r, p[1] * SS + r], fill=fill)


def rounded_tri(d, pts, fill, r=2.2):
    # draw triangle with soft corners via polygon + circles at vertices
    d.polygon([P(*p) for p in pts], fill=fill)


for name, col in (("play", WHITE), ("play_dark", BLACK)):
    im, d = canvas(); rounded_tri(d, [(15, 9), (15, 39), (39, 24)], col); done(im, f"ic_{name}.png")
for name, col in (("pause", WHITE), ("pause_dark", BLACK)):
    im, d = canvas()
    d.rounded_rectangle([*P(13, 10), *P(20, 38)], 2 * SS, fill=col)
    d.rounded_rectangle([*P(28, 10), *P(35, 38)], 2 * SS, fill=col)
    done(im, f"ic_{name}.png")

im, d = canvas(); tri(d, [(12, 11), (12, 37), (31, 24)], WHITE); d.rounded_rectangle([*P(32, 11), *P(36, 37)], SS * 1.5, fill=WHITE); done(im, "ic_next.png")
im, d = canvas(); tri(d, [(36, 11), (36, 37), (17, 24)], WHITE); d.rounded_rectangle([*P(12, 11), *P(16, 37)], SS * 1.5, fill=WHITE); done(im, "ic_prev.png")


def arrow_head(d, tip, direction, size=5):
    x, y = tip
    dx, dy = direction
    px, py = -dy, dx
    tri(d, [(x + dx * 1.5, y + dy * 1.5), (x - dx * size + px * size, y - dy * size + py * size),
            (x - dx * size - px * size, y - dy * size - py * size)], WHITE)


# shuffle
im, d = canvas()
line(d, [(8, 15), (17, 15), (29, 33), (36, 33)])
line(d, [(8, 33), (17, 33), (29, 15), (36, 15)])
arrow_head(d, (40, 15), (1, 0)); arrow_head(d, (40, 33), (1, 0))
done(im, "ic_shuffle.png")


def repeat_icon(one):
    im, d = canvas()
    line(d, [(12, 22), (12, 16), (34, 16)])
    line(d, [(36, 26), (36, 32), (14, 32)])
    arrow_head(d, (38, 16), (1, 0)); arrow_head(d, (10, 32), (-1, 0))
    if one:
        line(d, [(21, 22), (24.5, 20), (24.5, 29)], w=3.0)
    return im


done(repeat_icon(False), "ic_repeat.png")
done(repeat_icon(True), "ic_repeat_one.png")


def heart(filled):
    im, d = canvas()
    pts = []
    for i in range(200):
        t = math.pi * 2 * i / 200
        x = 16 * math.sin(t) ** 3
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        pts.append((24 + x * 1.08, 23 + y * 1.08))
    if filled:
        d.polygon([P(*p) for p in pts], fill=(255, 255, 255, 255))
    else:
        d.line([P(*p) for p in pts] + [P(*pts[0])], fill=WHITE, width=int(3 * SS), joint="curve")
    return im


done(heart(False), "ic_heart.png")
done(heart(True), "ic_heart_fill.png")

# queue / list
im, d = canvas()
for y in (14, 24, 34):
    line(d, [(10, y), (30 if y == 34 else 38, y)], w=3)
tri(d, [(33, 30), (33, 40), (41, 35)], WHITE)
done(im, "ic_queue.png")

# search
im, d = canvas()
d.ellipse([*P(9, 9), *P(31, 31)], outline=WHITE, width=int(3.4 * SS))
line(d, [(29, 29), (38, 38)], w=3.6)
done(im, "ic_search.png")

# back chevron
im, d = canvas(); line(d, [(29, 11), (16, 24), (29, 37)], w=3.6); done(im, "ic_back.png")

# refresh
im, d = canvas()
d.arc([*P(10, 10), *P(38, 38)], 30, 320, fill=WHITE, width=int(3.4 * SS))
arrow_head(d, (37, 13), (0.2, -1), size=5)
done(im, "ic_refresh.png")

# tabs: album grid, artist, song, fav(heart reuse)
im, d = canvas()
for (x, y) in ((9, 9), (26, 9), (9, 26), (26, 26)):
    d.rounded_rectangle([*P(x, y), *P(x + 13, y + 13)], 3 * SS, fill=WHITE)
done(im, "ic_album.png")
im, d = canvas()
d.ellipse([*P(16, 7), *P(32, 23)], fill=WHITE)
d.pieslice([*P(8, 26), *P(40, 58)], 180, 360, fill=WHITE)
done(im, "ic_artist.png")
im, d = canvas()
d.ellipse([*P(9, 29), *P(23, 41)], fill=WHITE)
d.rectangle([*P(19.5, 9), *P(23, 35)], fill=WHITE)
tri(d, [(21, 8), (36, 13), (36, 20), (21, 16)], WHITE)
done(im, "ic_song.png")

# check
im, d = canvas(); line(d, [(11, 25), (20, 34), (37, 14)], w=3.4); done(im, "ic_check.png")

# logo: circle with dot (like a record)
im, d = canvas()
d.ellipse([*P(5, 5), *P(43, 43)], outline=WHITE, width=int(3.4 * SS))
d.ellipse([*P(18, 18), *P(30, 30)], fill=WHITE)
done(im, "ic_logo.png")

# eq bars
im, d = canvas()
for i, h in enumerate((14, 26, 18, 30)):
    x = 10 + i * 8
    d.rounded_rectangle([*P(x, 40 - h), *P(x + 4.5, 40)], 2 * SS, fill=WHITE)
done(im, "ic_eq.png")


# ---------- vinyl disc ----------
def vinyl(size):
    S = size * SS
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([0, 0, S - 1, S - 1], fill=(14, 12, 13, 255))
    c = S / 2
    for i in range(8, 46):
        r = S / 2 * i / 48
        a = 18 + (i % 3) * 6
        d.ellipse([c - r, c - r, c + r, c + r], outline=(255, 255, 255, a), width=SS)
    # sheen
    sheen = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sheen)
    sd.pieslice([0, 0, S - 1, S - 1], 200, 240, fill=(255, 255, 255, 34))
    sd.pieslice([0, 0, S - 1, S - 1], 20, 60, fill=(255, 255, 255, 22))
    sheen = sheen.filter(ImageFilter.GaussianBlur(S / 40))
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, S - 1, S - 1], fill=255)
    im.paste(Image.alpha_composite(im, sheen), (0, 0), mask)
    d = ImageDraw.Draw(im)
    lr = S * 0.17
    d.ellipse([c - lr, c - lr, c + lr, c + lr], fill=(196, 150, 140, 255))
    hr = S * 0.025
    d.ellipse([c - hr, c - hr, c + hr, c + hr], fill=(10, 8, 9, 255))
    return im.resize((size, size), Image.LANCZOS)


save(vinyl(340), "vinyl.png")


# ---------- placeholders ----------
def gradient(w, h, top, bottom):
    im = Image.new("RGB", (w, h))
    px = im.load()
    for y in range(h):
        t = y / (h - 1)
        col = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = col
    return im


bg = gradient(360, 360, (122, 92, 92), (28, 22, 24))
glow = Image.new("RGB", (360, 360), (0, 0, 0))
ImageDraw.Draw(glow).ellipse([40, -60, 380, 200], fill=(70, 40, 42))
glow = glow.filter(ImageFilter.GaussianBlur(60))
bg = Image.blend(bg, Image.eval(Image.merge("RGB", [Image.eval(c, lambda v: v) for c in glow.split()]), lambda v: v), 0.0)
from PIL import ImageChops
bg = ImageChops.add(bg, glow)
bg.save(os.path.join(ROOT, "bg_default.jpg"), quality=90)


def nocover(size, r):
    g = gradient(size, size, (150, 112, 112), (60, 42, 46)).convert("RGBA")
    d = ImageDraw.Draw(g)
    s = size / 48
    d.ellipse([s * 15, s * 28, s * 25, s * 37], fill=(255, 255, 255, 150))
    d.rectangle([s * 22.5, s * 11, s * 25, s * 33], fill=(255, 255, 255, 150))
    d.polygon([(s * 24, s * 10), (s * 34, s * 14), (s * 34, s * 19), (s * 24, s * 16)], fill=(255, 255, 255, 150))
    mask = rrect(size, size, r, (255, 255, 255, 255)).split()[3]
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(g, (0, 0), mask)
    return out


save(nocover(360, 22), "nocover.png")
save(nocover(96, 12), "nocover_t.png")

# soft shadow under covers (9-slice)
sh = Image.new("RGBA", (96, 96), (0, 0, 0, 0))
ImageDraw.Draw(sh).rounded_rectangle([20, 22, 76, 80], 18, fill=(0, 0, 0, 150))
sh = sh.filter(ImageFilter.GaussianBlur(9))
save(sh, "shadow.png"); amd("shadow.amd", "shadow.png", 40, 40, 40, 40)

# ---------- app icon ----------
ic = Image.new("RGBA", (114, 114), (0, 0, 0, 0))
base = rrect(114, 114, 26, (38, 26, 28, 255))
ic.alpha_composite(base)
v = vinyl(92)
ic.alpha_composite(v, (11, 11))
ic.save(os.path.join(ROOT, "..", "..", "icon.png"))
print("assets written to", os.path.abspath(ROOT))
