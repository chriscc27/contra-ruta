"""Primitivas de pixel art para la ciudad de Contra-Ruta (vista 3/4 frontal).

Reglas del estilo (ver docs/DESARROLLO.md 2.2):
- Contorno oscuro de 1 px (carbón/marrón, nunca negro puro).
- Luz desde arriba a la izquierda: bordes superiores/izquierdos claros, inferiores/derechos oscuros.
- Bordes estrictamente horizontales/verticales en arquitectura.
- Paletas por rampas de 4 tonos (hl, base, shadow, dark).
"""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_PATH = os.path.join(ROOT, "assets/fonts/m5x7/m5x7.ttf")
OUT = (34, 26, 30, 255)
OUT_SOFT = (58, 46, 48, 255)
CLEAR = (0, 0, 0, 0)


class Ramp:
    def __init__(self, hl, base, shadow, dark):
        self.hl, self.base, self.shadow, self.dark = hl, base, shadow, dark


def rgb(hexstr: str, a: int = 255):
    hexstr = hexstr.lstrip("#")
    return (int(hexstr[0:2], 16), int(hexstr[2:4], 16), int(hexstr[4:6], 16), a)


def ramp(hl, base, shadow, dark) -> Ramp:
    return Ramp(rgb(hl), rgb(base), rgb(shadow), rgb(dark))


# Rampas comunes
WHITE_PAINT = ramp("f4f0e6", "dcd6c8", "b4ad9e", "7e776c")
CREAM = ramp("f1e3c2", "dcc8a0", "b49f78", "7c6a4e")
OCHRE = ramp("eab868", "d29a48", "a8743a", "70492a")
TERRACOTTA = ramp("d0745a", "b05a44", "844032", "582a22")
COLONIAL_BLUE = ramp("8fb6d8", "6a94bc", "4d7096", "324a66")
COLONIAL_GREEN = ramp("9cc290", "76a06c", "567a50", "385236")
PINK = ramp("e8a8a8", "cc8486", "a46266", "6e4044")
CONCRETE = ramp("c8c4bc", "aaa69e", "86837c", "5c5a56")
DARK_CONCRETE = ramp("8a8a90", "6e6e76", "54545c", "3a3a40")
GLASS = ramp("9cc8e0", "6a9ec0", "4a7698", "2e4c66")
GLASS_DARK = ramp("6e8ea8", "4e6c86", "384e66", "24344a")
BRICK = ramp("c46a48", "a65638", "84412a", "5a2c1e")
WOOD = ramp("a8764a", "865834", "643e24", "422818")
WOOD_DARK = ramp("7a5236", "5c3c26", "42281a", "2a1810")
IRON = ramp("6a6a72", "4a4a52", "34343a", "202024")
TILE_ROOF = ramp("cc6c48", "a85438", "84402c", "5a2a1e")
TIN = ramp("c4c8cc", "a0a4aa", "7c8086", "54585e")
STONE = ramp("bab2a4", "9c9486", "7c766a", "56524a")
METAL = ramp("e6eaee", "b6bcc4", "868c96", "585e66")
TIRE = ramp("5a5658", "3e3a3c", "2a2628", "1a1618")
RED = ramp("e05a4a", "c03c32", "922a24", "601a18")
BLUE = ramp("5a8ad8", "3a68b8", "2a4c8c", "1c3260")
YELLOW = ramp("f8dc6a", "e8bc3a", "c0922a", "86621c")
GREEN = ramp("7ac46a", "52a24a", "3a7a36", "265224")
ORANGE = ramp("f4a050", "e07c30", "b05a22", "783c18")
TEAL = ramp("5cc0b4", "3a9a90", "2a7470", "1c4e4c")
BLACK_PAINT = ramp("5a5c66", "3a3c46", "26282e", "16181c")
SILVER = ramp("dcdee4", "b8bcc4", "92969e", "686c74")


def new(w: int, h: int) -> Image.Image:
    return Image.new("RGBA", (w, h), CLEAR)


def px(img, x, y, c):
    if 0 <= x < img.width and 0 <= y < img.height and c is not None:
        img.putpixel((int(x), int(y)), c)


def rect(img, x0, y0, x1, y1, c):
    """Rectángulo relleno inclusivo."""
    if c is None:
        return
    x0, x1 = max(0, int(x0)), min(img.width - 1, int(x1))
    y0, y1 = max(0, int(y0)), min(img.height - 1, int(y1))
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            img.putpixel((x, y), c)


def hline(img, x0, x1, y, c):
    rect(img, x0, y, x1, y, c)


