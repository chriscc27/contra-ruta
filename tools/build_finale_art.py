"""Arte del Domingo: persecución «¡A Contra-Ruta!» (capas de parallax al amanecer) e ilustraciones de los finales.

Mismo estilo que tools/build_city_*.py (contorno carbón de 1 px, luz arriba-izquierda, rampas de 4 tonos),
re-iluminado para las 06:00 paceñas: sombras frías azul-violeta y primera luz rosada/dorada en lo alto.

Salida:
  assets/sprites/environments/fuga/  fuga_cielo, fuga_ladera, fuga_casas, fuga_calle, cono, barrera_obra,
                                     radio_comunitaria, parada_aliada (+ *_preview.png)
  assets/sprites/cutscenes/          final_a_1_intervencion, final_a_2_remate_suspendido, final_a_3_frente_en_alto,
                                     final_b_radio, final_b_pisadera (640×360)
  export/purapura/maqueta_fuga.png   maqueta de escala de la persecución (no es asset del juego)

Geometría de fuga_calle.png (640×184, se repite cada 640 px):
  y 0-23    acera superior + bordillo (cara del bordillo y 20-23)
  y 24-67   carril ARRIBA  (línea de ruedas recomendada y=62)
  y 68-111  carril MEDIO   (línea de ruedas y=106)
  y 112-155 carril ABAJO   (línea de ruedas y=150)
  y 156-183 bordillo + acera inferior
  Líneas discontinuas en y=67-68 y y=111-112: trazo de 24 px cada 40 px (empalma a 640).

Uso: python tools/build_finale_art.py
"""
import math
import os
import random
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import city_art_lib as cal  # noqa: E402
from city_art_lib import (  # noqa: E402
    OUT, ROOT, ramp, rgb, new, px, rect, hline, vline, frame, bevel, plaster, bricks, tiles_roof, tin_roof,
    window, shutters, iron_balcony, wooden_balcony, door, rolling_shutter, awning, sign, text, text_size,
    darker, lighter, outline, save, wheel,
    WHITE_PAINT, CREAM, OCHRE, TERRACOTTA, COLONIAL_BLUE, COLONIAL_GREEN, PINK, CONCRETE, DARK_CONCRETE,
    GLASS, GLASS_DARK, BRICK, WOOD, WOOD_DARK, IRON, TILE_ROOF, TIN, STONE, METAL, RED, BLUE, YELLOW,
    GREEN, ORANGE, TEAL, BLACK_PAINT, SILVER,
)

FUGA = "assets/sprites/environments/fuga/"
CUTS = "assets/sprites/cutscenes/"
CHARS = "assets/sprites/characters/"
VEH = "assets/sprites/vehicles/v2/"

BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))


# =============================================================== utilidades de color y luz

def mix(a, b, t):
    t = max(0.0, min(1.0, t))
    return (int(a[0] + (b[0] - a[0]) * t + 0.5), int(a[1] + (b[1] - a[1]) * t + 0.5),
            int(a[2] + (b[2] - a[2]) * t + 0.5), a[3] if len(a) > 3 else 255)


def dith(x, y, t):
    """True si el umbral de Bayer 4×4 deja pasar la fracción t (0..1)."""
    return t * 16 > BAYER[y % 4][x % 4] + 0.5


def hash01(x, y, seed=0):
    """Ruido determinista 0..1 por celda (texturas sin patrones diagonales)."""
    h = (x * 374761393 + y * 668265263 + seed * 2147483647) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF) / 65535


def stops_color(stops, t):
    t = max(0.0, min(1.0, t))
    for i in range(len(stops) - 1):
        t0, c0 = stops[i]
        t1, c1 = stops[i + 1]
        if t <= t1:
            return mix(c0, c1, (t - t0) / (t1 - t0) if t1 > t0 else 0)
    return stops[-1][1]


def gradient(img, x0, y0, x1, y1, stops, bands=26):
    """Degradado vertical cuantizado en bandas con tramado de Bayer entre bandas (cielo pixel art)."""
    p = img.load()
    for y in range(max(0, y0), min(img.height, y1 + 1)):
        f = (y - y0) / max(1, y1 - y0) * (bands - 1)
        k = int(f)
        fr = f - k
        ca = stops_color(stops, k / (bands - 1))
        cb = stops_color(stops, min(bands - 1, k + 1) / (bands - 1))
        for x in range(max(0, x0), min(img.width, x1 + 1)):
            p[x, y] = cb if dith(x, y, fr) else ca


def glow(img, cx, cy, rx, ry, color, strength=0.6, bands=7, wrap=False):
    """Halo radial cuantizado y tramado (sol, faroles, luces de patrulla)."""
    p = img.load()
    W, H = img.size
    for y in range(int(cy - ry), int(cy + ry) + 1):
        if not 0 <= y < H:
            continue
        for x in range(int(cx - rx), int(cx + rx) + 1):
            xx = x % W if wrap else x
            if not 0 <= xx < W:
                continue
            d = math.hypot((x - cx) / rx, (y - cy) / ry)
            if d >= 1:
                continue
            t = (1 - d) ** 1.6 * strength
            f = t * bands
            k = int(f)
            t = (k + (1 if dith(xx, y, f - k) else 0)) / bands
            c = p[xx, y]
            if c[3] == 0 or t <= 0:
                continue
            p[xx, y] = mix(c, color, t)[:3] + (c[3],)


def grade(img, mult=(0.6, 0.62, 0.8), add=(10, 6, 22), skip=None):
    """Re-ilumina una capa pintada «de día» a la penumbra fría del amanecer."""
    p = img.load()
    for y in range(img.height):
        for x in range(img.width):
            c = p[x, y]
            if c[3] == 0 or (skip and skip[x, y][3] > 0):
                continue
            p[x, y] = (min(255, int(c[0] * mult[0] + add[0])), min(255, int(c[1] * mult[1] + add[1])),
                       min(255, int(c[2] * mult[2] + add[2])), c[3])


def top_light(img, depth=22, color=rgb("ffb48a"), strength=0.55, wrap=True):
    """Primera luz del sol en lo alto de cada columna opaca (remate de edificios, cerros)."""
    p = img.load()
    W, H = img.size
    for x in range(W):
        top = None
        run = 0
        for y in range(H):
            a = p[x, y][3]
            if a > 0 and top is None:
                top = y
            if top is None:
                continue
            d = y - top
            if d > depth:
                break
            c = p[x, y]
            if c[3] == 0:
                continue
            t = (1 - d / depth) ** 1.3 * strength
            f = t * 5
            k = int(f)
            t = (k + (1 if dith(x, y, f - k) else 0)) / 5
            lit = (min(255, int(c[0] * 1.35 + 30)), min(255, int(c[1] * 1.1 + 12)), min(255, int(c[2] * 0.95)), c[3])
            p[x, y] = mix(c, mix(lit, color, 0.35), t)[:3] + (c[3],)


def vignette(img, strength=0.45, color=(18, 12, 26), bands=6, inner=0.55):
    """Viñeteado suave por escalones tramados (no rompe la paleta pixel art)."""
    p = img.load()
    W, H = img.size
    for y in range(H):
        for x in range(W):
            d = math.hypot((x - W / 2) / (W / 2), (y - H / 2) / (H / 2)) / 1.414
            if d <= inner:
                continue
            t = ((d - inner) / (1 - inner)) ** 1.5 * strength
            f = t * bands
            k = int(f)
            t = (k + (1 if dith(x, y, f - k) else 0)) / bands
            c = p[x, y]
            p[x, y] = mix(c, color + (255,), t)[:3] + (c[3],)


def paste(dst, src, x, y):
    dst.alpha_composite(src, (int(x), int(y)))


def scale(img, k):
    return img.resize((img.width * k, img.height * k), Image.NEAREST)


def flip(img):
    return img.transpose(Image.FLIP_LEFT_RIGHT)


def load(rel):
    return Image.open(os.path.join(ROOT, rel)).convert("RGBA")


def exists(rel):
    return os.path.exists(os.path.join(ROOT, rel))


def ellipse_fill(img, cx, cy, rx, ry, c):
    for y in range(int(cy - ry), int(cy + ry) + 1):
        for x in range(int(cx - rx), int(cx + rx) + 1):
            if ((x - cx) / max(rx, 0.5)) ** 2 + ((y - cy) / max(ry, 0.5)) ** 2 <= 1:
                px(img, x, y, c)


def shadow_ellipse(img, cx, cy, rx, ry, alpha=90, color=(14, 10, 24)):
    layer = new(img.width, img.height)
    ellipse_fill(layer, cx, cy, rx, ry, color + (alpha,))
    img.alpha_composite(layer)


def poly(img, pts, c):
    from PIL import ImageDraw
    layer = new(img.width, img.height)
    ImageDraw.Draw(layer).polygon(pts, fill=c)
    img.alpha_composite(layer)


def line(img, x0, y0, x1, y1, c):
    n = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(n + 1):
        px(img, round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), c)


def big_text(img, x, y, s, c, k=2, shadow=None):
    """Texto m5x7 ampliado ×k con nearest (rótulos grandes legibles)."""
    tw, _ = text_size(s)
    layer = new(tw + 4, 14)
    if shadow:
        text(layer, 2, 3, s, shadow)
    text(layer, 1, 2, s, c)
    paste(img, scale(layer, k), x - k, y - 2 * k)


def big_text_size(s, k=2):
    tw, _ = text_size(s)
    return tw * k, 7 * k


# =============================================================== paletas del amanecer

SKY_DAWN = [
    (0.00, rgb("141a3e")), (0.22, rgb("232c66")), (0.42, rgb("43407e")), (0.58, rgb("7c5590")),
    (0.72, rgb("c06e8c")), (0.84, rgb("ec9478")), (0.93, rgb("f8b878")), (1.00, rgb("ffdca0")),
]
SKY_GOLD = [
    (0.00, rgb("2a3a78")), (0.25, rgb("4a5a9a")), (0.45, rgb("8a7aaa")), (0.62, rgb("d498a0")),
    (0.78, rgb("f6b886")), (0.90, rgb("ffd28a")), (1.00, rgb("fff0bc")),
]
HAZE = rgb("b4789a")

SNOW_DAWN = {
    "lit_hl": rgb("fff0e0"), "lit": rgb("ffcfb8"), "lit_sh": rgb("f2a8a4"),
    "sh_hl": rgb("b4a4d0"), "sh": rgb("8c80b4"), "sh_dk": rgb("6e6498"),
    "rock_lit": rgb("9e6a80"), "rock_sh": rgb("4e4270"), "foot": rgb("6a5a86"),
}
SNOW_GOLD = {
    "lit_hl": rgb("fff8dc"), "lit": rgb("ffdc94"), "lit_sh": rgb("f4b468"),
    "sh_hl": rgb("e4b8b8"), "sh": rgb("b490b0"), "sh_dk": rgb("8a72a0"),
    "rock_lit": rgb("c07a50"), "rock_sh": rgb("6e4e6a"), "foot": rgb("8a6a7e"),
}


# =============================================================== Illimani

