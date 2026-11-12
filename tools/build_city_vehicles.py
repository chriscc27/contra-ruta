"""Vehículos paceños en vista lateral (mirando a la DERECHA) con el techo visible en 3/4.

Escala acorde a los personajes (32x48 ≈ 1,70 m):
  minibús Hiace ≈ 132 px · taxi/auto ≈ 112 px · vagoneta ≈ 120 px · micro ≈ 196 px · PumaKatari ≈ 244 px
Cada hoja tiene 2 frames horizontales (rayos de la rueda girados).
Salida: assets/sprites/vehicles/v2/*.png

Uso: python tools/build_city_vehicles.py
"""
import os
import random
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import city_art_lib
from city_art_lib import (  # noqa: E402
    OUT, Ramp, ramp, rgb, new, px, rect, hline, vline, frame, text_size, outline, wheel, save,
    WHITE_PAINT, SILVER, TIRE, RED, BLUE, YELLOW, GREEN, ORANGE, TEAL, BLACK_PAINT, METAL, IRON, darker,
)

_TEXTS = []


def text(img, x, y, s, c):
    """Texto diferido: se pinta después de orientar el vehículo para que nunca salga espejado."""
    _TEXTS.append((x, y, s, c))


def finish(img, left):
    """Orienta el vehículo (izquierda = espejo) y pinta los letreros legibles."""
    if left:
        img = img.transpose(Image.FLIP_LEFT_RIGHT)
    for x, y, s, c in _TEXTS:
        tw, _ = text_size(s)
        tx = img.width - x - tw if left else x
        city_art_lib.text(img, tx, y, s, c)
    _TEXTS.clear()
    return img


GLASS_V = ramp("8fb4cc", "5a7e98", "3e5a70", "28394a")
GLASS_TINT = ramp("5a6672", "343c46", "242a32", "161a20")
HEAD = rgb("fff3c0")
TAIL = rgb("e04030")
SIGNAL = rgb("f0a030")
DIRT = rgb("9a8268")
DIRT2 = rgb("7e6a54")
ARCH = rgb("2a2426")


def poly(img, points, c):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).polygon(points, fill=c)
    img.alpha_composite(layer)


def body_shading(img, body: Ramp, y_top, y_bottom, mask_color):
    """Aplica luz arriba / sombra abajo solo sobre los píxeles del color base de carrocería."""
    p = img.load()
    for y in range(img.height):
        for x in range(img.width):
            if p[x, y] != mask_color:
                continue
            if y <= y_top + 1:
                p[x, y] = body.hl
            elif y >= y_bottom - 2:
                p[x, y] = body.shadow


def arches(img, centers, r, y_limit):
    for cx, cy in centers:
        for y in range(cy - r - 2, cy + 1):
            for x in range(cx - r - 2, cx + r + 3):
                if (x - cx) ** 2 + (y - cy) ** 2 <= (r + 2) ** 2 and y <= y_limit:
                    px(img, x, y, ARCH)


def dirt(img, x0, y0, x1, y1, seed, amount=60):
    rng = random.Random(seed)
    p = img.load()
    for _ in range(amount):
        x, y = rng.randint(x0, x1), rng.randint(y0, y1)
        if 0 <= x < img.width and 0 <= y < img.height and p[x, y][3] > 0 and p[x, y] not in (OUT, ARCH):
            p[x, y] = DIRT if rng.random() < 0.6 else DIRT2