def vline(img, x, y0, y1, c):
    rect(img, x, y0, x, y1, c)


def frame(img, x0, y0, x1, y1, c):
    hline(img, x0, x1, y0, c)
    hline(img, x0, x1, y1, c)
    vline(img, x0, y0, y1, c)
    vline(img, x1, y0, y1, c)


def bevel(img, x0, y0, x1, y1, r: Ramp, outline=OUT):
    """Bloque con luz arriba-izquierda y sombra abajo-derecha."""
    rect(img, x0, y0, x1, y1, r.base)
    hline(img, x0, x1, y0, r.hl)
    vline(img, x0, y0, y1, r.hl)
    hline(img, x0, x1, y1, r.shadow)
    vline(img, x1, y0 + 1, y1, r.shadow)
    if outline:
        frame(img, x0 - 1, y0 - 1, x1 + 1, y1 + 1, outline)


def plaster(img, x0, y0, x1, y1, r: Ramp, seed=0, stains=0.06, cracks=True):
    """Revoque gastado: base con manchas claras/oscuras irregulares."""
    rng = random.Random(seed)
    rect(img, x0, y0, x1, y1, r.base)
    w, h = x1 - x0 + 1, y1 - y0 + 1
    for _ in range(int(w * h * stains / 18) + 1):
        cx, cy = rng.randint(x0, x1), rng.randint(y0, y1)
        col = r.hl if rng.random() < 0.45 else r.shadow
        rw, rh = rng.randint(2, 7), rng.randint(1, 4)
        for yy in range(cy, cy + rh):
            for xx in range(cx - rng.randint(0, 2), cx + rw - rng.randint(0, 2)):
                if x0 <= xx <= x1 and y0 <= yy <= y1 and rng.random() < 0.8:
                    px(img, xx, yy, col)
    if cracks:
        for _ in range(max(1, w // 60)):
            cx, cy = rng.randint(x0 + 2, x1 - 2), rng.randint(y0 + 2, y1 - 6)
            for i in range(rng.randint(3, 7)):
                px(img, cx, cy + i, r.dark)
                cx += rng.choice((-1, 0, 0, 1))


def bricks(img, x0, y0, x1, y1, r: Ramp, seed=0, mortar=None):
    """Ladrillo visto paceño (muros sin revocar)."""
    rng = random.Random(seed)
    mortar = mortar or r.dark
    rect(img, x0, y0, x1, y1, mortar)
    row = 0
    for y in range(y0, y1 + 1, 4):
        off = 0 if row % 2 == 0 else 4
        for x in range(x0 - off, x1 + 1, 8):
            col = r.base if rng.random() < 0.6 else (r.hl if rng.random() < 0.5 else r.shadow)
            rect(img, max(x, x0), y, min(x + 6, x1), min(y + 2, y1), col)
            if rng.random() < 0.3:
                px(img, max(x, x0) + 1, y, r.hl)
        row += 1


def tiles_roof(img, x0, y0, x1, y1, r: Ramp, seed=0):
    """Tejado de teja colonial visto desde arriba en 3/4 (bandas de tejas)."""
    rng = random.Random(seed)
    rect(img, x0, y0, x1, y1, r.base)
    for y in range(y0, y1 + 1):
        band = (y - y0) % 5
        for x in range(x0, x1 + 1):
            seam = (x - x0 + ((y - y0) // 5) * 3) % 6
            if band == 4:
                px(img, x, y, r.dark)
            elif band == 0:
                px(img, x, y, r.hl if seam not in (0,) else r.shadow)
            elif seam == 0:
                px(img, x, y, r.shadow)
    # Musgo y tejas sueltas
    for _ in range((x1 - x0) // 12):
        px(img, rng.randint(x0, x1), rng.randint(y0, y1), (96, 120, 70, 255))
    hline(img, x0, x1, y1 + 1, OUT)


def tin_roof(img, x0, y0, x1, y1, r: Ramp, seed=0):
    """Calamina ondulada (techos de la ladera y puestos)."""
    rng = random.Random(seed)
    for x in range(x0, x1 + 1):
        c = (r.hl, r.base, r.shadow, r.base)[(x - x0) % 4]
        vline(img, x, y0, y1, c)
    for _ in range((x1 - x0) // 10):
        rx = rng.randint(x0, x1)
        ry = rng.randint(y0, y1)
        px(img, rx, ry, (150, 96, 60, 255))


def window(img, x, y, w, h, glass=GLASS, frame_r=WHITE_PAINT, panes=2, curtain=None, lit=False):
    """Ventana con marco claro, vidrio con reflejo diagonal."""
    bevel(img, x, y, x + w - 1, y + h - 1, frame_r)
    gx0, gy0, gx1, gy1 = x + 2, y + 2, x + w - 3, y + h - 3
    rect(img, gx0, gy0, gx1, gy1, glass.shadow if not lit else (238, 210, 140, 255))
    rect(img, gx0, gy0, gx1, gy0 + (gy1 - gy0) // 2, glass.base if not lit else (250, 228, 160, 255))
    # Reflejo
    for i in range(min(gx1 - gx0, gy1 - gy0)):
        if i % 5 < 2:
            px(img, gx0 + i + 1, gy0 + i, glass.hl)
    if curtain:
        rect(img, gx0, gy0, gx0 + max(1, (gx1 - gx0) // 3), gy1, curtain)
    if panes >= 2:
        vline(img, (gx0 + gx1) // 2, gy0, gy1, frame_r.shadow)
    if panes >= 4:
        hline(img, gx0, gx1, (gy0 + gy1) // 2, frame_r.shadow)


def shutters(img, x, y, w, h, r: Ramp):
    """Postigos de madera a ambos lados de una ventana."""
    sw = max(3, w // 3)
    for sx in (x - sw - 1, x + w + 1):
        bevel(img, sx, y, sx + sw - 1, y + h - 1, r)
        for yy in range(y + 2, y + h - 2, 3):
            hline(img, sx + 1, sx + sw - 2, yy, r.shadow)


def iron_balcony(img, x, y, w, r=IRON):
    """Balcón de fierro forjado (losa + baranda)."""
    bevel(img, x - 2, y + 9, x + w + 1, y + 11, STONE)
    hline(img, x - 1, x + w, y, r.base)
    hline(img, x - 1, x + w, y + 8, r.base)
    for xx in range(x, x + w, 3):
        vline(img, xx, y, y + 8, r.base)
    hline(img, x - 1, x + w, y - 1, OUT)


def wooden_balcony(img, x, y, w, h, r=WOOD, glass=GLASS):
    """Balcón cerrado de madera tallada, muy colonial paceño."""
    bevel(img, x, y, x + w - 1, y + h - 1, r)
    # Celosías superiores
    for xx in range(x + 2, x + w - 2, 4):
        rect(img, xx, y + 2, xx + 2, y + h // 2 - 2, glass.shadow)
        px(img, xx, y + 2, glass.hl)
    # Tablero inferior con molduras
    for xx in range(x + 2, x + w - 4, 8):
        frame(img, xx, y + h // 2 + 1, xx + 6, y + h - 3, r.shadow)
    # Ménsulas
    for xx in (x + 2, x + w - 4):
        rect(img, xx, y + h, xx + 1, y + h + 3, r.shadow)
    hline(img, x - 1, x + w, y - 1, r.hl)
    rect(img, x - 2, y - 3, x + w + 1, y - 2, r.shadow)


def door(img, x, y, w, h, r=WOOD, arch=False, glass_top=False):
    """Puerta de dos hojas con tableros."""
    bevel(img, x, y, x + w - 1, y + h - 1, r)
    vline(img, x + w // 2, y + 1, y + h - 2, r.dark)
    for hx in (x + 2, x + w // 2 + 2):
        hw = w // 2 - 4
        if hw > 1:
            frame(img, hx, y + 3, hx + hw - 1, y + h // 2 - 2, r.shadow)
            frame(img, hx, y + h // 2 + 1, hx + hw - 1, y + h - 4, r.shadow)
    px(img, x + w // 2 - 2, y + h // 2 + 2, YELLOW.hl)
    px(img, x + w // 2 + 2, y + h // 2 + 2, YELLOW.hl)
    if arch:
        for i in range(w // 2):
            yy = y - int(math.sqrt(max(0, (w // 2) ** 2 - (i - w // 2) ** 2)) * 0.5)
            vline(img, x + i, yy, y, r.shadow)
            vline(img, x + w - 1 - i, yy, y, r.shadow)
            px(img, x + i, yy - 1, OUT)
            px(img, x + w - 1 - i, yy - 1, OUT)
    if glass_top:
        rect(img, x + 2, y + 2, x + w - 3, y + 6, GLASS.base)


def rolling_shutter(img, x, y, w, h, open_frac=0.5, r=METAL, interior=None):
    """Persiana metálica de tienda, abierta a medias, con interior oscuro."""
    oh = int(h * (1 - open_frac))
    rect(img, x, y, x + w - 1, y + h - 1, interior or (46, 38, 36, 255))
    for yy in range(y, y + oh):
        rect(img, x, yy, x + w - 1, yy, r.base if (yy - y) % 3 else r.shadow)
    if oh > 0:
        hline(img, x, x + w - 1, y + oh - 1, r.dark)
        hline(img, x, x + w - 1, y + oh, OUT)
    frame(img, x - 1, y - 1, x + w, y + h, OUT)


def awning(img, x, y, w, h, c1, c2, stripe=6, scallop=True):
    """Toldo a rayas con borde ondulado."""
    for xx in range(x, x + w):
        c = c1 if ((xx - x) // stripe) % 2 == 0 else c2
        vline(img, xx, y, y + h - 1, c)
    hline(img, x, x + w - 1, y, (255, 255, 255, 60) if False else c1)
    hline(img, x - 1, x + w, y - 1, OUT)
    vline(img, x - 1, y, y + h - 1, OUT)
    vline(img, x + w, y, y + h - 1, OUT)
    if scallop:
        for xx in range(x, x + w):
            d = (xx - x) % stripe
            if d in (0, stripe - 1):
                px(img, xx, y + h, OUT)
            else:
                c = c1 if ((xx - x) // stripe) % 2 == 0 else c2
                px(img, xx, y + h, c)
                px(img, xx, y + h + 1, OUT)
    # Sombra bajo el toldo
    hline(img, x, x + w - 1, y + h - 2, darker(c1, 0.75))


def darker(c, k=0.75):
    return (int(c[0] * k), int(c[1] * k), int(c[2] * k), c[3])


def lighter(c, k=1.2):
    return (min(255, int(c[0] * k)), min(255, int(c[1] * k)), min(255, int(c[2] * k)), c[3])


_FONT = None


def font():
    global _FONT
    if _FONT is None:
        _FONT = ImageFont.truetype(FONT_PATH, 16)
    return _FONT


def text_size(s: str):
    d = ImageDraw.Draw(new(1, 1))
    bb = d.textbbox((0, 0), s, font=font())
    return bb[2] - bb[0], 7


def text(img, x, y, s, c, shadow=None):
    """Texto pixel 5x7 (m5x7 a 16 px = 1:1). y es la línea superior de las mayúsculas."""
    layer = new(img.width, img.height)
    d = ImageDraw.Draw(layer)
    d.fontmode = "1"
    if shadow:
        d.text((x + 1, y - 3 + 1), s, font=font(), fill=shadow)
    d.text((x, y - 3), s, font=font(), fill=c)
    img.alpha_composite(layer)


def sign(img, x, y, w, h, s, bg: Ramp, fg, border=None, center=True):
    """Letrero pintado con texto centrado."""
    bevel(img, x, y, x + w - 1, y + h - 1, bg)
    if border:
        frame(img, x + 1, y + 1, x + w - 2, y + h - 2, border)
    tw, th = text_size(s)
    tx = x + (w - tw) // 2 if center else x + 3
    ty = y + (h - th) // 2
    text(img, tx, ty, s, fg)


def outline(img, c=OUT):
    """Contorno exterior de 1 px alrededor de todo lo opaco."""
    src = img.copy()
    s = src.load()
    o = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if s[x, y][3] > 20:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and s[nx, ny][3] > 20 and s[nx, ny] != c:
                    o[x, y] = c
                    break
    return img


def wheel(img, cx, cy, r, frame_i=0, rim=SILVER, tire=TIRE):
    """Rueda vista de lado: llanta, aro y rayos que giran entre frames."""
    for y in range(-r, r + 1):
        for x in range(-r, r + 1):
            d = math.hypot(x, y)
            if d <= r + 0.3:
                c = tire.base if d > r * 0.62 else (rim.base if d > r * 0.25 else rim.dark)
                if d > r - 0.9:
                    c = OUT
                elif d > r * 0.62 and y < -r * 0.3:
                    c = tire.hl
                elif r * 0.25 < d <= r * 0.62 and x + y < 0:
                    c = rim.hl
                px(img, cx + x, cy + y, c)
    ang = (math.pi / 4) * (frame_i % 2) + math.pi / 8
    for k in range(4):
        a = ang + k * math.pi / 2
        for t in range(int(r * 0.25), int(r * 0.6) + 1):
            px(img, cx + round(math.cos(a) * t), cy + round(math.sin(a) * t), rim.shadow)


def save(img: Image.Image, rel: str, preview: int = 0):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    if preview:
        bg = Image.new("RGBA", img.size, (92, 98, 104, 255))
        bg.alpha_composite(img)
        bg.resize((img.width * preview, img.height * preview), Image.NEAREST).save(path.replace(".png", "_preview.png"))
    print("  ", rel, img.size)