def illimani(img, x0, base_y, width, height, pal, seed=3, haze=None):
    """Macizo del Illimani: tres cumbres unidas por aristas nevadas, cara izquierda iluminada.

    x0/base_y: esquina inferior izquierda; width/height: tamaño del macizo.
    """
    rng = random.Random(seed)
    # (posición, altura) de Pico Norte, Pico Central y Pico Sur (el más alto)
    peaks = [(0.27, 0.86), (0.50, 0.93), (0.72, 1.00)]
    slope = 1.55
    W = img.width
    p = img.load()

    def smooth(a, b, u):
        t = max(0.0, min(1.0, (u - a) / (b - a)))
        return t * t * (3 - 2 * t)

    jag = []
    v = 0.0
    for i in range(width):
        v += rng.uniform(-0.8, 0.8)
        v *= 0.78
        jag.append(v)
    prof, dom = [], []
    for i in range(width):
        u = i / width
        best, bi = -9.0, 0
        for k, (pu, ph) in enumerate(peaks):
            h = ph - slope * abs(u - pu)
            if h > best:
                best, bi = h, k
        e = smooth(0.0, 0.16, u) * (1 - smooth(0.86, 1.0, u))
        h = max(0.0, best) * (0.3 + 0.7 * e) * e ** 0.3
        prof.append(h * height + jag[i] * 1.3 * (h > 0.3))
        dom.append(bi)
    # Cresta que baja de cada cumbre: separa la cara iluminada (izquierda) de la sombra
    ridge = {}
    for k, (pu, ph) in enumerate(peaks):
        wob, pts = 0.0, []
        for d in range(int(height) + 2):
            wob += rng.uniform(-0.7, 0.7)
            wob = max(-4, min(4, wob))
            pts.append(pu * width + wob + d * 0.22)
        ridge[k] = pts
    # Línea de nieve (altitud absoluta) con lenguas de glaciar
    snow = []
    v = 0.0
    for i in range(width):
        v += rng.uniform(-1.2, 1.2)
        v *= 0.9
        snow.append(base_y - height * 0.34 + v * 3 + (8 if hash01(i // 9, 1, seed) > 0.7 else 0))
    # Collados entre cumbres: la quebrada baja en diagonal (no en vertical)
    saddles = []
    for i in range(1, width):
        if dom[i] != dom[i - 1]:
            saddles.append((i, base_y - prof[i]))
    for i in range(width):
        x = x0 + i
        if not 0 <= x < W:
            continue
        top = int(base_y - prof[i])
        for y in range(max(0, top), min(img.height, base_y + 1)):
            k = sum(1 for sx, sy in saddles if i >= sx + max(0.0, y - sy) * 0.55)
            k = min(k, len(peaks) - 1)
            apex_y = base_y - peaks[k][1] * height
            depth = y - top
            rx = ridge[k][min(int(max(0, y - apex_y)), len(ridge[k]) - 1)]
            lit = i < rx
            streak = hash01(i // 2, y // 3, seed + 1)
            is_snow = y < snow[i] - (5 if streak < 0.2 else 0) or (y < snow[i] + 8 and streak > 0.9)
            if is_snow:
                # volumen: la nieve se aclara hacia las cumbres (tramado entre tonos según la altura)
                alt = (y - (base_y - height)) / height
                if lit:
                    if depth < 2:
                        c = pal["lit_hl"]
                    elif alt < 0.3:
                        c = pal["lit_hl"] if dith(x, y, (0.3 - alt) / 0.3 * 0.6) else pal["lit"]
                    elif alt > 0.5:
                        c = pal["lit_sh"] if dith(x, y, min(1.0, (alt - 0.5) / 0.3) * 0.5) else pal["lit"]
                    else:
                        c = pal["lit"]
                    if rx - i < 2 or streak < 0.05:
                        c = pal["lit_sh"]
                else:
                    c = pal["sh_hl"] if depth < 1 else (pal["sh_dk"] if streak < 0.07 else pal["sh"])
                    if alt > 0.5 and c == pal["sh"] and dith(x, y, min(1.0, (alt - 0.5) / 0.3) * 0.5):
                        c = pal["sh_dk"]
            else:
                c = pal["rock_lit"] if lit else pal["rock_sh"]
                if hash01(i // 4, y // 2, seed + 2) > 0.8:
                    c = mix(c, pal["lit_sh"] if lit else pal["sh_dk"], 0.5)
            rel = (y - snow[i]) / max(1.0, base_y - snow[i])
            if haze is not None and rel > 0.0:
                t = min(1.0, rel) * 4
                c = mix(c, haze, (int(t) + (1 if dith(x, y, t % 1) else 0)) / 4 * 0.9)
            p[x, y] = c[:3] + (255,)
    # Canaletas: vetas de sombra que bajan en diagonal por la cara iluminada
    lit_set = {pal["lit"][:3] + (255,), pal["lit_hl"][:3] + (255,)}
    sh_set = {pal["sh"][:3] + (255,)}
    # Seracs: grietas horizontales cortas en la parte media de las caras
    for _ in range(width // 5):
        i = rng.randint(6, width - 7)
        top = base_y - prof[i]
        y = int(top + (base_y - top) * rng.uniform(0.2, 0.55))
        for s in range(rng.randint(3, 7)):
            xx = x0 + i + s
            if 0 <= xx < W and 0 <= y < img.height:
                if p[xx, y] in lit_set:
                    p[xx, y] = pal["lit_sh"][:3] + (255,)
                elif p[xx, y] in sh_set:
                    p[xx, y] = pal["sh_dk"][:3] + (255,)
    # Aristas secundarias iluminadas en la cara de sombra
    for _ in range(width // 30):
        i = rng.randint(8, width - 9)
        y = int(base_y - prof[i]) + rng.randint(2, 6)
        for s in range(rng.randint(8, 20)):
            xx, yy = x0 + i + s // 2, y + s
            if 0 <= xx < W and 0 <= yy < img.height and p[xx, yy] in sh_set:
                p[xx, yy] = pal["sh_hl"][:3] + (255,)
    for _ in range(width // 7):
        i = rng.randint(4, width - 5)
        y = int(base_y - prof[i]) + rng.randint(4, 12)
        for s in range(rng.randint(6, 16)):
            xx, yy = x0 + i - s // 3, y + s
            if 0 <= xx < W and 0 <= yy < img.height and p[xx, yy] in lit_set:
                p[xx, yy] = pal["lit_sh"][:3] + (255,)


# =============================================================== FUGA · cielo

def clouds(img, rng, n, y0, y1, x0, x1, lit, mid, dark):
    """Nubes alargadas del altiplano: vientre iluminado, lomo frío."""
    for _ in range(n):
        cx = rng.randint(x0, x1)
        cy = rng.randint(y0, y1)
        w = rng.randint(30, 90)
        h = rng.randint(3, 6)
        for k in range(rng.randint(2, 4)):
            ox = rng.randint(-w // 3, w // 3)
            ww = w // 2 + rng.randint(0, w // 3)
            hh = h + rng.randint(-1, 2)
            for y in range(cy - hh, cy + 1):
                span = int(ww * math.sqrt(max(0.0, 1 - ((cy - y) / max(1, hh)) ** 2)))
                for x in range(cx + ox - span, cx + ox + span + 1):
                    t = (cy - y) / max(1, hh)
                    c = lit if t < 0.34 else (mid if t < 0.75 else dark)
                    px(img, x, y, c)


def fuga_cielo():
    W, H = 640, 360
    img = new(W, H)
    HZ = 176  # horizonte
    gradient(img, 0, 0, W - 1, HZ, SKY_DAWN, bands=30)
    rect(img, 0, HZ + 1, W - 1, H - 1, SKY_DAWN[-1][1])
    # Resplandor del sol aún bajo el horizonte (este, a la izquierda)
    glow(img, 110, HZ, 280, 120, rgb("fff0b8"), 0.85, bands=8)
    glow(img, 110, HZ, 120, 46, rgb("ffffff"), 0.5, bands=5)
    rng = random.Random(42)
    # Estrellas que se apagan
    for _ in range(90):
        x, y = rng.randint(0, W - 1), rng.randint(0, 80)
        if rng.random() < (1 - y / 80) * 0.9:
            px(img, x, y, mix(img.getpixel((x, y)), rgb("fff4e0"), rng.uniform(0.35, 0.9)))
    # Lucero (Venus) y luna menguante al oeste
    for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
        px(img, 70 + dx, 52 + dy, rgb("fff8e8") if dx == dy == 0 else rgb("e8d8e8"))
    ellipse_fill(img, 566, 34, 9, 9, rgb("efe6f0"))
    ellipse_fill(img, 571, 31, 8, 8, stops_color(SKY_DAWN, 31 / HZ))
    px(img, 560, 30, rgb("ffffff"))
    # Nubes altas teñidas de rosa
    clouds(img, rng, 6, 44, 96, 0, W, rgb("f6b0a0"), rgb("b06a8e"), rgb("6a4a80"))
    clouds(img, rng, 5, 100, 140, 0, W, rgb("ffd0a0"), rgb("e48a86"), rgb("a8668a"))
    # Illimani recibiendo la primera luz
    illimani(img, 236, 150, 400, 136, SNOW_DAWN, seed=7, haze=rgb("c4809a"))
    # Cerros lejanos del altiplano en violeta
    for x in range(W):
        top = 162 + int(5 * math.sin(x / 41) + 3 * math.sin(x / 13 + 1.3))
        for y in range(top, H):
            px(img, x, y, rgb("7a5a8a") if y > top else rgb("9a6a92"))
    return img


# =============================================================== FUGA · ladera lejana

def fuga_ladera(cable=True):
    """Ladera de El Alto/laderas paceñas al alba: casitas de ladrillo con luces aún encendidas. Repetible."""
    W, H = 640, 160
    img = new(W, H)
    emit = new(W, H)
    tau = 2 * math.pi

    def top_at(x):
        return 34 + 9 * math.sin(tau * x / W * 2 + 0.6) + 5 * math.sin(tau * x / W * 5 + 2.1) \
            + 2.5 * math.sin(tau * x / W * 13)

    hill_lit, hill, hill_sh = rgb("a0707a"), rgb("80586c"), rgb("6a4a62")
    for x in range(W):
        t = int(top_at(x))
        for y in range(t, H):
            c = hill if (x * 7 + y * 3) % 11 else hill_sh
            if y - t < 2:
                c = hill_lit
            img.putpixel((x, y), c)
    rng = random.Random(11)
    walls = [rgb("a8604a"), rgb("985440"), rgb("b46c50"), rgb("8c4c3c"), rgb("a87458")]
    painted = [rgb("d0b8a0"), rgb("88a0b8"), rgb("d8a868"), rgb("c08a9a")]
    for row in range(12):
        y = 46 + row * 9
        n = 22 + row * 5
        for _ in range(n):
            w = rng.randint(8, 15)
            h = rng.randint(6, 9)
            x = rng.randint(0, W - 1)
            if y < top_at(x + w // 2) + 3:
                continue
            c = rng.choice(walls) if rng.random() > 0.16 else rng.choice(painted)
            for xx in range(x, x + w):
                for yy in range(y, y + h):
                    img.putpixel((xx % W, min(H - 1, yy)), c if (xx - x) % 5 else darker(c, 0.88))
                img.putpixel((xx % W, y - 1), rgb("c8b8c0") if xx % 2 else rgb("8e8496"))
                img.putpixel((xx % W, min(H - 1, y + h)), darker(c, 0.62))
            # lado derecho en sombra (luz desde el este/izquierda)
            for yy in range(y, y + h):
                img.putpixel(((x + w - 1) % W, min(H - 1, yy)), darker(c, 0.72))
            # ventanitas: muchas encendidas todavía
            for k in range(rng.randint(1, 2)):
                wx = x + rng.randint(2, max(2, w - 4))
                lit = rng.random() < 0.42
                col = rgb("ffd27a") if lit else rgb("3a2e48")
                for xx in range(wx, wx + 2):
                    for yy in range(y + 2, y + 4):
                        (emit if lit else img).putpixel((xx % W, min(H - 1, yy)), col)
    # Neblina de distancia (más fuerte arriba, donde la ladera está más lejos)
    p = img.load()
    for y in range(H):
        a = 0.52 - 0.32 * (y / H)
        for x in range(W):
            c = p[x, y]
            if c[3]:
                f = a * 4
                k = int(f)
                t = (k + (1 if dith(x, y, f - k) else 0)) / 4
                p[x, y] = mix(c, HAZE, t)[:3] + (255,)
    top_light(img, depth=10, color=rgb("ffc09a"), strength=0.5)
    # Luces encendidas: sin neblina pero un poco atenuadas
    pe = emit.load()
    for y in range(H):
        for x in range(W):
            if pe[x, y][3] and p[x, y][3]:
                p[x, y] = rgb("ffd27a") if (x + y) % 3 else rgb("f4b060")
    if not cable:
        return img
    # Teleférico: cable continuo con cabinas (empalma a 640)
    cab_cols = [rgb("e04a3a"), rgb("f0c040"), rgb("e04a3a"), rgb("3a8ad8")]
    for x in range(W):
        y = int(36 + 7 * math.sin(tau * x / W) + 3 * math.cos(tau * x / W * 2))
        p[x, y] = rgb("4a3a52")
    for k, cx in enumerate((60, 220, 380, 540)):
        y = int(36 + 7 * math.sin(tau * cx / W) + 3 * math.cos(tau * cx / W * 2))
        vline(img, cx + 2, y, y + 2, rgb("4a3a52"))
        rect(img, cx, y + 3, cx + 4, y + 7, cab_cols[k])
        hline(img, cx, cx + 4, y + 3, lighter(cab_cols[k], 1.25))
        rect(img, cx + 1, y + 4, cx + 3, y + 5, rgb("f4dca0"))
    # Torres del teleférico
    for tx in (140, 460):
        y = int(36 + 7 * math.sin(tau * tx / W) + 3 * math.cos(tau * tx / W * 2))
        for yy in range(y, int(top_at(tx)) + 14):
            p[tx, yy] = rgb("5a4a62")
            p[tx + 1, yy] = rgb("7a6a80")
        hline(img, tx - 3, tx + 4, y, rgb("5a4a62"))
    return img


# =============================================================== FUGA · calle de 3 carriles

LANE_TOP = (24, 68, 112)
LANE_H = 44
WHEEL_Y = (62, 106, 150)
ASPH = rgb("47444f")
ASPH_HL = rgb("5a5662")
ASPH_DK = rgb("38363f")
PAINT = rgb("e2dcd8")
PAINT_WORN = rgb("a8a2a6")


def paving(img, x0, y0, x1, y1, seed, base, hl, joint, tile_w=16, tile_h=6):
    """Losetas de acera (repetibles: tile_w divide 640)."""
    for y in range(y0, y1 + 1):
        row = (y - y0) // tile_h
        off = (tile_w // 2) * (row % 2)
        for x in range(x0, x1 + 1):
            c = base
            if (y - y0) % tile_h == 0 or (x + off) % tile_w == 0:
                c = joint
            elif (y - y0) % tile_h == 1 or (x + off) % tile_w == 1:
                c = hl
            elif hash01(((x + off) % 640) // tile_w, row, seed) > 0.8:
                c = mix(base, joint, 0.25)
            px(img, x, y, c)


def fuga_calle():
    W, H = 640, 184
    img = new(W, H)
    rng = random.Random(77)
    # --- Acera superior + bordillo (cara del bordillo mirando a cámara)
    paving(img, 0, 0, W - 1, 17, 1, rgb("8e8698"), rgb("a29aac"), rgb("6a6476"))
    rect(img, 0, 18, W - 1, 19, rgb("bab2c0"))           # canto superior del bordillo
    hline(img, 0, W - 1, 18, rgb("d0c8d2"))
    rect(img, 0, 20, W - 1, 23, rgb("5c5668"))           # cara del bordillo en sombra
    hline(img, 0, W - 1, 20, rgb("70697c"))
    for x in range(0, W, 32):
        vline(img, x, 18, 23, rgb("4a4456"))
    # --- Asfalto
    rect(img, 0, 24, W - 1, 155, ASPH)
    for y in range(24, 156):
        for x in range(W):
            n = hash01(x, y, 5)
            if n > 0.93:
                px(img, x, y, ASPH_HL)
            elif n < 0.06:
                px(img, x, y, ASPH_DK)
    # Desgaste de llantas: franjas pulidas donde ruedan los vehículos
    for wy in WHEEL_Y:
        for y in (wy - 13, wy - 12, wy - 2, wy - 1):
            for x in range(W):
                if hash01(x // 3, y, 9) > 0.35:
                    px(img, x, y, mix(ASPH, ASPH_DK, 0.6))
    # Parches de asfalto nuevo y bacheo (posiciones en módulo 640)
    for _ in range(9):
        cx, cy = rng.randint(0, W - 1), rng.randint(30, 148)
        w, h = rng.randint(14, 40), rng.randint(5, 12)
        col = rgb("3c3a45") if rng.random() < 0.6 else rgb("524e5a")
        for y in range(cy, min(154, cy + h)):
            j0, j1 = rng.randint(0, 2), rng.randint(0, 2)
            for x in range(cx + j0, cx + w - j1):
                if hash01(x, y, 3) > 0.12:
                    px(img, x % W, y, col)
    # Grietas
    for _ in range(14):
        x, y = rng.randint(0, W - 1), rng.randint(28, 150)
        for _ in range(rng.randint(6, 18)):
            px(img, x % W, y, rgb("2c2a33"))
            x += 1
            y += rng.choice((-1, 0, 0, 1))
            y = max(26, min(153, y))
    # Manchas de aceite en el centro de cada carril
    for k, top in enumerate(LANE_TOP):
        for j in range(2):
            cx = (97 + k * 211 + j * 320) % W
            cy = top + 24 + rng.randint(-3, 3)
            for y in range(cy - 2, cy + 3):
                for x in range(cx - 7, cx + 8):
                    if ((x - cx) / 7.5) ** 2 + ((y - cy) / 2.6) ** 2 <= 1 and hash01(x, y, 4) > 0.2:
                        px(img, x % W, y, rgb("2e2c36") if hash01(x, y, 8) > 0.3 else rgb("4e4064"))
    # Tapas de alcantarilla
    for cx, cy in ((180, 46), (500, 134)):
        ellipse_fill(img, cx, cy, 8, 3, rgb("2a2830"))
        ellipse_fill(img, cx, cy, 7, 2, rgb("5a5664"))
        for x in range(cx - 5, cx + 6, 2):
            px(img, x, cy, rgb("3a3842"))
        hline(img, cx - 5, cx + 5, cy - 2, rgb("6e6a78"))
    # Líneas de borde (continuas, gastadas)
    for y in (27, 152):
        for x in range(W):
            if hash01(x // 2, y, 6) > 0.12:
                px(img, x, y, PAINT_WORN if hash01(x, y, 7) > 0.7 else rgb("c8c2c4"))
    # Líneas discontinuas entre carriles: trazo de 24 px cada 40 px (640/40 = 16, empalma)
    for y0 in (67, 111):
        for x in range(W):
            if (x % 40) < 24:
                for y in (y0, y0 + 1):
                    px(img, x, y, PAINT if hash01(x, y, 2) > 0.1 else PAINT_WORN)
                px(img, x, y0 + 2, mix(ASPH, ASPH_DK, 0.5))
    # Flechas pintadas: el tránsito normal baja hacia la IZQUIERDA (la 131 va en contra-ruta)
    # punta triangular de 11 px y astil fino de 3 px (se lee como flecha de calzada, no como pez)
    arrow = []
    for j in range(11):
        hw = 11 - abs(j - 5) * 2
        row = ['.'] * 38
        for i in range(11 - hw, 11):
            row[i] = 'X'
        if 4 <= j <= 6:
            for i in range(11, 38):
                row[i] = 'X'
        arrow.append(''.join(row))
    for k, top in enumerate(LANE_TOP):
        ax = (40 + k * 213) % W
        ay = top + 16
        for j, row in enumerate(arrow):
            for i, ch in enumerate(row):
                if ch == "X" and hash01(ax + i, ay + j, 12) > 0.15:
                    px(img, (ax + i) % W, ay + j, PAINT_WORN if hash01(i, j, 13) > 0.6 else rgb("c8c2c4"))
    # Sombra del bordillo superior sobre el asfalto
    for x in range(W):
        px(img, x, 24, ASPH_DK)
        if hash01(x, 25, 1) > 0.5:
            px(img, x, 25, mix(ASPH, ASPH_DK, 0.5))
    # Rejilla de desagüe en la cara del bordillo
    rect(img, 300, 21, 315, 23, rgb("1e1c24"))
    for x in range(301, 315, 2):
        vline(img, x, 21, 23, rgb("6a6476"))
    # --- Bordillo inferior + acera
    rect(img, 0, 156, W - 1, 157, rgb("2e2c36"))         # sombra al pie
    hline(img, 0, W - 1, 158, rgb("c8c0cc"))             # canto del bordillo
    hline(img, 0, W - 1, 159, rgb("a8a0b0"))
    for x in range(0, W, 32):
        px(img, x, 158, rgb("7a7486"))
        px(img, x, 159, rgb("7a7486"))
    paving(img, 0, 160, W - 1, H - 1, 2, rgb("928aa0"), rgb("a8a0b4"), rgb("6e687c"), tile_w=20, tile_h=8)
    for _ in range(18):
        x, y = rng.randint(0, W - 1), rng.randint(162, H - 2)
        px(img, x, y, rgb("6e687c"))
    return img


# =============================================================== FUGA · props de la avenida

def ground_shadow(img, y, alpha=80):
    for x in range(img.width):
        if img.getpixel((x, y))[3] == 0 and any(img.getpixel((x, yy))[3] > 0 for yy in range(max(0, y - 4), y)):
            img.putpixel((x, y), (20, 16, 28, alpha))


def cono():
    img = new(16, 24)
    org = ramp("ff9a4a", "f0702a", "c0501e", "803414")
    rect(img, 1, 19, 14, 22, rgb("2e2a30"))
    hline(img, 1, 14, 19, rgb("4a4450"))
    hline(img, 2, 13, 22, rgb("1c1820"))
    for y in range(2, 20):
        half = 1 + (y - 2) * 5 // 17
        for x in range(8 - half - 1, 8 + half + 1):
            c = org.base
            if x <= 8 - half:
                c = org.hl
            elif x >= 8 + half - 1:
                c = org.shadow
            px(img, x, y, c)
    for y0, y1 in ((7, 8), (13, 14)):
        for y in range(y0, y1 + 1):
            half = 1 + (y - 2) * 5 // 17
            for x in range(8 - half - 1, 8 + half + 1):
                px(img, x, y, rgb("f4f2f6") if x < 8 + half - 1 else rgb("bcb8c4"))
    px(img, 7, 2, org.hl)
    px(img, 8, 2, org.base)
    outline(img)
    ground_shadow(img, 23, 90)
    return img


def barrera_obra():
    img = new(48, 36)
    org = ramp("ff9a4a", "f0702a", "c0501e", "803414")
    # Patas de caballete
    for x in (7, 40):
        for y in range(12, 34):
            px(img, x - (y - 12) // 8, y, IRON.base)
            px(img, x + 1 + (y - 12) // 8, y, IRON.shadow)
        rect(img, x - 4, 33, x + 5, 34, rgb("2e2a30"))
    # Dos tablones con franjas diagonales naranja/blanco
    for y0 in (13, 23):
        for y in range(y0, y0 + 6):
            for x in range(2, 46):
                c = org.base if ((x + y) // 4) % 2 == 0 else rgb("f2eef0")
                if y == y0:
                    c = lighter(c, 1.08)
                elif y == y0 + 5:
                    c = darker(c, 0.75)
                px(img, x, y, c)
        frame(img, 1, y0 - 1, 46, y0 + 6, OUT)
    # Letrero DESVÍO
    vline(img, 12, 11, 12, IRON.base)
    vline(img, 30, 11, 12, IRON.base)
    bevel(img, 2, 1, 39, 10, ramp("ffe27a", "f2c43a", "c09624", "86621c"))
    text(img, 4, 2, "DESVÍO", rgb("2a1e18"))
    # Lámpara ámbar intermitente sobre la pata derecha
    rect(img, 41, 7, 45, 11, rgb("2e2a30"))
    rect(img, 42, 7, 44, 9, rgb("ffc84a"))
    px(img, 42, 7, rgb("fff0a0"))
    outline(img)
    ground_shadow(img, 35, 80)
    return img


def parada_aliada():
    """Parada de minibús con techito: aquí espera el chofer aliado que cierra el paso a las vagonetas."""
    img = new(64, 48)
    grn = ramp("7ad08a", "4aa860", "347a46", "22522e")
    # Techo de calamina con canto verde
    for x in range(4, 46):
        vline(img, x, 7, 10, (TIN.hl, TIN.base, TIN.shadow, TIN.base)[x % 4])
    rect(img, 3, 11, 46, 12, grn.base)
    hline(img, 3, 46, 12, grn.shadow)
    # Postes y banca
    for x in (7, 42):
        vline(img, x, 13, 44, IRON.base)
        vline(img, x + 1, 13, 44, IRON.shadow)
    # Panel trasero con la línea aliada
    rect(img, 10, 15, 39, 29, rgb("c8d8e0"))
    hline(img, 10, 39, 15, rgb("e8f0f4"))
    text(img, 10, 16, "LÍNEA", rgb("2a4a6a"))
    text(img, 17, 23, "131", RED.base)
    frame(img, 9, 14, 40, 30, OUT)
    rect(img, 8, 33, 41, 35, WOOD.base)
    hline(img, 8, 41, 33, WOOD.hl)
    hline(img, 8, 41, 36, OUT)
    for x in (12, 37):
        vline(img, x, 37, 44, IRON.shadow)
    # Señal de parada con minibús
    vline(img, 54, 6, 44, IRON.base)
    vline(img, 55, 6, 44, IRON.shadow)
    bevel(img, 47, 1, 62, 15, ramp("6ab0f0", "3a88d8", "2a64a8", "1c4478"))
    rect(img, 49, 5, 60, 10, rgb("f4f0e6"))
    rect(img, 50, 6, 52, 7, rgb("3a88d8"))
    rect(img, 54, 6, 57, 7, rgb("3a88d8"))
    px(img, 60, 6, rgb("3a88d8"))
    rect(img, 50, 11, 51, 12, OUT)
    rect(img, 57, 11, 58, 12, OUT)
    outline(img)
    ground_shadow(img, 45, 80)
    ground_shadow(img, 46, 60)
    return img


def dawn_prop(img, emit=None, top=True, strength="fondo"):
    """Aplica la luz del amanecer a un prop pintado de día (+ capa emisiva intacta).

    strength="prop": re-iluminación suave para obstáculos jugables (deben resaltar como los vehículos).
    """
    if strength == "prop":
        grade(img, (0.9, 0.88, 0.96), (8, 4, 12))
    else:
        grade(img, (0.72, 0.72, 0.86), (12, 8, 22))
    if top:
        top_light(img, depth=8, color=rgb("ffb48a"), strength=0.4)
    if emit is not None:
        img.alpha_composite(emit)
    return img


# =============================================================== FUGA · fila de casas paceñas

WARM = rgb("ffd88a")
WARM_HL = rgb("fff0c0")
WARM_DK = rgb("e8a858")


def lit_window(img, emit, x, y, w, h, lit, seed=0, frame_r=WHITE_PAINT, panes=2):
    """Ventana; si está encendida, el vidrio va a la capa emisiva (no se oscurece con la penumbra)."""
    window(img, x, y, w, h, GLASS_DARK, frame_r, panes=panes)
    if not lit:
        return
    rng = random.Random(seed)
    gx0, gy0, gx1, gy1 = x + 2, y + 2, x + w - 3, y + h - 3
    rect(emit, gx0, gy0, gx1, gy1, WARM)
    rect(emit, gx0, gy0, gx1, gy0 + 1, WARM_HL)
    # cortina o silueta adentro
    if rng.random() < 0.5:
        rect(emit, gx0, gy0, gx0 + max(1, (gx1 - gx0) // 3), gy1, WARM_DK)
    else:
        cx = rng.randint(gx0 + 2, max(gx0 + 2, gx1 - 3))
        rect(emit, cx, gy1 - 4, cx + 2, gy1, rgb("8a5a4a"))
        rect(emit, cx, gy1 - 6, cx + 2, gy1 - 5, rgb("8a5a4a"))
    if panes >= 2:
        vline(emit, (gx0 + gx1) // 2, gy0, gy1, darker(frame_r.shadow, 0.8))
    if panes >= 4:
        hline(emit, gx0, gx1, (gy0 + gy1) // 2, darker(frame_r.shadow, 0.8))


def water_tank(img, x, y):
    """Tanque de agua negro en la azotea (infaltable en La Paz)."""
    rect(img, x, y, x + 11, y + 12, rgb("3a3c44"))
    for yy in range(y + 2, y + 12, 3):
        hline(img, x, x + 11, yy, rgb("2a2c32"))
    vline(img, x, y, y + 12, rgb("5a5c66"))
    rect(img, x + 2, y - 2, x + 9, y - 1, rgb("4a4c56"))
    rect(img, x - 1, y + 13, x + 12, y + 14, IRON.base)
    frame(img, x - 1, y - 3, x + 12, y + 13, OUT)


def rebar(img, x0, x1, y):
    """Fierros de construcción esperando el siguiente piso."""
    for x in range(x0, x1, 9):
        vline(img, x, y - 7, y, rgb("7a4a32"))
        px(img, x, y - 8, rgb("9a6a4a"))


def facade_ladrillo(w, h, seed, emit):
    """Casa de ladrillo visto de 2-4 pisos con losas de hormigón, tanque y fierros arriba."""
    rng = random.Random(seed)
    img = new(w, h)
    roof = 12
    bricks(img, 0, roof, w - 1, h - 1, BRICK, seed=seed)
    floors = max(2, (h - roof) // 40)
    fh = (h - roof) // floors
    for f in range(floors):
        y = roof + f * fh
        rect(img, 0, y, w - 1, y + 2, CONCRETE.base)
        hline(img, 0, w - 1, y, CONCRETE.hl)
        hline(img, 0, w - 1, y + 3, OUT)
        if f < floors - 1:
            n = max(1, (w - 8) // 34)
            for k in range(n):
                wx = 8 + k * ((w - 16) // n) + rng.randint(0, 4)
                ww = rng.choice((20, 22, 24))
                lit_window(img, emit, wx, y + 10, ww, 20, rng.random() < 0.45, seed + k + f * 7, CONCRETE)
    # Planta baja: garaje metálico y puerta
    gy = roof + (floors - 1) * fh + 8
    gw = min(w - 40, 56)
    rolling_shutter(img, 6, gy, gw, h - gy - 4, open_frac=0.0, r=TIN)
    door(img, w - 30, gy + 2, 22, h - gy - 6, ramp("c8ccd2", "a8acb4", "8a8e96", "5e626a"))
    rebar(img, 4, w - 18, roof - 1)
    if rng.random() < 0.8:
        water_tank(img, w - 16, roof - 15)
    rect(img, 0, h - 3, w - 1, h - 1, CONCRETE.shadow)
    return outline(img)


def facade_pintada(w, h, wall, seed, emit, sign_txt=None, sign_r=None, sign_fg=None, kind="tienda"):
    """Casa revocada y pintada: piso alto con ventanas, planta baja con negocio cerrado o abierto."""
    rng = random.Random(seed)
    img = new(w, h)
    if kind == "colonial":
        tiles_roof(img, 0, 0, w - 1, 12, TILE_ROOF, seed=seed)
        plaster(img, 0, 14, w - 1, h - 1, wall, seed=seed)
        rect(img, 0, 14, w - 1, 16, WHITE_PAINT.base)
        hline(img, 0, w - 1, 17, OUT)
        cy = h - 66
        bw = min(w - 56, 60)
        bh = min(28, cy - 32)
        wooden_balcony(img, (w - bw) // 2, cy - bh - 6, bw, bh, WOOD)
        for x in (6, w - 26):
            lit_window(img, emit, x, cy - bh - 6, 20, bh, rng.random() < 0.5, seed + x, WHITE_PAINT)
        rect(img, 0, cy, w - 1, cy + 2, WHITE_PAINT.base)
        hline(img, 0, w - 1, cy + 3, OUT)
        door(img, w // 2 - 18, h - 58, 36, 54, WOOD_DARK, arch=True)
        for x in (10, w - 34):
            lit_window(img, emit, x, h - 52, 24, 30, rng.random() < 0.35, seed + 3 * x, WHITE_PAINT, panes=4)
            iron_balcony(img, x, h - 30, 24)
        # Farol colonial encendido
        fx = w // 2 - 28
        rect(img, fx, h - 66, fx + 4, h - 58, IRON.base)
        rect(emit, fx + 1, h - 65, fx + 3, h - 60, WARM_HL)
        frame(img, fx - 1, h - 67, fx + 5, h - 57, OUT)
        return outline(img)
    top = 8
    plaster(img, 0, top, w - 1, h - 1, wall, seed=seed)
    rect(img, 0, 0, w - 1, top - 1, DARK_CONCRETE.base)
    hline(img, 0, w - 1, top, OUT)
    if h >= 116:
        n = max(1, (w - 8) // 34)
        for k in range(n):
            wx = 8 + k * ((w - 16) // n) + 2
            lit_window(img, emit, wx, top + 12, 22, 24, rng.random() < 0.5, seed + k, WHITE_PAINT)
        sy = top + 46
    else:
        sy = top + 10
    rect(img, 0, sy - 4, w - 1, sy - 2, WHITE_PAINT.base)
    hline(img, 0, w - 1, sy - 1, OUT)
    if sign_txt:
        tw, _ = text_size(sign_txt)
        sw = tw + 10
        sign(img, (w - sw) // 2, sy + 2, sw, 13, sign_txt, sign_r, sign_fg)
    gy = sy + 20
    if kind == "panaderia":
        # Panadería ya abierta: luz cálida y canastas de marraqueta
        awning(img, 4, gy - 2, w - 8, 6, rgb("e8a040"), rgb("f6efe4"), stripe=8)
        rect(img, 8, gy + 8, w - 9, h - 5, OUT)
        rect(emit, 9, gy + 9, w - 10, h - 6, rgb("f8c070"))
        rect(emit, 9, gy + 9, w - 10, gy + 12, rgb("ffe0a0"))
        for k in range(3):
            bx = 14 + k * ((w - 30) // 3)
            rect(emit, bx, h - 18, bx + 16, h - 11, rgb("a8682e"))
            for j in range(4):
                rect(emit, bx + 1 + j * 4, h - 21, bx + 3 + j * 4, h - 19, rgb("e8b060"))
                px(emit, bx + 1 + j * 4, h - 21, rgb("ffe0a0"))
        # panadera detrás del mostrador (silueta)
        cx = w - 30
        rect(emit, cx, h - 34, cx + 7, h - 22, rgb("5a3a3a"))
        rect(emit, cx + 1, h - 40, cx + 6, h - 35, rgb("6a4a3a"))
        rect(emit, cx, h - 42, cx + 7, h - 40, rgb("f4f0e6"))
    elif kind == "farmacia":
        rect(img, 8, gy + 4, w - 9, h - 5, GLASS_DARK.base)
        rect(emit, 9, gy + 5, w - 10, h - 6, rgb("bfe8d0"))
        rect(emit, 9, gy + 5, w - 10, gy + 8, rgb("e8fff0"))
        for x in range(14, w - 14, 7):
            rect(emit, x, gy + 12, x + 4, gy + 15, rgb("ffffff"))
            rect(emit, x, gy + 20, x + 4, gy + 23, rgb("f0a0a0"))
        frame(img, 7, gy + 3, w - 8, h - 4, OUT)
        # Cruz verde encendida
        cx, cy = w - 12, sy + 8
        rect(img, cx - 6, cy - 6, cx + 6, cy + 6, OUT)
        rect(emit, cx - 1, cy - 5, cx + 1, cy + 5, rgb("6aff8a"))
        rect(emit, cx - 5, cy - 1, cx + 5, cy + 1, rgb("6aff8a"))
        px(emit, cx, cy, rgb("e0ffe8"))
    else:
        rolling_shutter(img, 8, gy, w // 2 - 8, h - gy - 4, open_frac=0.0)
        rolling_shutter(img, w // 2 + 4, gy, w // 2 - 12, h - gy - 4, open_frac=0.0)
        # grafiti/afiche pegado en la persiana
        if rng.random() < 0.6:
            ax = rng.randint(12, max(12, w // 2 - 20))
            rect(img, ax, gy + 10, ax + 8, gy + 20, rgb("f0e8c8"))
            hline(img, ax + 1, ax + 7, gy + 12, RED.base)
            hline(img, ax + 1, ax + 6, gy + 15, rgb("5a5a5a"))
    rect(img, 0, h - 3, w - 1, h - 1, STONE.shadow)
    return outline(img)


def facade_edificio(w, h, seed, emit):
    """Edificio de departamentos de 5 pisos con balcones y antena."""
    rng = random.Random(seed)
    img = new(w, h)
    wall = ramp("e0d4c4", "c8b8a4", "a4927e", "76644e")
    plaster(img, 0, 10, w - 1, h - 1, wall, seed=seed, stains=0.03)
    rect(img, 0, 6, w - 1, 10, DARK_CONCRETE.base)
    hline(img, 0, w - 1, 10, OUT)
    for k in range(3):
        vline(img, 20 + k * 30, 0, 6, IRON.base)
    hline(img, 18, 82, 2, IRON.base)
    fl = 0
    for y in range(18, h - 40, 30):
        for x in range(8, w - 20, 36):
            lit_window(img, emit, x, y, 26, 18, rng.random() < 0.4, seed + x * 3 + y, WHITE_PAINT)
            iron_balcony(img, x, y + 10, 26)
        rect(img, 0, y + 25, w - 1, y + 25, wall.shadow)
        fl += 1
    gy = h - 36
    rect(img, 0, gy - 2, w - 1, gy, DARK_CONCRETE.base)
    hline(img, 0, w - 1, gy + 1, OUT)
    door(img, w // 2 - 14, gy + 4, 28, 32, ramp("c8ccd2", "a8acb4", "8a8e96", "5e626a"), glass_top=True)
    rect(emit, w // 2 - 11, gy + 6, w // 2 + 10, gy + 9, rgb("f8e0a0"))
    rolling_shutter(img, 8, gy + 6, w // 2 - 30, 28, open_frac=0.0)
    rolling_shutter(img, w // 2 + 22, gy + 6, w // 2 - 30, 28, open_frac=0.0)
    return outline(img)


def street_lamp(img, emit, x, base_y, h=96, pole_h=124):
    """Poste de alumbrado con lámpara de sodio aún encendida; arriba sujeta el cableado."""
    top = base_y - h
    ptop = base_y - pole_h
    rect(img, x, ptop, x + 2, base_y, IRON.base)
    vline(img, x, ptop, base_y, IRON.hl)
    hline(img, x - 3, x + 5, ptop + 2, IRON.shadow)
    px(img, x - 3, ptop + 1, rgb("c8c0b0"))
    px(img, x + 5, ptop + 1, rgb("c8c0b0"))
    rect(img, x - 1, base_y - 6, x + 3, base_y, IRON.shadow)
    hline(img, x + 2, x + 14, top + 2, IRON.base)
    px(img, x + 3, top + 3, IRON.base)
    rect(img, x + 11, top, x + 18, top + 3, IRON.shadow)
    frame(img, x + 10, top - 1, x + 19, top + 4, OUT)
    rect(emit, x + 11, top + 4, x + 18, top + 5, rgb("ffc860"))
    hline(emit, x + 12, x + 17, top + 6, rgb("ffe8a0"))


def fuga_casas():
    """Fila de 1280 px de fachadas paceñas en penumbra del alba (repetible, fondo transparente)."""
    W, H = 1280, 176
    img = new(W, H)
    emit = new(W, H)
    cream_y = ramp("f4e4a8", "e4cc80", "beaa60", "86763e")
    salmon = ramp("f0b8a0", "dc9880", "b47662", "7c5040")
    lilac = ramp("d8c8e4", "bca8d0", "9a86ae", "6a5a7c")
    celeste = ramp("b8dcec", "94c4dc", "72a2bc", "4c7088")
    green_p = ramp("c8e0b0", "a8c890", "84a46c", "5a744a")
    # Alturas variadas: las casas bajas y los pasajes dejan ver la ladera y el Illimani detrás
    plan = [
        ("ladrillo", 112, 140, 1), ("gap", 22, 0, 0),
        ("pintada", 100, 98, 2, cream_y, "ABARROTES", ramp("2a6ab0", "1e5090", "163c6c", "0e2848"), rgb("fff6d0"), "tienda"),
        ("colonial", 132, 130, 3, COLONIAL_BLUE),
        ("pintada", 108, 100, 4, salmon, "PANADERÍA", ramp("f0d8a8", "e0c08a", "b89a68", "806a44"), rgb("6a2a14"), "panaderia"),
        ("edificio", 124, 164, 5), ("gap", 26, 0, 0),
        ("ladrillo", 96, 112, 6),
        ("pintada", 112, 100, 7, lilac, "FARMACIA", ramp("4ab06a", "2a9050", "1e6e3a", "124a26"), rgb("f6fff0"), "farmacia"),
        ("pintada", 92, 124, 8, celeste, "LUBRICANTES", ramp("f0a030", "d88218", "a46010", "6a3e0a"), rgb("2a1a10"), "tienda"),
        ("ladrillo", 124, 148, 9), ("gap", 18, 0, 0),
        ("colonial", 120, 126, 10, green_p),
    ]
    used = sum(item[1] for item in plan)
    plan.append(("pintada", W - used, 96, 11, PINK, "FOTOCOPIAS", ramp("3a3a8a", "2a2a70", "1e1e52", "121236"), rgb("f0f0ff"), "tienda"))
    x = 0
    for item in plan:
        kind, w, h = item[0], item[1], item[2]
        e = new(w, max(1, h))
        if kind == "gap":
            x += w
            continue
        if kind == "ladrillo":
            f = facade_ladrillo(w, h, item[3], e)
        elif kind == "colonial":
            f = facade_pintada(w, h, item[4], item[3], e, kind="colonial")
        elif kind == "edificio":
            f = facade_edificio(w, h, item[3], e)
        else:
            f = facade_pintada(w, h, item[4], item[3], e, item[5], item[6], item[7], item[8])
        paste(img, f, x, H - h)
        paste(emit, e, x, H - h)
        x += w
    # Penumbra fría + primera luz rosada en los remates
    grade(img, (0.56, 0.58, 0.78), (10, 6, 24))
    top_light(img, depth=26, color=rgb("ffb08a"), strength=0.6)
    # Postes de luz con lámparas de sodio todavía encendidas, y su halo sobre las fachadas
    lamps = (70, 390, 700, 1010)
    for lx in lamps:
        glow(img, lx + 15, H - 92, 46, 60, rgb("f0a858"), 0.55, bands=6, wrap=True)
    for lx in lamps:
        street_lamp(img, emit, lx, H - 1, 96)
    # Luces encendidas (sin penumbra) y su brillo alrededor
    p, pe = img.load(), emit.load()
    for y in range(H):
        for x in range(W):
            if pe[x, y][3]:
                p[x, y] = pe[x, y]
    # Cableado eléctrico entre postes (catenarias, empalma a 1280)
    poles = sorted(lamps)
    for i, a in enumerate(poles):
        b = poles[(i + 1) % len(poles)] + (W if i == len(poles) - 1 else 0)
        for k, (y0, sag) in enumerate(((H - 123, 12), (H - 121, 16))):
            for xx in range(a + 1, b + 1):
                t = (xx - a) / (b - a)
                yy = int(y0 + sag * 4 * t * (1 - t))
                px(img, xx % W, yy, rgb("2a2234"))
    return img


def radio_comunitaria():
    """Fachada 3/4 de la radio comunitaria del barrio: antena, letrero y luz «AL AIRE»."""
    W, H = 256, 176
    img = new(W, H)
    emit = new(W, H)
    top = 46          # remate de la azotea
    gf = 96           # inicio de la planta baja
    wall = ramp("f2e2b8", "e0c890", "b8a06c", "807048")
    # Antena reticulada sobre la azotea, con tensores y baliza roja
    ax = 200
    for y in range(5, top):
        half = 1 + (y - 5) // 12
        px(img, ax - half, y, IRON.base)
        px(img, ax + half + 1, y, IRON.shadow)
        if (y - 5) % 6 == 0:
            hline(img, ax - half, ax + half + 1, y, IRON.base)
        else:
            k = (y - 5) % 6
            px(img, ax - half + round(k * (2 * half + 1) / 6), y, IRON.hl)
    for i in range(0, 40):
        px(img, ax - 1 - i, 12 + int(i * 0.85), rgb("6a6670"))
        px(img, ax + 2 + i, 12 + int(i * 0.85), rgb("6a6670"))
    hline(img, ax - 4, ax + 5, 18, IRON.shadow)
    rect(img, ax - 6, 20, ax - 4, 26, METAL.base)      # antena de panel
    rect(img, ax + 5, 28, ax + 7, 34, METAL.base)
    rect(emit, ax - 1, 1, ax + 2, 4, rgb("ff4a3a"))
    px(emit, ax, 1, rgb("ffb0a0"))
    # Cuarto de azotea de ladrillo con tanque
    bricks(img, 10, top - 20, 86, top - 1, BRICK, seed=91)
    hline(img, 10, 86, top - 21, OUT)
    lit_window(img, emit, 26, top - 16, 22, 12, True, 4, CONCRETE)
    water_tank(img, 64, top - 36)
    # Cuerpo de dos pisos
    plaster(img, 0, top, W - 1, H - 1, wall, seed=92)
    rect(img, 0, top, W - 1, top + 3, WHITE_PAINT.base)
    hline(img, 0, W - 1, top, WHITE_PAINT.hl)
    hline(img, 0, W - 1, top + 4, OUT)
    # Letrero grande en el piso alto
    sr = ramp("3a5aa8", "24408a", "1a2e66", "101e44")
    bevel(img, 12, top + 10, W - 13, top + 40, sr)
    frame(img, 14, top + 12, W - 15, top + 38, rgb("f2c43a"))
    t1 = "RADIO COMUNITARIA"
    tw, _ = text_size(t1)
    text(img, (W - tw) // 2, top + 16, t1, rgb("fff2c8"))
    t2 = "SAN PEDRO · 98.5 FM"
    tw2, _ = text_size(t2)
    text(img, (W - tw2) // 2, top + 28, t2, rgb("f2c43a"))
    for side in (-1, 1):
        cx = W // 2 + side * (max(tw, tw2) // 2 + 8)
        cy = top + 25
        for r in (3, 6, 9):
            for dy in range(-r, r + 1):
                if abs(dy) <= r * 0.75:
                    px(img, cx + side * round(math.sqrt(r * r - dy * dy)), cy + dy, rgb("f2c43a"))
    rect(img, 0, gf - 4, W - 1, gf - 2, WHITE_PAINT.base)
    hline(img, 0, W - 1, gf - 1, OUT)
    # Planta baja: ventana de la cabina con el locutor, luz «AL AIRE», puerta y pizarra
    lit_window(img, emit, 14, gf + 18, 68, 36, True, 9, WHITE_PAINT, panes=2)
    rect(emit, 22, gf + 36, 35, gf + 51, rgb("5a3a3a"))      # silueta del locutor
    rect(emit, 24, gf + 28, 33, gf + 36, rgb("5a3a3a"))
    rect(emit, 23, gf + 27, 34, gf + 28, rgb("2e2222"))      # audífonos
    rect(emit, 40, gf + 40, 42, gf + 50, rgb("4a4a52"))      # micrófono
    rect(emit, 39, gf + 36, 43, gf + 40, rgb("6a6a72"))
    rect(emit, 54, gf + 44, 76, gf + 51, rgb("e8e0d0"))      # papeles en la mesa
    bevel(img, 18, gf + 4, 78, gf + 14, ramp("3a2a2a", "2a1e1e", "1e1414", "120a0a"))
    rect(emit, 20, gf + 6, 76, gf + 12, rgb("ff3a2a"))
    hline(emit, 20, 76, gf + 6, rgb("ff8a6a"))
    tw3, _ = text_size("AL AIRE")
    text(emit, 48 - tw3 // 2, gf + 6, "AL AIRE", rgb("fff4e8"))
    door(img, 104, gf + 12, 36, H - gf - 16, WOOD, glass_top=True)
    rect(emit, 106, gf + 14, 137, gf + 18, rgb("f8d890"))
    bevel(img, 158, gf + 10, 240, gf + 56, ramp("f4f0e6", "e4dcc8", "bcb4a0", "86806e"))
    for k, (line_txt, col) in enumerate((("LA VOZ", RED.base), ("DEL BARRIO", rgb("2a2a3a")), ("98.5 FM", rgb("24408a")))):
        tw4, _ = text_size(line_txt)
        text(img, 199 - tw4 // 2, gf + 15 + k * 13, line_txt, col)
    rect(img, 0, H - 4, W - 1, H - 1, STONE.shadow)
    hline(img, 0, W - 1, H - 4, STONE.hl)
    outline(img)
    dawn_prop(img, emit)
    return img


# =============================================================== maqueta de escala

def frame0(rel):
    """Primer frame de una hoja de vehículo de 2 frames horizontales."""
    sh = load(rel)
    return sh.crop((0, 0, sh.width // 2, sh.height))


LADERA_Y = 16  # posición recomendada de fuga_ladera en la escena (cielo y casas en y=0, calle en y=176)


def maqueta_fuga(cielo, ladera, casas, calle, cono_img, barrera_img, parada_img, radio_img):
    """Composición 640×360 para juzgar escala: capas + 131, vagoneta, taxi, PumaKatari y conos."""
    W, H = 640, 360
    m = cielo.copy()
    paste(m, ladera, 0, LADERA_Y)
    paste(m, casas, -300, 0)
    paste(m, radio_img, 360, 0)
    paste(m, calle, 0, 176)
    ground = 176
    # parada aliada en la acera superior con su minibús aliado detrás
    paste(m, parada_img, 300, ground + 18 - parada_img.height)

    def put(img, lane, x):
        paste(m, img, x, ground + WHEEL_Y[lane] - img.height + 1)

    put(frame0(VEH + "minibus_131.png"), 1, 250)
    put(frame0(VEH + "vagoneta_valdivia.png"), 1, 40)
    put(frame0(VEH + "vagoneta_valdivia.png"), 2, 10)
    for cx in (150, 172, 194):
        paste(m, cono_img, cx, ground + WHEEL_Y[0] - 24)
    paste(m, barrera_img, 214, ground + WHEEL_Y[0] - 36)
    put(frame0(VEH + "taxi_blanco_izq.png"), 0, 470)
    put(frame0(VEH + "pumakatari_izq.png"), 2, 430)
    return m


# =============================================================== ILUSTRACIONES · personajes a gran escala

def char_frame(name, row, col=0):
    """Frame 32×48 de una hoja del elenco (fila 4 de frente, fila 6 de lado mirando a la derecha)."""
    sh = load(CHARS + name + "_32x48.png")
    return sh.crop((col * 32, row * 48, col * 32 + 32, row * 48 + 48))


def dark(c):
    return c[3] > 0 and c[0] + c[1] + c[2] < 90


def skin_of(fr):
    """Tono de piel dominante de la cara (para manos dibujadas a mano)."""
    from collections import Counter
    cnt = Counter()
    for y in range(8, 17):
        for x in range(9, 23):
            c = fr.getpixel((x, y))
            if c[3] and c[0] > 150 and c[0] > c[2] + 50 and c[1] > 100:
                cnt[c] += 1
    return cnt.most_common(1)[0][0] if cnt else rgb("d0966a")


POLICE_GREEN = rgb("4e6838")


def policia_frame(row, col=0):
    """Policía de patrulla: usa el sprite del elenco si ya existe; si no, el de tránsito sin la banda blanca."""
    if exists(CHARS + "policia_patrulla_32x48.png"):
        return char_frame("policia_patrulla", row, col)
    fr = char_frame("policia_transito", row, col)
    p = fr.load()
    for y in range(17, 48):
        for x in range(32):
            c = p[x, y]
            if c[3] and c[0] > 185 and c[1] > 180 and c[2] > 165 and abs(c[0] - c[2]) < 40:
                p[x, y] = POLICE_GREEN
    return fr


def pad(fr, top=16, side=4):
    out = new(fr.width + side * 2, fr.height + top)
    paste(out, fr, side, top)
    return out


def raise_arm(fr, side=1, item="paper", skin=None, sleeve=None):
    """Personaje de frente levantando un brazo (con escritura en la mano o saludando).

    side=1 brazo derecho de la imagen, -1 izquierdo. Devuelve un lienzo 40×64.
    """
    skin = skin or skin_of(fr)
    sleeve = sleeve or fr.getpixel((25 if side > 0 else 6, 22))
    if dark(sleeve):
        sleeve = fr.getpixel((25 if side > 0 else 6, 20))
    img = pad(fr)
    p = img.load()
    for y in range(16 + 17, 16 + 34):
        for x in (range(4 + 23, 40) if side > 0 else range(0, 4 + 9)):
            p[x, y] = (0, 0, 0, 0)
    ax = 4 + (23 if side > 0 else 5)
    rect(img, ax, 16 + 6, ax + 3, 16 + 22, sleeve)
    vline(img, ax + (3 if side > 0 else 0), 16 + 6, 16 + 22, darker(sleeve, 0.75))
    rect(img, ax, 16 + 2, ax + 3, 16 + 5, skin)
    px(img, ax + (0 if side > 0 else 3), 16 + 1, skin)
    if item == "paper":
        x0 = ax - 3
        rect(img, x0, 4, x0 + 9, 16 + 3, rgb("f4eedc"))
        hline(img, x0, x0 + 9, 4, rgb("fffaf0"))
        for k, yy in enumerate(range(7, 17, 2)):
            hline(img, x0 + 2, x0 + 7 - (k % 2) * 2, yy, rgb("9a9488"))
        ellipse_fill(img, x0 + 6, 16 + 1, 1.5, 1.5, RED.base)
        rect(img, ax, 16 + 2, ax + 3, 16 + 4, skin)
    return outline(img)


def clap(fr, skin=None):
    """De frente aplaudiendo: antebrazos hacia el pecho y manos juntas."""
    skin = skin or skin_of(fr)
    sl = fr.getpixel((6, 22))
    sr = fr.getpixel((25, 22))
    img = pad(fr)
    p = img.load()
    for y in range(16 + 25, 16 + 34):
        for x in list(range(0, 4 + 9)) + list(range(4 + 23, 40)):
            p[x, y] = (0, 0, 0, 0)
    for t in range(0, 8):
        y = 16 + 25 - t // 3
        rect(img, 4 + 6 + t, y - 1, 4 + 8 + t, y + 1, sl)
        rect(img, 4 + 23 - t, y - 1, 4 + 25 - t, y + 1, sr)
    rect(img, 4 + 14, 16 + 20, 4 + 17, 16 + 24, skin)
    vline(img, 4 + 16, 16 + 20, 16 + 24, darker(skin, 0.8))
    outline(img)
    for (x, y) in ((4 + 11, 16 + 17), (4 + 20, 16 + 17)):
        px(img, x, y, rgb("fff4d8"))
        px(img, x + (-1 if x < 20 else 1), y - 1, rgb("fff4d8"))
    return img


def relight(fr, mult=(0.86, 0.84, 0.96), add=(6, 2, 16), rim=rgb("ffc89a"), rim_side=-1, rim_t=0.55, top_t=0.35):
    """Re-ilumina un sprite para el amanecer: penumbra fría + borde de luz cálida del lado del sol."""
    src = fr.copy()
    s = src.load()
    p = fr.load()
    W, H = fr.size

    def clear(x, y):
        return not (0 <= x < W and 0 <= y < H) or s[x, y][3] == 0

    def edge_at(x, y, dx, dy):
        nx, ny = x + dx, y + dy
        if clear(nx, ny):
            return True
        return dark(s[nx, ny]) and clear(nx + dx, ny + dy)

    for y in range(H):
        for x in range(W):
            c = s[x, y]
            if c[3] == 0 or dark(c):
                continue
            g = (min(255, int(c[0] * mult[0] + add[0])), min(255, int(c[1] * mult[1] + add[1])),
                 min(255, int(c[2] * mult[2] + add[2])), c[3])
            if edge_at(x, y, rim_side, 0):
                lit = (min(255, int(c[0] * 1.25 + 30)), min(255, int(c[1] * 1.1 + 18)), min(255, int(c[2] * 0.95 + 6)), 255)
                g = mix(g, mix(lit, rim, 0.4), rim_t)
            elif edge_at(x, y, 0, -1):
                lit = (min(255, int(c[0] * 1.2 + 20)), min(255, int(c[1] * 1.08 + 12)), min(255, int(c[2] * 0.95)), 255)
                g = mix(g, lit, top_t)
            p[x, y] = g[:3] + (c[3],)
    return fr


def figure(img, fr, x, feet_y, k=3, shadow=True, flip_x=False, **light):
    """Pega un personaje ampliado ×k con los pies en feet_y; x = centro horizontal."""
    if flip_x:
        fr = flip(fr)
        if "rim_side" not in light:
            light["rim_side"] = -1
    fr = relight(fr.copy(), **light)
    bb = fr.getbbox()
    big = scale(fr, k)
    cx = (bb[0] + bb[2]) / 2 * k
    if shadow:
        shadow_ellipse(img, x + k, feet_y - 1, (bb[2] - bb[0]) * k * 0.45, k * 1.6, 100)
    paste(img, big, x - cx, feet_y - bb[3] * k)


# =============================================================== ILUSTRACIONES · utilería

def patrulla_lateral():
    """Patrulla verde y blanca «POLICÍA» de lado (mirando a la derecha), con barra de luces."""
    if exists(VEH + "patrulla_policia.png"):
        return frame0(VEH + "patrulla_policia.png")
    import build_city_vehicles as bcv
    white = ramp("fafaf6", "e6e6e0", "c2c2ba", "86867e")
    green = ramp("5aa06a", "2f7a4a", "245e3a", "183e26")
    img = bcv.suv(white, bcv.GLASS_V, wheel_frame=0)
    p = img.load()
    mapping = {white.hl: green.hl, white.base: green.base, white.shadow: green.shadow, white.dark: green.dark}
    for y in range(28, 41):
        for x in range(img.width):
            if p[x, y] in mapping:
                p[x, y] = mapping[p[x, y]]
    hline(img, 4, 117, 28, green.hl)
    tw, _ = text_size("POLICÍA")
    text(img, 62 - tw // 2, 31, "POLICÍA", rgb("fbfaf2"))
    rect(img, 34, 3, 45, 6, rgb("e8402e"))
    rect(img, 46, 3, 57, 6, rgb("3a6ae8"))
    hline(img, 34, 45, 3, rgb("ff9a80"))
    hline(img, 46, 57, 3, rgb("90b4ff"))
    frame(img, 33, 2, 58, 7, OUT)
    return img


def ground_texture(img, x0, y0, x1, y1, base, lite, darkc, seed=1, density=0.12):
    rect(img, x0, y0, x1, y1, base)
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            n = hash01(x, y, seed)
            if n < density * 0.5:
                px(img, x, y, darkc)
            elif n > 1 - density * 0.5:
                px(img, x, y, lite)


def barbed_wire(img, x0, x1, y):
    for x in range(x0, x1 + 1):
        t = (x - x0) % 10
        yy = y - int(3 * math.sin(t / 10 * math.pi))
        px(img, x, yy, rgb("8a8a92"))
        if t in (2, 7):
            px(img, x, yy - 1, rgb("b0b0b8"))
            px(img, x, yy + 1, rgb("5a5a62"))


def porton_purapura(w, h, seed=5, poster=True):
    """Muro de Pura Pura con el portón enrejado y el letrero de Inversiones Valdivia (pintado de día)."""
    img = new(w, h)
    emit = new(w, h)
    wall = ramp("d8d0c4", "bcb2a4", "968c7e", "6a6256")
    top = 30
    plaster(img, 0, top, w - 1, h - 1, wall, seed=seed, stains=0.05)
    rect(img, 0, top - 4, w - 1, top - 1, CONCRETE.shadow)
    hline(img, 0, w - 1, top - 4, CONCRETE.hl)
    hline(img, 0, w - 1, top, OUT)
    for x in range(0, w, 40):
        vline(img, x, top - 14, top - 4, IRON.base)
    barbed_wire(img, 0, w - 1, top - 8)
    barbed_wire(img, 0, w - 1, top - 13)
    gx0, gx1 = w // 2 - 72, w // 2 + 72
    # Patio interior visto entre la reja: galpón en sombra y reflector encendido
    rect(img, gx0, top - 6, gx1, h - 1, rgb("8a8ea8"))
    for x in range(gx0, gx1 + 1):
        c = (TIN.hl, TIN.base, TIN.shadow, TIN.base)[x % 4]
        vline(img, x, top + 14, h - 26, darker(c, 0.62))
    hline(img, gx0, gx1, top + 13, OUT)
    rect(img, gx0 + 44, h - 60, gx1 - 44, h - 26, rgb("2a2a34"))
    rect(img, gx0, h - 26, gx1, h - 1, rgb("7a7468"))
    vline(img, gx1 - 22, top - 4, h - 26, IRON.base)
    rect(img, gx1 - 28, top - 6, gx1 - 16, top - 1, IRON.shadow)
    rect(emit, gx1 - 27, top - 1, gx1 - 17, top, rgb("fff0c0"))
    # Pilares de hormigón
    for x0 in list(range(0, gx0 - 30, 96)) + list(range(gx1 + 110, w, 96)) + [gx0 - 14, gx1 + 1]:
        bevel(img, x0, top - 12, x0 + 12, h - 1, CONCRETE)
        rect(img, x0 - 1, top - 15, x0 + 13, top - 12, CONCRETE.hl)
    # Reja corrediza: barrotes con puntas, travesaños y diagonal
    for x in range(gx0 + 2, gx1, 6):
        rect(img, x, top - 8, x + 1, h - 3, IRON.base)
        vline(img, x, top - 8, h - 3, IRON.hl)
        px(img, x, top - 9, IRON.hl)
        px(img, x + 1, top - 10, IRON.base)
    for y in (top + 2, h // 2 + 10, h - 10):
        rect(img, gx0, y, gx1, y + 2, IRON.base)
        hline(img, gx0, gx1, y, IRON.hl)
    for t in range(0, gx1 - gx0):
        yy = h - 10 - int(t * (h - 10 - top - 2) / (gx1 - gx0))
        rect(img, gx0 + t, yy, gx0 + t, yy + 1, IRON.base)
    vline(img, w // 2, top - 8, h - 3, OUT)
    for k in range(9):
        px(img, w // 2 - 4 + k, h // 2 + 6 + (k % 2), SILVER.base)
    rect(img, w // 2 - 2, h // 2 + 8, w // 2 + 2, h // 2 + 13, YELLOW.shadow)
    px(img, w // 2 - 1, h // 2 + 8, YELLOW.hl)
    # Letrero de la empresa sobre el portón
    sg = ramp("4a4e5a", "2e323c", "22252c", "16181c")
    bevel(img, w // 2 - 66, 0, w // 2 + 65, 20, sg)
    t1 = "INVERSIONES VALDIVIA S.A."
    tw, _ = text_size(t1)
    text(img, w // 2 - tw // 2, 3, t1, rgb("e8d8a8"))
    hline(img, w // 2 - 50, w // 2 + 50, 11, rgb("8a7a50"))
    t2 = "DEPÓSITO PURA PURA"
    tw2, _ = text_size(t2)
    text(img, w // 2 - tw2 // 2, 13, t2, rgb("c8c0b0"))
    for x in (w // 2 - 60, w // 2 + 58):
        vline(img, x, 21, top - 9, IRON.base)
    if poster:
        bx = gx0 - 70
        bevel(img, bx, top + 20, bx + 44, top + 60, ramp("fff8e8", "f2ead6", "d0c6ae", "968c74"))
        text(img, bx + 4, top + 23, "REMATE", RED.base)
        for k in range(4):
            hline(img, bx + 4, bx + 38 - (k % 2) * 8, top + 34 + k * 4, rgb("8a8478"))
        rect(img, bx + 4, top + 52, bx + 22, top + 54, RED.shadow)
    return outline(img), emit


def carpeta_roja(w=168, h=92):
    """Carpeta Roja abierta: contratos adulterados marcados en rojo, foto y clip."""
    img = new(w, h)
    red = ramp("e0584a", "b8342c", "8a2420", "5a1614")
    poly(img, [(8, 4), (w - 9, 4), (w - 1, h - 6), (0, h - 6)], red.base)
    poly(img, [(8, 4), (w - 9, 4), (w - 8, 7), (7, 7)], red.hl)
    rect(img, 0, h - 6, w - 1, h - 4, red.dark)
    paper = rgb("f6f0e2")
    paper_sh = rgb("d8d0bc")
    poly(img, [(14, 8), (w // 2 - 2, 8), (w // 2 - 2, h - 10), (8, h - 10)], paper)
    poly(img, [(w // 2 + 2, 8), (w - 15, 8), (w - 9, h - 10), (w // 2 + 2, h - 10)], paper)
    vline(img, w // 2 - 1, 8, h - 10, paper_sh)
    vline(img, w // 2, 6, h - 8, red.dark)
    vline(img, w // 2 + 1, 8, h - 10, paper_sh)
    # Página izquierda: CONTRATO con la cifra adulterada encerrada en rojo y firma
    text(img, 20, 12, "CONTRATO", rgb("2a2430"))
    for k in range(8):
        y = 24 + k * 6
        hline(img, 18 - k // 3, w // 2 - 8 - (k % 3) * 6, y, rgb("8e8878"))
    rect(img, 30, 41, 56, 42, RED.base)
    for a in range(0, 360, 4):
        px(img, 43 + int(18 * math.cos(math.radians(a))), 42 + int(5 * math.sin(math.radians(a))), RED.base)
    for t in range(22):
        px(img, 20 + t, 72 - int(3 * math.sin(t / 2.5)), rgb("2a3a8a"))
    # Página derecha: escritura con foto engrapada y sello «FALSO»
    rect(img, w // 2 + 8, 12, w // 2 + 32, 30, rgb("b8b0a0"))
    rect(img, w // 2 + 10, 14, w // 2 + 30, 28, rgb("8a9aa8"))
    rect(img, w // 2 + 16, 18, w // 2 + 23, 28, rgb("5a5048"))
    rect(img, w // 2 + 26, 9, w // 2 + 28, 16, SILVER.base)
    for k in range(3):
        hline(img, w // 2 + 38, w - 24, 14 + k * 6, rgb("8e8878"))
    for k in range(4):
        hline(img, w // 2 + 8, w - 18 - (k % 2) * 8, 38 + k * 6, rgb("8e8878"))
    sx, sy = w // 2 + 14, 62
    frame(img, sx, sy, sx + 42, sy + 12, RED.base)
    frame(img, sx + 1, sy + 1, sx + 41, sy + 11, RED.shadow)
    tw, _ = text_size("FALSO")
    text(img, sx + 21 - tw // 2, sy + 3, "FALSO", RED.base)
    rect(img, w - 14, 18, w - 6, 28, YELLOW.base)
    hline(img, w - 14, w - 6, 18, YELLOW.hl)
    return outline(img)


def sky_scene(img, stops, horizon, sun=None, stars=40, seed=1):
    gradient(img, 0, 0, img.width - 1, horizon, stops, bands=28)
    rect(img, 0, horizon + 1, img.width - 1, img.height - 1, stops[-1][1])
    if sun:
        glow(img, sun[0], sun[1], sun[2], sun[3], rgb("fff0b8"), 0.85, bands=8)
    rng = random.Random(seed)
    for _ in range(stars):
        x, y = rng.randint(0, img.width - 1), rng.randint(0, int(horizon * 0.3))
        px(img, x, y, mix(img.getpixel((x, y)), rgb("fff4e0"), rng.uniform(0.3, 0.8)))


def light_pool(img, cx, cy, rx, ry, color, strength):
    glow(img, cx, cy, rx, ry, color, strength, bands=6)


# =============================================================== ILUSTRACIONES · cuadros de los finales



TEXTBOX_Y = 290   # por debajo va la caja de texto del juego


def patrulla_img(left=False):
    """Patrulla de lado; versión izquierda sin espejar los letreros."""
    if exists(VEH + "patrulla_policia.png"):
        return frame0(VEH + ("patrulla_policia_izq.png" if left else "patrulla_policia.png"))
    img = patrulla_lateral()
    if not left:
        return img
    img = flip(img)
    # rehacer el rótulo legible
    p = img.load()
    for y in range(30, 39):
        for x in range(img.width):
            if p[x, y][:3] == (251, 250, 242):
                p[x, y] = rgb("2f7a4a")
    tw, _ = text_size("POLICÍA")
    text(img, img.width - 62 - tw // 2, 31, "POLICÍA", rgb("fbfaf2"))
    return img


def siren_glow(img, x, y, k=2):
    """Destello rojo/azul de la barra de luces sobre el entorno."""
    glow(img, x - 6 * k, y, 70, 46, rgb("ff5a4a"), 0.45, bands=6)
    glow(img, x + 6 * k, y, 70, 46, rgb("5a8aff"), 0.45, bands=6)


def held_folder(img, x0, y0, w, h):
    """Carpeta Roja abierta sostenida por Samuel (plano subjetivo): manos en las esquinas inferiores."""
    folder = carpeta_roja(w, h)
    dawn_prop(folder, top=False)
    # canto de hojas bajo la carpeta (grosor)
    red = ramp("e0584a", "b8342c", "8a2420", "5a1614")
    under = new(w, h + 6)
    rect(under, 2, h - 8, w - 3, h + 2, rgb("e8e0cc"))
    for y in range(h - 7, h + 2, 2):
        hline(under, 3, w - 4, y, rgb("b8b0a0"))
    rect(under, 0, h + 1, w - 1, h + 4, red.dark)
    outline(under)
    paste(img, under, x0, y0)
    paste(img, folder, x0, y0)
    skin, skin_hl, skin_sh, nail = rgb("c88a5c"), rgb("e0a678"), rgb("9a6440"), rgb("eec0a4")
    sleeve, sleeve_hl = rgb("26283e"), rgb("3a3e5c")
    for side in (-1, 1):
        hand = new(64, 64)
        # canto de la palma que asoma por fuera de la tapa y puño de la chompa
        poly(hand, [(0, 64), (0, 40), (14, 30), (24, 40), (26, 64)], sleeve)
        hline(hand, 2, 22, 41, sleeve_hl)
        poly(hand, [(8, 36), (18, 14), (26, 12), (28, 32), (20, 42)], skin)
        # pulgar en diagonal sobre la hoja, apuntando hacia el lomo
        poly(hand, [(18, 30), (40, 10), (48, 12), (50, 18), (28, 38)], skin)
        poly(hand, [(41, 11), (47, 12), (49, 17), (44, 18)], nail)
        line(hand, 20, 34, 42, 16, skin_sh)
        line(hand, 19, 15, 25, 13, skin_hl)
        outline(hand)
        if side > 0:
            hand = flip(hand)
        hx = x0 - 14 if side < 0 else x0 + w - 50
        paste(img, hand, hx, y0 + h - 46)


def final_a_1():
    W, H = 640, 360
    img = new(W, H)
    sky_scene(img, SKY_DAWN, 150, sun=(70, 150, 300, 120), stars=30, seed=3)
    clouds(img, random.Random(5), 5, 30, 70, 0, W, rgb("f6b0a0"), rgb("b06a8e"), rgb("6a4a80"))
    illimani(img, 330, 150, 330, 116, SNOW_DAWN, seed=9, haze=rgb("c4809a"))
    paste(img, fuga_ladera(), 0, 58)
    # Muro y portón de Pura Pura
    wall, wemit = porton_purapura(W, 150, seed=12)
    ground = new(W, H)
    ground_texture(ground, 0, 246, W - 1, H - 1, rgb("a49888"), rgb("bcb0a0"), rgb("847868"), seed=4, density=0.2)
    for y in range(246, 250):
        hline(ground, 0, W - 1, y, rgb("6e6458") if y < 248 else rgb("8c8070"))
    layer = new(W, H)
    paste(layer, wall, 0, 96)
    layer.alpha_composite(ground)
    grade(layer, (0.66, 0.64, 0.82), (14, 8, 26))
    top_light(layer, depth=14, color=rgb("ffb08a"), strength=0.5, wrap=False)
    paste(layer, wemit, 0, 96)
    img.alpha_composite(layer)
    # primera luz rasante del sol sobre el muro (desde el este, a la izquierda)
    glow(img, 40, 190, 300, 110, rgb("ffb890"), 0.3, bands=6)
    # Vagoneta negra de Valdivia (fondo) y patrulla (derecha)
    vag = scale(dawn_prop(frame0(VEH + "vagoneta_valdivia.png"), top=True), 2)
    vx = 168
    shadow_ellipse(img, vx + 122, 266, 120, 7, 110)
    paste(img, vag, vx, 266 - vag.height + 2)
    pat = scale(dawn_prop(patrulla_img(left=True), top=True), 2)
    px0 = 470
    ptop = 282 - pat.height + 2
    shadow_ellipse(img, px0 + 122, 282, 120, 8, 110)
    siren_glow(img, px0 + 90, ptop + 8, 2)
    paste(img, pat, px0, ptop)
    # Personajes: un policía de frente; Valdivia de lado frente al policía que lo interviene
    figure(img, policia_frame(4), 312, 274, k=3)
    figure(img, char_frame("valdivia", 6), 392, 284, k=3)
    figure(img, policia_frame(6), 470, 288, k=3, flip_x=True)
    # Carpeta Roja abierta en primer plano
    held_folder(img, 14, 150, 212, 116)
    vignette(img, 0.5, inner=0.5)
    return img


def remate_poster(w=248, h=176):
    """Cartel de remate de Inversiones Valdivia pegado en el muro (pintado de día)."""
    img = new(w, h)
    paper = ramp("fffaf0", "f4ecd8", "d8ccb0", "a0957a")
    rect(img, 0, 0, w - 1, h - 1, paper.base)
    for _ in range(40):
        x, y = random.Random(_).randint(2, w - 3), random.Random(_ + 99).randint(2, h - 3)
        px(img, x, y, paper.shadow)
    frame(img, 4, 4, w - 5, h - 5, rgb("2a2430"))
    frame(img, 6, 6, w - 7, h - 7, rgb("2a2430"))

    def center(y, s, c, k=1):
        tw, _ = big_text_size(s, k)
        if k == 1:
            text(img, (w - tw) // 2, y, s, c)
        else:
            big_text(img, (w - tw) // 2, y, s, c, k)

    center(12, "INVERSIONES VALDIVIA S.A.", rgb("2a2430"))
    hline(img, 40, w - 41, 22, rgb("8a8478"))
    center(27, "AVISO DE", rgb("2a2430"))
    center(39, "REMATE", rgb("2a2430"), 3)
    center(66, "DOMINGO 07:00", RED.shadow, 2)
    center(86, "INMUEBLES DEL BARRIO", rgb("2a2430"))
    center(96, "DE SAN PEDRO", rgb("2a2430"))
    for k in range(6):
        hline(img, 24, w - 25 - (k % 3) * 18, 110 + k * 6, rgb("9a9488"))
    for t in range(26):
        px(img, w - 70 + t, h - 26 - int(3 * math.sin(t / 3)), rgb("2a3a8a"))
    hline(img, w - 74, w - 40, h - 20, rgb("6a6458"))
    # cinta adhesiva en las esquinas
    for cx, cy in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        for d in range(-7, 8):
            for e in range(-3, 4):
                xx = cx + d + (e if cx == 0 else -e) * (1 if cy == 0 else -1)
                yy = cy + d * (1 if (cx == 0) == (cy == 0) else -1) + e
                px(img, xx, yy, (236, 230, 200, 210))
    return img


def stamp(text_s, k=3, slope=-0.16, color=RED.base):
    """Sello oficial «SUSPENDIDO»: franja de papel con borde y letras rojas, inclinada por escalones
    de píxel (cizalla por columnas a 1× y luego ×k, para que las letras no se deformen)."""
    tw, _ = text_size(text_s)
    w, h = tw + 14, 17
    flat = new(w, h)
    rect(flat, 0, 0, w - 1, h - 1, rgb("f8f0e0"))
    for y in (1, h - 2):
        hline(flat, 1, w - 2, y, color)
    vline(flat, 1, 1, h - 2, color)
    vline(flat, w - 2, 1, h - 2, color)
    text(flat, 7, 5, text_s, color)
    for x in range(2, w - 2):
        if hash01(x, 3, 40) < 0.12:
            px(flat, x, 1, rgb("f8f0e0"))
    shift = int(abs(slope) * w) + 2
    out = new(w, h + shift)
    for x in range(w):
        dy = int(round((w - 1 - x) * abs(slope))) if slope < 0 else int(round(x * slope))
        paste(out, flat.crop((x, 0, x + 1, h)), x, dy)
    outline(out, rgb("6a2a24"))
    return scale(out, k)


def final_a_2():
    W, H = 640, 360
    img = new(W, H)
    sky_scene(img, SKY_DAWN, 120, sun=(40, 120, 260, 110), stars=10, seed=8)
    wall, wemit = porton_purapura(1040, 330, seed=21, poster=False)
    # primer plano del muro: recortamos el lado izquierdo del portón para que entren reja y pilar
    layer = new(W, H)
    paste(layer, wall, -150, 2)
    poster = remate_poster()
    paste(layer, poster, 196, 30)
    grade(layer, (0.7, 0.68, 0.84), (14, 8, 24))
    top_light(layer, depth=10, color=rgb("ffb08a"), strength=0.5, wrap=False)
    paste(layer, wemit, -150, 20)
    img.alpha_composite(layer)
    # luz rasante del amanecer cruzando el muro
    glow(img, 120, 150, 260, 120, rgb("ffb890"), 0.32, bands=6)
    st = stamp("SUSPENDIDO", 3, slope=-0.1)
    paste(img, st, 322 - st.width // 2, 152 - st.height // 2)
    # Vecinos con sus escrituras en alto
    cast = [
        ("senora", -1, 40, 352), ("abuelito_palomas", 1, 120, 362), ("vendedora", -1, 210, 348),
        ("obrero", 1, 300, 364), ("torrico", 1, 388, 350), ("cholita", -1, 474, 360),
        ("estudiante", 1, 556, 352), ("joven_chompa", -1, 630, 362),
    ]
    for name, side, x, feet in cast:
        fr = char_frame(name, 4)
        figure(img, raise_arm(fr, side), x, feet, k=3, shadow=False)
    vignette(img, 0.45, inner=0.55)
    return img


def sun_rays(img, origin, n=7, spread=0.9, color=rgb("ffd8a0"), strength=0.18, seed=2, y_max=None):
    """Haces de luz del sol bajo: bandas tramadas que salen del punto origin."""
    rng = random.Random(seed)
    ox, oy = origin
    angs = sorted(rng.uniform(-spread, spread) for _ in range(n))
    widths = [rng.uniform(0.025, 0.06) for _ in range(n)]
    p = img.load()
    W, H = img.size
    for y in range(H if y_max is None else y_max):
        for x in range(W):
            a = math.atan2(y - oy, x - ox)
            for ang, wd in zip(angs, widths):
                d = abs(a - ang)
                if d < wd:
                    t = (1 - d / wd) * strength * max(0.0, 1 - math.hypot(x - ox, y - oy) / (W * 1.1))
                    f = t * 4
                    k = int(f)
                    t = (k + (1 if dith(x, y, f - k) else 0)) / 4
                    c = p[x, y]
                    if c[3]:
                        p[x, y] = mix(c, color, t)[:3] + (c[3],)
                    break


def final_a_3():
    W, H = 640, 360
    img = new(W, H)
    sky_scene(img, SKY_DAWN, 176, sun=(60, 176, 320, 150), stars=12, seed=4)
    clouds(img, random.Random(12), 6, 26, 90, 0, W, rgb("ffc0a0"), rgb("c87890"), rgb("7a5088"))
    illimani(img, 236, 196, 420, 160, SNOW_DAWN, seed=7, haze=rgb("c4809a"))
    paste(img, fuga_ladera(), 0, 92)
    paste(img, fuga_ladera(), -320, 104)
    # Calle de tierra frente al depósito con acera de enfrente
    ground = new(W, H)
    rect(ground, 0, 218, W - 1, 226, rgb("9a92a0"))
    hline(ground, 0, W - 1, 218, rgb("bab2c0"))
    hline(ground, 0, W - 1, 226, OUT)
    ground_texture(ground, 0, 227, W - 1, H - 1, rgb("a89a88"), rgb("c0b2a0"), rgb("887a68"), seed=6, density=0.22)
    for x in range(0, W, 2):
        if hash01(x // 6, 3, 2) > 0.5:
            px(ground, x, 248 + int(3 * math.sin(x / 40)), rgb("948674"))
    grade(ground, (0.7, 0.66, 0.82), (14, 8, 24))
    img.alpha_composite(ground)
    # Muro de Pura Pura asomando a la izquierda (ya amaneció sobre la reja)
    wall, wemit = porton_purapura(420, 150, seed=33, poster=False)
    wl = new(W, H)
    paste(wl, wall.crop((0, 0, 140, 150)), -10, 76)
    bevel(wl, 124, 76 + 18, 136, 76 + 149, CONCRETE)
    rect(wl, 123, 76 + 15, 137, 76 + 18, CONCRETE.hl)
    frame(wl, 122, 76 + 14, 138, 76 + 150, OUT)
    grade(wl, (0.62, 0.6, 0.8), (12, 6, 24))
    top_light(wl, depth=10, color=rgb("ffb08a"), strength=0.5, wrap=False)
    img.alpha_composite(wl)
    # Patrolla esperando a la derecha
    pat = scale(dawn_prop(patrulla_img(left=True), top=True), 2)
    px0, pb = 452, 270
    shadow_ellipse(img, px0 + 122, pb, 120, 8, 110)
    siren_glow(img, px0 + 90, pb - pat.height + 10, 2)
    paste(img, pat, px0, pb - pat.height + 2)
    # Rayos de sol y viñeta sobre el escenario (antes de los personajes para no crear ruido de dithering sobre sus caras)
    sun_rays(img, (-30, 170), n=6, spread=0.32, strength=0.2, y_max=300)
    vignette(img, 0.42, inner=0.55)
    # Barrio al fondo aplaudiendo y con escrituras en alto (×2)
    back = [("cholita", "paper", -1, 20), ("obrero", "clap", 0, 62), ("saltenera", "paper", 1, 104),
            ("estudiante", "clap", 0, 146), ("anticuchera", "paper", -1, 188), ("lustrabotas", "clap", 0, 230),
            ("senora", "paper", 1, 272)]
    for i, (name, pose, side, x) in enumerate(back):
        fr = char_frame(name, 4)
        fr2 = raise_arm(fr, side) if pose == "paper" else clap(fr)
        figure(img, fr2, x + 4, 250 + (i % 2) * 4, k=2, mult=(0.8, 0.78, 0.94))
    # Padrino Torrico y Doña Julia en primer plano
    figure(img, clap(char_frame("torrico", 4)), 92, 292, k=3)
    figure(img, raise_arm(char_frame("vendedora", 4), 1, item=None), 186, 288, k=3)
    # Samuel camina con la frente en alto hacia el policía que lo espera junto a la patrulla
    sam = "samuel_noche" if exists(CHARS + "samuel_noche_32x48.png") else "samuel_villca"
    figure(img, char_frame(sam, 2, 1), 330, 284, k=3)
    figure(img, policia_frame(6), 446, 280, k=3, flip_x=True)
    return img


def foam_wall(img, x0, y0, x1, y1, base=rgb("3e3248"), hl=rgb("54465e"), sh=rgb("2a2032")):
    """Paneles de espuma acústica (caja de huevo) en la pared de la cabina."""
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            u, v = (x - x0) % 8, (y - y0) % 8
            q = ((x - x0) // 8 + (y - y0) // 8) % 2
            if q == 0:
                c = hl if u + v < 6 else (sh if u + v > 10 else base)
            else:
                c = sh if u + v < 5 else (hl if u + v > 11 else base)
            px(img, x, y, c)
    for x in range(x0, x1 + 1, 48):
        vline(img, x, y0, y1, rgb("1e1624"))
    for y in range(y0, y1 + 1, 48):
        hline(img, x0, x1, y, rgb("1e1624"))


def paper_sheet(img, x, y, w, h, title=None, stamp_txt=None, seed=0, tilt=0):
    """Hoja de contrato fotocopiada sobre la mesa (tilt: corrimiento por filas para variedad)."""
    sheet = new(w, h)
    rect(sheet, 0, 0, w - 1, h - 1, rgb("f2ecdc"))
    hline(sheet, 0, w - 1, 0, rgb("fffaf0"))
    rng = random.Random(seed)
    yy = 4
    if title:
        tw, _ = text_size(title)
        text(sheet, (w - tw) // 2, 3, title, rgb("2a2430"))
        yy = 13
    while yy < h - 6:
        hline(sheet, 4, w - 5 - rng.randint(0, w // 3), yy, rgb("a09a8c"))
        yy += 3
    if stamp_txt:
        tw, _ = text_size(stamp_txt)
        sx, sy = w - tw - 9, h - 15
        rect(sheet, sx - 2, sy - 2, sx + tw + 1, sy + 8, rgb("f2ecdc"))
        frame(sheet, sx - 3, sy - 3, sx + tw + 2, sy + 9, RED.base)
        text(sheet, sx, sy, stamp_txt, RED.base)
    outline(sheet)
    if tilt:
        out = new(w + abs(tilt) * h // 8 + 2, h)
        for r in range(h):
            dx = (r * tilt) // 8 + (abs(tilt) * h // 8 if tilt < 0 else 0)
            paste(out, sheet.crop((0, r, w, r + 1)), dx, r)
        sheet = out
    paste(img, sheet, x, y)


def final_b_radio():
    W, H = 640, 360
    img = new(W, H)
    foam_wall(img, 0, 0, W - 1, 200)
    # Ventana con el amanecer sobre la ciudad
    wx0, wy0, wx1, wy1 = 392, 26, 612, 168
    view = new(wx1 - wx0, wy1 - wy0)
    sky_scene(view, SKY_DAWN, 110, sun=(10, 110, 160, 80), stars=6, seed=9)
    illimani(view, 40, 112, 190, 84, SNOW_DAWN, seed=7, haze=rgb("c4809a"))
    paste(view, fuga_ladera(), -100, 40)
    cas = fuga_casas()
    paste(view, cas.crop((520, 0, 760, 176)), -10, 60)
    paste(img, view, wx0, wy0)
    # Persiana a medio subir
    for y in range(wy0, wy0 + 30, 3):
        hline(img, wx0, wx1 - 1, y, rgb("d8d0c0"))
        hline(img, wx0, wx1 - 1, y + 1, rgb("b8b0a0"))
        hline(img, wx0, wx1 - 1, y + 2, rgb("8a8478"))
    vline(img, wx0 + 30, wy0 + 30, wy0 + 60, rgb("d8d0c0"))
    # Marco de la ventana
    bevel(img, wx0 - 6, wy0 - 6, wx0 - 1, wy1 + 6, WHITE_PAINT)
    bevel(img, wx1 + 1, wy0 - 6, wx1 + 6, wy1 + 6, WHITE_PAINT)
    bevel(img, (wx0 + wx1) // 2 - 2, wy0, (wx0 + wx1) // 2 + 2, wy1, WHITE_PAINT)
    bevel(img, wx0 - 6, wy0 - 6, wx1 + 6, wy0 - 2, WHITE_PAINT)
    bevel(img, wx0 - 10, wy1 + 2, wx1 + 10, wy1 + 7, WHITE_PAINT)
    glow(img, (wx0 + wx1) // 2, wy1 + 30, 200, 60, rgb("c8a0c8"), 0.25, bands=5)
    # Luz AL AIRE encendida, con su resplandor rojo
    glow(img, 190, 52, 150, 70, rgb("ff4a3a"), 0.45, bands=6)
    bevel(img, 128, 34, 252, 70, ramp("4a3a3a", "2a1e1e", "1e1414", "120a0a"))
    rect(img, 132, 38, 248, 66, rgb("ff3a2a"))
    rect(img, 132, 38, 248, 41, rgb("ff8a6a"))
    rect(img, 132, 63, 248, 66, rgb("d02a1e"))
    tw, _ = big_text_size("AL AIRE", 2)
    big_text(img, 190 - tw // 2, 46, "AL AIRE", rgb("fff6ec"), 2)
    vline(img, 190, 26, 33, IRON.base)
    # Reloj de pared: 06:40, antes del remate de las 07:00
    cx, cy = 310, 64
    ellipse_fill(img, cx, cy, 20, 20, OUT)
    ellipse_fill(img, cx, cy, 18, 18, rgb("f4f0e6"))
    for k in range(12):
        a = k * math.pi / 6
        px(img, cx + round(15 * math.sin(a)), cy - round(15 * math.cos(a)), rgb("2a2430"))
    line(img, cx, cy, cx - 6, cy + 9, rgb("2a2430"))
    line(img, cx, cy, cx - 12, cy - 7, rgb("2a2430"))
    line(img, cx, cy, cx + 3, cy + 15, RED.base)
    px(img, cx, cy, RED.base)
    # Banderín de la radio
    poly(img, [(24, 26), (104, 26), (104, 58), (64, 70), (24, 58)], rgb("24408a"))
    poly(img, [(28, 30), (100, 30), (100, 55), (64, 66), (28, 55)], rgb("3a5aa8"))
    for k, t in enumerate(("RADIO", "98.5 FM")):
        tw2, _ = text_size(t)
        text(img, 64 - tw2 // 2, 34 + k * 11, t, rgb("f2c43a") if k else rgb("fff2c8"))
    # Mesa de madera (tapa vista en 3/4 + frente)
    rect(img, 0, 200, W - 1, 236, rgb("9a6a44"))
    hline(img, 0, W - 1, 200, rgb("c08a5a"))
    for y in range(204, 236, 6):
        for x in range(0, W, 2):
            if hash01(x // 9, y, 5) > 0.6:
                px(img, x, y, rgb("8a5c38"))
    hline(img, 0, W - 1, 236, rgb("5a3a24"))
    rect(img, 0, 237, W - 1, H - 1, rgb("6a4430"))
    for x in range(0, W, 80):
        vline(img, x, 237, H - 1, rgb("4a2e1e"))
    hline(img, 0, W - 1, 199, OUT)
    # Consola de mezcla con faders, perillas y vúmetros encendidos
    bevel(img, 40, 168, 330, 226, ramp("6a6a74", "4a4a54", "36363e", "222228"))
    rect(img, 44, 172, 326, 178, rgb("2a2a30"))
    for k in range(10):
        fx = 52 + k * 26
        for j, col in enumerate((RED.base, YELLOW.base, BLUE.base)):
            ellipse_fill(img, fx + 4, 184 + j * 7, 2.2, 2.2, rgb("1e1e22"))
            px(img, fx + 4, 183 + j * 7, col)
        rect(img, fx + 3, 204, fx + 5, 222, rgb("16161a"))
        ky = 206 + (k * 5) % 12
        rect(img, fx, ky, fx + 8, ky + 3, rgb("d8d8e0"))
        hline(img, fx, fx + 8, ky, rgb("ffffff"))
    for k in range(12):
        col = rgb("4ae06a") if k < 7 else (rgb("f0d040") if k < 10 else rgb("ff4a3a"))
        rect(img, 46 + k * 4, 174, 48 + k * 4, 176, col if k < 9 else darker(col, 0.35))
        rect(img, 186 + k * 4, 174, 188 + k * 4, 176, col if k < 8 else darker(col, 0.35))
    # Contratos fotocopiados desparramados y la Carpeta Roja
    paste(img, carpeta_roja(120, 66), 344, 200)
    paper_sheet(img, 24, 226, 64, 52, "CONTRATO", "COPIA", seed=1, tilt=2)
    paper_sheet(img, 96, 232, 64, 50, "ESCRITURA", "COPIA", seed=2, tilt=-1)
    paper_sheet(img, 168, 228, 64, 54, "CONTRATO", "FALSO", seed=3, tilt=1)
    paper_sheet(img, 240, 236, 64, 48, "PAGARÉ", "COPIA", seed=4, tilt=-2)
    # Termo y taza de lata con vapor
    bevel(img, 482, 168, 498, 226, ramp("e05a4a", "c03c32", "922a24", "601a18"))
    rect(img, 480, 164, 500, 170, rgb("4a4a52"))
    hline(img, 480, 500, 164, rgb("6a6a72"))
    rect(img, 512, 206, 530, 226, rgb("e8eef4"))
    hline(img, 512, 530, 206, rgb("ffffff"))
    rect(img, 514, 208, 528, 210, rgb("6a4a2a"))
    rect(img, 531, 210, 534, 220, rgb("c8d0d8"))
    frame(img, 511, 205, 531, 227, OUT)
    steam = new(W, H)
    for k in range(3):
        for t in range(12):
            px(steam, 516 + k * 5 + int(2 * math.sin(t / 2 + k)), 202 - t, (255, 255, 255, 120 - t * 8))
    img.alpha_composite(steam)
    # Micrófono de estudio en brazo articulado (primer plano, el protagonista del cuadro)
    arm, arm_hl = rgb("2a2a32"), rgb("6a6a76")
    joint = (528, 62)
    for (x0_, y0_), (x1_, y1_) in (((660, -14), joint), (joint, (500, 176))):
        n = int(max(abs(x1_ - x0_), abs(y1_ - y0_)))
        for t in range(n + 1):
            x = x0_ + (x1_ - x0_) * t / n
            y = y0_ + (y1_ - y0_) * t / n
            rect(img, int(x) - 2, int(y) - 2, int(x) + 2, int(y) + 2, arm)
            px(img, int(x) - 2, int(y) - 2, arm_hl)
    ellipse_fill(img, joint[0], joint[1], 7, 7, OUT)
    ellipse_fill(img, joint[0], joint[1], 5, 5, rgb("4a4a54"))
    px(img, joint[0] - 2, joint[1] - 2, arm_hl)
    mx, my, mw, mh = 470, 112, 44, 96
    x0m, x1m = mx - mw // 2, mx + mw // 2
    for x in range(x0m, x1m + 1):
        t = (x - x0m) / mw
        vline(img, x, my + 48, my + mh, mix(rgb("7a7a88"), rgb("1e1e26"), t ** 0.8))
    for y in range(my + 4, my + 44):
        for x in range(x0m + 1, x1m):
            base = mix(rgb("a4a4b2"), rgb("3a3a44"), (x - x0m) / mw)
            px(img, x, y, base if (x + y) % 2 else darker(base, 0.72))
    rect(img, x0m - 1, my + 44, x1m + 1, my + 49, rgb("c8ccd4"))
    hline(img, x0m - 1, x1m + 1, my + 44, rgb("f0f2f6"))
    hline(img, x0m - 1, x1m + 1, my + 49, rgb("8a8e96"))
    ellipse_fill(img, mx, my + 3, mw // 2, 6, rgb("6a6a76"))
    ellipse_fill(img, mx - 3, my + 2, mw // 2 - 6, 3, rgb("a4a4b2"))
    vline(img, x0m + 1, my + 50, my + mh - 2, rgb("c06a7a"))   # reflejo rojo de la luz AL AIRE
    vline(img, x0m, my + 4, my + mh, OUT)
    vline(img, x1m, my + 4, my + mh, OUT)
    hline(img, x0m, x1m, my + mh + 1, OUT)
    for a in range(180, 360, 3):
        px(img, mx + int((mw // 2) * math.cos(math.radians(a))), my + 3 + int(6 * math.sin(math.radians(a))), OUT)
    # Suspensión antivibración (anillo) sujeta al brazo
    ring_rx, ring_y = mw // 2 + 8, my + 62
    for a in range(0, 360, 2):
        x = mx + int(ring_rx * math.cos(math.radians(a)))
        y = ring_y + int(7 * math.sin(math.radians(a)))
        if 0 < a < 180:
            rect(img, x, y, x + 1, y + 1, rgb("1e1e24"))
            px(img, x, y - 1, rgb("5a5a66"))
        else:
            px(img, x, y, rgb("2a2a32"))
    line(img, x0m - 8, ring_y, x0m - 2, my + 30, rgb("1e1e24"))
    line(img, x1m + 8, ring_y, x1m + 2, my + 30, rgb("1e1e24"))
    rect(img, mx - 4, my + mh + 2, mx + 4, my + mh + 10, rgb("2a2a32"))
    for t in range(40):
        px(img, mx + int(5 * math.sin(t / 6)), my + mh + 10 + t, rgb("16161c"))
    # Lámpara de escritorio cálida sobre los papeles
    glow(img, 170, 240, 190, 70, rgb("ffd890"), 0.3, bands=6)
    vignette(img, 0.55, inner=0.45)
    return img


def shear_up(img, slope):
    """Inclina una imagen por columnas (pendiente que sube hacia la derecha) sin deformar los píxeles."""
    rise = int(math.ceil(abs(slope) * img.width)) + 1
    out = new(img.width, img.height + rise)
    for x in range(img.width):
        dy = rise - 1 - int(x * abs(slope))
        paste(out, img.crop((x, 0, x + 1, img.height)), x, dy)
    return out


def golden(img, mult=(1.08, 0.94, 0.78), add=(18, 8, 0), haze=None, haze_t=0.0):
    p = img.load()
    for y in range(img.height):
        for x in range(img.width):
            c = p[x, y]
            if not c[3]:
                continue
            c = (min(255, int(c[0] * mult[0] + add[0])), min(255, int(c[1] * mult[1] + add[1])),
                 min(255, int(c[2] * mult[2] + add[2])), c[3])
            if haze is not None and haze_t > 0:
                f = haze_t * 4
                k = int(f)
                c = mix(c, haze, (k + (1 if dith(x, y, f - k) else 0)) / 4)[:3] + (c[3],)
            p[x, y] = c
    return img


def voceador_minibus():
    """Minibús 131 (1×) con la puerta corrediza abierta y Samuel colgado de la pisadera, voceando."""
    bus = frame0(VEH + "minibus_131.png")
    top = 6
    W, H = bus.width + 10, bus.height + 4 + top
    img = new(W, H)
    paste(img, bus, 0, top)
    # Puerta corrediza abierta: interior cálido con pasajeros en contraluz
    rect(img, 53, top + 13, 77, top + 48, rgb("8a6250"))
    rect(img, 53, top + 13, 77, top + 16, rgb("b88a68"))
    for hx, col, hc in ((55, rgb("4a3436"), rgb("5a4040")), (69, rgb("3e3448"), rgb("4e3c3c"))):
        rect(img, hx, top + 26, hx + 6, top + 44, col)
        rect(img, hx + 1, top + 19, hx + 5, top + 25, hc)
    rect(img, 53, top + 45, 77, top + 48, rgb("5a4038"))
    hline(img, 53, 77, top + 49, rgb("b8bcc4"))          # pisadera
    hline(img, 52, 78, top + 50, OUT)
    vline(img, 52, top + 12, top + 49, OUT)
    vline(img, 78, top + 12, top + 49, OUT)
    # Samuel de lado sobre la pisadera, inclinado hacia afuera, agarrado de la parrilla del techo
    sam = "samuel_noche" if exists(CHARS + "samuel_noche_32x48.png") else "samuel_villca"
    fr = char_frame(sam, 6, 0)
    skin = skin_of(char_frame(sam, 4, 0))
    sleeve = fr.getpixel((14, 24))
    if dark(sleeve) or sleeve[3] == 0:
        sleeve = rgb("2e3150")
    sleeve_sh = darker(sleeve, 0.75)
    fig = new(40, 62)
    ox, oy = 6, 12
    # brazo de atrás, alzado hasta la parrilla (detrás de la cabeza)
    for t in range(0, 26):
        x = ox + 12 - t * 6 // 25
        y = oy + 20 - t
        rect(fig, x - 1, y, x + 1, y, sleeve if t % 4 else sleeve_sh)
    rect(fig, ox + 4, oy - 9, ox + 8, oy - 5, skin)
    hline(fig, ox + 4, ox + 8, oy - 9, lighter(skin, 1.12))
    paste(fig, fr, ox, oy)
    # boca abierta, voceando
    px(fig, ox + 23, oy + 13, rgb("5a2a2a"))
    px(fig, ox + 23, oy + 14, rgb("5a2a2a"))
    outline(fig)
    # se inclina hacia afuera: torso y cabeza adelantados un píxel
    lean = new(40, 62)
    paste(lean, fig.crop((0, 0, 40, oy + 22)), 1, 0)
    paste(lean, fig.crop((0, oy + 22, 40, 62)), 0, oy + 22)
    relit = relight(lean, mult=(1.04, 0.96, 0.88), add=(18, 8, 0), rim=rgb("ffe0a0"), rim_side=-1, rim_t=0.7, top_t=0.5)
    fx = 65 - (ox + 16)
    fy = top + 52 - (oy + 45)
    paste(img, relit, fx, fy)
    # líneas de voceo saliendo de la boca
    mx, my = fx + ox + 26, fy + oy + 13
    for k, dy in enumerate((-3, 0, 3)):
        hline(img, mx + 2, mx + 5 + (k % 2), my + dy + (k - 1), rgb("fff8e0"))
        px(img, mx + 1, my + dy + (k - 1), rgb("fff8e0") if k == 1 else None)
    return img


def ladera_dorada(W=640, H=360, seed=31):
    """Ladera paceña cercana bañada por el sol de la mañana: sube hacia la derecha, casas de ladrillo
    con caras iluminadas, techos de calamina que brillan y ventanas que reflejan el sol."""
    rng = random.Random(seed)
    img = new(W, H)

    def ridge(x):
        return 244 - 0.15 * x - 7 * math.sin(x / 47.0) - 4 * math.sin(x / 13.0 + 1)

    earth, earth_lit, earth_sh = rgb("b07050"), rgb("d8946a"), rgb("8a5240")
    for x in range(W):
        t = int(ridge(x))
        for y in range(max(0, t), H):
            c = earth if hash01(x // 3, y // 2, 4) > 0.25 else earth_sh
            if y - t < 2:
                c = earth_lit
            px(img, x, y, c)
    bricks_r = [ramp("f0a070", "cc7a50", "9a5038", "6a3428"), ramp("e89870", "c06a48", "8e4a34", "5e3024"),
                ramp("f4b080", "d8885a", "a8603e", "703e2a")]
    painted = [ramp("fff0d0", "f0d4a8", "c8a880", "8a7050"), ramp("f8d0c8", "e0aaa0", "b07c74", "7a5048"),
               ramp("d8e4e8", "b4c8d0", "8aa0aa", "5a6c74"), ramp("fff0a8", "f0d070", "c4a048", "86702c")]
    rows = 22
    for k in range(rows):
        x = rng.randint(-10, 0)
        while x < W:
            w = rng.randint(9, 17)
            h = rng.randint(8, 13) + (2 if rng.random() < 0.3 else 0)
            base = int(ridge(x + w // 2)) + 6 + k * 9 + rng.randint(-1, 1)
            top = base - h
            r = rng.choice(bricks_r) if rng.random() > 0.2 else rng.choice(painted)
            if top > H:
                x += w
                continue
            rect(img, x, top, x + w - 1, base, r.base)
            # cara iluminada a la izquierda, sombra a la derecha
            vline(img, x, top, base, r.hl)
            vline(img, x + w - 1, top, base, r.shadow)
            vline(img, x + w - 2, top, base, r.shadow if w > 11 else r.base)
            if r in bricks_r:
                for yy in range(top + 2, base, 3):
                    for xx in range(x + 1, x + w - 2):
                        if (xx + (yy // 3) * 2) % 5 == 0:
                            px(img, xx, yy, r.shadow)
            # techo de calamina que brilla al sol
            hline(img, x - 1, x + w, top - 1, rgb("fff0c8") if rng.random() < 0.5 else rgb("c8c0b8"))
            hline(img, x - 1, x + w, top - 2, OUT)
            # ventanas: algunas reflejan el sol
            for wx in range(x + 2, x + w - 3, 5):
                if rng.random() < 0.75:
                    glint = rng.random() < 0.35
                    rect(img, wx, top + 3, wx + 2, top + 5, rgb("fff6c8") if glint else rgb("3a2a3a"))
                    if glint:
                        px(img, wx, top + 3, rgb("ffffff"))
            hline(img, x, x + w - 1, base + 1, r.dark)
            if rng.random() < 0.12:
                rebar(img, x + 2, x + w - 2, top - 2)
            x += w + rng.choice((0, 0, 1, 2))
    # bruma dorada en la parte alta (más lejos)
    p = img.load()
    for y in range(H):
        for x in range(W):
            c = p[x, y]
            if not c[3]:
                continue
            d = (y - ridge(x)) / 80.0
            t = max(0.0, 0.42 - d * 0.4)
            if t > 0:
                f = t * 4
                kk = int(f)
                p[x, y] = mix(c, rgb("f4c8a0"), (kk + (1 if dith(x, y, f - kk) else 0)) / 4)[:3] + (255,)
    return img


def final_b_pisadera():
    W, H = 640, 360
    img = new(W, H)
    sky_scene(img, SKY_GOLD, 206, sun=None, stars=0, seed=6)
    # Sol recién salido sobre la cordillera, a la izquierda
    SUN = (70, 160)
    glow(img, SUN[0], SUN[1], 340, 200, rgb("fff4c8"), 0.85, bands=9)
    glow(img, SUN[0], SUN[1], 70, 70, rgb("ffffff"), 0.8, bands=5)
    ellipse_fill(img, SUN[0], SUN[1], 17, 17, rgb("fff8dc"))
    ellipse_fill(img, SUN[0], SUN[1], 14, 14, rgb("ffffff"))
    rng = random.Random(21)
    clouds(img, rng, 5, 30, 80, 140, W, rgb("fff0c0"), rgb("f0b890"), rgb("c08a9a"))
    clouds(img, rng, 4, 90, 140, 0, 260, rgb("fff8d8"), rgb("ffd0a0"), rgb("e0a090"))
    # Illimani dorado, enorme, dominando el cuadro
    illimani(img, 214, 214, 460, 196, SNOW_GOLD, seed=7, haze=rgb("e8b090"))
    # Cerros y laderas con casitas de ladrillo encendidas por el sol
    far = golden(fuga_ladera(cable=False), (1.12, 1.0, 0.8), (24, 12, 0), rgb("f0c0a0"), 0.35)
    paste(img, far, 0, 138)
    img.alpha_composite(ladera_dorada())
    # Aves sobre la ladera
    for bx, by in ((300, 70), (316, 62), (330, 74), (520, 44), (534, 50)):
        px(img, bx - 2, by - 1, rgb("4a3a40"))
        px(img, bx - 1, by, rgb("4a3a40"))
        px(img, bx, by, rgb("4a3a40"))
        px(img, bx + 1, by, rgb("4a3a40"))
        px(img, bx + 2, by - 1, rgb("4a3a40"))
    # Primer plano a 1×: calle que sube con el minibús, luego inclinada y ampliada ×2
    fw, fh = 330, 76
    fg = new(fw, fh)
    rect(fg, 0, 36, fw - 1, 40, rgb("c8b8a8"))           # acera de arriba
    hline(fg, 0, fw - 1, 36, rgb("e8d8c0"))
    hline(fg, 0, fw - 1, 35, OUT)
    rect(fg, 0, 41, fw - 1, 42, rgb("8a7a72"))           # cara del bordillo
    rect(fg, 0, 43, fw - 1, 64, rgb("6e6070"))           # asfalto
    for y in range(43, 65):
        for x in range(fw):
            n = hash01(x, y, 17)
            if n > 0.9:
                px(fg, x, y, rgb("82748a"))
            elif n < 0.07:
                px(fg, x, y, rgb("5a4e5e"))
    for x in range(fw):
        if x % 20 < 12:
            px(fg, x, 53, rgb("f0e4c8"))
    rect(fg, 0, 65, fw - 1, 66, rgb("e8d8c0"))
    rect(fg, 0, 67, fw - 1, fh - 1, rgb("b8a898"))
    for x in range(0, fw, 10):
        vline(fg, x, 67, fh - 1, rgb("a09080"))
    bus = voceador_minibus()
    golden(bus, (1.04, 0.98, 0.9), (10, 4, 0))
    top_light(bus, depth=6, color=rgb("ffe8b0"), strength=0.5, wrap=False)
    bx = 96
    shadow_ellipse(fg, bx + 68, 59, 66, 3, 110)
    paste(fg, bus, bx, 60 - (bus.height - 4) + 1)
    # Polvo y líneas de velocidad detrás
    for k in range(7):
        y = 22 + k * 6
        x1 = bx - 4 - (k * 13) % 26
        hline(fg, max(0, x1 - 30 - (k * 7) % 20), x1, y, (255, 246, 220, 200))
        hline(fg, max(0, x1 - 50 - (k * 7) % 20), x1 - 34 - (k * 7) % 20, y, (255, 246, 220, 110))
    for k in range(5):
        ellipse_fill(fg, bx - 4 - k * 7, 56 - k % 2, 4 + k, 2 + k // 2, (230, 200, 170, 120 - k * 18))
    sun_rays(img, SUN, n=9, spread=1.0, color=rgb("fff0c0"), strength=0.2, seed=5, y_max=300)
    slope = 0.06
    rise1 = int(math.ceil(slope * fw)) + 1
    big = scale(shear_up(fg, slope), 2)
    paste(img, big, -10, 298 - 2 * (rise1 - 1) - 2 * 64)
    vignette(img, 0.3, color=(40, 20, 30), inner=0.62)
    return img


# =============================================================== main

def main():
    print("Fuga · capas de parallax y props")
    cielo, ladera, casas, calle = fuga_cielo(), fuga_ladera(), fuga_casas(), fuga_calle()
    save(cielo, FUGA + "fuga_cielo.png", 1)
    save(ladera, FUGA + "fuga_ladera.png", 1)
    save(casas, FUGA + "fuga_casas.png", 1)
    save(calle, FUGA + "fuga_calle.png", 1)
    cono_img = dawn_prop(cono(), strength="prop")
    barrera_img = dawn_prop(barrera_obra(), strength="prop")
    parada_img = dawn_prop(parada_aliada(), strength="prop")
    radio_img = radio_comunitaria()
    save(cono_img, FUGA + "cono.png", 4)
    save(barrera_img, FUGA + "barrera_obra.png", 4)
    save(radio_img, FUGA + "radio_comunitaria.png", 2)
    save(parada_img, FUGA + "parada_aliada.png", 4)
    os.makedirs(os.path.join(ROOT, "export/purapura"), exist_ok=True)
    maq = maqueta_fuga(cielo, ladera, casas, calle, cono_img, barrera_img, parada_img, radio_img)
    save(maq, "export/purapura/maqueta_fuga.png", 0)
    print("Ilustraciones de los finales")
    for name, fn in (("final_a_1_intervencion", final_a_1), ("final_a_2_remate_suspendido", final_a_2),
                     ("final_a_3_frente_en_alto", final_a_3), ("final_b_radio", final_b_radio),
                     ("final_b_pisadera", final_b_pisadera)):
        save(fn(), CUTS + name + ".png", 0)


if __name__ == "__main__":
    main()