def window_pane(img, x0, y0, x1, y1, g: Ramp, seat=False):
    rect(img, x0, y0, x1, y1, g.shadow)
    rect(img, x0, y0, x1, y0 + (y1 - y0) // 2, g.base)
    for i in range(0, min(x1 - x0, y1 - y0) + 1):
        if i % 6 < 2:
            px(img, x0 + i + 1, y0 + i, g.hl)
    if seat:
        rect(img, x0 + 2, y1 - 4, x0 + 5, y1, darker(g.dark, 0.9))
    frame(img, x0 - 1, y0 - 1, x1 + 1, y1 + 1, OUT)


# ------------------------------------------------------------------- MINIBÚS HIACE

def hiace(body: Ramp, stripe1, stripe2, *, rack=False, route="", side_text="", seed=1, weathered=False, wheel_frame=0):
    W, H = 134, 62
    img = new(W, H)
    wheels = [(32, 51), (104, 51)]
    if rack:
        for x in range(10, 104, 12):
            vline(img, x, 3, 8, IRON.base)
        hline(img, 8, 106, 3, IRON.hl)
        hline(img, 8, 106, 4, IRON.base)
    # Techo visto desde arriba (3/4)
    poly(img, [(6, 7), (108, 7), (112, 11), (3, 11)], body.hl)
    # Carrocería
    shape = [(3, 11), (111, 11), (123, 23), (129, 28), (130, 45), (128, 50), (3, 50)]
    poly(img, shape, body.base)
    body_shading(img, body, 11, 50, body.base)
    # Franja de cintura y rayas de la línea
    hline(img, 4, 127, 28, body.shadow)
    rect(img, 4, 31, 128, 33, stripe1)
    rect(img, 4, 36, 128, 36, stripe2)
    # Ventanas
    window_pane(img, 7, 14, 24, 26, GLASS_V, seat=True)
    window_pane(img, 28, 14, 49, 26, GLASS_V, seat=True)
    window_pane(img, 55, 14, 76, 26, GLASS_V, seat=True)
    window_pane(img, 80, 14, 96, 26, GLASS_V, seat=True)
    # Ventana del chofer con el borde inclinado del parabrisas
    poly(img, [(100, 14), (110, 14), (120, 25), (100, 25)], GLASS_V.base)
    poly(img, [(100, 20), (115, 20), (120, 25), (100, 25)], GLASS_V.shadow)
    for i in range(10):
        px(img, 110 + i, 14 + i, OUT)
    hline(img, 99, 110, 13, OUT)
    vline(img, 99, 13, 26, OUT)
    hline(img, 99, 121, 26, OUT)
    # Letrero de ruta pintado a mano tras el parabrisas
    rect(img, 102, 20, 111, 25, YELLOW.base)
    hline(img, 102, 111, 20, YELLOW.hl)
    hline(img, 103, 110, 22, stripe1)
    hline(img, 103, 108, 24, RED.base)
    frame(img, 101, 19, 112, 26, OUT)
    # Parabrisas (canto)
    for i in range(12):
        px(img, 112 + i, 11 + i, GLASS_V.hl)
        px(img, 113 + i, 11 + i, GLASS_V.base)
    # Puertas: corrediza lateral y del chofer
    vline(img, 52, 12, 48, body.dark)
    vline(img, 78, 12, 48, body.dark)
    hline(img, 74, 77, 32, OUT)
    vline(img, 98, 12, 48, body.dark)
    hline(img, 100, 103, 30, OUT)
    # Riel de la puerta corrediza
    hline(img, 52, 98, 27, body.dark)
    # Arcos y ruedas
    arches(img, wheels, 9, 50)
    for cx, cy in wheels:
        wheel(img, cx, cy, 9, wheel_frame)
    # Parachoques, luces, espejo
    rect(img, 1, 44, 6, 48, SILVER.base)
    hline(img, 1, 6, 44, SILVER.hl)
    rect(img, 124, 43, 131, 47, SILVER.base)
    hline(img, 124, 131, 43, SILVER.hl)
    rect(img, 3, 29, 4, 37, TAIL)
    rect(img, 127, 31, 129, 34, HEAD)
    rect(img, 127, 36, 129, 37, SIGNAL)
    rect(img, 118, 19, 121, 23, BLACK_PAINT.base)
    px(img, 118, 19, BLACK_PAINT.hl)
    # Placa
    rect(img, 120, 39, 125, 41, WHITE_PAINT.hl)
    # Letrero de la ruta pintado en el costado
    if route:
        tw, _ = text_size(route)
        rect(img, 9, 37, 9 + tw + 3, 46, WHITE_PAINT.hl)
        frame(img, 8, 36, 9 + tw + 4, 47, OUT)
        text(img, 11, 38, route, stripe1)
    if side_text:
        tw, _ = text_size(side_text)
        text(img, 80 + max(0, (40 - tw) // 2), 38, side_text, darker(stripe1, 0.8))
    if weathered:
        dirt(img, 3, 36, 128, 50, seed, 90)
        dirt(img, 3, 11, 128, 30, seed + 1, 18)
    outline(img)
    return img


# ------------------------------------------------------------------- SEDÁN / TAXI

def sedan(body: Ramp, *, taxi=False, taxi_text="TAXI", radio=False, seed=3, wheel_frame=0):
    W, H = 114, 46
    img = new(W, H)
    wheels = [(25, 37), (88, 37)]
    if taxi:
        rect(img, 46, 2, 70, 8, YELLOW.base)
        hline(img, 46, 70, 2, YELLOW.hl)
        frame(img, 45, 1, 71, 9, OUT)
        # "TAX" + una I de palo (la I de la fuente se confunde con T)
        text(img, 49, 2, "TAX|", rgb("2a2020"))
        rect(img, 50, 9, 52, 10, IRON.base)
        rect(img, 64, 9, 66, 10, IRON.base)
    # Techo 3/4
    poly(img, [(42, 9), (72, 9), (74, 12), (40, 12)], body.hl)
    shape = [(2, 26), (8, 21), (30, 20), (40, 12), (74, 12), (86, 20), (106, 22), (111, 27), (111, 36), (2, 36)]
    poly(img, shape, body.base)
    body_shading(img, body, 20, 36, body.base)
    # Ventanas
    poly(img, [(35, 20), (42, 14), (56, 14), (56, 20)], GLASS_V.base)
    poly(img, [(59, 14), (72, 14), (81, 20), (59, 20)], GLASS_V.base)
    hline(img, 36, 81, 20, OUT)
    for i in range(7):
        px(img, 35 + i, 20 - i, OUT)
        px(img, 72 + i, 13 + i, OUT)
    hline(img, 42, 72, 13, OUT)
    vline(img, 57, 13, 20, OUT)
    vline(img, 58, 13, 20, body.shadow)
    for i in range(0, 5, 2):
        px(img, 45 + i, 15 + i // 2, GLASS_V.hl)
        px(img, 62 + i, 15 + i // 2, GLASS_V.hl)
    # Línea de cintura, puertas, manijas
    hline(img, 3, 109, 23, body.shadow)
    vline(img, 57, 21, 34, body.dark)
    vline(img, 34, 21, 34, body.dark)
    vline(img, 81, 21, 34, body.dark)
    hline(img, 50, 53, 25, OUT)
    hline(img, 74, 77, 25, OUT)
    if taxi:
        # Franja de damero de taxi
        for x in range(4, 108, 4):
            rect(img, x, 28, x + 1, 29, OUT if (x // 4) % 2 == 0 else YELLOW.base)
            rect(img, x + 2, 28, x + 3, 29, YELLOW.base if (x // 4) % 2 == 0 else OUT)
    if radio:
        text(img, 38, 27, "RADIO", rgb("2a3a6a"))
    arches(img, wheels, 7, 36)
    for cx, cy in wheels:
        wheel(img, cx, cy, 7, wheel_frame)
    rect(img, 1, 30, 5, 34, SILVER.base)
    rect(img, 107, 30, 112, 34, SILVER.base)
    rect(img, 2, 24, 3, 27, TAIL)
    rect(img, 108, 24, 110, 26, HEAD)
    rect(img, 76, 17, 78, 19, BLACK_PAINT.base)
    outline(img)
    return img


# ------------------------------------------------------------------- VAGONETA (SUV)

def suv(body: Ramp, glass: Ramp, wheel_frame=0):
    W, H = 122, 52
    img = new(W, H)
    wheels = [(27, 42), (95, 42)]
    poly(img, [(10, 7), (84, 7), (88, 11), (6, 11)], body.hl)
    shape = [(3, 14), (8, 11), (86, 11), (98, 23), (116, 25), (119, 30), (119, 41), (3, 41)]
    poly(img, shape, body.base)
    body_shading(img, body, 11, 41, body.base)
    rect(img, 6, 6, 82, 7, IRON.base)
    window_pane(img, 8, 14, 30, 23, glass)
    window_pane(img, 34, 14, 58, 23, glass)
    poly(img, [(62, 14), (85, 14), (94, 23), (62, 23)], glass.base)
    for i in range(9):
        px(img, 86 + i, 14 + i, OUT)
    hline(img, 61, 86, 13, OUT)
    vline(img, 61, 13, 24, OUT)
    hline(img, 61, 95, 24, OUT)
    hline(img, 4, 117, 27, body.shadow)
    vline(img, 32, 12, 39, body.dark)
    vline(img, 60, 12, 39, body.dark)
    hline(img, 52, 55, 29, SILVER.hl)
    hline(img, 82, 85, 29, SILVER.hl)
    arches(img, wheels, 8, 41)
    for cx, cy in wheels:
        wheel(img, cx, cy, 8, wheel_frame)
    rect(img, 1, 35, 6, 39, SILVER.base)
    rect(img, 114, 35, 120, 39, SILVER.base)
    rect(img, 3, 16, 4, 22, TAIL)
    rect(img, 115, 28, 118, 30, HEAD)
    rect(img, 92, 18, 95, 21, body.dark)
    outline(img)
    return img


# ------------------------------------------------------------------- MICRO PACEÑO

def micro(top: Ramp, bottom: Ramp, s1, s2, number="2", wheel_frame=0, seed=5):
    W, H = 198, 74
    img = new(W, H)
    wheels = [(42, 63), (156, 63)]
    # Parrilla de techo con bultos
    for x in range(14, 150, 14):
        vline(img, x, 2, 8, IRON.base)
    hline(img, 12, 152, 2, IRON.hl)
    rect(img, 30, 3, 44, 7, rgb("6a8ac0"))
    rect(img, 96, 4, 108, 7, rgb("b08a5a"))
    poly(img, [(6, 8), (154, 8), (158, 11), (3, 11)], top.hl)
    # Caja + trompa
    poly(img, [(3, 11), (158, 11), (166, 16), (168, 36), (192, 38), (194, 56), (192, 62), (3, 62)], top.base)
    rect(img, 3, 38, 193, 61, bottom.base)
    body_shading(img, top, 11, 62, top.base)
    body_shading(img, bottom, 38, 62, bottom.base)
    rect(img, 3, 33, 192, 35, s1)
    rect(img, 3, 37, 192, 37, s2)
    hline(img, 168, 192, 38, bottom.hl)
    # Ventanas
    for x in range(8, 138, 18):
        window_pane(img, x, 16, x + 14, 29, GLASS_V, seat=True)
    # Puerta plegable delantera
    window_pane(img, 141, 16, 154, 29, GLASS_V)
    vline(img, 140, 14, 60, OUT)
    vline(img, 155, 14, 60, OUT)
    vline(img, 147, 31, 59, top.shadow)
    # Parabrisas en canto + trompa
    for i in range(18):
        px(img, 159 + i // 3, 13 + i, GLASS_V.base)
    rect(img, 186, 42, 191, 46, rgb("fff3c0"))
    rect(img, 170, 40, 184, 54, bottom.shadow)
    for y in range(41, 54, 2):
        hline(img, 171, 183, y, bottom.dark)
    # Letrero del número de línea
    rect(img, 120, 39, 134, 51, WHITE_PAINT.hl)
    frame(img, 119, 38, 135, 52, OUT)
    tw, _ = text_size(number)
    text(img, 127 - tw // 2, 41, number, s1)
    text(img, 14, 42, "MICRO", darker(s2, 0.7))
    arches(img, wheels, 10, 62)
    for cx, cy in wheels:
        wheel(img, cx, cy, 10, wheel_frame)
    rect(img, 1, 56, 7, 61, SILVER.base)
    rect(img, 188, 56, 196, 61, SILVER.base)
    hline(img, 188, 196, 56, SILVER.hl)
    rect(img, 3, 40, 4, 48, TAIL)
    dirt(img, 3, 48, 192, 62, seed, 70)
    outline(img)
    return img


# ------------------------------------------------------------------- PUMAKATARI

def pumakatari(wheel_frame=0):
    """Bus municipal PumaKatari: amarillo dorado, panel ocre con motivos tiwanakotas (puma,
    escalonados y ojos), franja blanca, zócalo negro y ventanales polarizados."""
    W, H = 246, 80
    img = new(W, H)
    gold = ramp("ffd86a", "f2b83a", "c88e22", "8a5e14")
    ochre = ramp("e8a050", "d0822c", "a8621e", "6e3e12")
    brown = rgb("4a2a14")
    brown2 = rgb("6e3e1a")
    skirt = ramp("4a4a50", "2e2e34", "202024", "141418")
    wheels = [(52, 68), (192, 68)]
    # Techo amarillo visto en 3/4
    poly(img, [(8, 5), (232, 5), (236, 9), (4, 9)], gold.hl)
    rect(img, 3, 9, 240, 66, gold.base)
    body_shading(img, gold, 9, 40, gold.base)
    # Panel inferior ocre con el diseño tiwanakota
    rect(img, 3, 38, 240, 58, ochre.base)
    hline(img, 3, 240, 38, ochre.hl)
    for x in range(6, 236, 26):
        # escalonado (chakana) y espiral de puma alternados
        k = (x // 26) % 3
        if k == 0:
            for st in range(4):
                rect(img, x + st * 3, 52 - st * 3, x + 14 - st * 3, 53 - st * 3, brown)
        elif k == 1:
            rect(img, x, 42, x + 16, 54, brown2)
            rect(img, x + 3, 45, x + 13, 51, ochre.base)
            rect(img, x + 6, 47, x + 9, 49, brown)
            px(img, x + 10, 48, rgb("f6f0e0"))
        else:
            for t in range(18):
                px(img, x + t, 48 + int(3 * ((t // 3) % 2 * 2 - 1)), brown)
                px(img, x + t, 49 + int(3 * ((t // 3) % 2 * 2 - 1)), brown)
    # Franja blanca y zócalo negro
    rect(img, 3, 58, 240, 59, rgb("f6f2e6"))
    rect(img, 3, 60, 240, 66, skirt.base)
    hline(img, 3, 240, 60, skirt.hl)
    # Ventanales polarizados con marcos amarillos
    rect(img, 8, 13, 206, 34, GLASS_TINT.shadow)
    rect(img, 8, 13, 206, 22, GLASS_TINT.base)
    for x in range(8, 206, 6):
        px(img, x + 2, 14 + (x // 6) % 3, GLASS_TINT.hl)
    for x in range(8, 208, 33):
        vline(img, x, 13, 34, gold.shadow)
        vline(img, x + 1, 13, 34, gold.base)
    frame(img, 7, 12, 207, 35, OUT)
    # Asientos/pasamanos amarillos que se ven por la ventana
    for x in range(14, 202, 17):
        rect(img, x, 29, x + 3, 33, gold.hl)
    # Puertas de vidrio con escalón azul
    for dx in (78, 188):
        rect(img, dx, 13, dx + 15, 57, GLASS_TINT.base)
        vline(img, dx + 7, 13, 57, OUT)
        rect(img, dx, 55, dx + 15, 57, rgb("3a6ad8"))
        frame(img, dx - 1, 12, dx + 16, 58, OUT)
    # Frente: parabrisas grande y letrero luminoso de ruta
    rect(img, 210, 10, 239, 21, rgb("1e1c1c"))
    text(img, 213, 12, "PUMA", rgb("ffd86a"))
    rect(img, 224, 23, 238, 46, GLASS_V.base)
    vline(img, 225, 24, 45, GLASS_V.hl)
    frame(img, 223, 22, 239, 47, OUT)
    rect(img, 234, 50, 239, 53, rgb("fff3c0"))
    rect(img, 3, 40, 4, 50, TAIL)
    # Placa
    rect(img, 150, 40, 164, 45, gold.hl)
    frame(img, 149, 39, 165, 46, OUT)
    arches(img, wheels, 11, 66)
    for cx, cy in wheels:
        wheel(img, cx, cy, 11, wheel_frame)
    outline(img)
    return img


def sheet(builder, left=False, **kw):
    _TEXTS.clear()
    a = finish(builder(wheel_frame=0, **kw), left)
    b = finish(builder(wheel_frame=1, **kw), left)
    out = new(a.width * 2, a.height)
    out.alpha_composite(a, (0, 0))
    out.alpha_composite(b, (a.width, 0))
    return out


def save_both(builder, path, preview, **kw):
    """Guarda la hoja mirando a la derecha y su versión _izq (letreros legibles en ambos sentidos)."""
    save(sheet(builder, left=False, **kw), path, preview)
    save(sheet(builder, left=True, **kw), path.replace(".png", "_izq.png"), 0)


def vertical_car(body: Ramp, taxi=False):
    """Hoja de 2 frames verticales (frame 0 = frente bajando Sur, frame 1 = trasera subiendo Norte)."""
    W, H = 34, 52
    out = new(W * 2, H)
    for idx in range(2):
        img = new(W, H)
        # Sombra y llantas
        rect(img, 4, 44, 9, 50, TIRE.base)
        rect(img, 24, 44, 29, 50, TIRE.base)
        # Techo visto en 3/4 y carrocería
        rect(img, 5, 10, 28, 45, body.base)
        hline(img, 6, 27, 10, body.hl)
        rect(img, 7, 13, 26, 25, body.hl)
        # Parabrisas / luneta
        rect(img, 7, 25, 26, 33, GLASS_V.base)
        hline(img, 8, 25, 26, GLASS_V.hl)
        frame(img, 6, 24, 27, 34, OUT)
        # Capó / baúl
        rect(img, 5, 34, 28, 44, body.shadow)
        if idx == 0:
            # Frente: parrilla y faros blancos
            rect(img, 11, 38, 22, 42, IRON.dark)
            rect(img, 6, 37, 10, 41, HEAD)
            rect(img, 23, 37, 27, 41, HEAD)
        else:
            # Trasera: luces rojas y placa
            rect(img, 6, 36, 11, 40, TAIL)
            rect(img, 22, 36, 27, 40, TAIL)
            rect(img, 14, 38, 19, 41, WHITE_PAINT.hl)
        if taxi:
            rect(img, 10, 11, 23, 21, YELLOW.base)
            frame(img, 9, 10, 24, 22, OUT)
            city_art_lib.text(img, 11, 12, "TX", OUT)
        outline(img)
        out.alpha_composite(img, (idx * W, 0))
    return out


def vertical_minibus(body: Ramp, stripe):
    """Minibús Hiace vertical (2 frames: frame 0 bajando Sur, frame 1 subiendo Norte)."""
    W, H = 38, 60
    out = new(W * 2, H)
    for idx in range(2):
        img = new(W, H)
        rect(img, 4, 52, 10, 58, TIRE.base)
        rect(img, 27, 52, 33, 58, TIRE.base)
        rect(img, 5, 8, 32, 53, body.base)
        rect(img, 7, 10, 30, 26, body.hl)
        rect(img, 5, 39, 32, 43, stripe)
        rect(img, 7, 26, 30, 36, GLASS_V.base)
        frame(img, 6, 25, 31, 37, OUT)
        if idx == 0:
            rect(img, 6, 44, 11, 48, HEAD)
            rect(img, 26, 44, 31, 48, HEAD)
            rect(img, 12, 45, 25, 49, IRON.dark)
            rect(img, 11, 14, 26, 23, rgb("1a2430"))
            city_art_lib.text(img, 13, 14, "PU", rgb("88e0ff"))
        else:
            rect(img, 6, 44, 11, 48, TAIL)
            rect(img, 26, 44, 31, 48, TAIL)
            rect(img, 15, 45, 22, 49, WHITE_PAINT.hl)
        outline(img)
        out.alpha_composite(img, (idx * W, 0))
    return out


def main():
    d = "assets/sprites/vehicles/v2/"
    cream = ramp("fbf7ee", "ece6d8", "c8c0ae", "8c8474")
    save_both(hiace, d + "minibus_131.png", 4, body=cream, stripe1=BLUE.base, stripe2=RED.base, rack=True,
              route="131", side_text="PEREZ", weathered=True, seed=131)
    save_both(hiace, d + "minibus_verde.png", 3, body=cream, stripe1=GREEN.base, stripe2=YELLOW.base,
              route="273", side_text="CEJA", seed=273)
    save_both(hiace, d + "minibus_celeste.png", 3, body=ramp("c8e2ee", "a8cee0", "84aec4", "5a8094"),
              stripe1=WHITE_PAINT.hl, stripe2=BLUE.shadow, route="212", side_text="PRADO", seed=212)
    save_both(hiace, d + "minibus_rojo.png", 3, body=ramp("f0f0ec", "dcdcd6", "b6b6ae", "7e7e78"),
              stripe1=RED.base, stripe2=ORANGE.base, rack=True, route="5", side_text="VILLA", seed=5, weathered=True)
    save_both(sedan, d + "taxi_blanco.png", 3, body=ramp("fafaf6", "e6e6e0", "c2c2ba", "86867e"), taxi=True)
    save_both(sedan, d + "taxi_radio.png", 3, body=ramp("a6d2ea", "80b4d4", "5e90b2", "3e6684"), taxi=True, radio=True)
    save_both(sedan, d + "auto_rojo.png", 3, body=RED)
    save_both(sedan, d + "auto_gris.png", 3, body=ramp("9aa2ac", "7c848e", "5e666e", "40464e"))
    save_both(sedan, d + "auto_verde.png", 3, body=GREEN)
    save_both(sedan, d + "auto_beige.png", 3, body=ramp("e8d29a", "d0b674", "a89058", "74603a"))
    save_both(suv, d + "vagoneta_valdivia.png", 3, body=BLACK_PAINT, glass=GLASS_TINT)
    save_both(suv, d + "vagoneta_plata.png", 3, body=ramp("dcdcd8", "c0c0bc", "9a9a96", "6a6a66"), glass=GLASS_V)
    save_both(micro, d + "micro_azul.png", 3, top=ramp("f8eed2", "e8dab4", "c4b48c", "8a7c5c"),
              bottom=ramp("7ab4e0", "5a94c4", "44749c", "2e506e"), s1=RED.base, s2=YELLOW.base, number="2")
    save_both(micro, d + "micro_rojo.png", 3, top=ramp("f8eed2", "e8dab4", "c4b48c", "8a7c5c"),
              bottom=ramp("e88a6a", "cc6a4a", "a24e36", "6e3424"), s1=GREEN.base, s2=ORANGE.base, number="N", seed=9)
    save_both(pumakatari, d + "pumakatari.png", 2)
    save(vertical_car(ramp("fafaf6", "e6e6e0", "c2c2ba", "86867e"), taxi=True), d + "taxi_vertical.png", 2)
    save(vertical_car(RED, taxi=False), d + "auto_rojo_vertical.png", 2)
    save(vertical_minibus(ramp("fbf7ee", "ece6d8", "c8c0ae", "8c8474"), GREEN.base), d + "minibus_vertical.png", 2)


if __name__ == "__main__":
    main()
