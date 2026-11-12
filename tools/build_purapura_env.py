"""Arte de entorno del Sábado nocturno «El Golpe en Pura Pura» (vista 3/4 frontal).

Depósito privado de Inversiones Valdivia S.A.: patio ferroviario en desuso, galpón, oficinas y bóveda.

- Los sprites se pintan con sus colores «de día» en paleta industrial apagada: el juego aplica la noche con
  un CanvasModulate (#2b3448) y los ilumina con PointLight2D.
- Excepción: los dos fondos (noche / amanecer) se pintan ya con su luz final porque son telón.
- Contorno oscuro integrado (city_art_lib.OUT), luz desde arriba-izquierda, bordes horizontales/verticales.
- El borde inferior de cada prop es el punto donde toca el suelo (origen = centro del borde inferior).

Salidas:
  assets/sprites/environments/tiles_purapura.png       (256×160, tiles 32×32, 8 col × 5 filas)
  assets/sprites/props/purapura/<nombre>.png (+ _preview.png ×4)
  export/purapura/*.png                                 (maquetas y pruebas de costura, solo QA)

Uso: python tools/build_purapura_env.py
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (  # noqa: E402
    OUT, ROOT, ramp, rgb, new, px, rect, hline, vline, frame, bevel, text, text_size,
    darker, lighter, outline, WOOD, WOOD_DARK, IRON, YELLOW, GLASS, GLASS_DARK, STONE, CONCRETE,
)

D = "assets/sprites/props/purapura/"
TILESET = "assets/sprites/environments/tiles_purapura.png"
EXPORT = "export/purapura/"
T = 32
SHADOW = (20, 16, 18, 80)

# ------------------------------------------------------------------ PALETAS (industrial apagada, «de día»)
BALLAST = ramp("aaa49a", "8c867e", "6e6a64", "4c4946")
BALLAST_WARM = ramp("b09c88", "92806e", "736454", "504438")
EARTH = ramp("b49470", "987a58", "7c6044", "58442e")
GRASS = ramp("d6c486", "b8a462", "927f46", "665a32")
ASPHALT = ramp("72727a", "5c5c64", "4a4a52", "36363c")
CONC = ramp("bcb8b0", "a4a098", "8a867f", "64615c")
POLISHED = ramp("aeb0b0", "9a9c9c", "848686", "626464")
SLEEPER = ramp("8e7458", "735b44", "584434", "3c2e24")
RAIL = ramp("d4d8dc", "8e9096", "5a5c62", "3a3a40")
RUST = ramp("c88a5a", "a46a42", "7c4e32", "523424")
OXIDE = ramp("b4664e", "924e3c", "70392e", "4a2620")       # vagón cerrado
HOPPER = ramp("7e7a76", "625e5c", "4a4846", "32302f")      # tolva gris carbón
STEEL = ramp("aab2ba", "889098", "6a7078", "464c54")
STEEL_DARK = ramp("727880", "565c64", "40454c", "2a2e34")
GALV = ramp("c0c6ca", "9ea4aa", "7e848a", "585c62")        # chapa galvanizada
CRATE = ramp("d2ac74", "b08a56", "8a6840", "5e462a")
TARP = ramp("94a074", "748058", "5a6442", "3c442c")
JUTE = ramp("d8c08a", "bca26c", "967e50", "665434")
CONTAINER = ramp("7e9a78", "62805e", "4c6448", "324432")
NAVY = ramp("40587e", "2c4062", "1f2e4a", "141e32")         # corporativo Valdivia
GOLD = ramp("f6de90", "deba5c", "b28e3c", "765c24")
HAZARD = ramp("f6d25a", "e4b834", "bc9228", "84661c")
HAZ_BLACK = rgb("2c2a2e")
OFFICE = ramp("e0d4bc", "c8bc9e", "a6997c", "766c56")
BRICK_IND = ramp("b8684a", "985238", "783e2c", "522a1e")
PARQUET = ramp("cc965e", "ac7a46", "8a5e34", "5e3e22")
WINE = ramp("a8465a", "883444", "682834", "461a24")
MAHOGANY = ramp("a45a3e", "84442e", "643222", "422016")
LEATHER = ramp("a24a3a", "82362c", "622820", "421a16")
OLIVE_MET = ramp("a2a88e", "848a70", "686e56", "484c3a")
KRAFT = ramp("d6b282", "ba9464", "96744a", "665032")
GREEN_LAMP = ramp("5abc7a", "2e9050", "206a3a", "144626")
SODIUM = rgb("ffbf5e")
LENS = rgb("fff2c4")
CREAMTXT = rgb("e8dcc0")


# ------------------------------------------------------------------ UTILIDADES
def blend(a, b, t):
    return (int(a[0] + (b[0] - a[0]) * t), int(a[1] + (b[1] - a[1]) * t), int(a[2] + (b[2] - a[2]) * t),
            int(a[3] + (b[3] - a[3]) * t) if len(a) > 3 and len(b) > 3 else 255)


def solid(w, h, c):
    return Image.new("RGBA", (w, h), c)


def wpx(img, x, y, c):
    """Pixel con envoltura (para tiles repetibles sin costura)."""
    img.putpixel((int(x) % img.width, int(y) % img.height), c)


def wget(img, x, y):
    return img.getpixel((int(x) % img.width, int(y) % img.height))


def wrect(img, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            wpx(img, x, y, c)


def speckle(img, rng, n, cols):
    for _ in range(n):
        wpx(img, rng.randrange(img.width), rng.randrange(img.height), rng.choice(cols))


def blotches(img, rng, n, cols, wr=(2, 6), hr=(1, 3), keep=0.75):
    """Manchas irregulares con envoltura."""
    for _ in range(n):
        cx, cy = rng.randrange(img.width), rng.randrange(img.height)
        c = rng.choice(cols)
        w, h = rng.randint(*wr), rng.randint(*hr)
        for yy in range(h):
            j = rng.randint(-1, 1)
            for xx in range(w):
                if rng.random() < keep:
                    wpx(img, cx + xx + j, cy + yy, c)


def pebble(img, x, y, w, h, r: "ramp", wrap=True):
    put = wpx if wrap else px
    for yy in range(h):
        for xx in range(w):
            corner = (xx in (0, w - 1)) and (yy in (0, h - 1)) and w > 2 and h > 2
            if corner:
                continue
            c = r.base
            if yy == 0 or xx == 0:
                c = r.hl
            if yy == h - 1 or xx == w - 1:
                c = r.shadow
            put(img, x + xx, y + yy, c)
    put(img, x + w // 2, y + h, r.dark)
    put(img, x + w - 1, y + h, r.dark)


def tint_region(img, x0, y0, x1, y1, c, t, mask_rng=None, p=1.0):
    """Mezcla un color sobre los pixeles opacos de una región."""
    for y in range(max(0, y0), min(img.height, y1 + 1)):
        for x in range(max(0, x0), min(img.width, x1 + 1)):
            o = img.getpixel((x, y))
            if o[3] == 0:
                continue
            if mask_rng is not None and mask_rng.random() > p:
                continue
            img.putpixel((x, y), blend(o, c, t)[:3] + (o[3],))


def grime(img, x0, y0, x1, y1, rng, n, cols, wr=(2, 7), hr=(1, 4), keep=0.7, t=0.55):
    """Manchas (óxido/hollín) solo sobre lo opaco, sin envoltura."""
    for _ in range(n):
        cx, cy = rng.randint(x0, x1), rng.randint(y0, y1)
        c = rng.choice(cols)
        w, h = rng.randint(*wr), rng.randint(*hr)
        for yy in range(h):
            j = rng.randint(-1, 1)
            for xx in range(w):
                x, y = cx + xx + j, cy + yy
                if x0 <= x <= x1 and y0 <= y <= y1 and rng.random() < keep:
                    o = img.getpixel((x, y))
                    if o[3]:
                        img.putpixel((x, y), blend(o, c, t)[:3] + (o[3],))


def streaks(img, x0, y0, x1, y1, rng, n, c, t=0.45, lmin=4, lmax=16):
    """Chorreaduras verticales de óxido desde y0 hacia abajo."""
    for _ in range(n):
        x = rng.randint(x0, x1)
        y = rng.randint(y0, y0 + max(0, (y1 - y0) // 3))
        ln = rng.randint(lmin, lmax)
        for i in range(ln):
            yy = y + i
            if yy > y1:
                break
            o = img.getpixel((x, yy))
            if o[3]:
                k = t * (1 - i / (ln + 1))
                img.putpixel((x, yy), blend(o, c, k)[:3] + (o[3],))


def stencil(img, x, y, s, c, rng, wear=0.18):
    """Texto pintado con plantilla y gastado (pixeles perdidos)."""
    layer = new(img.width, img.height)
    text(layer, x, y, s, c)
    for yy in range(max(0, y - 4), min(img.height, y + 10)):
        for xx in range(max(0, x - 2), min(img.width, x + text_size(s)[0] + 4)):
            p = layer.getpixel((xx, yy))
            if p[3] and rng.random() > wear:
                base = img.getpixel((xx, yy))
                if base[3]:
                    img.putpixel((xx, yy), blend(base, p, 0.85)[:3] + (base[3],))
                else:
                    img.putpixel((xx, yy), p)


def rivets_h(img, x0, x1, y, step, r=STEEL):
    for x in range(x0, x1 + 1, step):
        px(img, x, y, r.hl)
        px(img, x + 1, y + 1, r.dark)


def rivets_v(img, x, y0, y1, step, r=STEEL):
    for y in range(y0, y1 + 1, step):
        px(img, x, y, r.hl)
        px(img, x + 1, y + 1, r.dark)


def ground_shadow(img, x0, x1, y, rows=2):
    for x in range(max(0, x0), min(img.width, x1 + 1)):
        for yy in range(y - rows + 1, y + 1):
            if 0 <= yy < img.height and img.getpixel((x, yy))[3] == 0:
                img.putpixel((x, yy), SHADOW)


def disc(img, cx, cy, r, fn):
    """Llama fn(x, y, d, dx, dy) para cada pixel del disco."""
    for y in range(int(-r) - 1, int(r) + 2):
        for x in range(int(-r) - 1, int(r) + 2):
            d = math.hypot(x, y)
            if d <= r + 0.25:
                fn(cx + x, cy + y, d, x, y)


def save(img, rel, preview=4, bg=(92, 98, 104, 255)):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    if preview:
        b = Image.new("RGBA", img.size, bg)
        b.alpha_composite(img)
        b.resize((img.width * preview, img.height * preview), Image.NEAREST).save(path.replace(".png", "_preview.png"))
    print("  ", rel, img.size)


# ================================================================== TILESET
def t_ballast(seed, variant=False):
    img = solid(T, T, BALLAST.dark)
    rng = random.Random(seed)
    blotches(img, rng, 30, [BALLAST.shadow], wr=(3, 8), hr=(2, 4), keep=0.9)
    for _ in range(115):
        x, y = rng.randrange(T), rng.randrange(T)
        r = BALLAST_WARM if rng.random() < 0.3 else BALLAST
        pebble(img, x, y, rng.choice((2, 3, 3, 4)), rng.choice((2, 2, 3)), r)
    if variant:
        for _ in range(4):
            pebble(img, rng.randrange(T), rng.randrange(T), 5, 4, BALLAST_WARM)
        # mata de pasto seco entre las piedras
        cx, cy = 22, 9
        for i in range(-3, 4):
            h = 4 - abs(i) // 2 + rng.randint(0, 1)
            for k in range(h):
                wpx(img, cx + i + (k // 3) * (1 if i > 0 else -1), cy - k, GRASS.base if k else GRASS.shadow)
            wpx(img, cx + i, cy - h, GRASS.hl)
        # clavo de riel oxidado
        wrect(img, 6, 24, 9, 24, RUST.base)
        wpx(img, 6, 23, RUST.hl)
        wpx(img, 9, 25, RUST.dark)
    return img


def t_earth(seed, variant=False):
    img = solid(T, T, EARTH.base)
    rng = random.Random(seed)
    blotches(img, rng, 26, [EARTH.shadow], wr=(3, 9), hr=(1, 3), keep=0.6)
    blotches(img, rng, 18, [EARTH.hl], wr=(2, 6), hr=(1, 2), keep=0.6)
    speckle(img, rng, 26, [EARTH.shadow, EARTH.dark])
    for _ in range(9):
        x, y = rng.randrange(T), rng.randrange(T)
        wpx(img, x, y, EARTH.hl)
        wpx(img, x + 1, y, EARTH.shadow)
        wpx(img, x, y + 1, EARTH.dark)
    if variant:
        # grietas de tierra seca y piedritas
        for sx, sy in ((5, 8), (20, 22)):
            x, y = sx, sy
            for i in range(9):
                wpx(img, x, y, EARTH.dark)
                wpx(img, x, y + 1, EARTH.hl) if i % 3 == 0 else None
                x += 1
                y += rng.choice((-1, 0, 0, 1))
        for _ in range(5):
            pebble(img, rng.randrange(T), rng.randrange(T), 3, 2, BALLAST_WARM)
    return img


def t_concrete(seed, r=CONC, joints=True):
    img = solid(T, T, r.base)
    rng = random.Random(seed)
    blotches(img, rng, 20, [r.shadow], wr=(3, 9), hr=(1, 3), keep=0.45)
    blotches(img, rng, 16, [r.hl], wr=(2, 7), hr=(1, 2), keep=0.45)
    speckle(img, rng, 30, [r.shadow, r.hl])
    speckle(img, rng, 6, [r.dark])
    if joints:
        hline(img, 0, T - 1, 0, r.dark)
        vline(img, 0, 0, T - 1, r.dark)
        for x in range(1, T):
            if rng.random() < 0.8:
                px(img, x, 1, r.hl)
        for y in range(1, T):
            if rng.random() < 0.8:
                px(img, 1, y, r.hl)
    return img


def crack(img, x, y, n, rng, r, dx=1):
    for _ in range(n):
        px(img, x, y, r.dark)
        px(img, x + 1, y + 1, r.hl) if rng.random() < 0.5 else None
        x += dx if rng.random() < 0.7 else 0
        y += rng.choice((0, 1, 1, -1))
        if rng.random() < 0.15:
            bx, by = x, y
            for _ in range(rng.randint(2, 4)):
                bx += 1
                by += rng.choice((-1, 1))
                px(img, bx, by, r.shadow)


def t_concrete_cracked(seed):
    img = t_concrete(seed)
    rng = random.Random(seed + 1)
    crack(img, 4, 9, 22, rng, CONC)
    crack(img, 18, 3, 10, rng, CONC, dx=0)
    # desconchado
    rect(img, 22, 22, 26, 24, CONC.shadow)
    hline(img, 22, 26, 22, CONC.dark)
    hline(img, 23, 25, 25, CONC.hl)
    return img


def t_concrete_hazard(seed):
    img = t_concrete(seed)
    rng = random.Random(seed + 2)
    for y in range(11, 21):
        for x in range(T):
            c = HAZARD.base if ((x + y) // 4) % 2 == 0 else HAZ_BLACK
            if y == 11 and c != HAZ_BLACK:
                c = HAZARD.hl
            if rng.random() < 0.13:
                continue  # pintura gastada
            px(img, x, y, c)
    for x in range(T):
        if rng.random() < 0.85:
            px(img, x, 21, CONC.shadow)
    return img


def t_asphalt(seed, r=ASPHALT):
    img = solid(T, T, r.base)
    rng = random.Random(seed)
    blotches(img, rng, 20, [r.shadow], wr=(3, 8), hr=(1, 3), keep=0.5)
    blotches(img, rng, 8, [r.hl], wr=(2, 4), hr=(1, 2), keep=0.4)
    speckle(img, rng, 60, [r.shadow, r.dark, r.hl])
    speckle(img, rng, 10, [lighter(r.hl, 1.15)])
    return img


def tie_h(img, x, y0, y1, rng):
    """Durmiente de madera visto desde arriba (vía horizontal → durmiente vertical)."""
    w = 6
    for y in range(y0, y1 + 1):
        for xx in range(w):
            c = SLEEPER.base
            if xx == 0:
                c = SLEEPER.hl
            elif xx == w - 1:
                c = SLEEPER.shadow
            elif rng.random() < 0.18:
                c = SLEEPER.shadow
            wpx(img, x + xx, y, c)
    for xx in range(w):
        wpx(img, x + xx, y1 + 1, SLEEPER.dark)  # cara frontal
        wpx(img, x + xx, y1 + 2, BALLAST.dark)
    wpx(img, x + w, y0 + 1, BALLAST.dark)
    for y in range(y0 + 1, y1 + 2):
        wpx(img, x + w, y, BALLAST.dark)  # sombra a la derecha
    # vetas y rajaduras
    gx = x + 2 + rng.randint(0, 1)
    for y in range(y0 + 2, y1 - 1):
        if rng.random() < 0.6:
            wpx(img, gx, y, SLEEPER.shadow)
    wpx(img, x + 1, y0, SLEEPER.hl)


def tie_v(img, y, x0, x1, rng):
    """Durmiente horizontal (vía vertical)."""
    h = 5
    for x in range(x0, x1 + 1):
        for yy in range(h):
            c = SLEEPER.base
            if yy == 0:
                c = SLEEPER.hl
            elif yy == h - 1:
                c = SLEEPER.shadow
            elif rng.random() < 0.18:
                c = SLEEPER.shadow
            wpx(img, x, y + yy, c)
        wpx(img, x, y + h, SLEEPER.dark)
        wpx(img, x + 1, y + h + 1, BALLAST.dark)
    wpx(img, x1 + 1, y + 1, BALLAST.dark)
    gy = y + 2
    for x in range(x0 + 2, x1 - 1):
        if rng.random() < 0.5:
            wpx(img, x, gy, SLEEPER.shadow)


def rail_h(img, y, x0=0, x1=T - 1, rng=None):
    for x in range(x0, x1 + 1):
        wpx(img, x, y, RAIL.hl)
        wpx(img, x, y + 1, RAIL.base if (rng is None or rng.random() > 0.25) else RUST.shadow)
        wpx(img, x, y + 2, RAIL.shadow)
        wpx(img, x, y + 3, RUST.dark)


def rail_v(img, x, y0=0, y1=T - 1, rng=None):
    for y in range(y0, y1 + 1):
        wpx(img, x - 1, y, RAIL.shadow)
        wpx(img, x, y, RAIL.hl)
        wpx(img, x + 1, y, RAIL.base if (rng is None or rng.random() > 0.25) else RUST.shadow)
        wpx(img, x + 2, y, RUST.dark)


def t_rail_h(seed, weeds=False, rails=True, ballast_seed=11):
    img = t_ballast(ballast_seed)
    rng = random.Random(seed)
    for tx in (4, 20):
        tie_h(img, tx, 3, 26, rng)
    if not rails:
        # durmiente roto y clavos sueltos
        wrect(img, 21, 12, 24, 13, BALLAST.dark)
        for y in (9, 22):
            for tx in (4, 20):
                wpx(img, tx + 2, y, RUST.base)
                wpx(img, tx + 3, y, RUST.dark)
        return img
    for ry in (7, 20):
        rail_h(img, ry, rng=rng)
        for tx in (4, 20):
            wrect(img, tx - 1, ry + 2, tx + 6, ry + 3, RUST.shadow)
            wpx(img, tx, ry + 2, RUST.hl)
            wpx(img, tx + 5, ry + 2, RUST.hl)
    if weeds:
        for cx, cy in ((14, 17), (30, 6), (13, 30)):
            for i in range(-2, 3):
                h = 4 - abs(i) + rng.randint(0, 1)
                for k in range(h):
                    wpx(img, cx + i, cy - k, GRASS.base if k else GRASS.shadow)
                wpx(img, cx + i, cy - h, GRASS.hl)
        for _ in range(10):
            wpx(img, rng.choice((12, 13, 14, 15, 28, 29, 30, 31)), rng.randrange(T), GRASS.shadow)
    return img


def t_rail_v(seed):
    img = t_ballast(12)
    rng = random.Random(seed)
    for ty in (4, 20):
        tie_v(img, ty, 3, 28, rng)
    for rx in (8, 22):
        rail_v(img, rx, rng=rng)
        for ty in (4, 20):
            wrect(img, rx - 2, ty - 1, rx + 3, ty, RUST.shadow)
            wrect(img, rx - 2, ty + 5, rx + 3, ty + 5, RUST.shadow)
    return img


def t_buffer(seed):
    img = t_ballast(11)
    rng = random.Random(seed)
    tie_h(img, 4, 3, 26, rng)
    for ry in (7, 20):
        rail_h(img, ry, 0, 20, rng=rng)
        wrect(img, 3, ry + 2, 10, ry + 3, RUST.shadow)
    # montículo de tierra detrás del tope
    for y in range(T):
        for x in range(25, T):
            if rng.random() < 0.85:
                wpx(img, x, y, EARTH.base if (x + y) % 5 else EARTH.shadow)
    # tope: viga pintada a franjas rojo/blanco con cara frontal
    red, white = rgb("b8443a"), rgb("e8e2d6")
    for y in range(2, 27):
        for x in range(20, 27):
            c = red if ((y - 2) // 4) % 2 == 0 else white
            if x == 20:
                c = lighter(c, 1.12)
            elif x == 26:
                c = darker(c, 0.75)
            if rng.random() < 0.08:
                c = RUST.base
            px(img, x, y, c)
    for x in range(20, 27):
        px(img, x, 27, darker(red, 0.6))
        px(img, x, 28, darker(red, 0.5))
        px(img, x, 29, OUT)
    vline(img, 19, 2, 28, OUT)
    vline(img, 27, 2, 29, OUT)
    hline(img, 19, 27, 1, OUT)
    for y in range(3, 30):
        px(img, 28, y, EARTH.dark)
    # placas de choque
    for ry in (7, 20):
        rect(img, 18, ry - 1, 19, ry + 3, STEEL_DARK.base)
        px(img, 18, ry - 1, STEEL_DARK.hl)
    return img


def t_dry_grass(seed, variant=False):
    img = solid(T, T, GRASS.shadow)
    rng = random.Random(seed)
    blotches(img, rng, 14, [EARTH.shadow], wr=(2, 5), hr=(1, 2), keep=0.6)
    blotches(img, rng, 18, [GRASS.base], wr=(3, 8), hr=(2, 4), keep=0.8)
    for _ in range(95):
        x, y = rng.randrange(T), rng.randrange(T)
        h = rng.randint(2, 4)
        lean = rng.choice((-1, 0, 0, 1))
        for k in range(h):
            c = GRASS.hl if k == h - 1 else (GRASS.base if k else GRASS.dark)
            wpx(img, x + (lean if k >= 2 else 0), y - k, c)
    if variant:
        for _ in range(4):
            pebble(img, rng.randrange(T), rng.randrange(T), 3, 2, BALLAST_WARM)
        # cardo seco
        cx, cy = 10, 20
        for k in range(6):
            wpx(img, cx, cy - k, rgb("7a6a3e"))
        for dx, dy in ((-1, -6), (1, -6), (0, -7), (-2, -4), (2, -3)):
            wpx(img, cx + dx, cy + dy, rgb("a08a9a"))
        # lata oxidada
        wrect(img, 23, 9, 25, 10, RUST.base)
        wpx(img, 23, 9, RUST.hl)
        wpx(img, 26, 10, GRASS.dark)
    return img


def t_puddle(seed):
    img = t_earth(21)
    rng = random.Random(seed)
    water = [rgb("5a6c86"), rgb("4a5a74"), rgb("3e4c64")]
    cx, cy = 16, 16
    shape = {}
    for y in range(T):
        for x in range(T):
            ang = math.atan2(y - cy, x - cx)
            rx = 12 + 1.5 * math.sin(ang * 3 + 1) + math.sin(ang * 5)
            ry = 7.5 + math.sin(ang * 2 + 0.5)
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            shape[(x, y)] = d
    for (x, y), d in shape.items():
        if d <= 1.0:
            t = (y - (cy - 8)) / 16
            c = water[0] if t < 0.4 else water[1] if t < 0.75 else water[2]
            px(img, x, y, c)
        elif d <= 1.35:
            px(img, x, y, EARTH.dark if y < cy else darker(EARTH.dark, 0.85))
        elif d <= 1.7 and rng.random() < 0.5:
            px(img, x, y, EARTH.shadow)
    # orilla iluminada abajo (borde húmedo)
    for (x, y), d in shape.items():
        if 1.0 < d <= 1.35 and y > cy + 3:
            px(img, x, y, EARTH.hl)
    # reflejos: franjas del cielo y la luna
    for x0, y0, ln in ((9, 12, 9), (13, 15, 6), (17, 19, 7), (8, 18, 3)):
        hline(img, x0, x0 + ln - 1, y0, rgb("8aa0bc"))
    rect(img, 20, 12, 22, 13, rgb("e6eef8"))
    px(img, 21, 11, rgb("c8d6ea"))
    px(img, 23, 13, rgb("c8d6ea"))
    hline(img, 19, 23, 15, rgb("9eb2cc"))
    return img


def t_drain(seed):
    img = t_concrete(31)
    rect(img, 8, 9, 23, 22, STEEL_DARK.dark)
    frame(img, 8, 9, 23, 22, STEEL_DARK.base)
    hline(img, 8, 23, 9, STEEL_DARK.hl)
    vline(img, 8, 9, 22, STEEL_DARK.hl)
    for y in range(11, 21, 3):
        hline(img, 10, 21, y, STEEL.base)
        hline(img, 10, 21, y + 1, STEEL_DARK.shadow)
        px(img, 10, y, STEEL.hl)
    hline(img, 7, 24, 23, CONC.dark)
    vline(img, 24, 9, 23, CONC.dark)
    hline(img, 7, 24, 8, CONC.shadow)
    # mancha de óxido que chorrea
    rng = random.Random(seed)
    for _ in range(14):
        x, y = rng.randint(9, 22), rng.randint(23, 27)
        o = img.getpixel((x, y))
        img.putpixel((x, y), blend(o, RUST.shadow, 0.5))
    return img


# ---- interiores
def t_parquet(seed, worn=False):
    img = solid(T, T, PARQUET.base)
    rng = random.Random(seed)
    tones = [PARQUET.base, PARQUET.base, blend(PARQUET.base, PARQUET.shadow, 0.4), blend(PARQUET.base, PARQUET.hl, 0.3)]
    for by in range(0, T, 8):
        for bx in range(0, T, 8):
            horiz = ((bx // 8) + (by // 8)) % 2 == 0
            for s in range(4):
                c = rng.choice(tones)
                for i in range(8):
                    for j in range(2):
                        x, y = (bx + i, by + s * 2 + j) if horiz else (bx + s * 2 + j, by + i)
                        cc = c
                        if j == 0:
                            cc = blend(c, PARQUET.hl, 0.35)
                        else:
                            cc = blend(c, PARQUET.shadow, 0.35)
                        if rng.random() < 0.08:
                            cc = blend(cc, PARQUET.shadow, 0.5)
                        px(img, x, y, cc)
            # junta del bloque
            for i in range(8):
                px(img, bx + 7, by + i, PARQUET.dark if i % 2 == 0 else PARQUET.shadow)
                px(img, bx + i, by + 7, PARQUET.dark if i % 2 == 0 else PARQUET.shadow)
    if worn:
        blotches(img, rng, 8, [blend(PARQUET.base, PARQUET.hl, 0.5)], wr=(3, 8), hr=(1, 3), keep=0.5)
        for _ in range(4):  # rayones
            x, y = rng.randrange(T), rng.randrange(T)
            for i in range(rng.randint(3, 7)):
                wpx(img, x + i, y + i // 3, PARQUET.hl)
        wrect(img, 22, 5, 23, 6, PARQUET.dark)  # nudo
    return img


def t_carpet(seed, border=False):
    img = solid(T, T, WINE.base)
    rng = random.Random(seed)
    speckle(img, rng, 120, [WINE.shadow, blend(WINE.base, WINE.hl, 0.4)])
    for y in range(T):
        for x in range(T):
            a, b = (x % 8) - 4, (y % 8) - 4
            if abs(a) + abs(b) == 2:
                px(img, x, y, WINE.shadow)
            elif a == 0 and b == 0:
                px(img, x, y, blend(WINE.base, GOLD.shadow, 0.35))
    if border:
        for i in range(T):
            for k, c in ((1, GOLD.shadow), (2, GOLD.base), (3, GOLD.hl if True else None), (4, GOLD.shadow)):
                pass
        frame(img, 2, 2, T - 3, T - 3, GOLD.shadow)
        frame(img, 3, 3, T - 4, T - 4, GOLD.base)
        hline(img, 3, T - 4, 3, GOLD.hl)
        vline(img, 3, 3, T - 4, GOLD.hl)
        frame(img, 4, 4, T - 5, T - 5, WINE.dark)
        frame(img, 6, 6, T - 7, T - 7, GOLD.shadow)
        for cx, cy in ((3, 3), (T - 4, 3), (3, T - 4), (T - 4, T - 4)):
            for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                px(img, cx + dx, cy + dy, GOLD.hl)
            px(img, cx, cy, GOLD.dark)
        # medallón central
        for y in range(-4, 5):
            for x in range(-4, 5):
                if abs(x) + abs(y) == 4:
                    px(img, 16 + x, 16 + y, GOLD.base)
                elif abs(x) + abs(y) == 2:
                    px(img, 16 + x, 16 + y, GOLD.shadow)
        px(img, 16, 16, GOLD.hl)
        frame(img, 0, 0, T - 1, T - 1, WINE.dark)
    return img


def t_polished(seed, line=False):
    img = solid(T, T, POLISHED.base)
    rng = random.Random(seed)
    blotches(img, rng, 10, [blend(POLISHED.base, POLISHED.shadow, 0.5)], wr=(4, 10), hr=(2, 4), keep=0.4)
    blotches(img, rng, 8, [blend(POLISHED.base, POLISHED.hl, 0.6)], wr=(3, 8), hr=(1, 2), keep=0.4)
    speckle(img, rng, 18, [POLISHED.shadow, POLISHED.hl])
    # brillo de pulido diagonal
    for i in range(10):
        px(img, 18 + i, 4 + i // 2, POLISHED.hl)
    for x in range(T):
        if x % 2 == 0:
            px(img, x, 0, POLISHED.shadow)
    if line:
        for y in range(13, 19):
            for x in range(T):
                c = YELLOW.base if y not in (13,) else YELLOW.hl
                if y == 18:
                    c = YELLOW.shadow
                if rng.random() < 0.1:
                    c = blend(c, POLISHED.base, 0.6)
                px(img, x, y, c)
        speckle_line = random.Random(seed + 9)
        for _ in range(6):
            x = speckle_line.randrange(T)
            px(img, x, speckle_line.randint(14, 17), POLISHED.shadow)
    return img


def t_diamond_plate(seed):
    img = solid(T, T, STEEL.base)
    rng = random.Random(seed)
    speckle(img, rng, 30, [STEEL.shadow, blend(STEEL.base, STEEL.hl, 0.5)])
    for gy in range(0, T, 8):
        for gx in range(0, T, 8):
            for lug, (ox, oy, d) in enumerate(((1, 1, 1), (5, 5, -1))):
                x0, y0 = gx + ox, gy + oy
                for k in range(3):
                    if d > 0:
                        px(img, x0 + k, y0 + 2 - k, STEEL.hl)
                        px(img, x0 + k + 1, y0 + 3 - k, STEEL.dark)
                    else:
                        px(img, x0 + k, y0 + k, STEEL.hl)
                        px(img, x0 + k + 1, y0 + k + 1, STEEL.dark)
    # junta de plancha y remaches
    hline(img, 0, T - 1, 31, STEEL_DARK.shadow)
    vline(img, 31, 0, T - 1, STEEL_DARK.shadow)
    return img


def t_grating(seed):
    img = solid(T, T, rgb("1c1e24"))
    for y in range(T):
        for x in range(T):
            if x % 4 in (0, 1):
                c = STEEL.base if x % 4 == 0 else STEEL.shadow
                if y % 8 == 7:
                    c = STEEL_DARK.shadow
                px(img, x, y, c)
            elif y % 8 in (3,):
                px(img, x, y, STEEL_DARK.base)
            elif y % 8 == 4:
                px(img, x, y, STEEL_DARK.dark)
    for x in range(0, T, 4):
        for y in range(T):
            if y % 8 == 3:
                px(img, x, y, STEEL.hl)
    rng = random.Random(seed)
    grime(img, 0, 0, T - 1, T - 1, rng, 6, [RUST.shadow], t=0.35)
    return img


# ---- muros (cara sur, 3/4 frontal)
def t_brick(seed):
    img = solid(T, T, rgb("6e5a4c"))  # mortero
    rng = random.Random(seed)
    for row in range(8):
        y = row * 4
        off = 0 if row % 2 == 0 else 4
        for bx in range(-8, T, 8):
            x = bx + off
            r = rng.random()
            base = BRICK_IND.base if r < 0.55 else (BRICK_IND.shadow if r < 0.8 else blend(BRICK_IND.base, BRICK_IND.hl, 0.6))
            if rng.random() < 0.08:
                base = blend(base, rgb("3a3236"), 0.35)  # hollín
            for xx in range(7):
                for yy in range(3):
                    c = base
                    if yy == 0:
                        c = blend(base, BRICK_IND.hl, 0.45)
                    elif yy == 2:
                        c = blend(base, BRICK_IND.dark, 0.3)
                    if xx == 6:
                        c = blend(c, BRICK_IND.dark, 0.3)
                    wpx(img, x + xx, y + yy, c)
            wpx(img, x, y + 3, rgb("5a483c"))
    grime(img, 0, 0, T - 1, T - 1, rng, 5, [rgb("4a3c38")], t=0.3)
    return img


def t_office_wall(seed):
    img = solid(T, T, OFFICE.base)
    rng = random.Random(seed)
    blotches(img, rng, 10, [OFFICE.shadow], wr=(3, 8), hr=(1, 3), keep=0.35)
    blotches(img, rng, 8, [OFFICE.hl], wr=(3, 7), hr=(1, 2), keep=0.35)
    speckle(img, rng, 14, [OFFICE.shadow])
    # moldura a media altura (guardasilla)
    hline(img, 0, T - 1, 14, OFFICE.hl)
    hline(img, 0, T - 1, 15, OFFICE.shadow)
    # zócalo de madera oscura
    hline(img, 0, T - 1, 24, WOOD_DARK.hl)
    rect(img, 0, 25, T - 1, 30, WOOD_DARK.base)
    hline(img, 0, T - 1, 26, blend(WOOD_DARK.base, WOOD_DARK.hl, 0.4))
    hline(img, 0, T - 1, 31, WOOD_DARK.dark)
    for x in range(0, T, 16):
        vline(img, x, 25, 30, WOOD_DARK.shadow)
    for y in range(17, 24):
        for x in range(T):
            if rng.random() < 0.05:
                px(img, x, y, OFFICE.shadow)
    return img


def t_corrugated(seed, r=GALV):
    img = solid(T, T, r.base)
    rng = random.Random(seed)
    prof = [r.hl, r.hl, r.base, r.base, r.shadow, r.dark, r.shadow, r.base]
    for x in range(T):
        vline(img, x, 0, T - 1, prof[x % 8])
    # tornillos en la correa
    for x in range(1, T, 8):
        px(img, x, 3, STEEL.hl)
        px(img, x, 4, r.dark)
    # chorreaduras de óxido con envoltura vertical
    for _ in range(5):
        x = rng.randrange(T)
        y = rng.randrange(T)
        ln = rng.randint(6, 14)
        for i in range(ln):
            o = wget(img, x, y + i)
            wpx(img, x, y + i, blend(o, RUST.base, 0.55 * (1 - i / (ln + 2))))
    blotches(img, rng, 4, [blend(r.base, RUST.shadow, 0.4)], wr=(2, 4), hr=(2, 4), keep=0.5)
    return img


def t_wall_cap(seed):
    img = solid(T, T, rgb("3c3a42"))
    rng = random.Random(seed)
    speckle(img, rng, 70, [rgb("34323a"), rgb("46444c"), rgb("302e36")])
    blotches(img, rng, 6, [rgb("44424a")], wr=(3, 8), hr=(1, 2), keep=0.5)
    hline(img, 0, T - 1, 27, rgb("2a282e"))
    hline(img, 0, T - 1, 28, rgb("8e8a92"))
    hline(img, 0, T - 1, 29, rgb("6e6a74"))
    hline(img, 0, T - 1, 30, rgb("5a5660"))
    hline(img, 0, T - 1, 31, OUT)
    for x in range(0, T, 16):
        vline(img, x, 28, 30, rgb("4a4650"))
    return img


def t_vault_wall(seed):
    img = solid(T, T, STEEL_DARK.base)
    rng = random.Random(seed)
    for y in range(T):
        for x in range(T):
            if rng.random() < 0.18:
                px(img, x, y, blend(STEEL_DARK.base, STEEL_DARK.hl, 0.35) if y % 3 else STEEL_DARK.shadow)
    hline(img, 0, T - 1, 0, STEEL_DARK.hl)
    hline(img, 0, T - 1, 31, STEEL_DARK.dark)
    vline(img, 0, 0, T - 1, STEEL_DARK.hl)
    vline(img, 31, 0, T - 1, STEEL_DARK.dark)
    hline(img, 1, 30, 30, STEEL_DARK.shadow)
    vline(img, 30, 1, 30, STEEL_DARK.shadow)
    for x in range(4, T - 2, 8):
        for y in (3, 27):
            px(img, x, y, STEEL.hl)
            px(img, x + 1, y, STEEL.base)
            px(img, x, y + 1, STEEL.base)
            px(img, x + 1, y + 1, STEEL_DARK.dark)
    return img


def t_doorway(seed):
    img = solid(T, T, rgb("121016"))
    for y in range(T):
        c = blend(rgb("0e0c12"), rgb("2a2630"), y / T)
        hline(img, 4, T - 5, y, c)
    for x0 in (0, T - 4):
        rect(img, x0, 0, x0 + 3, T - 1, WOOD_DARK.base)
        vline(img, x0, 0, T - 1, WOOD_DARK.hl)
        vline(img, x0 + 3, 0, T - 1, WOOD_DARK.dark)
    rect(img, 0, 0, T - 1, 3, WOOD_DARK.base)
    hline(img, 0, T - 1, 0, WOOD_DARK.hl)
    hline(img, 4, T - 5, 3, WOOD_DARK.dark)
    hline(img, 4, T - 5, 4, rgb("060508"))
    # brillo de piso al fondo
    hline(img, 8, T - 9, T - 2, rgb("38343e"))
    return img


def t_window(seed):
    img = solid(T, T, CONC.base)
    rng = random.Random(seed)
    speckle(img, rng, 30, [CONC.shadow, CONC.hl])
    # vano y vidrio oscuro
    rect(img, 4, 3, T - 5, T - 7, GLASS_DARK.shadow)
    rect(img, 4, 3, T - 5, 12, GLASS_DARK.base)
    for i in range(0, 12):
        if i % 6 < 2:
            px(img, 6 + i, 4 + i, GLASS_DARK.hl)
    frame(img, 3, 2, T - 4, T - 6, OUT)
    vline(img, 16, 3, T - 7, WOOD_DARK.shadow)
    hline(img, 4, T - 5, 13, WOOD_DARK.shadow)
    # reja
    for x in range(6, T - 5, 5):
        vline(img, x, 3, T - 7, IRON.base)
        vline(img, x + 1, 3, T - 7, IRON.dark)
    hline(img, 4, T - 5, 8, IRON.base)
    hline(img, 4, T - 5, 19, IRON.base)
    # alféizar
    rect(img, 2, T - 6, T - 3, T - 4, CONC.hl)
    hline(img, 2, T - 3, T - 4, CONC.shadow)
    hline(img, 2, T - 3, T - 3, CONC.dark)
    # dintel
    hline(img, 2, T - 3, 1, CONC.hl)
    return img


def t_void():
    return solid(T, T, rgb("0e0c12"))


# ---- extras
def t_crosswalk(seed):
    img = t_asphalt(41)
    rng = random.Random(seed)
    paint = rgb("dcd8cc")
    for bx in (3, 19):
        for y in range(T):
            for x in range(bx, bx + 10):
                px(img, x, y, paint if rng.random() > 0.15 else rgb("b8b4aa"))
    # desgaste en grumos (pintura saltada donde pisan las llantas)
    for _ in range(9):
        cx, cy = rng.choice((rng.randint(3, 12), rng.randint(19, 28))), rng.randrange(T)
        for k in range(rng.randint(2, 5)):
            o = wget(img, cx + k % 3, cy + k // 2)
            if o[:3] in (paint[:3], (0xb8, 0xb4, 0xaa)):
                wpx(img, cx + k % 3, cy + k // 2, ASPHALT.base if k % 2 else ASPHALT.shadow)
    return img


def t_manhole(seed):
    img = t_asphalt(41)

    def fn(x, y, d, dx, dy):
        if d > 10.5:
            c = ASPHALT.dark
        elif d > 9.5:
            c = STEEL_DARK.hl if dx + dy < 0 else STEEL_DARK.dark
        else:
            c = STEEL_DARK.base
            if (dx + 20) % 3 == 0 and (dy + 20) % 3 == 0:
                c = STEEL_DARK.hl
            elif (dx + 21) % 3 == 0 and (dy + 21) % 3 == 0:
                c = STEEL_DARK.dark
            if abs(dy) <= 1 and abs(dx) <= 6:
                c = STEEL_DARK.shadow
        px(img, x, y, c)
    disc(img, 16, 16, 11, fn)
    hline(img, 12, 20, 16, STEEL.base)
    rng = random.Random(seed)
    grime(img, 6, 6, 26, 26, rng, 6, [RUST.shadow], t=0.35)
    return img


def t_oil(seed):
    img = t_concrete(51)
    rng = random.Random(seed)
    for cx, cy, rx, ry in ((12, 12, 8, 5), (22, 22, 6, 4), (25, 9, 3, 2)):
        for y in range(cy - ry - 1, cy + ry + 2):
            for x in range(cx - rx - 1, cx + rx + 2):
                d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 + rng.uniform(-0.25, 0.25)
                if d < 1:
                    o = img.getpixel((x % T, y % T))
                    c = blend(o, rgb("2c2a30"), 0.65 if d < 0.6 else 0.4)
                    wpx(img, x, y, c)
    for x, y, c in ((10, 11, rgb("6a5a8a")), (11, 11, rgb("4a7a7a")), (14, 13, rgb("5a6a4a")), (21, 21, rgb("6a5a8a"))):
        px(img, x, y, c)
    return img


def t_cobble(seed, variant=False):
    img = solid(T, T, rgb("4a4852"))
    rng = random.Random(seed)
    st = ramp("aaa6a6", "8e8a8c", "726e72", "504c52")
    st2 = ramp("a8a294", "8c8678", "6e6a5e", "4c4840")
    for row in range(4):
        y = row * 8
        off = 0 if row % 2 == 0 else 4
        for bx in range(-8, T, 8):
            x = bx + off
            r = st2 if rng.random() < 0.35 else st
            if variant and rng.random() < 0.06:
                continue
            for yy in range(7):
                for xx in range(7):
                    if (xx in (0, 6)) and (yy in (0, 6)):
                        continue
                    c = r.base
                    if yy <= 1 or xx == 0:
                        c = r.hl if yy == 0 or xx == 0 else blend(r.base, r.hl, 0.4)
                    if yy >= 5 or xx == 6:
                        c = r.shadow
                    if yy == 6:
                        c = r.dark
                    wpx(img, x + xx, y + yy, c)
            if rng.random() < 0.3:
                wpx(img, x + 3, y + 3, r.shadow)
    if variant:
        for _ in range(6):
            wpx(img, rng.randrange(T), rng.choice((7, 15, 23, 31)), rgb("6a7a4a"))
    return img


def t_sidewalk(seed):
    r = ramp("c4beb4", "aca69c", "908a82", "6a6660")
    img = solid(T, T, r.base)
    rng = random.Random(seed)
    blotches(img, rng, 14, [r.shadow], wr=(2, 6), hr=(1, 2), keep=0.45)
    blotches(img, rng, 10, [r.hl], wr=(2, 5), hr=(1, 2), keep=0.45)
    speckle(img, rng, 20, [r.shadow, r.hl])
    for k in (0, 16):
        hline(img, 0, T - 1, k, r.dark)
        vline(img, k, 0, T - 1, r.dark)
        hline(img, 0, T - 1, k + 1, r.hl)
        vline(img, k + 1, 0, T - 1, r.hl)
    return img, r


def t_curb(seed):
    side, r = t_sidewalk(seed)
    img = t_asphalt(41)
    img.paste(side.crop((0, 0, T, 16)), (0, 0))
    curb = ramp("d4d0c8", "b8b4aa", "929088", "6a6862")
    hline(img, 0, T - 1, 16, curb.hl)
    rect(img, 0, 17, T - 1, 19, curb.base)
    rect(img, 0, 20, T - 1, 23, curb.shadow)
    hline(img, 0, T - 1, 24, OUT)
    hline(img, 0, T - 1, 25, ASPHALT.dark)
    hline(img, 0, T - 1, 26, ASPHALT.shadow)
    for x in (0, 16):
        vline(img, x, 17, 23, curb.dark)
    rng = random.Random(seed)
    speckle_pts = [(rng.randrange(T), rng.randint(17, 22)) for _ in range(8)]
    for x, y in speckle_pts:
        px(img, x, y, curb.dark)
    return img


def build_tileset():
    sheet = Image.new("RGBA", (8 * T, 5 * T), (0, 0, 0, 255))
    rows = [
        [t_ballast(11), t_ballast(13, True), t_earth(21), t_earth(23, True), t_concrete(31), t_concrete_cracked(31),
         t_concrete_hazard(31), t_asphalt(41)],
        [t_rail_h(1), t_rail_h(2, weeds=True), t_rail_v(3), t_buffer(4), t_dry_grass(61), t_dry_grass(63, True),
         t_puddle(5), t_drain(6)],
        [t_parquet(71), t_parquet(71, worn=True), t_carpet(81), t_carpet(81, border=True), t_polished(91),
         t_polished(91, line=True), t_diamond_plate(93), t_grating(95)],
        [t_brick(101), t_office_wall(103), t_corrugated(105), t_wall_cap(107), t_vault_wall(109), t_doorway(111),
         t_window(113), t_void()],
        [t_crosswalk(121), t_manhole(123), t_oil(125), t_rail_h(7, rails=False), t_cobble(127),
         t_cobble(129, variant=True), t_curb(131), t_sidewalk(131)[0]],
    ]
    for ry, row in enumerate(rows):
        for cx, tile in enumerate(row):
            sheet.paste(tile.convert("RGBA"), (cx * T, ry * T))
    return sheet


# ================================================================== PROPS — FERROVIARIO
def rail_wheel(img, cx, cy, r=7):
    def fn(x, y, d, dx, dy):
        if d > r - 0.9:
            c = OUT
        elif d > r - 2:
            c = STEEL_DARK.shadow if dy > -2 else STEEL_DARK.base
        elif d < 1.5:
            c = STEEL.hl
        elif d < 2.6:
            c = STEEL_DARK.dark
        else:
            c = STEEL_DARK.base
            if dx + dy < -2:
                c = STEEL_DARK.hl
        px(img, x, y, c)
    disc(img, cx, cy, r, fn)


def bogie(img, cx, ground, r=7, spread=13):
    cy = ground - r
    for wx in (cx - spread, cx + spread):
        rail_wheel(img, wx, cy, r)
    # bastidor lateral
    rect(img, cx - spread - 5, cy - 3, cx + spread + 5, cy + 1, IRON.base)
    hline(img, cx - spread - 5, cx + spread + 5, cy - 3, IRON.hl)
    hline(img, cx - spread - 5, cx + spread + 5, cy + 1, IRON.dark)
    frame(img, cx - spread - 6, cy - 4, cx + spread + 6, cy + 2, OUT)
    for wx in (cx - spread, cx + spread):
        bevel(img, wx - 2, cy - 3, wx + 2, cy + 1, STEEL_DARK)
    # paquete de resortes central
    rect(img, cx - 5, cy - 7, cx + 5, cy + 1, IRON.shadow)
    for y in range(cy - 6, cy + 1, 2):
        hline(img, cx - 4, cx + 4, y, IRON.hl)
    frame(img, cx - 6, cy - 8, cx + 6, cy + 2, OUT)


def underframe(img, x0, x1, y0, y1):
    rect(img, x0, y0, x1, y1, IRON.shadow)
    hline(img, x0, x1, y0, IRON.base)
    hline(img, x0, x1, y1, IRON.dark)
    hline(img, x0, x1, y1 + 1, OUT)


def coupler(img, x, y, left=True):
    if left:
        rect(img, x, y, x + 5, y + 4, IRON.base)
        rect(img, x, y + 1, x + 2, y + 3, IRON.shadow)
        frame(img, x - 1, y - 1, x + 6, y + 5, OUT)
    else:
        rect(img, x - 5, y, x, y + 4, IRON.base)
        rect(img, x - 2, y + 1, x, y + 3, IRON.shadow)
        frame(img, x - 6, y - 1, x + 1, y + 5, OUT)


def ladder(img, x, y0, y1, r=IRON):
    vline(img, x, y0, y1, r.base)
    vline(img, x + 4, y0, y1, r.base)
    for y in range(y0 + 2, y1, 4):
        hline(img, x, x + 4, y, r.hl)


def vagon_carga():
    W, H = 160, 88
    img = new(W, H)
    rng = random.Random(201)
    ground = H - 1
    # techo visto desde arriba
    rect(img, 4, 2, W - 5, 10, GALV.shadow)
    for x in range(4, W - 4):
        if (x - 4) % 8 == 0:
            vline(img, x, 3, 9, GALV.dark)
        elif (x - 4) % 8 == 1:
            vline(img, x, 3, 9, GALV.base)
    hline(img, 4, W - 5, 2, GALV.hl)
    rect(img, 8, 5, W - 9, 7, WOOD.base)  # pasarela de madera
    hline(img, 8, W - 9, 5, WOOD.hl)
    for x in range(8, W - 9, 5):
        px(img, x, 7, WOOD.shadow)
    hline(img, 3, W - 4, 11, OUT)
    hline(img, 4, W - 5, 10, GALV.dark)
    grime(img, 4, 2, W - 5, 10, rng, 10, [RUST.base, RUST.shadow], t=0.5)
    # cara lateral
    rect(img, 4, 12, W - 5, 64, OXIDE.base)
    for x in range(4, W - 4):
        for y in range(12, 65):
            if rng.random() < 0.06:
                px(img, x, y, OXIDE.shadow)
    hline(img, 4, W - 5, 12, OXIDE.hl)
    rect(img, 4, 13, W - 5, 15, OXIDE.shadow)  # larguero superior
    hline(img, 4, W - 5, 13, OXIDE.hl)
    rect(img, 4, 60, W - 5, 64, OXIDE.dark)  # larguero inferior
    hline(img, 4, W - 5, 60, OXIDE.shadow)
    # postes verticales cada 16
    for x in list(range(6, 58, 13)) + list(range(104, W - 8, 13)):
        vline(img, x, 16, 59, OXIDE.hl)
        vline(img, x + 1, 16, 59, OXIDE.base)
        vline(img, x + 2, 16, 59, OXIDE.shadow)
        vline(img, x + 3, 16, 59, OXIDE.dark)
        rivets_v(img, x + 1, 18, 58, 8, OXIDE)
    # puerta corrediza
    door = ramp("a65c48", "86483a", "68372e", "462420")
    rect(img, 60, 15, 100, 62, door.base)
    for x in range(60, 101):
        if (x - 60) % 8 in (0,):
            vline(img, x, 16, 61, door.hl)
        elif (x - 60) % 8 == 6:
            vline(img, x, 16, 61, door.shadow)
    frame(img, 59, 14, 101, 63, OUT)
    hline(img, 56, 104, 13, IRON.base)  # riel superior de la puerta
    hline(img, 56, 104, 12, IRON.hl)
    hline(img, 56, 104, 64, IRON.base)
    rect(img, 92, 34, 95, 44, IRON.base)  # manija y precinto
    px(img, 92, 34, IRON.hl)
    rect(img, 96, 38, 97, 40, rgb("d8c050"))
    rivets_h(img, 62, 98, 17, 6, door)
    rivets_h(img, 62, 98, 59, 6, door)
    # parches de óxido y chorreaduras
    grime(img, 4, 14, W - 5, 62, rng, 46, [RUST.base, RUST.shadow, RUST.hl], wr=(2, 9), hr=(1, 5), t=0.55)
    streaks(img, 4, 16, W - 5, 62, rng, 40, RUST.dark, t=0.4, lmin=5, lmax=22)
    # rotulado ferroviario gastado
    stencil(img, 12, 22, "F.C. ANDINO", CREAMTXT, rng, 0.03)
    stencil(img, 14, 34, "N° 3172", CREAMTXT, rng, 0.05)
    stencil(img, 106, 46, "CAP 40T", CREAMTXT, rng, 0.15)
    # grafiti viejo descolorido
    for i, c in enumerate((rgb("6a8ab0"), rgb("d8c87a"))):
        for x in range(118 + i, 146):
            y = 26 + int(3 * math.sin((x + i * 3) / 4.0))
            o = img.getpixel((x, y))
            img.putpixel((x, y), blend(o, c, 0.55))
    # escaleras y volante de freno en los extremos
    ladder(img, 6, 18, 58)
    ladder(img, W - 11, 18, 58)
    disc(img, W - 9, 8, 4, lambda x, y, d, dx, dy: px(img, x, y, IRON.base if d > 2.5 else (IRON.hl if d < 1 else None)))
    vline(img, W - 9, 9, 14, IRON.base)
    # bastidor, enganches y bogies
    underframe(img, 10, W - 11, 65, 68)
    rect(img, 50, 69, 110, 72, IRON.dark)  # depósito de freno
    hline(img, 50, 110, 69, IRON.base)
    coupler(img, 0, 63)
    coupler(img, W - 1, 63, left=False)
    bogie(img, 34, ground - 1)
    bogie(img, W - 35, ground - 1)
    outline(img)
    ground_shadow(img, 8, W - 9, ground, 2)
    return img


def tarp_bundle(img, x0, y0, x1, y1, rng):
    """Bulto cubierto con lona y amarrado con soga."""
    for x in range(x0, x1 + 1):
        t = (x - x0) / max(1, x1 - x0)
        top = y0 + int(5 * (1 - math.sin(t * math.pi)) ** 1.5) + int(1.6 * abs(math.sin((x - x0) / 6.0)))
        for y in range(top, y1 + 1):
            c = TARP.base
            if y == top or y == top + 1:
                c = TARP.hl
            if x - x0 < 2:
                c = TARP.hl
            if x1 - x < 3:
                c = TARP.shadow
            px(img, x, y, c)
        px(img, x, top - 1, OUT)
    # pliegues
    for _ in range(9):
        fx = rng.randint(x0 + 4, x1 - 4)
        for y in range(y0 + 6 + rng.randint(0, 6), y1 - rng.randint(0, 4)):
            px(img, fx, y, TARP.shadow)
            if rng.random() < 0.5:
                px(img, fx + 1, y, TARP.hl)
    # faldón de la lona y ojales
    hline(img, x0, x1, y1 - 2, TARP.dark)
    for x in range(x0 + 3, x1 - 2, 9):
        px(img, x, y1 - 3, GOLD.shadow)
    # sogas
    rope = ramp("e6d6a4", "c8b480", "a08c5c", "6c5c3a")
    for x in range(x0 + 10, x1 - 6, 18):
        for y in range(y0 + 2, y1 + 1):
            px(img, x, y, rope.base if y % 3 else rope.shadow)
        px(img, x + 1, y0 + 4, rope.hl)
    yy = (y0 + y1) // 2
    for x in range(x0 + 1, x1):
        px(img, x, yy, rope.base if x % 3 else rope.shadow)
    grime(img, x0, y0, x1, y1, rng, 10, [rgb("6a6a4a"), TARP.dark], t=0.35)


def crate_block(img, x0, y_top, w, depth, h, r=CRATE, seed=0, mark=None, rng=None):
    """Caja de madera en 3/4: cara superior (depth px) + cara frontal (h px)."""
    rng = rng or random.Random(seed)
    x1 = x0 + w - 1
    yf = y_top + depth
    y1 = yf + h - 1
    # cara superior
    rect(img, x0, y_top, x1, yf - 1, r.hl)
    for y in range(y_top, yf):
        if (y - y_top) % 3 == 2:
            hline(img, x0 + 1, x1 - 1, y, blend(r.hl, r.base, 0.6))
    frame(img, x0, y_top, x1, yf - 1, blend(r.base, r.shadow, 0.3))
    # cara frontal con tablas horizontales
    rect(img, x0, yf, x1, y1, r.base)
    for y in range(yf + 4, y1 - 2, 5):
        hline(img, x0 + 3, x1 - 3, y, r.shadow)
        hline(img, x0 + 3, x1 - 3, y + 1, blend(r.base, r.hl, 0.3))
    for y in range(yf, y1 + 1):
        for x in range(x0, x1 + 1):
            if rng.random() < 0.05:
                px(img, x, y, r.shadow)
    # marco y diagonal
    for x0b, x1b in ((x0, x0 + 2), (x1 - 2, x1)):
        rect(img, x0b, yf, x1b, y1, r.shadow)
        vline(img, x0b, yf, y1, r.base)
    rect(img, x0, yf, x1, yf + 2, r.shadow)
    hline(img, x0, x1, yf, r.base)
    rect(img, x0, y1 - 2, x1, y1, r.shadow)
    hline(img, x0, x1, y1, r.dark)
    hh = y1 - 3 - (yf + 3)
    ww = x1 - 3 - (x0 + 3)
    for i in range(ww + 1):
        y = y1 - 3 - int(i * hh / max(1, ww))
        px(img, x0 + 3 + i, y, r.shadow)
        px(img, x0 + 3 + i, y - 1, blend(r.base, r.hl, 0.4))
    # clavos
    for x in (x0 + 1, x1 - 1):
        for y in (yf + 1, y1 - 1):
            px(img, x, y, IRON.base)
    if mark:
        tw, _ = text_size(mark)
        stencil(img, x0 + (w - tw) // 2, yf + (h - 7) // 2, mark, rgb("3a2a22"), rng, 0.2)
    frame(img, x0 - 1, y_top - 1, x1 + 1, y1 + 1, OUT)
    hline(img, x0, x1, yf, OUT if False else r.hl)


def vagon_plataforma():
    W, H = 160, 72
    img = new(W, H)
    rng = random.Random(211)
    ground = H - 1
    # carga: bulto con lona + cajas
    tarp_bundle(img, 10, 10, 84, 43, rng)
    crate_block(img, 92, 20, 28, 5, 19, seed=1, mark="IVSA", rng=rng)
    crate_block(img, 122, 20, 28, 5, 19, seed=2, rng=rng)
    crate_block(img, 104, 2, 30, 5, 13, seed=3, rng=rng)
    # cinchas
    for x in (100, 140):
        vline(img, x, 25, 44, rgb("c8a83a"))
    # plataforma: cubierta de madera vista desde arriba + viga lateral
    rect(img, 3, 44, W - 4, 47, WOOD.base)
    hline(img, 3, W - 4, 44, WOOD.hl)
    for x in range(3, W - 4, 9):
        vline(img, x, 44, 47, WOOD.shadow)
    rect(img, 3, 48, W - 4, 54, OXIDE.base)
    hline(img, 3, W - 4, 48, OXIDE.hl)
    hline(img, 3, W - 4, 54, OXIDE.dark)
    for x in range(10, W - 8, 16):  # bolsillos para teleros
        rect(img, x, 49, x + 3, 53, OXIDE.shadow)
        px(img, x, 49, OXIDE.hl)
    grime(img, 3, 48, W - 4, 54, rng, 20, [RUST.base, RUST.shadow], t=0.5)
    stencil(img, 64, 49, "FCA 507", CREAMTXT, rng, 0.25)
    frame(img, 2, 43, W - 3, 55, OUT)
    underframe(img, 12, W - 13, 56, 58)
    coupler(img, 0, 52)
    coupler(img, W - 1, 52, left=False)
    bogie(img, 32, ground - 1)
    bogie(img, W - 33, ground - 1)
    outline(img)
    ground_shadow(img, 8, W - 9, ground, 2)
    return img


def vagon_tolva():
    W, H = 128, 88
    img = new(W, H)
    rng = random.Random(221)
    ground = H - 1
    # boca superior abierta con mineral
    rect(img, 4, 3, W - 5, 11, HOPPER.dark)
    ore = ramp("a08a70", "806c56", "64543f", "443a2c")
    for x in range(6, W - 6):
        top = 5 + int(2 * math.sin(x / 7.0) + math.sin(x / 3.0))
        for y in range(top, 11):
            px(img, x, y, ore.base if (x * 3 + y) % 5 else ore.shadow)
        px(img, x, top, ore.hl)
    for _ in range(30):
        pebble(img, rng.randint(7, W - 9), rng.randint(5, 9), 2, 2, ore, wrap=False)
    frame(img, 4, 2, W - 5, 11, HOPPER.hl)
    hline(img, 4, W - 5, 11, HOPPER.shadow)
    # cara lateral
    rect(img, 4, 12, W - 5, 56, HOPPER.base)
    hline(img, 4, W - 5, 12, HOPPER.hl)
    rect(img, 4, 13, W - 5, 15, HOPPER.shadow)
    for x in range(8, W - 8, 15):
        vline(img, x, 16, 55, HOPPER.hl)
        vline(img, x + 1, 16, 55, HOPPER.base)
        vline(img, x + 2, 16, 55, HOPPER.dark)
        rivets_v(img, x + 1, 18, 54, 7, HOPPER)
    rect(img, 4, 53, W - 5, 56, HOPPER.dark)
    grime(img, 4, 14, W - 5, 56, rng, 40, [ore.base, ore.shadow, RUST.shadow], t=0.5)
    streaks(img, 4, 14, W - 5, 56, rng, 30, ore.hl, t=0.35)
    stencil(img, 30, 24, "MINERAL", CREAMTXT, rng, 0.25)
    stencil(img, 34, 36, "FCA 815", CREAMTXT, rng, 0.3)
    frame(img, 3, 1, W - 4, 57, OUT)
    # tolvas inferiores escalonadas
    for cx in (46, 82):
        for i in range(14):
            half = 16 - i
            y = 58 + i
            hline(img, cx - half, cx + half, y, HOPPER.base if i < 10 else HOPPER.shadow)
            px(img, cx - half, y, HOPPER.hl)
            px(img, cx + half, y, HOPPER.dark)
        rect(img, cx - 3, 70, cx + 3, 73, IRON.shadow)
        hline(img, cx - 3, cx + 3, 70, IRON.hl)
    underframe(img, 10, W - 11, 57, 59)
    coupler(img, 0, 54)
    coupler(img, W - 1, 54, left=False)
    bogie(img, 22, ground - 1, spread=11)
    bogie(img, W - 23, ground - 1, spread=11)
    ladder(img, 7, 16, 52)
    outline(img)
    ground_shadow(img, 6, W - 7, ground, 2)
    return img


def cajas_madera():
    img = new(64, 56)
    rng = random.Random(231)
    crate_block(img, 2, 22, 30, 6, 26, seed=4, mark="IVSA", rng=rng)
    crate_block(img, 32, 24, 30, 6, 24, r=ramp("c8a26c", "a6824e", "82623a", "584226"), seed=5, rng=rng)
    crate_block(img, 15, 2, 30, 6, 20, seed=6, rng=rng)
    # flecha «este lado arriba»
    for y in range(31, 38):
        px(img, 47, y, rgb("3a2a22"))
    for k in range(3):
        px(img, 47 - k, 31 + k, rgb("3a2a22"))
        px(img, 47 + k, 31 + k, rgb("3a2a22"))
    outline(img)
    ground_shadow(img, 1, 63, 55, 1)
    return img


def caja_madera():
    img = new(32, 36)
    rng = random.Random(241)
    crate_block(img, 2, 2, 28, 6, 26, seed=7, rng=rng)
    outline(img)
    return img


def pallet_bultos():
    img = new(64, 48)
    rng = random.Random(251)
    # pallet
    pal = ramp("c49e6c", "a07c50", "7c5e3a", "523e26")
    rect(img, 2, 38, 61, 40, pal.base)
    hline(img, 2, 61, 38, pal.hl)
    for x in (2, 29, 56):
        bevel(img, x, 41, x + 5, 43, pal.shadow if False else pal, outline=None)
    for x in range(8, 56):
        if not (29 <= x <= 34):
            vline(img, x, 41, 43, rgb("2a2226"))
    rect(img, 2, 44, 61, 45, pal.shadow)
    hline(img, 2, 61, 45, pal.dark)
    # sacos de yute en dos filas
    def sack(x0, y0, w, h, r):
        for y in range(h):
            for x in range(w):
                ex = (x - w / 2 + 0.5) / (w / 2)
                ey = (y - h / 2 + 0.5) / (h / 2)
                if ex * ex * 0.6 + ey ** 4 > 1.0:
                    continue
                c = r.base
                if y <= 1 or x <= 1:
                    c = r.hl
                if y >= h - 2 or x >= w - 2:
                    c = r.shadow
                if (x + y * 2) % 4 == 0 and r.base == c:
                    c = blend(r.base, r.shadow, 0.35)
                px(img, x0 + x, y0 + y, c)
        # costura
        for x in range(2, w - 2, 2):
            px(img, x0 + x, y0 + 2, r.dark)
    for i, x in enumerate((3, 23, 43)):
        sack(x, 25, 19, 13, JUTE)
    for i, x in enumerate((12, 32)):
        sack(x, 12, 20, 14, JUTE)
    sack(20, 1, 22, 12, ramp("e4d8c0", "ccbe9e", "a8987a", "786a52"))
    stencil(img, 8, 29, "CAL", rgb("6a4a2a"), rng, 0.2)
    # film / cincha
    for y in range(1, 38):
        if y % 9 == 4:
            hline(img, 6, 57, y, rgb("dcecf4")) if False else None
    vline(img, 31, 2, 37, rgb("4a6ab0"))
    vline(img, 32, 2, 37, rgb("34508a"))
    outline(img)
    ground_shadow(img, 1, 63, 47, 1)
    return img


def corrugate_v(img, x0, y0, x1, y1, r, period=6):
    prof = [r.hl, r.base, r.base, r.shadow, r.dark, r.shadow] if period == 6 else \
        [r.hl, r.hl, r.base, r.base, r.shadow, r.dark, r.shadow, r.base]
    for x in range(x0, x1 + 1):
        vline(img, x, y0, y1, prof[(x - x0) % period])


def contenedor():
    W, H = 128, 80
    img = new(W, H)
    rng = random.Random(261)
    # techo
    rect(img, 3, 2, W - 4, 9, CONTAINER.hl)
    for x in range(3, W - 3):
        if (x - 3) % 6 == 4:
            vline(img, x, 3, 8, CONTAINER.base)
    hline(img, 3, W - 4, 9, CONTAINER.shadow)
    # lateral corrugado
    corrugate_v(img, 3, 10, W - 4, 70, CONTAINER)
    rect(img, 3, 10, W - 4, 13, CONTAINER.shadow)  # riel superior
    hline(img, 3, W - 4, 10, CONTAINER.hl)
    rect(img, 3, 67, W - 4, 71, CONTAINER.dark)  # riel inferior
    hline(img, 3, W - 4, 67, CONTAINER.shadow)
    for x0 in (3, W - 9):  # postes esquineros
        rect(img, x0, 2, x0 + 5, 71, CONTAINER.base)
        vline(img, x0, 2, 71, CONTAINER.hl)
        vline(img, x0 + 5, 2, 71, CONTAINER.dark)
        for y in (3, 66):
            rect(img, x0 + 1, y, x0 + 4, y + 4, STEEL_DARK.base)
            rect(img, x0 + 2, y + 1, x0 + 3, y + 2, rgb("1a1a1e"))
    grime(img, 3, 2, W - 4, 71, rng, 50, [RUST.base, RUST.shadow, RUST.hl], wr=(2, 8), hr=(1, 5), t=0.55)
    streaks(img, 9, 12, W - 10, 66, rng, 45, RUST.dark, t=0.45, lmin=6, lmax=24)
    # rotulado
    rect(img, 20, 22, 104, 34, rgb("e4dcc8"))
    frame(img, 20, 22, 104, 34, rgb("a49c88"))
    tw, _ = text_size("IVSA LOGÍSTICA")
    text(img, 20 + (85 - tw) // 2, 25, "IVSA LOGÍSTICA", NAVY.base)
    stencil(img, 22, 44, "VALU 304812 6", CREAMTXT, rng, 0.2)
    stencil(img, 22, 54, "MAX 30480 KG", CREAMTXT, rng, 0.3)
    frame(img, 2, 1, W - 3, 72, OUT)
    # calzas de durmiente sobre las que descansa
    for x0 in (8, W - 26):
        rect(img, x0, 73, x0 + 17, 77, SLEEPER.base)
        hline(img, x0, x0 + 17, 73, SLEEPER.hl)
        hline(img, x0, x0 + 17, 77, SLEEPER.dark)
        frame(img, x0 - 1, 72, x0 + 18, 78, OUT)
    outline(img)
    ground_shadow(img, 2, W - 3, 79, 2)
    return img


def drum(img, x0, y0, w, h, r, label=None):
    """Bidón de 200 L en 3/4: tapa elíptica + cuerpo cilíndrico con aros."""
    x1 = x0 + w - 1
    cap = 4
    for x in range(x0, x1 + 1):
        t = (x - x0) / (w - 1)
        if t < 0.18:
            c = r.hl
        elif t < 0.55:
            c = r.base
        elif t < 0.85:
            c = r.shadow
        else:
            c = r.dark
        vline(img, x, y0 + cap // 2, y0 + h - 1, c)
    for y in (y0 + cap + 7, y0 + h - 8):  # aros
        for x in range(x0, x1 + 1):
            o = img.getpixel((x, y))
            px(img, x, y, lighter(o, 1.2))
            px(img, x, y + 1, darker(o, 0.7))
    # tapa
    cx = x0 + w / 2 - 0.5
    for y in range(y0, y0 + cap + 1):
        for x in range(x0, x1 + 1):
            ex = (x - cx) / (w / 2)
            ey = (y - (y0 + cap / 2)) / (cap / 2 + 0.5)
            if ex * ex + ey * ey <= 1.0:
                px(img, x, y, blend(r.hl, rgb("ffffff"), 0.15) if ey < 0.2 else r.base)
    px(img, x0 + w // 3, y0 + 2, r.dark)
    px(img, x0 + w // 3 + 1, y0 + 2, r.shadow)
    hline(img, x0 + 2, x1 - 2, y0 + cap + 1, r.dark)
    if label:
        label(img, x0, y0 + cap + 9, w)


def bidones():
    img = new(48, 44)
    rng = random.Random(271)
    blue = ramp("6a88b4", "4a6896", "364e74", "243450")
    red = ramp("c06a4e", "9c4e3a", "763a2e", "4e2620")
    yel = ramp("e8c45a", "c8a03c", "9c7a2e", "6a521e")
    drum(img, 13, 1, 20, 30, blue)

    def haz(im, x0, y, w):
        cx = x0 + w // 2
        for k in range(5):
            hline(im, cx - k, cx + k, y + k, HAZ_BLACK)
        for k in range(1, 4):
            hline(im, cx - k + 1, cx + k - 1, y + k + 1 - 1, HAZARD.hl) if k < 3 else None
        px(im, cx, y + 2, HAZ_BLACK)
    drum(img, 2, 12, 20, 31, red)
    drum(img, 25, 13, 20, 30, yel, label=haz)
    grime(img, 2, 12, 45, 42, rng, 22, [RUST.base, RUST.shadow, rgb("3a3438")], t=0.5)
    streaks(img, 2, 16, 45, 42, rng, 10, rgb("2a2628"), t=0.4)
    outline(img)
    ground_shadow(img, 1, 46, 43, 1)
    return img


def torre_reflector():
    W, H = 48, 120
    img = new(W, H)
    rng = random.Random(281)
    # zapata de hormigón
    bevel(img, 9, 112, 38, 118, CONC)
    hline(img, 9, 38, 112, CONC.hl)
    # patas
    for x in (13, 32):
        rect(img, x, 24, x + 2, 111, STEEL.base)
        vline(img, x, 24, 111, STEEL.hl)
        vline(img, x + 2, 24, 111, STEEL.shadow)
        bevel(img, x - 1, 108, x + 3, 111, STEEL_DARK)
    # arriostramiento
    for y0 in range(28, 104, 16):
        hline(img, 16, 31, y0, STEEL.shadow)
        hline(img, 16, 31, y0 + 1, STEEL_DARK.shadow)
        for i in range(16):
            px(img, 16 + i, y0 + 1 + i, STEEL_DARK.base)
            px(img, 31 - i, y0 + 1 + i, STEEL_DARK.base)
    hline(img, 16, 31, 104, STEEL.shadow)
    # escalera de gato
    ladder(img, 18, 26, 108, STEEL_DARK)
    # cable y caja de conexión
    vline(img, 35, 18, 100, rgb("26242a"))
    bevel(img, 34, 92, 41, 101, OLIVE_MET)
    px(img, 37, 95, rgb("e8b030"))
    # plataforma con baranda
    bevel(img, 4, 21, 43, 24, STEEL_DARK)
    for x in range(5, 43, 3):
        px(img, x, 22, STEEL_DARK.dark)
    hline(img, 4, 43, 15, STEEL.base)
    for x in (4, 23, 43):
        vline(img, x, 15, 20, STEEL.base)
    hline(img, 4, 43, 18, STEEL.shadow)
    # reflectores
    for x0 in (5, 25):
        bevel(img, x0, 3, x0 + 17, 13, STEEL_DARK)
        rect(img, x0 + 2, 5, x0 + 15, 11, LENS)
        rect(img, x0 + 2, 9, x0 + 15, 11, rgb("f0d890"))
        hline(img, x0 + 3, x0 + 8, 5, rgb("ffffff"))
        for x in range(x0 + 4, x0 + 15, 4):
            vline(img, x, 5, 11, rgb("d8c690"))
        rect(img, x0 - 1, 1, x0 + 18, 2, STEEL_DARK.shadow)  # visera
        rect(img, x0 + 7, 14, x0 + 10, 16, STEEL_DARK.base)  # rótula
    grime(img, 4, 15, 43, 111, rng, 18, [RUST.base, RUST.shadow], t=0.5)
    outline(img)
    ground_shadow(img, 7, 40, 119, 1)
    return img


def caja_fusibles(on=True):
    W, H = 32, 56
    img = new(W, H)
    rng = random.Random(291)
    # poste de madera
    rect(img, 14, 20, 18, 54, SLEEPER.base)
    vline(img, 14, 20, 54, SLEEPER.hl)
    vline(img, 18, 20, 54, SLEEPER.shadow)
    for y in range(24, 54, 5):
        px(img, 16, y, SLEEPER.shadow)
    hline(img, 13, 19, 55, SLEEPER.dark)
    # conducto
    vline(img, 20, 30, 54, rgb("2a2a30"))
    box = ramp("a8aea4", "8a9086", "6c7268", "4a4e46")
    if on:
        bevel(img, 5, 5, 26, 33, box)
        # puerta con bisagras
        frame(img, 7, 7, 24, 31, box.shadow)
        px(img, 7, 10, STEEL.hl)
        px(img, 7, 27, STEEL.hl)
        rect(img, 21, 18, 22, 21, STEEL_DARK.base)  # cerrojo
        # visor + LED verde encendido
        rect(img, 10, 10, 18, 14, rgb("1e2a24"))
        rect(img, 11, 11, 12, 12, rgb("8af07a"))
        px(img, 11, 11, rgb("e6ffd8"))
        rect(img, 15, 11, 17, 12, rgb("3a4a40"))
        # señal de rayo
        for k in range(5):
            hline(img, 15 - k, 15 + k, 18 + k, HAZARD.base)
        hline(img, 10, 20, 23, HAZ_BLACK)
        for (x, y) in ((15, 19), (14, 20), (15, 20), (15, 21), (16, 21), (15, 22)):
            px(img, x, y, HAZ_BLACK)
        rect(img, 9, 26, 21, 28, rgb("e8e2d4"))
        hline(img, 10, 20, 27, rgb("8a3a30"))
    else:
        # caja abierta: fondo con fusibles arrancados
        bevel(img, 5, 5, 26, 33, box)
        rect(img, 7, 7, 24, 31, rgb("2a2c2a"))
        for y in (10, 17, 24):
            hline(img, 8, 23, y, rgb("4a4c48"))
            for x in range(9, 23, 5):
                rect(img, x, y + 1, x + 2, y + 4, rgb("c8c2b0"))
                px(img, x, y + 1, rgb("eae4d4"))
        # cables cortados
        for x0, y0, c in ((12, 13, rgb("c03a2a")), (17, 20, rgb("2a4ab0")), (10, 27, rgb("d8b030"))):
            for i in range(4):
                px(img, x0 + i // 2, y0 + i, c)
            px(img, x0 + 2, y0 + 4, rgb("e8a050"))
        # LED apagado
        rect(img, 20, 8, 21, 9, rgb("2a3a2e"))
        # puerta abierta abatida a la izquierda (canto)
        rect(img, 0, 6, 4, 32, box.base)
        vline(img, 0, 6, 32, box.hl)
        vline(img, 4, 6, 32, box.dark)
        for k in range(3):
            hline(img, 1, 3, 15 + k, HAZARD.base)
        px(img, 2, 15, HAZ_BLACK)
    grime(img, 5, 5, 26, 33, rng, 6, [RUST.shadow], t=0.4)
    outline(img)
    ground_shadow(img, 10, 22, 55, 1)
    return img


def barbed_wire(img, x0, x1, y, period=8):
    for x in range(x0, x1 + 1):
        px(img, x, y, STEEL.base if x % 2 else STEEL.shadow)
    for x in range(x0 + 2, x1 + 1, period):
        px(img, x, y - 1, STEEL.hl)
        px(img, x + 1, y + 1, STEEL.shadow)
        px(img, x - 1, y + 1, STEEL.shadow)
        px(img, x + 1, y - 1, STEEL.base)


def cerca_malla():
    W, H = 64, 64
    img = new(W, H)
    mesh = ramp("c2c6ca", "a0a6ac", "7e848a", "5a5e64")
    # malla romboidal (período 8 → repetible en 64)
    for y in range(13, 62):
        for x in range(W):
            a, b = (x + y) % 8, (x - y) % 8
            if a == 0 or b == 0:
                c = mesh.base
                if a == 0 and b == 0:
                    c = mesh.hl
                elif b == 0:
                    c = mesh.shadow
                px(img, x, y, c)
    # tubos superior e inferior
    for y, r in ((12, STEEL), (62, STEEL_DARK)):
        hline(img, 0, W - 1, y, r.hl)
        hline(img, 0, W - 1, y + 1, r.shadow)
    # poste en x=0..2 (el siguiente tramo aporta el próximo)
    rect(img, 0, 2, 2, 63, STEEL.base)
    vline(img, 0, 2, 63, STEEL.hl)
    vline(img, 2, 2, 63, STEEL.shadow)
    hline(img, 0, 2, 1, STEEL_DARK.base)
    # brazo y púas
    for y in (3, 6, 9):
        barbed_wire(img, 0, W - 1, y)
    # sujeciones de alambre en el poste
    for y in range(18, 60, 10):
        px(img, 3, y, mesh.hl)
    return img


def concrete_pillar(img, x0, x1, y0, y1, r=CONC, lamp=False):
    bevel(img, x0, y0 + 6, x1, y1, r)
    for y in range(y0 + 10, y1 - 2, 8):
        hline(img, x0 + 1, x1 - 1, y, r.shadow)
    # sombrerete
    rect(img, x0 - 2, y0, x1 + 2, y0 + 5, r.hl)
    rect(img, x0 - 2, y0 + 3, x1 + 2, y0 + 5, r.base)
    hline(img, x0 - 2, x1 + 2, y0 + 5, r.shadow)
    frame(img, x0 - 3, y0 - 1, x1 + 3, y0 + 6, OUT)


def porton(open_=False):
    W, H = 192, 88
    img = new(W, H)
    rng = random.Random(301 if not open_ else 302)
    gate = ramp("6e7880", "525a62", "3e444c", "2a2e34")
    sheet = ramp("8a9298", "6e767e", "565c64", "3a3e44")
    top, bot = 16, 84
    leaves = [(22, 95), (96, 169)]
    if open_:
        leaves = [(22, 33), (158, 169)]
    for li, (x0, x1) in enumerate(leaves):
        narrow = open_
        rect(img, x0, top, x1, top + 2, gate.base)
        hline(img, x0, x1, top, gate.hl)
        rect(img, x0, bot - 2, x1, bot, gate.shadow)
        rect(img, x0, top, x0 + 2, bot, gate.base)
        vline(img, x0, top, bot, gate.hl)
        rect(img, x1 - 2, top, x1, bot, gate.shadow)
        if narrow:
            # hoja abierta, vista de canto (barrotes se apiñan)
            for x in range(x0 + 3, x1 - 2):
                vline(img, x, top + 3, bot - 3, gate.base if x % 2 else gate.dark)
            rect(img, x0 + 3, 56, x1 - 3, bot - 3, sheet.shadow)
            hline(img, x0, x1, 54, gate.base)
            continue
        hline(img, x0, x1, 54, gate.hl)
        hline(img, x0, x1, 55, gate.shadow)
        for x in range(x0 + 6, x1 - 3, 6):
            vline(img, x, top + 3, 53, gate.base)
            vline(img, x + 1, top + 3, 53, gate.dark)
            px(img, x, top + 3, gate.hl)
        # puntas de lanza
        for x in range(x0 + 6, x1 - 3, 6):
            px(img, x, top - 1, gate.hl)
            px(img, x, top - 2, gate.base)
        # plancha inferior
        rect(img, x0 + 3, 56, x1 - 3, bot - 3, sheet.base)
        hline(img, x0 + 3, x1 - 3, 56, sheet.hl)
        for x in range(x0 + 3, x1 - 2, 12):
            vline(img, x, 57, bot - 3, sheet.shadow)
        grime(img, x0, 56, x1, bot, rng, 12, [RUST.base, RUST.shadow], t=0.5)
        streaks(img, x0, 18, x1, bot, rng, 10, RUST.shadow, t=0.4)
    if not open_:
        # cartel PROPIEDAD PRIVADA
        bevel(img, 30, 58, 87, 79, ramp("f4f0e6", "e2dcd0", "bab2a2", "807868"))
        text(img, 32, 61, "PROPIEDAD", rgb("b02a24"))
        tw, _ = text_size("PRIVADA")
        text(img, 30 + (58 - tw) // 2, 70, "PRIVADA", rgb("b02a24"))
        bevel(img, 104, 60, 161, 77, NAVY)
        tw, _ = text_size("I.V. S.A.")
        text(img, 104 + (58 - tw) // 2, 65, "I.V. S.A.", GOLD.base)
        # cadena y candado al centro
        for y in range(34, 46):
            px(img, 95 + (y % 2), y, STEEL.hl if y % 2 else STEEL.shadow)
        bevel(img, 93, 45, 98, 51, ramp("e6c45a", "c8a03a", "9c7a2a", "6a521c"))
        px(img, 95, 48, rgb("2a2226"))
    else:
        # cadena suelta colgando de la hoja izquierda y candado abierto en el suelo
        for i in range(8):
            px(img, 34 + i, 40 + i // 2 + (i % 2), STEEL.hl if i % 2 else STEEL.shadow)
        bevel(img, 44, 80, 48, 84, ramp("e6c45a", "c8a03a", "9c7a2a", "6a521c"))
        px(img, 45, 79, STEEL.base)
        px(img, 45, 78, STEEL.base)
        px(img, 47, 77, STEEL.base)
    # pilares
    concrete_pillar(img, 3, 19, 6, 86)
    concrete_pillar(img, W - 20, W - 4, 6, 86)
    # concertina sobre los pilares y la reja
    for x0, x1 in ((0, 22), (W - 23, W - 1)) if open_ else ((0, W - 1),):
        for cx in range(x0 + 5, x1 - 3, 9):
            for a in range(0, 360, 20):
                xx = cx + round(5 * math.cos(math.radians(a)))
                yy = 7 + round(3.4 * math.sin(math.radians(a)))
                if open_ or True:
                    px(img, xx, yy, STEEL.hl if a < 180 else STEEL.shadow)
    # placa de peligro en pilar derecho
    for k in range(6):
        hline(img, W - 12 - k, W - 12 + k, 30 + k, HAZARD.base)
    hline(img, W - 18, W - 6, 36, HAZ_BLACK)
    vline(img, W - 12, 32, 35, HAZ_BLACK)
    # lámpara en pilar izquierdo
    rect(img, 8, 22, 14, 27, STEEL_DARK.base)
    rect(img, 9, 24, 13, 27, SODIUM)
    outline(img)
    ground_shadow(img, 0, W - 1, 87, 1)
    return img


# ================================================================== PROPS — EDIFICIOS
def corrugated_wall(img, x0, y0, x1, y1, r=GALV, seed=0):
    rng = random.Random(seed)
    prof = [r.hl, r.hl, r.base, r.base, r.shadow, r.dark, r.shadow, r.base]
    for x in range(x0, x1 + 1):
        vline(img, x, y0, y1, prof[(x - x0) % 8])
    for y in (y0 + 3, (y0 + y1) // 2, y1 - 4):
        for x in range(x0 + 1, x1, 8):
            px(img, x, y, STEEL.hl)
            px(img, x, y + 1, r.dark)
    grime(img, x0, y0, x1, y1, rng, int((x1 - x0) * (y1 - y0) / 480), [RUST.base, RUST.shadow, blend(r.base, RUST.hl, 0.5)],
          wr=(3, 9), hr=(2, 6), t=0.4)
    streaks(img, x0, y0, x1, y1, rng, int((x1 - x0) / 4), RUST.shadow, t=0.4, lmin=8, lmax=30)


def gooseneck(img, x, y):
    """Lámpara de cuello de cisne sobre letrero."""
    vline(img, x, y, y + 6, IRON.base)
    hline(img, x, x + 5, y, IRON.base)
    rect(img, x + 4, y + 1, x + 9, y + 3, IRON.shadow)
    hline(img, x + 5, x + 8, y + 4, SODIUM)
    frame(img, x + 3, y, x + 10, y + 4, OUT)


def galpon_fachada():
    W, H = 384, 176
    img = new(W, H)
    rng = random.Random(311)
    # techo de calamina visto desde arriba (faldón hacia el frente)
    for x in range(0, W):
        c = (GALV.hl, GALV.base, GALV.base, GALV.shadow)[x % 4]
        vline(img, x, 0, 15, c)
    for y in range(0, 16, 5):
        for x in range(0, W):
            if rng.random() < 0.1:
                px(img, x, y, GALV.dark)
    grime(img, 0, 0, W - 1, 15, rng, 40, [RUST.base, RUST.shadow, RUST.hl], wr=(4, 14), hr=(1, 4), t=0.5)
    hline(img, 0, W - 1, 16, GALV.dark)
    rect(img, 0, 17, W - 1, 19, STEEL_DARK.base)  # canaleta
    hline(img, 0, W - 1, 17, STEEL_DARK.hl)
    hline(img, 0, W - 1, 20, OUT)
    # muro de chapa
    corrugated_wall(img, 0, 21, W - 1, 163, GALV, seed=312)
    # zócalo de hormigón
    rect(img, 0, 164, W - 1, 175, CONC.base)
    hline(img, 0, W - 1, 164, CONC.hl)
    hline(img, 0, W - 1, 163, OUT)
    hline(img, 0, W - 1, 175, CONC.dark)
    for x in range(0, W, 24):
        vline(img, x, 165, 174, CONC.shadow)
    grime(img, 0, 165, W - 1, 175, rng, 30, [CONC.shadow, rgb("5a5450")], t=0.5)
    # bajantes en los extremos
    for x in (4, W - 9):
        rect(img, x, 18, x + 4, 166, STEEL_DARK.base)
        vline(img, x, 18, 166, STEEL_DARK.hl)
        vline(img, x + 4, 18, 166, STEEL_DARK.dark)
        for y in range(30, 160, 32):
            hline(img, x - 1, x + 5, y, STEEL_DARK.shadow)
        frame(img, x - 1, 18, x + 5, 167, OUT)
    # ventanas altas con vidrio armado
    for x0 in list(range(20, 120, 34)) + list(range(268, 360, 34)):
        rect(img, x0, 30, x0 + 27, 44, rgb("4c5a66"))
        for x in range(x0, x0 + 28, 7):
            vline(img, x, 30, 44, STEEL_DARK.base)
        hline(img, x0, x0 + 27, 37, STEEL_DARK.base)
        for x in range(x0 + 1, x0 + 27):
            for y in range(31, 44):
                if (x + y) % 3 == 0 and img.getpixel((x, y))[:3] == (0x4c, 0x5a, 0x66):
                    px(img, x, y, rgb("5a6a78"))
        for i in range(5):
            px(img, x0 + 2 + i, 31 + i, rgb("9ab0c0"))
        hline(img, x0 - 1, x0 + 28, 45, CONC.hl)
        hline(img, x0 - 1, x0 + 28, 46, CONC.shadow)
        frame(img, x0 - 1, 29, x0 + 28, 47, OUT)
    # vidrio roto en una
    for (x, y) in ((63, 32), (64, 33), (65, 33), (64, 34), (66, 35), (63, 34)):
        px(img, x, y, rgb("1a1e24"))
    # letrero corporativo
    sx0, sx1, sy0, sy1 = 84, 299, 50, 66
    bevel(img, sx0, sy0, sx1, sy1, NAVY)
    frame(img, sx0 + 2, sy0 + 2, sx1 - 2, sy1 - 2, GOLD.shadow)
    s = "INVERSIONES VALDIVIA S.A. · DEPÓSITO"
    tw, _ = text_size(s)
    text(img, sx0 + (sx1 - sx0 + 1 - tw) // 2, sy0 + 5, s, GOLD.hl, shadow=NAVY.dark)
    for x in (sx0 + 4, sx1 - 4):
        px(img, x, sy0 + 4, GOLD.base)
        px(img, x, sy1 - 4, GOLD.base)
    grime(img, sx0, sy0, sx1, sy1, rng, 10, [RUST.shadow], t=0.3)
    for gx in (120, 186, 252):
        gooseneck(img, gx, 41)
    # portón corredizo grande
    dx0, dx1, dy0, dy1 = 118, 265, 74, 163
    rect(img, dx0 - 8, dy0 - 5, dx1 + 30, dy0 - 2, STEEL_DARK.base)  # riel superior
    hline(img, dx0 - 8, dx1 + 30, dy0 - 5, STEEL_DARK.hl)
    hline(img, dx0 - 8, dx1 + 30, dy0 - 1, OUT)
    for x in range(dx0 - 4, dx1 + 30, 20):
        rect(img, x, dy0 - 7, x + 2, dy0 - 5, STEEL_DARK.shadow)
    door = ramp("8a9aa4", "6e7e8a", "56646e", "3a444c")
    mid = (dx0 + dx1) // 2
    for (a, b) in ((dx0, mid), (mid + 1, dx1)):
        rect(img, a, dy0, b, dy1, door.base)
        for y in range(dy0, dy1 + 1):
            k = (y - dy0) % 10
            if k == 0:
                hline(img, a, b, y, door.hl)
            elif k == 8:
                hline(img, a, b, y, door.shadow)
            elif k == 9:
                hline(img, a, b, y, door.dark)
        vline(img, a, dy0, dy1, door.hl)
        vline(img, a + 1, dy0, dy1, door.hl)
        vline(img, b, dy0, dy1, door.dark)
        vline(img, b - 1, dy0, dy1, door.shadow)
        # cruz de refuerzo
        for y in range(dy0 + 2, dy1 - 1):
            t = (y - dy0) / (dy1 - dy0)
            xx = int(a + 3 + t * (b - a - 6))
            px(img, xx, y, door.shadow)
            px(img, xx + 1, y, door.hl)
    rect(img, mid - 6, 114, mid - 3, 128, STEEL_DARK.dark)  # manijas
    rect(img, mid + 4, 114, mid + 7, 128, STEEL_DARK.dark)
    px(img, mid - 6, 114, STEEL.hl)
    px(img, mid + 4, 114, STEEL.hl)
    # franjas de seguridad en el borde inferior
    for y in range(dy1 - 7, dy1 + 1):
        for x in range(dx0, dx1 + 1):
            if ((x + y) // 5) % 2 == 0:
                px(img, x, y, HAZARD.base if y > dy1 - 7 else HAZARD.hl)
            else:
                px(img, x, y, HAZ_BLACK)
    grime(img, dx0, dy0, dx1, dy1, rng, 40, [RUST.base, RUST.shadow], wr=(2, 7), hr=(1, 4), t=0.45)
    streaks(img, dx0, dy0 + 2, dx1, dy1, rng, 30, RUST.dark, t=0.4)
    stencil(img, dx0 + 14, dy0 + 13, "PORTÓN 2", rgb("e8e4dc"), rng, 0.08)
    tw, _ = text_size("ESTACIONAR")
    sx = mid + 1 + (dx1 - mid - tw) // 2
    stencil(img, sx + (tw - text_size("NO")[0]) // 2, dy0 + 8, "NO", rgb("e8e4dc"), rng, 0.05)
    stencil(img, sx, dy0 + 17, "ESTACIONAR", rgb("e8e4dc"), rng, 0.08)
    frame(img, dx0 - 1, dy0 - 1, dx1 + 1, dy1 + 1, OUT)
    # puerta de personal
    px0, py0 = 306, 120
    rect(img, px0 - 3, py0 - 3, px0 + 31, 163, STEEL_DARK.shadow)
    hline(img, px0 - 3, px0 + 31, py0 - 3, STEEL_DARK.hl)
    pdoor = ramp("8a7a5a", "6e6046", "564a36", "3a3226")
    bevel(img, px0, py0, px0 + 28, 163, ramp("9aa4ac", "7c868e", "626a72", "444a50"))
    rect(img, px0 + 6, py0 + 6, px0 + 22, py0 + 16, rgb("4c5a66"))
    for x in range(px0 + 6, px0 + 23, 4):
        vline(img, x, py0 + 6, py0 + 16, STEEL_DARK.base)
    frame(img, px0 + 5, py0 + 5, px0 + 23, py0 + 17, STEEL_DARK.dark)
    rect(img, px0 + 22, py0 + 24, px0 + 25, py0 + 26, rgb("d8c060"))
    px(img, px0 + 22, py0 + 24, rgb("fff0a0"))
    frame(img, px0 - 4, py0 - 4, px0 + 32, 163, OUT)
    _ = pdoor
    # lámpara sobre la puerta
    rect(img, px0 + 10, py0 - 12, px0 + 18, py0 - 7, STEEL_DARK.base)
    rect(img, px0 + 11, py0 - 8, px0 + 17, py0 - 6, SODIUM)
    frame(img, px0 + 9, py0 - 13, px0 + 19, py0 - 5, OUT)
    # cartel PROPIEDAD PRIVADA (izquierda) y PELIGRO (derecha del portón)
    bevel(img, 22, 104, 101, 128, ramp("f4f0e6", "e2dcd0", "bab2a2", "807868"))
    rect(img, 24, 106, 99, 110, rgb("b02a24"))
    tw, _ = text_size("PROPIEDAD")
    text(img, 22 + (80 - tw) // 2, 112, "PROPIEDAD", rgb("b02a24"))
    tw, _ = text_size("PRIVADA")
    text(img, 22 + (80 - tw) // 2, 120, "PRIVADA", rgb("b02a24"))
    for (x, y) in ((24, 112), (99, 112), (24, 126), (99, 126)):
        px(img, x, y, STEEL.base)
    # extintor y caja de fusibles junto a la puerta
    rect(img, 290, 136, 294, 150, rgb("c0382c"))
    vline(img, 290, 136, 150, rgb("e05a4a"))
    rect(img, 291, 133, 293, 135, STEEL_DARK.base)
    frame(img, 289, 132, 295, 151, OUT)
    # cámara de seguridad en la esquina
    rect(img, 352, 26, 362, 31, rgb("d8d8d4"))
    rect(img, 349, 27, 352, 30, rgb("2a2a2e"))
    px(img, 350, 28, rgb("e04a3a"))
    vline(img, 360, 32, 36, STEEL_DARK.base)
    frame(img, 348, 25, 363, 32, OUT)
    outline(img)
    return img


def oficinas_fachada():
    W, H = 256, 160
    img = new(W, H)
    rng = random.Random(321)
    # parapeto (vista superior)
    rect(img, 0, 0, W - 1, 7, rgb("4a464e"))
    for x in range(0, W):
        if rng.random() < 0.3:
            px(img, x, rng.randint(1, 6), rgb("56525a"))
    hline(img, 0, W - 1, 6, rgb("8e8a92"))
    hline(img, 0, W - 1, 7, OUT)
    # muro revocado
    from city_art_lib import plaster
    plaster(img, 0, 8, W - 1, 151, OFFICE, seed=322, stains=0.05)
    rect(img, 0, 8, W - 1, 12, OFFICE.shadow)  # cornisa superior
    hline(img, 0, W - 1, 8, OFFICE.hl)
    hline(img, 0, W - 1, 13, OUT)
    # piso superior
    from city_art_lib import window
    lit_x = 146
    for x in (14, 78, 146, 210):
        if x == lit_x:
            window(img, x, 22, 32, 28, GLASS, OFFICE, panes=2, lit=True)
            # persiana a medio bajar con luz cálida
            for y in range(24, 31, 2):
                hline(img, x + 2, x + 29, y, rgb("e2c27a"))
            # silueta de lámpara dentro
            rect(img, x + 21, 38, x + 25, 40, rgb("3a7a4a"))
            vline(img, x + 23, 41, 45, rgb("8a6a3a"))
        else:
            window(img, x, 22, 32, 28, GLASS_DARK, OFFICE, panes=2)
            for y in range(24, 30, 2):
                hline(img, x + 2, x + 29, y, rgb("8a929a"))
        rect(img, x - 2, 50, x + 33, 52, OFFICE.hl)  # alféizar
        hline(img, x - 2, x + 33, 52, OFFICE.dark)
    # aire acondicionado
    bevel(img, 52, 54, 70, 62, ramp("e8e8e4", "c8c8c4", "a4a4a0", "70706c"))
    for y in range(56, 61, 2):
        hline(img, 54, 68, y, rgb("8a8a86"))
    for y in range(63, 72):
        px(img, 60, y, rgb("6a7a8a"))  # goteo
    # cornisa entre pisos
    rect(img, 0, 66, W - 1, 69, OFFICE.base)
    hline(img, 0, W - 1, 66, OFFICE.hl)
    hline(img, 0, W - 1, 69, OFFICE.shadow)
    hline(img, 0, W - 1, 70, OUT)
    # letrero corporativo
    bevel(img, 58, 76, 211, 90, NAVY)
    frame(img, 60, 78, 209, 88, GOLD.shadow)
    s = "INVERSIONES VALDIVIA S.A."
    tw, _ = text_size(s)
    text(img, 58 + (154 - tw) // 2, 80, s, GOLD.hl, shadow=NAVY.dark)
    # planta baja: ventanas con reja
    for x in (14, 78, 210):
        window(img, x, 98, 32, 30, GLASS_DARK, OFFICE, panes=2)
        for xx in range(x + 3, x + 30, 5):
            vline(img, xx, 99, 127, IRON.base)
            vline(img, xx + 1, 99, 127, IRON.dark)
        hline(img, x + 1, x + 30, 106, IRON.base)
        hline(img, x + 1, x + 30, 120, IRON.base)
        rect(img, x - 2, 128, x + 33, 130, OFFICE.hl)
        hline(img, x - 2, x + 33, 130, OFFICE.dark)
    # puerta de vidrio y metal con marquesina
    dx = 150
    rect(img, dx - 13, 91, dx + 42, 99, NAVY.base)
    hline(img, dx - 13, dx + 42, 91, NAVY.hl)
    hline(img, dx - 13, dx + 42, 99, NAVY.dark)
    hline(img, dx - 13, dx + 42, 100, OUT)
    tw, _ = text_size("OFICINAS")
    text(img, dx - 13 + (56 - tw) // 2, 92, "OFICINAS", rgb("eef0f4"))
    door_r = ramp("a4acb4", "848c96", "686e78", "484c54")
    bevel(img, dx, 102, dx + 29, 151, door_r)
    for (a, b) in ((dx + 2, dx + 13), (dx + 16, dx + 27)):
        rect(img, a, 104, b, 138, GLASS_DARK.base)
        rect(img, a, 122, b, 138, GLASS_DARK.shadow)
        for i in range(6):
            px(img, a + 1 + i, 105 + i, GLASS_DARK.hl)
    vline(img, dx + 14, 103, 150, door_r.dark)
    rect(img, dx + 11, 124, dx + 12, 132, METAL_HANDLE)
    rect(img, dx + 17, 124, dx + 18, 132, METAL_HANDLE)
    # aplique junto a la puerta
    rect(img, 188, 104, 193, 110, IRON.base)
    rect(img, 189, 106, 192, 110, rgb("f6e2a4"))
    frame(img, 187, 103, 194, 111, OUT)
    # cámara
    rect(img, 236, 76, 246, 81, rgb("d8d8d4"))
    rect(img, 233, 77, 236, 80, rgb("2a2a2e"))
    px(img, 234, 78, rgb("e04a3a"))
    frame(img, 232, 75, 247, 82, OUT)
    # zócalo de piedra y escalón
    rect(img, 0, 140, W - 1, 151, DARK_STONE.base)
    hline(img, 0, W - 1, 140, DARK_STONE.hl)
    for x in range(0, W, 16):
        vline(img, x, 141, 151, DARK_STONE.shadow)
    bevel(img, dx - 4, 150, dx + 33, 151, CONC, outline=None)
    hline(img, 0, W - 1, 152, OUT)
    rect(img, 0, 153, W - 1, 159, CONC.base)  # vereda / grada
    hline(img, 0, W - 1, 153, CONC.hl)
    hline(img, 0, W - 1, 159, CONC.dark)
    # repintar la puerta encima del zócalo
    bevel(img, dx, 140, dx + 29, 151, door_r, outline=None)
    vline(img, dx + 14, 140, 151, door_r.dark)
    frame(img, dx - 1, 101, dx + 30, 152, OUT)
    outline(img)
    return img


METAL_HANDLE = rgb("d8dce0")
DARK_STONE = ramp("9a948c", "7e786f", "625d56", "46423d")


def caseta_guardia():
    W, H = 64, 88
    img = new(W, H)
    rng = random.Random(331)
    wall = ramp("dcd8ce", "c2bdb0", "9c9688", "6c665a")
    # losa de techo vista desde arriba + canto
    rect(img, 1, 1, W - 2, 8, rgb("5a5660"))
    for x in range(1, W - 1):
        if rng.random() < 0.3:
            px(img, x, rng.randint(2, 7), rgb("66626c"))
    rect(img, 1, 9, W - 2, 17, NAVY.base)  # fascia con rótulo
    hline(img, 1, W - 2, 9, NAVY.hl)
    hline(img, 1, W - 2, 17, NAVY.dark)
    tw, _ = text_size("SEGURIDAD")
    text(img, (W - tw) // 2, 10, "SEGURIDAD", rgb("eef0f4"))
    hline(img, 1, W - 2, 18, OUT)
    # muros
    rect(img, 4, 19, W - 5, 82, wall.base)
    vline(img, 4, 19, 82, wall.hl)
    vline(img, W - 5, 19, 82, wall.shadow)
    hline(img, 4, W - 5, 19, wall.shadow)
    grime(img, 4, 19, W - 5, 82, rng, 14, [wall.shadow, wall.hl], t=0.5)
    # ventanal con interior iluminado tenue
    rect(img, 8, 24, W - 9, 50, rgb("34404c"))
    rect(img, 8, 24, W - 9, 30, rgb("44505e"))
    # interior: monitor encendido y termo
    rect(img, 34, 38, 46, 47, rgb("2a2a2e"))
    rect(img, 35, 39, 45, 45, rgb("6aa88a"))
    hline(img, 36, 44, 41, rgb("9ad8b0"))
    rect(img, 16, 36, 18, 47, rgb("b03a2a"))
    hline(img, 8, W - 9, 48, rgb("6a5a48"))  # mesón
    for i in range(10):
        px(img, 11 + i, 26 + i, rgb("8aa0b8"))
    vline(img, 32, 24, 50, STEEL_DARK.base)
    frame(img, 7, 23, W - 8, 51, STEEL_DARK.dark)
    rect(img, 6, 52, W - 7, 54, wall.hl)  # repisa
    hline(img, 6, W - 7, 54, wall.dark)
    # ventanilla de atención y timbre
    rect(img, 12, 60, 28, 72, rgb("3a3640"))
    frame(img, 11, 59, 29, 73, STEEL_DARK.base)
    px(img, 22, 66, rgb("d8c060"))
    # puerta lateral (canto)
    rect(img, 38, 58, 54, 82, ramp("9aa4ac", "7c868e", "626a72", "444a50").base)
    vline(img, 38, 58, 82, rgb("9aa4ac"))
    vline(img, 54, 58, 82, rgb("444a50"))
    rect(img, 50, 70, 51, 72, rgb("d8c060"))
    frame(img, 37, 57, 55, 83, OUT)
    # zócalo y grada
    rect(img, 2, 83, W - 3, 86, CONC.base)
    hline(img, 2, W - 3, 83, CONC.hl)
    hline(img, 2, W - 3, 86, CONC.dark)
    # luz de la caseta
    rect(img, 28, 20, 35, 22, SODIUM)
    outline(img)
    ground_shadow(img, 1, W - 2, 87, 1)
    return img


def luminaria():
    W, H = 16, 88
    img = new(W, H)
    pole = ramp("9ea4aa", "7e848a", "62686e", "44484e")
    rect(img, 5, 10, 7, 84, pole.base)
    vline(img, 5, 10, 84, pole.hl)
    vline(img, 7, 10, 84, pole.shadow)
    bevel(img, 3, 82, 9, 86, STEEL_DARK)
    # brazo y cabeza tipo cobra
    for i, (x, y) in enumerate(((6, 9), (7, 8), (8, 7), (9, 6), (10, 6))):
        px(img, x, y, pole.base)
        px(img, x, y + 1, pole.shadow)
    rect(img, 4, 2, 14, 5, ramp("c4c8cc", "a4a8ae", "80868c", "5a5e64").base)
    hline(img, 5, 13, 2, rgb("c8ccd0"))
    hline(img, 5, 13, 6, SODIUM)
    hline(img, 6, 12, 7, rgb("ffe0a0"))
    # placa de número
    rect(img, 4, 40, 8, 46, rgb("e8e4d8"))
    px(img, 6, 42, rgb("2a2a2e"))
    px(img, 6, 44, rgb("2a2a2e"))
    outline(img)
    return img


def transformador(broken=False):
    W, H = 48, 72
    img = new(W, H)
    rng = random.Random(341 + broken)
    cab = ramp("98a492", "7a8674", "5e6a5a", "404a3e")
    # cables que suben
    for x in (14, 24, 34):
        vline(img, x, 0, 12, rgb("26242a"))
    # aisladores
    for x in (14, 24, 34):
        for y in range(8, 15):
            c = rgb("a86a3a") if y % 2 else rgb("7a4a28")
            hline(img, x - 2, x + 2, y, c)
        px(img, x - 2, 8, rgb("d08a5a"))
    if broken:
        # aislador roto y cable colgando
        rect(img, 32, 8, 36, 11, (0, 0, 0, 0))
        for i in range(12):
            px(img, 34 + (i // 4), 8 + i, rgb("26242a"))
        px(img, 37, 19, rgb("ffd27a"))
    # gabinete
    bevel(img, 5, 15, 42, 62, cab)
    rect(img, 5, 15, 42, 18, cab.hl)  # tapa superior
    hline(img, 5, 42, 18, cab.shadow)
    # rejillas
    for y in range(22, 32, 2):
        hline(img, 9, 20, y, cab.dark)
        hline(img, 9, 20, y + 1, cab.hl)
    vline(img, 23, 20, 60, cab.dark)  # junta de puertas
    rect(img, 20, 38, 21, 42, STEEL.hl)
    rect(img, 25, 38, 26, 42, STEEL.hl)
    # señal de peligro triangular con rayo
    def triangle(cx, ty, burnt=False):
        for k in range(10):
            hline(img, cx - k // 1 + k // 2, cx + k - k // 2, ty + k, HAZ_BLACK)
        for k in range(1, 9):
            a = cx - (k - k // 2) + 1
            b = cx + (k - k // 2) - 1
            if a <= b:
                hline(img, a, b, ty + k, HAZARD.base if k > 1 else HAZARD.hl)
        for (x, y) in ((cx, ty + 3), (cx - 1, ty + 4), (cx, ty + 4), (cx, ty + 5), (cx + 1, ty + 5), (cx, ty + 6), (cx, ty + 7)):
            px(img, x, y, HAZ_BLACK)
    triangle(33, 21)
    # placa PELIGRO
    rect(img, 2, 45, 45, 54, rgb("b02a24"))
    hline(img, 2, 45, 45, rgb("d04a3a"))
    hline(img, 2, 45, 54, rgb("7a1c18"))
    frame(img, 1, 44, 46, 55, OUT)
    tw, _ = text_size("PELIGRO")
    text(img, 2 + (44 - tw) // 2 + 1, 47, "PELIGRO", rgb("f6f2e8"))
    # base de hormigón
    bevel(img, 2, 63, 45, 69, CONC)
    grime(img, 5, 15, 42, 62, rng, 10, [RUST.base, RUST.shadow], t=0.45)
    if broken:
        # hollín y chamuscado desde las rejillas, puerta entreabierta
        for _ in range(240):
            x = rng.randint(5, 42)
            y = rng.randint(14, 62)
            dist = abs(x - 22) / 22 + abs(y - 28) / 40
            if rng.random() > dist:
                o = img.getpixel((x, y))
                if o[3]:
                    img.putpixel((x, y), blend(o, rgb("1e1a1c"), 0.75))
        streaks(img, 6, 14, 41, 40, rng, 30, rgb("161214"), t=0.7, lmin=4, lmax=14)
        rect(img, 24, 20, 30, 60, rgb("141012"))  # puerta abierta: hueco
        rect(img, 26, 30, 28, 36, rgb("e86a2a"))  # brasas
        px(img, 27, 31, rgb("ffd27a"))
        rect(img, 31, 20, 34, 60, cab.shadow)  # canto de la puerta
        vline(img, 31, 20, 60, cab.base)
        frame(img, 23, 19, 35, 61, OUT)
        # chispas
        for (x, y) in ((20, 10), (22, 8), (30, 13), (18, 14), (40, 18)):
            px(img, x, y, rgb("ffe08a"))
        # humo
        for (x, y, c) in ((16, 6, rgb("6a6670")), (17, 5, rgb("7a7680")), (19, 3, rgb("6a6670")), (20, 2, rgb("5a5660"))):
            px(img, x, y, c)
    outline(img)
    ground_shadow(img, 1, 46, 71, 1)
    return img


# ================================================================== PROPS — INTERIOR
def escritorio_valdivia():
    W, H = 96, 60
    img = new(W, H)
    rng = random.Random(351)
    # tablero visto desde arriba
    rect(img, 3, 18, W - 4, 29, MAHOGANY.hl)
    for y in range(18, 30):
        for x in range(3, W - 3):
            if (x * 7 + y * 13) % 11 == 0:
                px(img, x, y, blend(MAHOGANY.hl, MAHOGANY.base, 0.6))
    hline(img, 3, W - 4, 18, lighter(MAHOGANY.hl, 1.1))
    for i in range(18):
        px(img, 60 + i, 19 + i // 6, lighter(MAHOGANY.hl, 1.2))  # reflejo del barniz
    # canto del tablero
    rect(img, 2, 30, W - 3, 32, MAHOGANY.base)
    hline(img, 2, W - 3, 30, MAHOGANY.hl)
    hline(img, 2, W - 3, 33, MAHOGANY.dark)
    # cuerpo frontal con paneles
    rect(img, 4, 34, W - 5, 56, MAHOGANY.base)
    for (a, b) in ((7, 29), (33, 62), (66, 88)):
        frame(img, a, 37, b, 53, MAHOGANY.shadow)
        hline(img, a + 1, b - 1, 38, MAHOGANY.hl)
        vline(img, a + 1, 38, 52, MAHOGANY.hl)
        frame(img, a + 3, 40, b - 3, 50, blend(MAHOGANY.base, MAHOGANY.shadow, 0.5))
    # escudo dorado en el panel central
    rect(img, 45, 42, 50, 48, GOLD.base)
    hline(img, 45, 50, 42, GOLD.hl)
    px(img, 47, 45, GOLD.dark)
    px(img, 48, 45, GOLD.dark)
    vline(img, 4, 34, 56, MAHOGANY.hl)
    vline(img, W - 5, 34, 56, MAHOGANY.dark)
    rect(img, 3, 56, W - 4, 58, MAHOGANY.dark)  # zócalo
    hline(img, 3, W - 4, 56, MAHOGANY.shadow)
    # carpeta de cuero verde
    rect(img, 30, 20, 64, 28, rgb("2e5a40"))
    frame(img, 30, 20, 64, 28, rgb("1e3e2a"))
    hline(img, 31, 63, 21, rgb("4a7a5a"))
    # papeles y carpeta roja
    rect(img, 36, 21, 50, 27, rgb("f2eee2"))
    for y in (23, 25):
        hline(img, 38, 48, y, rgb("9a968e"))
    rect(img, 52, 20, 62, 26, rgb("b8302a"))
    hline(img, 52, 62, 20, rgb("d84a40"))
    rect(img, 70, 22, 84, 27, rgb("ece6d6"))
    rect(img, 71, 21, 85, 26, rgb("f6f2e8"))
    hline(img, 72, 83, 23, rgb("9a968e"))
    # teléfono
    rect(img, 76, 13, 88, 19, rgb("2a2628"))
    rect(img, 76, 13, 88, 14, rgb("4a4448"))
    rect(img, 79, 16, 85, 18, rgb("5a5458"))
    # lámpara de banquero verde
    rect(img, 13, 22, 21, 25, GOLD.shadow)
    hline(img, 13, 21, 22, GOLD.base)
    vline(img, 17, 11, 21, GOLD.base)
    for y in range(4, 11):
        span = 3 + (y - 4)
        for x in range(17 - span, 17 + span + 1):
            c = GREEN_LAMP.base
            if y == 4 or x == 17 - span:
                c = GREEN_LAMP.hl
            if x > 17 + span - 2:
                c = GREEN_LAMP.shadow
            px(img, x, y, c)
    hline(img, 10, 24, 11, rgb("fff0b0"))  # borde iluminado
    px(img, 17, 3, GOLD.base)
    # portaplumas e insignia
    rect(img, 25, 17, 27, 21, GOLD.shadow)
    vline(img, 26, 13, 16, rgb("2a2628"))
    bevel(img, 40, 30, 56, 31, GOLD, outline=None)  # placa con nombre en el canto
    outline(img)
    ground_shadow(img, 1, W - 2, 59, 1)
    return img


def archivador():
    W, H = 32, 60
    img = new(W, H)
    rng = random.Random(361)
    r = OLIVE_MET
    rect(img, 3, 2, 28, 7, r.hl)  # tapa superior
    hline(img, 3, 28, 7, r.shadow)
    rect(img, 3, 8, 28, 57, r.base)
    vline(img, 3, 8, 57, r.hl)
    vline(img, 28, 8, 57, r.dark)
    for i in range(4):
        y0 = 9 + i * 12
        bevel(img, 5, y0, 26, y0 + 10, r, outline=None)
        hline(img, 5, 26, y0 + 10, r.dark)
        rect(img, 12, y0 + 2, 19, y0 + 4, rgb("e8e4d4"))  # etiqueta
        frame(img, 11, y0 + 1, 20, y0 + 5, STEEL.base)
        rect(img, 13, y0 + 6, 18, y0 + 7, STEEL.hl)  # tirador
        hline(img, 13, 18, y0 + 8, STEEL_DARK.shadow)
    rect(img, 4, 57, 27, 58, r.dark)
    grime(img, 3, 8, 28, 57, rng, 6, [r.shadow], t=0.4)
    outline(img)
    return img


def box(img, x0, y1, w, h, r=KRAFT, rng=None, label=True, tape=None):
    """Caja de cartón en 3/4 (y1 = base)."""
    y0 = y1 - h + 1
    top = max(2, h // 5)
    rect(img, x0, y0, x0 + w - 1, y0 + top - 1, r.hl)
    rect(img, x0, y0 + top, x0 + w - 1, y1, r.base)
    vline(img, x0 + w - 1, y0 + top, y1, r.shadow)
    hline(img, x0, x0 + w - 1, y1, r.shadow)
    hline(img, x0, x0 + w - 1, y0 + top, r.shadow)
    vline(img, x0 + w // 2, y0, y0 + top - 1, r.shadow)
    if tape:
        vline(img, x0 + w // 2, y0, y0 + top + 2, tape)
    if label and w >= 8 and h >= 8:
        rect(img, x0 + 2, y0 + top + 2, x0 + min(w - 3, 7), y0 + top + 4, rgb("f4f0e6"))
        hline(img, x0 + 3, x0 + min(w - 4, 6), y0 + top + 3, rgb("6a6660"))
    frame(img, x0 - 1, y0 - 1, x0 + w, y1 + 1, OUT)


def shelf_frame(img, W, H, levels, r=STEEL):
    rect(img, 3, 2, W - 4, 5, r.hl)  # tapa superior vista desde arriba
    hline(img, 3, W - 4, 5, r.shadow)
    for x in (2, W - 5):
        rect(img, x, 2, x + 2, H - 2, r.base)
        vline(img, x, 2, H - 2, r.hl)
        vline(img, x + 2, 2, H - 2, r.shadow)
        for y in range(6, H - 2, 4):
            px(img, x + 1, y, r.dark)
    for y in levels:
        rect(img, 3, y, W - 4, y + 2, r.base)
        hline(img, 3, W - 4, y, r.hl)
        hline(img, 3, W - 4, y + 2, r.dark)
    # fondo oscuro del estante
    for i, y in enumerate([5] + levels[:-1]):
        y_next = levels[i]
        rect(img, 5, y + 3 if i else 6, W - 6, y_next - 1, rgb("3a3438"))


def estante_cajas():
    W, H = 64, 80
    img = new(W, H)
    rng = random.Random(371)
    levels = [24, 46, 68, 76]
    shelf_frame(img, W, H, levels)
    tape = rgb("c8a83a")
    box(img, 6, 23, 16, 13, rng=rng, tape=tape)
    box(img, 24, 23, 12, 10, rng=rng)
    box(img, 38, 23, 19, 15, r=ramp("c8a87e", "aa8a62", "866a48", "5e4a32"), rng=rng, tape=tape)
    box(img, 6, 45, 22, 17, rng=rng, tape=tape)
    box(img, 30, 45, 13, 12, rng=rng)
    box(img, 45, 45, 13, 9, rng=rng)
    box(img, 45, 35, 11, 8, rng=rng, label=False)
    box(img, 6, 67, 14, 11, rng=rng)
    box(img, 22, 67, 18, 16, r=ramp("c8a87e", "aa8a62", "866a48", "5e4a32"), rng=rng, tape=tape)
    box(img, 42, 67, 15, 13, rng=rng)
    outline(img)
    ground_shadow(img, 1, W - 2, 79, 1)
    return img


def estante_alto():
    W, H = 64, 96
    img = new(W, H)
    rng = random.Random(381)
    levels = [22, 42, 62, 82, 92]
    shelf_frame(img, W, H, levels)
    box(img, 6, 21, 14, 12, rng=rng, tape=rgb("c8a83a"))
    # rollos de planos (tubos vistos de canto)
    for i, x in enumerate(range(22, 46, 5)):
        for y in range(15, 22):
            px(img, x, y, rgb("e8e0c8") if y > 15 else rgb("f6f0e0"))
            px(img, x + 1, y, rgb("c8bea4"))
            px(img, x + 2, y, rgb("a89e84"))
        disc(img, x + 1, 14, 1.3, lambda xx, yy, d, dx, dy: px(img, xx, yy, rgb("8a826c")))
    box(img, 47, 21, 11, 9, rng=rng)
    # archivadores de lomo (biblioratos)
    cols = [rgb("b03a30"), rgb("2a4a8a"), rgb("2a6a4a"), rgb("b08a2a"), rgb("4a4a52"), rgb("b03a30")]
    for i, x in enumerate(range(6, 40, 5)):
        c = cols[i % len(cols)]
        rect(img, x, 28, x + 3, 41, c)
        vline(img, x, 28, 41, lighter(c, 1.25))
        rect(img, x + 1, 31, x + 2, 34, rgb("f0ece0"))
        px(img, x + 1, 38, rgb("2a2226"))
    box(img, 42, 41, 16, 12, rng=rng)
    # rollos de cable
    for cx in (14, 32):
        def fn(x, y, d, dx, dy, cx=cx):
            c = rgb("3a3a40")
            if d < 3:
                c = rgb("8a6a44")
            elif (dx + dy) % 3 == 0:
                c = rgb("5a5a62")
            if d > 7.5:
                c = rgb("2a2a30")
            px(img, x, y, c)
        disc(img, cx, 53, 8, fn)
    box(img, 44, 61, 13, 10, rng=rng)
    box(img, 6, 81, 22, 14, rng=rng, tape=rgb("c8a83a"))
    box(img, 30, 81, 12, 10, rng=rng)
    box(img, 44, 81, 14, 16, r=ramp("c8a87e", "aa8a62", "866a48", "5e4a32"), rng=rng)
    outline(img)
    ground_shadow(img, 1, W - 2, 95, 1)
    return img


def sillon():
    W, H = 48, 52
    img = new(W, H)
    r = LEATHER
    # respaldo capitoné
    rect(img, 7, 3, 40, 26, r.base)
    hline(img, 7, 40, 3, r.hl)
    hline(img, 8, 39, 4, r.hl)
    for y in range(7, 25, 5):
        for x in range(10 + (2 if (y // 5) % 2 else 0), 39, 5):
            px(img, x, y, r.dark)
            px(img, x - 1, y - 1, r.hl)
            px(img, x + 1, y + 1, r.shadow)
    # brazos enrollados
    for (a, b, hl) in ((2, 11, True), (36, 45, False)):
        rect(img, a, 16, b, 44, r.base)
        rect(img, a, 14, b, 19, r.hl if hl else r.base)
        hline(img, a + 1, b - 1, 14, lighter(r.hl, 1.1))
        vline(img, a, 16, 44, r.hl if hl else r.shadow)
        vline(img, b, 16, 44, r.shadow)
        hline(img, a, b, 20, r.shadow)
        for y in range(23, 43, 4):
            px(img, (a + b) // 2, y, r.dark)
    # cojín de asiento
    rect(img, 12, 27, 35, 34, r.hl)
    hline(img, 12, 35, 34, r.shadow)
    vline(img, 23, 27, 33, r.shadow)
    # faldón frontal
    rect(img, 12, 35, 35, 44, r.base)
    hline(img, 12, 35, 35, r.shadow)
    for x in range(13, 35, 3):
        px(img, x, 43, r.shadow)
    hline(img, 2, 45, 45, r.dark)
    # patas torneadas
    for x in (4, 42):
        rect(img, x, 46, x + 1, 49, WOOD_DARK.base)
    for x in (4, 42):
        px(img, x, 50, GOLD.shadow)
    outline(img)
    ground_shadow(img, 3, W - 4, 51, 1)
    return img


def planta():
    W, H = 24, 44
    img = new(W, H)
    rng = random.Random(391)
    pot = ramp("e2dacc", "c8bea8", "a29882", "6e6656")
    # tallo
    vline(img, 12, 14, 31, WOOD.shadow)
    leaves = ramp("7ab468", "52904c", "3a6e3a", "264a28")
    for _ in range(26):
        cx = 12 + rng.randint(-8, 8)
        cy = 4 + rng.randint(0, 22)
        lw = rng.randint(3, 5)
        right = cx >= 12
        for i in range(lw):
            yy = cy + i // 2
            xx = cx + (i if right else -i)
            px(img, xx, yy, leaves.base)
            px(img, xx, yy - 1, leaves.hl if not right or i < 2 else leaves.base)
            px(img, xx, yy + 1, leaves.shadow)
    for _ in range(14):
        px(img, 12 + rng.randint(-7, 7), rng.randint(6, 26), leaves.dark)
    # maceta de cerámica
    for y in range(30, 43):
        half = 8 if y < 33 else 7 - (y - 33) // 4
        for x in range(12 - half, 12 + half):
            c = pot.base
            if x < 12 - half + 2:
                c = pot.hl
            elif x > 12 + half - 3:
                c = pot.shadow
            if y in (30, 31):
                c = pot.hl if y == 30 else pot.base
            px(img, x, y, c)
    hline(img, 5, 18, 32, pot.dark)
    hline(img, 6, 17, 37, NAVY.base)  # franja decorativa
    outline(img)
    ground_shadow(img, 4, 19, 43, 1)
    return img


def cuadro_valdivia():
    W, H = 32, 36
    img = new(W, H)
    # marco dorado
    bevel(img, 1, 1, 30, 34, GOLD, outline=None)
    frame(img, 2, 2, 29, 33, GOLD.hl)
    frame(img, 3, 3, 28, 32, GOLD.shadow)
    for (x, y) in ((2, 2), (29, 2), (2, 33), (29, 33)):
        px(img, x, y, GOLD.dark)
    # fondo del retrato
    for y in range(4, 32):
        for x in range(4, 28):
            t = math.hypot(x - 16, y - 13) / 18
            px(img, x, y, blend(rgb("4a5a42"), rgb("1e2a20"), min(1, t)))
    # busto
    suit = ramp("4a4c56", "34363e", "24262c", "18191e")
    skin = ramp("c8906a", "a8724e", "86583c", "5e3c28")
    hair = ramp("e0e0e0", "b8b8bc", "8a8a90", "5a5a60")
    for y in range(22, 32):  # hombros
        half = 9 + (y - 22) // 2
        hline(img, 16 - half, 15 + half, y, suit.base)
        px(img, 16 - half, y, suit.hl)
    for y in range(22, 32):
        hline(img, 14, 17, y, rgb("eeeae0"))
    for y in range(23, 31):
        hline(img, 15, 16, y, rgb("b8282a"))
    px(img, 15, 23, rgb("d84040"))
    hline(img, 12, 13, 25, suit.shadow)
    hline(img, 18, 19, 25, suit.shadow)
    for (x, y) in ((13, 22), (18, 22), (12, 23), (19, 23)):
        px(img, x, y, suit.hl)
    # cabeza
    rect(img, 12, 9, 19, 20, skin.base)
    vline(img, 12, 10, 19, skin.hl)
    vline(img, 19, 10, 19, skin.shadow)
    hline(img, 13, 18, 20, skin.shadow)
    rect(img, 14, 21, 17, 22, skin.shadow)  # cuello
    # pelo canoso peinado hacia atrás
    rect(img, 11, 6, 20, 10, hair.base)
    hline(img, 12, 19, 6, hair.hl)
    hline(img, 13, 18, 5, hair.base)
    vline(img, 11, 8, 14, hair.shadow)
    vline(img, 20, 8, 14, hair.shadow)
    px(img, 14, 7, hair.hl)
    px(img, 16, 7, hair.hl)
    # rasgos
    hline(img, 13, 14, 12, rgb("4a3028"))
    hline(img, 17, 18, 12, rgb("4a3028"))
    px(img, 14, 13, rgb("1e1416"))
    px(img, 17, 13, rgb("1e1416"))
    vline(img, 16, 14, 16, skin.shadow)
    hline(img, 14, 17, 17, hair.shadow)  # bigote canoso
    hline(img, 15, 16, 18, skin.dark)
    # plaquita
    rect(img, 12, 33, 19, 34, GOLD.hl)
    px(img, 15, 33, GOLD.dark)
    px(img, 16, 33, GOLD.dark)
    # brillo del barniz
    for i in range(4):
        px(img, 5 + i, 7 - i, blend(rgb("4a5a42"), rgb("ffffff"), 0.22))
    outline(img)
    return img


def mesa_guardia():
    W, H = 64, 48
    img = new(W, H)
    rng = random.Random(401)
    top = ramp("b4a890", "988c74", "7a705c", "54503e")
    # tablero
    rect(img, 2, 22, W - 3, 28, top.hl)
    for x in range(2, W - 2):
        if rng.random() < 0.2:
            px(img, x, rng.randint(23, 27), top.base)
    rect(img, 2, 29, W - 3, 31, top.base)
    hline(img, 2, W - 3, 31, top.shadow)
    hline(img, 2, W - 3, 32, OUT)
    # patas metálicas
    for x in (4, W - 7):
        rect(img, x, 33, x + 2, 46, STEEL_DARK.base)
        vline(img, x, 33, 46, STEEL_DARK.hl)
    hline(img, 6, W - 8, 42, STEEL_DARK.shadow)
    # monitor CRT con imagen de cámara
    crt = ramp("e2dcc8", "c8c0a8", "a29a84", "6e6856")
    rect(img, 30, 3, 54, 24, crt.base)
    hline(img, 30, 54, 3, crt.hl)
    vline(img, 30, 3, 24, crt.hl)
    vline(img, 54, 4, 24, crt.shadow)
    rect(img, 33, 6, 50, 19, rgb("2a3a34"))
    for y in range(6, 20):
        for x in range(33, 51):
            if (y % 2) == 0:
                px(img, x, y, rgb("3e5a4c"))
    vline(img, 41, 6, 19, rgb("1e2a24"))
    hline(img, 33, 50, 12, rgb("1e2a24"))
    for (x, y) in ((36, 9), (37, 9), (45, 15), (46, 15), (36, 16)):
        px(img, x, y, rgb("9ad8b0"))
    rect(img, 47, 21, 49, 22, rgb("8af07a"))
    rect(img, 36, 25, 48, 26, crt.shadow)
    # termo
    rect(img, 8, 6, 13, 24, rgb("b83a2e"))
    vline(img, 8, 6, 24, rgb("d85a48"))
    vline(img, 13, 7, 24, rgb("7a2620"))
    rect(img, 8, 3, 13, 6, STEEL.base)
    hline(img, 8, 13, 3, STEEL.hl)
    hline(img, 8, 13, 15, STEEL.base)
    # taza
    rect(img, 16, 18, 20, 24, rgb("e8e4dc"))
    px(img, 21, 20, rgb("e8e4dc"))
    px(img, 21, 21, rgb("c8c4bc"))
    hline(img, 17, 19, 18, rgb("6a4228"))
    # radio portátil
    rect(img, 23, 14, 27, 25, rgb("2a2a2e"))
    vline(img, 26, 7, 13, rgb("3a3a40"))
    rect(img, 24, 16, 26, 18, rgb("4a5a4e"))
    px(img, 24, 20, rgb("e04a3a"))
    # cuaderno de novedades
    rect(img, 56, 24, 61, 27, rgb("2a4a8a"))
    hline(img, 56, 61, 24, rgb("4a6ab0"))
    outline(img)
    ground_shadow(img, 2, W - 3, 47, 1)
    return img


def silla():
    W, H = 20, 32
    img = new(W, H)
    fab = ramp("5a5c66", "40424a", "2e3036", "1e2024")
    bevel(img, 4, 1, 15, 13, fab, outline=None)
    hline(img, 5, 14, 2, lighter(fab.hl, 1.1))
    rect(img, 8, 14, 11, 15, STEEL_DARK.base)
    bevel(img, 2, 16, 17, 20, fab, outline=None)
    vline(img, 9, 21, 25, STEEL.base)
    vline(img, 10, 21, 25, STEEL.shadow)
    hline(img, 3, 16, 26, STEEL_DARK.base)
    hline(img, 3, 16, 27, STEEL_DARK.shadow)
    for x in (3, 9, 15):
        rect(img, x, 28, x + 1, 29, rgb("1e1e22"))
    outline(img)
    ground_shadow(img, 2, 17, 31, 1)
    return img


def cama_perro():
    W, H = 40, 20
    img = new(W, H)
    rim = ramp("b0584a", "8e4238", "6c302a", "4a201c")
    cush = ramp("d8c8a8", "bcaa88", "98886a", "6a5e48")
    for y in range(H):
        for x in range(W):
            ex = (x - 19.5) / 19
            ey = (y - 10) / 8.5
            d = ex * ex + ey * ey
            if d <= 1:
                c = rim.base
                if ey < -0.5:
                    c = rim.hl
                if ey > 0.6:
                    c = rim.shadow
                ix = (x - 19.5) / 14
                iy = (y - 9) / 5
                if ix * ix + iy * iy <= 1:
                    c = cush.base if iy > -0.3 else cush.shadow
                    if (x + y) % 5 == 0:
                        c = cush.hl
                px(img, x, y, c)
    # hueso de juguete
    hline(img, 22, 27, 9, rgb("f4f0e6"))
    for (x, y) in ((21, 8), (21, 10), (28, 8), (28, 10)):
        px(img, x, y, rgb("f4f0e6"))
    # pelos
    for (x, y) in ((12, 8), (15, 11), (18, 7)):
        px(img, x, y, rgb("3a2e28"))
    outline(img)
    return img


def puerta_interior(open_=False):
    W, H = 32, 60
    img = new(W, H)
    casing = WOOD_DARK
    leaf = ramp("b48058", "966440", "744c30", "4e3220")
    # marco
    rect(img, 1, 1, W - 2, H - 1, casing.base)
    hline(img, 1, W - 2, 1, casing.hl)
    vline(img, 1, 1, H - 1, casing.hl)
    vline(img, W - 2, 1, H - 1, casing.dark)
    if not open_:
        bevel(img, 4, 4, W - 5, H - 1, leaf, outline=None)
        for (a, b, c, d) in ((7, 8, W - 8, 26), (7, 30, W - 8, H - 5)):
            frame(img, a, b, c, d, leaf.shadow)
            hline(img, a + 1, c - 1, b + 1, leaf.hl)
            vline(img, a + 1, b + 1, d - 1, leaf.hl)
        rect(img, W - 9, 32, W - 7, 34, GOLD.base)
        px(img, W - 9, 32, GOLD.hl)
        px(img, W - 8, 36, rgb("2a2226"))
        frame(img, 3, 3, W - 4, H - 1, OUT)
    else:
        for y in range(4, H):
            hline(img, 4, W - 5, y, blend(rgb("0e0c12"), rgb("2a2630"), (y - 4) / (H - 4)))
        hline(img, 6, W - 7, H - 2, rgb("4a4450"))  # brillo de piso interior
        # hoja abierta hacia adentro (canto junto a la bisagra derecha)
        rect(img, W - 10, 4, W - 5, H - 1, leaf.shadow)
        vline(img, W - 10, 4, H - 1, leaf.base)
        vline(img, W - 9, 4, H - 1, leaf.hl)
        rect(img, W - 11, 32, W - 11, 34, GOLD.base)
        frame(img, 3, 3, W - 4, H - 1, OUT)
    outline(img)
    return img


def puerta_boveda(open_=False):
    W, H = 64, 88
    img = new(W, H)
    rng = random.Random(411)
    fr = STEEL_DARK
    # marco/muro de acero empotrado
    rect(img, 1, 1, W - 2, H - 1, fr.base)
    hline(img, 1, W - 2, 1, fr.hl)
    vline(img, 1, 1, H - 1, fr.hl)
    vline(img, W - 2, 1, H - 1, fr.dark)
    for x in range(5, W - 4, 7):
        for y in (4, H - 5):
            px(img, x, y, STEEL.hl)
            px(img, x + 1, y + 1, fr.dark)
    for y in range(10, H - 8, 9):
        for x in (4, W - 6):
            px(img, x, y, STEEL.hl)
            px(img, x + 1, y + 1, fr.dark)
    cx, cy, R = 32, 44, 25
    if not open_:
        def fn(x, y, d, dx, dy):
            if d > R - 1:
                c = OUT
            elif d > R - 4:
                c = STEEL.hl if dx + dy < -4 else (STEEL.shadow if dx + dy > 4 else STEEL.base)
            elif d > R - 6:
                c = fr.dark
            else:
                c = STEEL.base
                if dx + dy < -10:
                    c = blend(STEEL.base, STEEL.hl, 0.5)
                if d > R - 9 and int(math.degrees(math.atan2(dy, dx)) + 360) % 30 < 6:
                    c = STEEL.hl  # pernos radiales
                if 10 < d < 12:
                    c = STEEL.shadow
            px(img, x, y, c)
        disc(img, cx, cy, R, fn)
        # volante de 4 rayos
        for a in (45, 135, 225, 315):
            for t in range(3, 11):
                x = cx + round(math.cos(math.radians(a)) * t)
                y = cy + 4 + round(math.sin(math.radians(a)) * t)
                px(img, x, y, rgb("d8dce0"))
                px(img, x + 1, y + 1, STEEL_DARK.dark)
                px(img, x - 1, y, STEEL.base)
        disc(img, cx, cy + 4, 2.5, lambda x, y, d, dx, dy: px(img, x, y, GOLD.base if d > 1 else GOLD.hl))
        # dial de la combinación
        def dial(x, y, d, dx, dy):
            if d > 4.6:
                c = rgb("2a2c30")
            elif d > 3.4:
                c = rgb("b8bcc2") if (dx + dy) % 2 else rgb("6a6e76")  # escala graduada
            elif d > 1.4:
                c = rgb("4a4e56") if dx + dy > 0 else rgb("5e626a")
            else:
                c = rgb("c8ccd0")
            px(img, x, y, c)
        disc(img, cx, cy - 14, 5.5, dial)
        px(img, cx, cy - 20, rgb("e04a3a"))
        px(img, cx, cy - 19, rgb("e04a3a"))
        # bisagras a la derecha
        for y in (30, 54):
            bevel(img, cx + R - 2, y, cx + R + 3, y + 7, STEEL, outline=OUT)
    else:
        # vano circular abierto con el interior de la bóveda
        def fn(x, y, d, dx, dy):
            if d > R - 1:
                c = OUT
            elif d > R - 4:
                c = STEEL.shadow if dy < 0 else STEEL.base
            else:
                t = (dy + R) / (2 * R)
                c = blend(rgb("16141a"), rgb("38343c"), t)
            px(img, x, y, c)
        disc(img, cx, cy, R, fn)
        # estantes y cajas dentro
        for y in (36, 50):
            hline(img, cx - 18, cx + 18, y, rgb("5a5660"))
            hline(img, cx - 18, cx + 18, y + 1, rgb("26242a"))
        for x0, y1, c in ((14, 35, rgb("6a6a5a")), (24, 35, rgb("8a7a5a")), (36, 49, rgb("6a6a5a")), (18, 49, rgb("a08a5a"))):
            rect(img, x0, y1 - 6, x0 + 7, y1, c)
            hline(img, x0, x0 + 7, y1 - 6, lighter(c, 1.2))
        # hoja de la puerta, vista de canto, abierta hacia la derecha
        rect(img, W - 13, 18, W - 3, 70, STEEL.base)
        vline(img, W - 13, 18, 70, STEEL.hl)
        vline(img, W - 4, 18, 70, STEEL.shadow)
        vline(img, W - 3, 18, 70, fr.dark)
        hline(img, W - 13, W - 3, 18, STEEL.hl)
        hline(img, W - 13, W - 3, 70, fr.dark)
        for y in range(24, 66, 7):  # pernos de cierre
            rect(img, W - 17, y, W - 14, y + 1, rgb("d8dce0"))
            px(img, W - 17, y + 1, STEEL.shadow)
        frame(img, W - 14, 17, W - 2, 71, OUT)
    # placa de fabricante
    rect(img, 22, H - 9, 41, H - 6, GOLD.shadow)
    hline(img, 22, 41, H - 9, GOLD.base)
    grime(img, 1, 1, W - 2, H - 1, rng, 8, [fr.shadow], t=0.3)
    outline(img)
    return img


def casilleros_boveda():
    W, H = 96, 72
    img = new(W, H)
    rng = random.Random(421)
    r = ramp("c8b47a", "a8945c", "86743e", "5c4e28")  # latón envejecido
    fr = STEEL_DARK
    rect(img, 2, 2, W - 3, 6, fr.hl)  # tapa superior
    hline(img, 2, W - 3, 6, fr.shadow)
    rect(img, 2, 7, W - 3, 65, fr.base)
    cols, rows = 8, 5
    cw, ch = 11, 11
    for j in range(rows):
        for i in range(cols):
            x0 = 4 + i * (cw + 0)
            y0 = 9 + j * ch
            big = (j == 4)
            bevel(img, x0, y0, x0 + cw - 2, y0 + ch - 2, r, outline=None)
            hline(img, x0, x0 + cw - 1, y0 + ch - 1, fr.dark)
            vline(img, x0 + cw - 1, y0, y0 + ch - 1, fr.dark)
            # placa con número y bocallave
            hline(img, x0 + 2, x0 + 5, y0 + 2, r.dark)
            px(img, x0 + 7, y0 + 5, rgb("1e1a1a"))
            px(img, x0 + 7, y0 + 6, rgb("1e1a1a"))
            px(img, x0 + 6, y0 + 5, r.hl)
            _ = big
    # un casillero abierto (vacío)
    x0, y0 = 4 + 5 * cw, 9 + 2 * ch
    rect(img, x0, y0, x0 + cw - 2, y0 + ch - 2, rgb("141216"))
    hline(img, x0, x0 + cw - 2, y0 + ch - 2, rgb("38343c"))
    # zócalo
    rect(img, 2, 64, W - 3, 69, fr.shadow)
    hline(img, 2, W - 3, 64, fr.hl)
    hline(img, 2, W - 3, 69, fr.dark)
    grime(img, 4, 9, W - 5, 63, rng, 14, [r.shadow, rgb("4a5a4a")], t=0.35)
    outline(img)
    ground_shadow(img, 1, W - 2, 71, 1)
    return img


def caja_escrituras_prop():
    W, H = 32, 28
    img = new(W, H)
    r = ramp("8a9a8c", "6c7c6e", "546254", "3a443a")
    # carpetas que sobresalen (vistas desde arriba)
    cols = [rgb("e8dcb8"), rgb("d8c48a"), rgb("e8dcb8"), rgb("c8a86a"), rgb("e8dcb8")]
    for i, x in enumerate(range(5, 27, 4)):
        rect(img, x, 2, x + 3, 9, cols[i % len(cols)])
        hline(img, x, x + 3, 2, lighter(cols[i % len(cols)], 1.1))
        vline(img, x + 3, 3, 9, darker(cols[i % len(cols)], 0.8))
    rect(img, 13, 1, 16, 2, rgb("c03a30"))  # pestaña roja
    # boca de la caja
    rect(img, 3, 8, 28, 10, r.hl)
    hline(img, 3, 28, 10, r.dark)
    # frente
    rect(img, 3, 11, 28, 25, r.base)
    vline(img, 3, 11, 25, r.hl)
    vline(img, 28, 11, 25, r.dark)
    hline(img, 3, 25, 25, r.dark)
    rect(img, 10, 14, 21, 19, rgb("ece6d4"))  # portaetiqueta
    frame(img, 9, 13, 22, 20, STEEL.base)
    hline(img, 11, 20, 16, rgb("6a6660"))
    rect(img, 14, 21, 17, 23, GOLD.base)  # cerrojo
    px(img, 15, 22, rgb("2a2226"))
    outline(img)
    ground_shadow(img, 2, W - 3, 27, 1)
    return img


# ================================================================== PROPS EXTRA
def letrero_propiedad():
    W, H = 64, 48
    img = new(W, H)
    for x in (12, 49):
        rect(img, x, 24, x + 2, 46, STEEL.base)
        vline(img, x, 24, 46, STEEL.hl)
        vline(img, x + 2, 24, 46, STEEL.shadow)
    plate = ramp("f4f0e6", "e2dcd0", "bab2a2", "807868")
    bevel(img, 2, 2, 61, 29, plate)
    rect(img, 3, 3, 60, 6, rgb("b02a24"))
    for s, y in (("PROPIEDAD", 10), ("PRIVADA", 19)):
        tw, _ = text_size(s)
        text(img, 2 + (60 - tw) // 2, y, s, rgb("b02a24"))
    for (x, y) in ((4, 9), (59, 9), (4, 27), (59, 27)):
        px(img, x, y, STEEL.shadow)
    rng = random.Random(431)
    grime(img, 2, 2, 61, 29, rng, 6, [RUST.shadow], t=0.35)
    streaks(img, 2, 4, 61, 29, rng, 6, RUST.shadow, t=0.35)
    outline(img)
    ground_shadow(img, 9, 54, 47, 1)
    return img


def letrero_peligro():
    W, H = 88, 48
    img = new(W, H)
    for x in (20, 66):
        rect(img, x, 33, x + 1, 46, STEEL.base)
        vline(img, x + 1, 33, 46, STEEL.shadow)
    bevel(img, 2, 2, W - 3, 32, HAZARD)
    frame(img, 4, 4, W - 5, 30, HAZ_BLACK)
    # triángulo con rayo
    cx = 16
    for k in range(12):
        hline(img, cx - k // 2 - 1, cx + k // 2 + 1, 7 + k, HAZ_BLACK)
    for k in range(3, 11):
        hline(img, cx - k // 2 + 1, cx + k // 2 - 1, 7 + k, HAZARD.hl)
    for (x, y) in ((cx, 10), (cx - 1, 11), (cx, 11), (cx, 12), (cx + 1, 12), (cx, 13), (cx, 14), (cx, 15)):
        px(img, x, y, HAZ_BLACK)
    tw, _ = text_size("PELIGRO")
    text(img, 26 + (W - 31 - tw) // 2, 10, "PELIGRO", HAZ_BLACK)
    tw, _ = text_size("ALTA TENSIÓN")
    text(img, 2 + (W - 4 - tw) // 2, 21, "ALTA TENSIÓN", HAZ_BLACK)
    rng = random.Random(433)
    grime(img, 2, 2, W - 3, 32, rng, 5, [RUST.shadow], t=0.3)
    outline(img)
    ground_shadow(img, 16, 70, 47, 1)
    return img


def montacargas():
    W, H = 64, 64
    img = new(W, H)
    body = ramp("f0c050", "d8a030", "a87a24", "74541a")
    # mástil (izquierda) y horquillas
    rect(img, 8, 6, 12, 54, STEEL_DARK.base)
    vline(img, 8, 6, 54, STEEL_DARK.hl)
    vline(img, 12, 6, 54, STEEL_DARK.dark)
    rect(img, 13, 10, 15, 54, STEEL_DARK.shadow)
    for y in range(12, 52, 8):
        hline(img, 8, 15, y, STEEL_DARK.dark)
    rect(img, 1, 52, 13, 54, STEEL.base)  # horquilla
    hline(img, 1, 13, 52, STEEL.hl)
    rect(img, 4, 40, 7, 54, STEEL.base)  # tablero portahorquillas
    # jaula de protección
    for x in (22, 44):
        vline(img, x, 6, 34, IRON.base)
        vline(img, x + 1, 6, 34, IRON.shadow)
    rect(img, 20, 4, 47, 6, IRON.base)
    hline(img, 20, 47, 4, IRON.hl)
    # asiento y volante
    rect(img, 34, 22, 41, 30, rgb("2a2a2e"))
    hline(img, 34, 41, 22, rgb("4a4a52"))
    vline(img, 28, 22, 32, IRON.base)
    hline(img, 25, 31, 21, rgb("2a2a2e"))
    # carrocería y contrapeso
    rect(img, 16, 32, 58, 50, body.base)
    hline(img, 16, 58, 32, body.hl)
    vline(img, 16, 32, 50, body.hl)
    vline(img, 58, 32, 50, body.shadow)
    rect(img, 48, 26, 60, 50, body.shadow)  # contrapeso
    hline(img, 48, 60, 26, body.base)
    for y in range(29, 49, 3):
        hline(img, 50, 58, y, body.dark)
    # franjas de seguridad
    for x in range(16, 47):
        if (x // 3) % 2 == 0:
            px(img, x, 48, HAZ_BLACK)
            px(img, x, 49, HAZ_BLACK)
    rect(img, 49, 22, 52, 25, rgb("e8792a"))  # baliza
    px(img, 50, 22, rgb("ffc080"))
    rng = random.Random(441)
    grime(img, 16, 26, 60, 50, rng, 12, [body.dark, rgb("4a4040")], t=0.4)
    # ruedas
    from city_art_lib import wheel
    wheel(img, 23, 55, 7)
    wheel(img, 51, 56, 6)
    outline(img)
    ground_shadow(img, 1, 62, 63, 1)
    return img


def rollo_cable():
    W, H = 40, 36
    img = new(W, H)
    wood = ramp("c49a64", "a07a4a", "7a5a36", "523c24")
    cable = ramp("5a5a62", "3e3e46", "2c2c32", "1c1c20")

    def fn(x, y, d, dx, dy):
        if d > 16:
            c = wood.shadow
        elif d > 15:
            c = wood.hl if dy < 0 else wood.base
        elif d > 9:
            c = cable.base if (dx * 2 + dy) % 4 else cable.hl
            if dy > 6:
                c = cable.shadow
        elif d > 3:
            c = wood.base
            if dx % 6 == 0:
                c = wood.shadow
            if dx + dy < -5:
                c = wood.hl
        else:
            c = rgb("1e1a1a")
        px(img, x, y, c)
    disc(img, 20, 17, 16.6, fn)
    for a in (0, 90, 180, 270):
        x = 20 + round(math.cos(math.radians(a)) * 6)
        y = 17 + round(math.sin(math.radians(a)) * 6)
        px(img, x, y, IRON.hl)
    # extremo de cable suelto
    for i in range(6):
        px(img, 33 + i // 2, 26 + i, cable.base)
    stencil(img, 15, 4, "IV", rgb("3a2a22"), random.Random(1), 0.1) if False else None
    outline(img)
    ground_shadow(img, 4, 36, 35, 1)
    return img


def camara_seguridad():
    W, H = 16, 20
    img = new(W, H)
    # soporte de pared
    rect(img, 11, 2, 14, 8, STEEL_DARK.base)
    vline(img, 11, 2, 8, STEEL_DARK.hl)
    rect(img, 9, 7, 12, 9, STEEL_DARK.shadow)
    # cuerpo de la cámara apuntando abajo-izquierda
    body = ramp("ecece8", "d0d0cc", "a8a8a4", "74746e")
    rect(img, 2, 9, 12, 14, body.base)
    hline(img, 2, 12, 9, body.hl)
    hline(img, 2, 12, 14, body.shadow)
    rect(img, 0, 10, 2, 14, rgb("1e1e22"))
    px(img, 1, 12, rgb("4a6ab0"))
    px(img, 9, 11, rgb("e0382c"))  # LED rojo
    hline(img, 3, 11, 8, body.shadow)  # visera
    outline(img)
    return img


def caja_fuerte_chica():
    W, H = 32, 36
    img = new(W, H)
    r = ramp("6a7468", "50584e", "3c4238", "282c26")
    rect(img, 3, 2, 28, 7, r.hl)
    hline(img, 3, 28, 7, r.shadow)
    bevel(img, 3, 8, 28, 32, r, outline=None)
    bevel(img, 6, 11, 25, 29, r, outline=None)
    frame(img, 5, 10, 26, 30, r.dark)
    disc(img, 13, 18, 3.5, lambda x, y, d, dx, dy: px(img, x, y, rgb("c8ccd0") if d < 2.6 else rgb("2a2c30")))
    px(img, 13, 14, rgb("e04a3a"))
    rect(img, 19, 16, 22, 21, GOLD.shadow)  # manija
    hline(img, 19, 22, 16, GOLD.hl)
    hline(img, 9, 22, 26, GOLD.base)  # filete
    rect(img, 4, 33, 7, 34, r.dark)
    rect(img, 24, 33, 27, 34, r.dark)
    outline(img)
    ground_shadow(img, 2, 29, 35, 1)
    return img


def durmientes_pila():
    W, H = 64, 28
    img = new(W, H)
    rng = random.Random(451)
    # durmientes largos (eje este-oeste) apilados en capas escalonadas
    beams = [(2, 18, 58), (6, 10, 52), (10, 2, 44)]
    for x0, y0, w in beams:
        x1 = x0 + w
        rect(img, x0, y0, x1, y0 + 2, SLEEPER.hl)  # cara superior
        rect(img, x0, y0 + 3, x1, y0 + 7, SLEEPER.base)  # cara frontal
        hline(img, x0, x1, y0 + 3, blend(SLEEPER.base, SLEEPER.hl, 0.4))
        hline(img, x0, x1, y0 + 7, SLEEPER.dark)
        # vetas a lo largo y rajaduras
        for gy in (y0 + 1, y0 + 5):
            x = x0 + rng.randint(2, 6)
            while x < x1 - 4:
                ln = rng.randint(5, 14)
                hline(img, x, min(x1 - 2, x + ln), gy, SLEEPER.shadow)
                x += ln + rng.randint(3, 8)
        # testa (corte) del extremo izquierdo con anillos
        rect(img, x0, y0 + 3, x0 + 3, y0 + 7, blend(SLEEPER.hl, rgb("d8c09a"), 0.4))
        px(img, x0 + 1, y0 + 5, SLEEPER.shadow)
        px(img, x0 + 2, y0 + 5, SLEEPER.shadow)
        vline(img, x0 + 4, y0 + 3, y0 + 7, SLEEPER.dark)
        # placa de asiento oxidada y perno
        rect(img, x0 + 12, y0 + 4, x0 + 17, y0 + 5, RUST.base)
        px(img, x0 + 12, y0 + 4, RUST.hl)
        px(img, x1 - 10, y0 + 1, RUST.dark)
        frame(img, x0 - 1, y0 - 1, x1 + 1, y0 + 8, OUT)
    # maleza al pie
    for x in range(3, 60, 4):
        px(img, x, 26, GRASS.base)
        px(img, x + 1, 25, GRASS.hl)
    outline(img)
    ground_shadow(img, 1, 62, 27, 1)
    return img


# ================================================================== FONDOS (pintados con su luz final)
def periodic_noise(x, W, terms):
    return sum(a * math.sin(2 * math.pi * k * x / W + p) for (a, k, p) in terms)


def build_background(night=True):
    W, H = 640, 192
    rng = random.Random(501)
    img = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    # --- paleta según la hora
    if night:
        sky = [(0, rgb("0e1226")), (60, rgb("1a2140")), (110, rgb("2c3658"))]
        snow_l, snow_r, rock = rgb("b6c4dc"), rgb("7e8cac"), rgb("3e4662")
        hill_far, hill = rgb("2c2a3e"), rgb("262234")
        house_cols = [rgb("3a3040"), rgb("34303e"), rgb("40343e"), rgb("2e2a38"), rgb("463a40")]
        roof_c = rgb("4a4a58")
        win_on = [rgb("ffd27a"), rgb("ffc45e"), rgb("ffe6a4"), rgb("dfe8ff")]
        win_off = rgb("1e1c26")
        p_lit = 0.5
        mist = (70, 80, 110)
    else:
        sky = [(0, rgb("3a4a86")), (40, rgb("8a6ea0")), (78, rgb("e89a94")), (110, rgb("f6c27e"))]
        snow_l, snow_r, rock = rgb("c0b6d6"), rgb("8c84aa"), rgb("5a5070")
        hill_far, hill = rgb("6e5468"), rgb("5e4658")
        house_cols = [rgb("8a5a52"), rgb("7a5050"), rgb("94685a"), rgb("6e4c50"), rgb("9a7a6a")]
        roof_c = rgb("9a90a0")
        win_on = [rgb("ffd88a"), rgb("ffe2a8")]
        win_off = rgb("4a3a46")
        p_lit = 0.12
        mist = (220, 160, 150)

    def sky_col(y):
        for i in range(len(sky) - 1):
            y0, c0 = sky[i]
            y1, c1 = sky[i + 1]
            if y0 <= y <= y1:
                return blend(c0, c1, (y - y0) / (y1 - y0))
        return sky[-1][1]
    for y in range(H):
        c = sky_col(y)
        for x in range(W):
            # tramado ordenado para suavizar el degradado sin bandas
            img.putpixel((x, y), c)
    # dithering suave entre bandas
    for y in range(H):
        c2 = sky_col(y + 3)
        for x in range(W):
            if (x + y * 2) % 4 == 0 and y % 2 == 0:
                img.putpixel((x, y), c2)
    # --- estrellas y luna / resplandor del amanecer
    if night:
        for _ in range(140):
            x, y = rng.randrange(W), rng.randrange(0, 70)
            b = rng.choice((rgb("8a96c0"), rgb("c8d0f0"), rgb("ffffff"), rgb("6a7698")))
            img.putpixel((x, y), b)
        for _ in range(8):
            x, y = rng.randrange(W), rng.randrange(0, 50)
            img.putpixel((x, y), rgb("ffffff"))
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                img.putpixel(((x + dx) % W, y + dy if y + dy >= 0 else 0), rgb("7a86b0"))
        mx, my = 500, 26
        for y in range(my - 18, my + 19):
            for x in range(mx - 18, mx + 19):
                d = math.hypot(x - mx, y - my)
                if 8.5 < d < 18:
                    o = img.getpixel((x % W, y))
                    k = 0.28 * (1 - (d - 8.5) / 9.5)
                    if (x + y) % 2 == 0 or k > 0.12:
                        img.putpixel((x % W, y), blend(o, rgb("8a9ac8"), k))
        def moon(x, y, d, dx, dy):
            c = rgb("f4f2e4")
            if dx + dy > 3:
                c = rgb("dcdac8")
            if (dx, dy) in ((-2, -1), (-3, -1), (2, 3), (1, 2), (3, -3)):
                c = rgb("c8c6b4")
            if d > 7.2:
                c = rgb("c8ccd0")
            img.putpixel((x, y), c)
        disc(img, mx, my, 7.6, moon)
    else:
        # resplandor del sol detrás del Illimani
        gx, gy = 330, 70
        for y in range(0, 110):
            for x in range(W):
                dxw = min(abs(x - gx), W - abs(x - gx))
                d = math.hypot(dxw * 0.55, (y - gy) * 1.3)
                if d < 120:
                    k = (1 - d / 120) ** 2 * 0.75
                    o = img.getpixel((x, y))
                    img.putpixel((x, y), blend(o, rgb("ffe0a0"), k))
        # nubes alargadas iluminadas desde abajo
        for (cx, cy, ln) in ((90, 30, 70), (420, 22, 90), (560, 44, 50), (230, 50, 40)):
            for i in range(ln):
                x = (cx + i) % W
                th = 2 if 6 < i < ln - 6 else 1
                for k in range(th):
                    img.putpixel((x, cy + k), rgb("f6b4a0") if k == th - 1 else rgb("c890a8"))
                if i % 9 == 0:
                    img.putpixel((x, cy - 1), rgb("b88aa8"))
        for _ in range(12):
            x, y = rng.randrange(W), rng.randrange(0, 22)
            img.putpixel((x, y), rgb("a8a8d8"))
    # --- Illimani (tres cumbres nevadas)
    peaks = [(252, 30, 1.2), (318, 16, 1.0), (392, 26, 1.15), (440, 44, 1.4)]
    base_y = 92
    ridge = [H] * W
    owner = [None] * W
    for x in range(W):
        top = base_y
        for (cx, py, sl) in peaks:
            dxw = min(abs(x - cx), W - abs(x - cx))
            t = py + dxw * 0.62 * sl + abs(periodic_noise(x, W, [(1.2, 37, 0.3), (0.8, 71, 1.1)]))
            if t < top:
                top, owner[x] = t, cx
        ridge[x] = int(top)
    for x in range(W):
        top = ridge[x]
        if top >= base_y:
            continue
        cx = owner[x]
        lit_face = x <= cx  # la luna (o el cielo del amanecer) ilumina las caras oeste
        for y in range(top, base_y + 6):
            depth = y - top
            c = snow_l if lit_face else snow_r
            # arista: la cara en sombra se ensancha hacia abajo (lectura de volumen)
            if lit_face and (cx - x) < depth * 0.18:
                c = snow_r
            snowline = 24 + 5 * math.sin(2 * math.pi * 9 * x / W) + 3 * math.sin(2 * math.pi * 23 * x / W)
            if depth > snowline:
                c = rock if (x + y) % 4 else blend(rock, snow_r, 0.4)
            elif depth > snowline - 5 and (x * 3 + y) % 5 == 0:
                c = blend(c, rock, 0.55)  # nieve rala sobre la roca
            # pocas canaletas suaves
            if 8 < depth < snowline - 2 and (x * 5 + depth) % 41 == 0:
                c = blend(c, rock, 0.35)
            img.putpixel((x, y), c)
        if not night:
            img.putpixel((x, top), rgb("ffe8c8"))  # borde a contraluz
        else:
            img.putpixel((x, top), rgb("dce6f6") if ridge[(x - 1) % W] > top else snow_l)
    # --- cerros lejanos y ladera
    far = [int(84 + periodic_noise(x, W, [(5, 3, 0.4), (3, 7, 1.3), (1.5, 17, 0.2)])) for x in range(W)]
    near = [int(104 + periodic_noise(x, W, [(9, 2, 1.1), (5, 5, 0.3), (2, 13, 2.0)])) for x in range(W)]
    for x in range(W):
        for y in range(far[x], H):
            img.putpixel((x, y), hill_far)
        img.putpixel((x, far[x]), lighter(hill_far, 1.25))
    # casitas de la ladera lejana (diminutas)
    for _ in range(420):
        x = rng.randrange(W)
        y = far[x] + rng.randint(2, 24)
        if y >= near[x]:
            continue
        c = rng.choice(house_cols)
        for k in range(rng.randint(2, 4)):
            img.putpixel(((x + k) % W, y), lighter(c, 1.08))
        if rng.random() < p_lit * 0.9:
            img.putpixel((x % W, y), rng.choice(win_on))
    for x in range(W):
        for y in range(near[x], H):
            img.putpixel((x, y), hill)
    # casas de ladrillo apiladas en la ladera cercana (más densas abajo)
    rng2 = random.Random(777)
    for row in range(14):
        n = 26 + row * 5
        for _ in range(n):
            x = rng2.randrange(W)
            y = near[x] + 2 + row * 6 + rng2.randint(-2, 2)
            if y > H - 6:
                continue
            w = rng2.randint(8, 16)
            h = rng2.randint(6, 10)
            c = rng2.choice(house_cols)
            for yy in range(y, min(H, y + h)):
                for xx in range(x, x + w):
                    shade = c if (xx - x) < w - 2 else darker(c, 0.85)
                    img.putpixel((xx % W, yy), shade)
            for xx in range(x - 1, x + w + 1):
                img.putpixel((xx % W, y - 1), roof_c if xx % 2 else darker(roof_c, 0.8))
            # ventanas
            for wx in range(x + 2, x + w - 2, 4):
                for wy in (y + 2,) if h < 9 else (y + 2, y + 6):
                    if wy + 1 >= H:
                        continue
                    lit = rng2.random() < p_lit
                    col = rng2.choice(win_on) if lit else win_off
                    img.putpixel((wx % W, wy), col)
                    img.putpixel(((wx + 1) % W, wy), col)
                    if lit and night:
                        img.putpixel((wx % W, wy + 1), darker(col, 0.7))
    # hileras de luminarias de sodio en las calles en zigzag
    for k in range(6):
        y0 = 120 + k * 12
        ph = rng.random() * 6.28
        for x in range(0, W, 7):
            y = int(y0 + 4 * math.sin(2 * math.pi * 3 * x / W + ph))
            if y < H - 2 and y > near[x]:
                c = SODIUM if night else rgb("ffcf8a")
                if night or rng.random() < 0.35:
                    img.putpixel((x, y), c)
                    if night:
                        o = img.getpixel(((x + 1) % W, y))
                        img.putpixel(((x + 1) % W, y), blend(o, c, 0.45))
    # neblina en el pie de la ladera (mezcla aditiva suave)
    for y in range(130, H):
        k = ((y - 130) / (H - 130)) ** 1.4 * (0.42 if night else 0.35)
        for x in range(W):
            o = img.getpixel((x, y))
            img.putpixel((x, y), blend(o, mist + (255,), k))
    return img


# ================================================================== QA: mosaicos y maquetas
def seam_test(sheet):
    """Repite cada tile 4×4 para verificar costuras (y una mezcla de variantes)."""
    S = 4 * T
    out = Image.new("RGBA", (8 * S + 7 * 4, 5 * S + 4 * 4), (255, 0, 255, 255))
    for ry in range(5):
        for cx in range(8):
            tile = sheet.crop((cx * T, ry * T, cx * T + T, ry * T + T))
            for j in range(4):
                for i in range(4):
                    out.paste(tile, (cx * (S + 4) + i * T, ry * (S + 4) + j * T))
    return out


def modulate_and_light(img, mod=(43, 52, 72), lights=()):
    """Simula CanvasModulate × (1 + PointLight2D aditivas) como en Godot."""
    rgba = np.asarray(img.convert("RGBA")).astype(np.float32) / 255.0
    a, alpha = rgba[..., :3], rgba[..., 3:]
    H, W, _ = a.shape
    m = np.array(mod, dtype=np.float32) / 255.0
    L = np.zeros((H, W, 3), dtype=np.float32) + m
    yy, xx = np.mgrid[0:H, 0:W]
    for (lx, ly, r, col, energy) in lights:
        d = np.sqrt((xx - lx) ** 2 + (yy - ly) ** 2) / r
        f = np.clip(1 - d, 0, 1) ** 1.6 * energy
        L += f[..., None] * (np.array(col, dtype=np.float32) / 255.0)
    out = np.concatenate([np.clip(a * L, 0, 1), alpha], axis=2)
    return Image.fromarray((out * 255).astype(np.uint8), "RGBA")


def fill_tiles(canvas, sheet, x0, y0, cols, rows, picker):
    for j in range(rows):
        for i in range(cols):
            cx, cy = picker(i, j)
            tile = sheet.crop((cx * T, cy * T, cx * T + T, cy * T + T))
            canvas.paste(tile, (x0 + i * T, y0 + j * T))


def place(canvas, prop, cx, by):
    """Coloca un prop con su origen (centro del borde inferior) en (cx, by)."""
    canvas.alpha_composite(prop, (int(cx - prop.width // 2), int(by - prop.height)))


def maqueta_patio(sheet, P, chars):
    W, H = 960, 540
    bg = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    bg.alpha_composite(P["fondo_noche_illimani"], (0, 0))
    bg.alpha_composite(P["fondo_noche_illimani"].crop((0, 0, W - 640, 192)), (640, 0))
    cv = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rng = random.Random(9)
    # suelo
    fill_tiles(cv, sheet, 0, 160, 30, 12, lambda i, j: (rng.choice((0, 0, 0, 1)), 0) if j < 3 else (
        (rng.choice((2, 2, 3)), 0) if j < 6 else (rng.choice((4, 4, 5)), 0)))
    fill_tiles(cv, sheet, 0, 160 + 3 * T, 30, 1, lambda i, j: (0, 1) if i % 7 else (1, 1))
    fill_tiles(cv, sheet, 0, 160 + 6 * T, 30, 1, lambda i, j: (6, 0))
    fill_tiles(cv, sheet, 0, 160 + 9 * T, 30, 1, lambda i, j: (0, 1))
    fill_tiles(cv, sheet, 29 * T, 160 + 9 * T, 1, 1, lambda i, j: (3, 1))
    for (tx, ty, t) in ((5, 5, (6, 1)), (12, 7, (7, 1)), (20, 8, (2, 4)), (24, 4, (4, 1)), (25, 4, (5, 1)),
                        (3, 10, (1, 4)), (16, 11, (3, 4))):
        fill_tiles(cv, sheet, tx * T, 160 + ty * T, 1, 1, lambda i, j, t=t: t)
    for i in range(30):  # cerca al fondo
        if i % 2 == 0:
            place(cv, P["cerca_malla"], i * T + 32, 168)
    place(cv, P["galpon_fachada"], 700, 260)
    place(cv, P["torre_reflector"], 60, 300)
    place(cv, P["luminaria"], 470, 262)
    place(cv, P["caseta_guardia"], 470, 340)
    place(cv, P["transformador"], 560, 330)
    place(cv, P["letrero_peligro"], 610, 332)
    place(cv, P["caja_fusibles"], 120, 300)
    place(cv, P["vagon_carga"], 200, 270)
    place(cv, P["vagon_tolva"], 360, 270)
    place(cv, P["contenedor"], 180, 420)
    place(cv, P["cajas_madera"], 330, 410)
    place(cv, P["bidones"], 395, 405)
    place(cv, P["pallet_bultos"], 620, 420)
    place(cv, P["durmientes_pila"], 520, 445)
    place(cv, P["montacargas"], 760, 430)
    place(cv, P["vagon_plataforma"], 700, 462)
    place(cv, P["caja_madera"], 880, 400)
    place(cv, P["rollo_cable"], 900, 460)
    place(cv, P["caja_fusibles_off"], 860, 340)
    place(cv, P["transformador_roto"], 920, 340)
    for name, x, y in chars:
        place(cv, name, x, y)
    lit = modulate_and_light(cv, lights=[
        (60, 200, 240, (255, 240, 200), 1.6),    # torre
        (474, 186, 130, (255, 190, 110), 1.3),    # luminaria de sodio
        (470, 290, 60, (255, 200, 140), 0.9),     # caseta
        (692, 150, 110, (255, 190, 110), 0.9),    # lámparas del letrero del galpón
        (828, 205, 55, (255, 190, 110), 0.9),     # lámpara de la puerta de personal
        (430, 470, 70, (230, 240, 255), 1.0),     # linterna de guardia
    ])
    day = bg.copy()
    day.alpha_composite(cv)
    night = bg.copy()  # el telón ya viene con su luz final
    night.alpha_composite(lit)
    return day.convert("RGB"), night.convert("RGB")


def maqueta_interior(sheet, P, chars):
    W, H = 960, 540
    cv = Image.new("RGBA", (W, H), (14, 12, 18, 255))
    rng = random.Random(10)
    # Despacho (izquierda): muro de oficina + parquet + alfombra
    fill_tiles(cv, sheet, 0, 0, 15, 1, lambda i, j: (3, 3))
    fill_tiles(cv, sheet, 0, T, 15, 2, lambda i, j: (1, 3) if j == 1 else (1, 3))
    fill_tiles(cv, sheet, 0, 3 * T, 15, 13, lambda i, j: (rng.choice((0, 0, 1)), 2))
    fill_tiles(cv, sheet, 3 * T, 6 * T, 8, 5, lambda i, j: (3, 2) if i in (0, 7) or j in (0, 4) else (2, 2))
    fill_tiles(cv, sheet, 6 * T, T, 1, 2, lambda i, j: (5, 3))
    fill_tiles(cv, sheet, 11 * T, 1 * T, 1, 1, lambda i, j: (6, 3))
    # Galpón/bóveda (derecha)
    fill_tiles(cv, sheet, 15 * T, 0, 15, 1, lambda i, j: (3, 3))
    fill_tiles(cv, sheet, 15 * T, T, 15, 2, lambda i, j: (2, 3) if i < 9 else (4, 3))
    fill_tiles(cv, sheet, 15 * T, 3 * T, 9, 13, lambda i, j: (5, 2) if j == 6 else (4, 2))
    fill_tiles(cv, sheet, 24 * T, 3 * T, 6, 8, lambda i, j: (6, 2))
    fill_tiles(cv, sheet, 24 * T, 11 * T, 6, 5, lambda i, j: (7, 2))
    fill_tiles(cv, sheet, 14 * T, 0, 1, 17, lambda i, j: (7, 3) if j > 2 else (3, 3))
    place(cv, P["cuadro_valdivia"], 160, 70)
    place(cv, P["puerta_interior"], 6 * T + 16, 3 * T)
    place(cv, P["archivador"], 300, 3 * T + 40)
    place(cv, P["archivador"], 334, 3 * T + 40)
    place(cv, P["estante_alto"], 410, 3 * T + 60)
    place(cv, P["planta"], 30, 3 * T + 30)
    place(cv, P["caja_fuerte_chica"], 70, 3 * T + 34)
    place(cv, P["escritorio_valdivia"], 225, 300)
    place(cv, P["silla"], 225, 262)
    place(cv, P["sillon"], 90, 380)
    place(cv, P["sillon"], 360, 380)
    place(cv, P["planta"], 440, 500)
    place(cv, P["camara_seguridad"], 450, 40)
    place(cv, P["puerta_interior_abierta"], 17 * T + 16, 3 * T)
    place(cv, P["estante_cajas"], 640, 3 * T + 40)
    place(cv, P["mesa_guardia"], 600, 330)
    place(cv, P["silla"], 600, 300)
    place(cv, P["cama_perro"], 700, 470)
    place(cv, P["puerta_boveda"], 28 * T + 16, 3 * T + 8)
    place(cv, P["casilleros_boveda"], 25 * T + 24, 3 * T + 40)
    place(cv, P["caja_escrituras_prop"], 25 * T + 40, 3 * T + 76)
    place(cv, P["caja_fuerte_chica"], 29 * T, 3 * T + 60)
    for name, x, y in chars:
        place(cv, name, x, y)
    lit = modulate_and_light(cv, lights=[
        (215, 250, 150, (255, 230, 150), 1.4),   # lámpara de banquero
        (600, 290, 120, (200, 230, 210), 1.0),   # monitor del guardia
        (850, 150, 120, (230, 240, 255), 1.1),   # linterna de Samuel
        (520, 30, 90, (255, 200, 130), 0.7),     # fluorescente del pasillo
    ])
    return cv.convert("RGB"), lit


def load_chars():
    out = []
    base = os.path.join(ROOT, "assets/sprites/characters/")
    for fn in ("samuel_noche_32x48.png", "samuel_villca_32x48.png"):
        p = os.path.join(base, fn)
        if os.path.exists(p):
            samuel = Image.open(p).convert("RGBA").crop((0, 0, 32, 48))
            break
    else:
        samuel = None
    gp = os.path.join(base, "guardia_privado_32x48.png")
    if not os.path.exists(gp):
        gp = os.path.join(base, "guardia_32x48.png")
    guard = Image.open(gp).convert("RGBA").crop((0, 0, 32, 48)) if os.path.exists(gp) else None
    return samuel, guard


# ================================================================== MAIN
def main():
    print("Tileset:")
    sheet = build_tileset()
    save(sheet, TILESET, preview=0)
    big = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    os.makedirs(os.path.join(ROOT, EXPORT), exist_ok=True)
    big.save(os.path.join(ROOT, EXPORT, "tiles_purapura_preview.png"))
    seam_test(sheet).save(os.path.join(ROOT, EXPORT, "tiles_purapura_mosaico.png"))

    print("Props:")
    props = {
        "vagon_carga": vagon_carga, "vagon_plataforma": vagon_plataforma, "vagon_tolva": vagon_tolva,
        "cajas_madera": cajas_madera, "caja_madera": caja_madera, "pallet_bultos": pallet_bultos,
        "contenedor": contenedor, "bidones": bidones, "torre_reflector": torre_reflector,
        "caja_fusibles": lambda: caja_fusibles(True), "caja_fusibles_off": lambda: caja_fusibles(False),
        "cerca_malla": cerca_malla, "porton_reja": lambda: porton(False), "porton_reja_abierto": lambda: porton(True),
        "galpon_fachada": galpon_fachada, "oficinas_fachada": oficinas_fachada, "caseta_guardia": caseta_guardia,
        "luminaria": luminaria, "transformador": lambda: transformador(False),
        "transformador_roto": lambda: transformador(True),
        "escritorio_valdivia": escritorio_valdivia, "archivador": archivador, "estante_cajas": estante_cajas,
        "estante_alto": estante_alto, "sillon": sillon, "planta": planta, "cuadro_valdivia": cuadro_valdivia,
        "mesa_guardia": mesa_guardia, "silla": silla, "cama_perro": cama_perro,
        "puerta_interior": lambda: puerta_interior(False), "puerta_interior_abierta": lambda: puerta_interior(True),
        "puerta_boveda": lambda: puerta_boveda(False), "puerta_boveda_abierta": lambda: puerta_boveda(True),
        "casilleros_boveda": casilleros_boveda, "caja_escrituras_prop": caja_escrituras_prop,
        # extras
        "letrero_propiedad": letrero_propiedad, "letrero_peligro": letrero_peligro, "montacargas": montacargas,
        "rollo_cable": rollo_cable, "camara_seguridad": camara_seguridad, "caja_fuerte_chica": caja_fuerte_chica,
        "durmientes_pila": durmientes_pila,
    }
    P = {}
    for name, fn in props.items():
        P[name] = fn()
        save(P[name], D + name + ".png", 4)
    for name, night in (("fondo_noche_illimani", True), ("fondo_amanecer_illimani", False)):
        P[name] = build_background(night)
        save(P[name], D + name + ".png", 4)

    print("Maquetas:")
    samuel, guard = load_chars()
    chars_p = [c for c in ((samuel, 300, 470), (guard, 430, 470), (guard, 80, 330)) if c[0] is not None]
    raw, lit = maqueta_patio(sheet, P, chars_p)
    raw.save(os.path.join(ROOT, EXPORT, "maqueta_patio_dia.png"))
    lit.save(os.path.join(ROOT, EXPORT, "maqueta_patio.png"))
    chars_i = [c for c in ((samuel, 870, 210), (guard, 640, 360)) if c[0] is not None]
    raw, lit = maqueta_interior(sheet, P, chars_i)
    raw.save(os.path.join(ROOT, EXPORT, "maqueta_interior_dia.png"))
    lit.save(os.path.join(ROOT, EXPORT, "maqueta_interior.png"))
    # fondos lado a lado para comprobar la repetición horizontal
    rep = Image.new("RGBA", (1280, 384))
    for i in range(2):
        rep.alpha_composite(P["fondo_noche_illimani"], (i * 640, 0))
        rep.alpha_composite(P["fondo_amanecer_illimani"], (i * 640, 192))
    rep.save(os.path.join(ROOT, EXPORT, "fondos_repeticion.png"))
    print("   export/purapura/: maquetas, mosaico y repetición de fondos")


if __name__ == "__main__":
    main()
