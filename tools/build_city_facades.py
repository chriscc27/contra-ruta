"""Fachadas nuevas por barrio + fondo de ladera paceña.

Vista 3/4 frontal: solo se ve la cara sur del edificio (y el borde del techo).
El borde inferior de cada PNG es la línea de la acera (origen del Prop).
Salida: assets/sprites/props/city/*.png

Uso: python tools/build_city_facades.py
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (  # noqa: E402
    OUT, ramp, rgb, new, px, rect, hline, vline, frame, bevel, plaster, bricks, tiles_roof, tin_roof,
    window, shutters, iron_balcony, wooden_balcony, door, rolling_shutter, awning, sign, text, text_size,
    darker, lighter, outline, save,
    WHITE_PAINT, CREAM, OCHRE, TERRACOTTA, COLONIAL_BLUE, COLONIAL_GREEN, PINK, CONCRETE, DARK_CONCRETE,
    GLASS, GLASS_DARK, BRICK, WOOD, WOOD_DARK, IRON, TILE_ROOF, TIN, STONE, METAL, RED, BLUE, YELLOW,
    GREEN, ORANGE, TEAL, BLACK_PAINT, SILVER,
)

D = "assets/sprites/props/city/"


def zocalo(img, h=8, r=STONE):
    """Zócalo de piedra al pie del muro."""
    y0 = img.height - h
    rect(img, 0, y0, img.width - 1, img.height - 1, r.base)
    hline(img, 0, img.width - 1, y0, r.hl)
    for x in range(0, img.width, 16):
        vline(img, x, y0 + 1, img.height - 1, r.shadow)
    hline(img, 0, img.width - 1, img.height - 1, r.dark)


def cornice(img, y, r=WHITE_PAINT, h=4):
    rect(img, 0, y, img.width - 1, y + h - 1, r.base)
    hline(img, 0, img.width - 1, y, r.hl)
    hline(img, 0, img.width - 1, y + h - 1, r.shadow)
    hline(img, 0, img.width - 1, y + h, OUT)


def pilasters(img, xs, y0, y1, r=WHITE_PAINT, w=4):
    for x in xs:
        rect(img, x, y0, x + w - 1, y1, r.base)
        vline(img, x, y0, y1, r.hl)
        vline(img, x + w - 1, y0, y1, r.shadow)


def goods(img, x0, y0, x1, y1, seed, palette=None):
    """Estantes de tienda con mercadería de colores."""
    rng = random.Random(seed)
    palette = palette or [RED.base, YELLOW.base, BLUE.base, GREEN.base, ORANGE.base, WHITE_PAINT.hl, PINK.base]
    rect(img, x0, y0, x1, y1, rgb("3a2e2a"))
    for y in range(y0 + 2, y1 - 1, 7):
        hline(img, x0, x1, y + 5, WOOD.shadow)
        x = x0 + 1
        while x < x1 - 2:
            w = rng.randint(2, 4)
            h = rng.randint(3, 5)
            c = rng.choice(palette)
            rect(img, x, y + 5 - h, min(x + w - 1, x1 - 1), y + 4, c)
            px(img, x, y + 5 - h, lighter(c, 1.25))
            x += w + 1


def produce(img, x0, y, x1, seed):
    """Cajones de fruta y verdura apilados."""
    rng = random.Random(seed)
    fruits = [rgb("f08a24"), rgb("f4d23a"), rgb("d63a2a"), rgb("6aaa3a"), rgb("8a3a8a"), rgb("e86a50")]
    x = x0
    while x < x1 - 10:
        w = rng.randint(12, 16)
        bevel(img, x, y + 6, x + w - 1, y + 13, WOOD)
        c = rng.choice(fruits)
        for fx in range(x + 1, x + w - 1):
            for fy in range(y, y + 6):
                if (fx + fy) % 2 == 0 or fy > y + 2:
                    px(img, fx, fy + (1 if (fx % 3 == 0 and fy == y) else 0), c if (fx * 7 + fy) % 5 else lighter(c, 1.3))
        hline(img, x, x + w - 1, y - 1, OUT)
        x += w + 2


def clothes(img, x0, y0, x1, seed):
    """Prendas colgadas en un fierro (comercio popular)."""
    rng = random.Random(seed)
    hline(img, x0, x1, y0, IRON.base)
    x = x0 + 1
    cols = [RED.base, BLUE.base, YELLOW.base, GREEN.base, PINK.base, rgb("2a2a3a"), ORANGE.base, TEAL.base]
    while x < x1 - 8:
        c = rng.choice(cols)
        kind = rng.random()
        if kind < 0.5:  # polera
            rect(img, x, y0 + 2, x + 7, y0 + 4, c)
            rect(img, x + 2, y0 + 2, x + 5, y0 + 12, c)
            vline(img, x + 5, y0 + 3, y0 + 12, darker(c))
            frame(img, x + 1, y0 + 1, x + 6, y0 + 13, OUT)
        else:  # pantalón / chompa larga
            rect(img, x + 1, y0 + 2, x + 6, y0 + 14, c)
            vline(img, x + 3, y0 + 7, y0 + 14, darker(c, 0.6))
            frame(img, x, y0 + 1, x + 7, y0 + 15, OUT)
        vline(img, x + 3, y0, y0 + 1, IRON.hl)
        x += 9


# ---------------------------------------------------------------- SAN PEDRO

def mercado_rodriguez():
    img = new(320, 192)
    plaster(img, 0, 24, 319, 191, CREAM, seed=11)
    # Remate superior con letrero grande
    rect(img, 0, 10, 319, 24, CREAM.shadow)
    cornice(img, 22, WHITE_PAINT)
    sign(img, 70, 6, 180, 14, "MERCADO RODRÍGUEZ", ramp("3a6a4a", "2a5438", "1e3e2a", "122818"), rgb("f4e8c0"))
    # Piso superior
    for x in range(14, 310, 38):
        window(img, x, 40, 22, 30, GLASS, WHITE_PAINT, panes=4)
    cornice(img, 82, WHITE_PAINT)
    pilasters(img, [0, 104, 212, 316], 86, 184, WHITE_PAINT, 4)
    # Tres arcos con puestos de verdura
    for i, x in enumerate((14, 118, 226)):
        rect(img, x, 104, x + 79, 183, rgb("4a3a30"))
        for k in range(40):
            yy = 104 - int((1 - ((k - 40) / 40) ** 2) ** 0.5 * 12)
            vline(img, x + k, yy, 104, rgb("4a3a30"))
            vline(img, x + 79 - k, yy, 104, rgb("4a3a30"))
        awning(img, x + 2, 108, 76, 8, rgb("3a78c8"), rgb("2a5ca0"), stripe=8)
        goods(img, x + 4, 120, x + 75, 150, seed=30 + i, palette=[rgb("f08a24"), rgb("f4d23a"), rgb("d63a2a"), rgb("6aaa3a"), rgb("c8a060")])
        produce(img, x + 2, 164, x + 78, seed=40 + i)
        frame(img, x - 1, 92, x + 80, 184, OUT)
    zocalo(img)
    return outline(img)


def salteneria():
    img = new(192, 176)
    tiles_roof(img, 0, 0, 191, 14, TILE_ROOF, seed=21)
    plaster(img, 0, 16, 191, 175, OCHRE, seed=22)
    cornice(img, 16, WHITE_PAINT, 3)
    wooden_balcony(img, 58, 36, 76, 30)
    for x in (16, 150):
        window(img, x, 34, 24, 30, GLASS, WHITE_PAINT, panes=2)
        shutters(img, x, 34, 24, 30, COLONIAL_GREEN)
    cornice(img, 84, WHITE_PAINT, 3)
    sign(img, 34, 92, 124, 14, "SALTEÑERÍA", ramp("e04a3a", "c03028", "902018", "601010"), rgb("fff2c8"))
    awning(img, 10, 110, 172, 8, rgb("e84a3a"), rgb("f6efe4"), stripe=8)
    # Vitrina con salteñas
    bevel(img, 16, 132, 110, 166, WOOD)
    rect(img, 20, 134, 106, 152, GLASS.hl)
    for x in range(24, 104, 9):
        rect(img, x, 145, x + 6, 150, rgb("d88a3a"))
        hline(img, x + 1, x + 5, 144, rgb("f0b060"))
        px(img, x + 3, 145, rgb("9a5a20"))
    text(img, 30, 155, "DE POLLO · CARNE", rgb("fff2c8"))
    door(img, 128, 122, 40, 52, WOOD_DARK, glass_top=True)
    zocalo(img, 6)
    return outline(img)


def casa_balcon():
    img = new(192, 192)
    tiles_roof(img, 0, 0, 191, 16, TILE_ROOF, seed=31)
    plaster(img, 0, 18, 191, 191, COLONIAL_BLUE, seed=32)
    cornice(img, 18, WHITE_PAINT, 3)
    wooden_balcony(img, 18, 40, 64, 34, WOOD)
    wooden_balcony(img, 110, 40, 64, 34, WOOD)
    cornice(img, 96, WHITE_PAINT, 3)
    door(img, 76, 122, 40, 62, WOOD_DARK, arch=True)
    for x in (22, 142):
        window(img, x, 120, 28, 36, GLASS, WHITE_PAINT, panes=4)
        iron_balcony(img, x, 150, 28)
    # Farol colonial
    rect(img, 62, 112, 66, 120, IRON.base)
    rect(img, 61, 113, 67, 118, rgb("f4dc8a"))
    frame(img, 60, 111, 68, 121, OUT)
    zocalo(img, 8)
    return outline(img)


def abarrotes():
    img = new(128, 176)
    # Segundo piso en ladrillo visto, con fierros de construcción (obra "en espera")
    bricks(img, 0, 22, 127, 92, BRICK, seed=41)
    for x in (6, 40, 84, 120):
        vline(img, x, 6, 22, rgb("6a4a3a"))
        px(img, x, 5, rgb("8a6a5a"))
    window(img, 14, 38, 30, 28, GLASS, CONCRETE, panes=2, curtain=rgb("c86a8a"))
    window(img, 80, 38, 30, 28, GLASS, CONCRETE, panes=2)
    hline(img, 0, 127, 22, OUT)
    plaster(img, 0, 92, 127, 175, ramp("f4e08a", "e4c860", "bea446", "86722e"), seed=42)
    cornice(img, 92, WHITE_PAINT, 3)
    sign(img, 10, 100, 108, 14, "ABARROTES", ramp("2a6ab0", "1e5090", "163c6c", "0e2848"), rgb("fff6d0"))
    rolling_shutter(img, 12, 120, 64, 50, open_frac=0.7)
    goods(img, 12, 136, 75, 168, seed=43)
    door(img, 88, 120, 28, 52, WOOD)
    # Cajas de refresco en la puerta
    for i, c in enumerate((RED.base, YELLOW.base)):
        bevel(img, 80 + i * 0, 160 - i * 6, 87, 165 - i * 6, ramp("e05a4a", "c03c32", "922a24", "601a18") if i == 0 else YELLOW)
    zocalo(img, 6)
    return outline(img)


# ---------------------------------------------------------------- OBELISCO

def edificio_oficinas():
    img = new(256, 256)
    rect(img, 0, 0, 255, 255, CONCRETE.base)
    plaster(img, 0, 0, 255, 255, CONCRETE, seed=51, stains=0.03, cracks=False)
    rect(img, 0, 0, 255, 6, DARK_CONCRETE.base)
    hline(img, 0, 255, 6, OUT)
    # Rejilla de pisos con vidrio azul
    for floor_y in range(14, 190, 34):
        hline(img, 0, 255, floor_y - 2, CONCRETE.hl)
        for x in range(10, 246, 30):
            rect(img, x, floor_y, x + 25, floor_y + 24, GLASS.base)
            rect(img, x, floor_y + 12, x + 25, floor_y + 24, GLASS.shadow)
            for i in range(0, 20, 6):
                px(img, x + 3 + i // 2, floor_y + 2 + i // 3, GLASS.hl)
            vline(img, x + 13, floor_y, floor_y + 24, DARK_CONCRETE.shadow)
            frame(img, x - 1, floor_y - 1, x + 26, floor_y + 25, OUT)
        hline(img, 0, 255, floor_y + 27, CONCRETE.shadow)
    # Planta baja: columnas y lobby vidriado
    rect(img, 0, 196, 255, 255, DARK_CONCRETE.base)
    for x in range(0, 256, 42):
        rect(img, x, 196, x + 7, 255, CONCRETE.base)
        vline(img, x, 196, 255, CONCRETE.hl)
        vline(img, x + 7, 196, 255, CONCRETE.shadow)
    rect(img, 92, 214, 162, 255, GLASS_DARK.base)
    vline(img, 127, 214, 255, METAL.base)
    frame(img, 91, 213, 163, 255, METAL.shadow)
    text(img, 86, 202, "EDIFICIO ILLIMANI", METAL.hl, shadow=OUT)
    hline(img, 0, 255, 255, OUT)
    return outline(img)


def casa_cambio():
    img = new(160, 192)
    plaster(img, 0, 8, 159, 191, ramp("e8e0d4", "d4cab8", "aea28e", "7a705e"), seed=61, stains=0.04)
    rect(img, 0, 0, 159, 8, DARK_CONCRETE.base)
    hline(img, 0, 159, 8, OUT)
    for y in (22, 66):
        for x in (14, 62, 110):
            window(img, x, y, 34, 30, GLASS, WHITE_PAINT, panes=2)
        # Aire acondicionado
        bevel(img, 130, y + 34, 146, y + 40, METAL)
    sign(img, 8, 106, 144, 16, "CASA DE CAMBIO", ramp("4ab06a", "2a9050", "1e6e3a", "124a26"), rgb("f6fff0"))
    rect(img, 8, 128, 151, 184, GLASS_DARK.base)
    rect(img, 8, 128, 151, 140, GLASS_DARK.hl)
    frame(img, 7, 127, 152, 185, OUT)
    # Pizarra de cotizaciones
    bevel(img, 18, 142, 76, 176, BLACK_PAINT)
    text(img, 22, 145, "$ COMPRA", rgb("8af08a"))
    text(img, 22, 155, "$ VENTA", rgb("f0d06a"))
    text(img, 22, 165, "EUROS", rgb("a0c8ff"))
    door(img, 98, 140, 36, 44, ramp("c8ccd2", "a8acb4", "8a8e96", "5e626a"), glass_top=True)
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def banco():
    img = new(256, 224)
    plaster(img, 0, 16, 255, 223, STONE, seed=71, stains=0.03, cracks=False)
    rect(img, 0, 0, 255, 16, STONE.shadow)
    for x in range(0, 256, 12):
        rect(img, x, 2, x + 6, 10, STONE.base)
    cornice(img, 16, STONE, 6)
    sign(img, 48, 28, 160, 14, "BANCO ANDINO", ramp("2a4a8a", "1e3a70", "162a52", "0e1c36"), rgb("f0d890"))
    for x in (14, 70, 158, 214):
        window(img, x, 52, 28, 46, GLASS, STONE, panes=4)
    cornice(img, 104, STONE, 4)
    # Columnas clásicas
    for x in range(10, 250, 40):
        rect(img, x, 112, x + 11, 216, STONE.hl)
        vline(img, x + 11, 112, 216, STONE.shadow)
        vline(img, x + 4, 116, 212, STONE.base)
        rect(img, x - 2, 110, x + 13, 113, STONE.base)
        rect(img, x - 2, 214, x + 13, 217, STONE.base)
        frame(img, x - 3, 109, x + 14, 218, OUT)
    door(img, 104, 140, 48, 76, ramp("8a6a4a", "6a4c32", "4c3422", "302014"), glass_top=True)
    # Cajero automático
    bevel(img, 176, 150, 196, 196, METAL)
    rect(img, 180, 156, 192, 166, GLASS_DARK.base)
    text(img, 172, 140, "24 HRS", rgb("2a4a8a"))
    zocalo(img, 8)
    return outline(img)


def hotel():
    img = new(192, 240)
    plaster(img, 0, 6, 191, 239, ramp("f0d8c8", "dcbca8", "b49684", "7c6658"), seed=81, stains=0.04)
    rect(img, 0, 0, 191, 6, TERRACOTTA.shadow)
    hline(img, 0, 191, 6, OUT)
    for y in range(18, 170, 38):
        for x in (14, 78, 142):
            window(img, x, y, 34, 26, GLASS, WHITE_PAINT, panes=2, lit=(x + y) % 3 == 0)
            iron_balcony(img, x, y + 18, 34)
    # Letrero vertical
    bevel(img, 4, 30, 14, 150, ramp("e05a4a", "c03c32", "922a24", "601a18"))
    for i, ch in enumerate("HOTEL"):
        text(img, 7, 40 + i * 12, ch, rgb("fff0c0"))
    awning(img, 50, 180, 92, 8, rgb("7a2a2a"), rgb("9a3a3a"), stripe=92)
    text(img, 66, 181, "HOTEL SAJAMA", rgb("f6e0b0"))
    door(img, 76, 196, 40, 40, WOOD_DARK, glass_top=True)
    for x in (16, 140):
        window(img, x, 198, 36, 30, GLASS, WHITE_PAINT, panes=4, lit=True)
    zocalo(img, 6)
    return outline(img)


# ---------------------------------------------------------------- PÉREZ VELASCO

def galeria():
    img = new(256, 192)
    plaster(img, 0, 10, 255, 191, ramp("dcd0e4", "c4b4d0", "9c8cac", "6a5c7a"), seed=91, stains=0.05)
    rect(img, 0, 0, 255, 10, DARK_CONCRETE.base)
    hline(img, 0, 255, 10, OUT)
    sign(img, 40, 18, 176, 16, "GALERÍA LA PÉREZ", ramp("f4c43a", "e0a828", "b08020", "785616"), rgb("3a1e40"))
    for x in (12, 76, 140, 204):
        window(img, x, 44, 40, 34, GLASS, WHITE_PAINT, panes=2, curtain=rgb("e86a6a") if x % 3 else None)
    # Banners colgando
    for x, c in ((60, RED.base), (128, BLUE.base), (190, GREEN.base)):
        rect(img, x, 40, x + 8, 76, c)
        text(img, x + 2, 44, "%", rgb("ffffff"))
        frame(img, x - 1, 39, x + 9, 77, OUT)
    cornice(img, 86, WHITE_PAINT, 3)
    # Entrada central de la galería con pasillo oscuro
    rect(img, 100, 100, 156, 191, rgb("2e2630"))
    for y in range(110, 190, 10):
        hline(img, 104, 152, y, rgb("4a3e4a"))
    frame(img, 99, 99, 157, 191, OUT)
    # Locales laterales con ropa colgada y zapatillas
    for x0, seed in ((6, 92), (162, 93)):
        rect(img, x0, 100, x0 + 87, 184, rgb("3a2e2a"))
        clothes(img, x0 + 2, 104, x0 + 86, seed)
        goods(img, x0 + 2, 124, x0 + 85, 150, seed, palette=[rgb("f4f4f4"), RED.base, BLUE.base, rgb("2a2a2a"), YELLOW.base])
        frame(img, x0 - 1, 99, x0 + 88, 185, OUT)
        # Zapatillas en exhibición
        for k in range(6):
            sx = x0 + 6 + k * 13
            rect(img, sx, 168, sx + 8, 172, rgb("f4f4f4") if k % 2 else RED.base)
            hline(img, sx, sx + 8, 173, rgb("2a2a2a"))
    zocalo(img, 6)
    return outline(img)


def celulares():
    img = new(160, 176)
    plaster(img, 0, 12, 159, 175, ramp("f8f0c0", "ecdc90", "c8b468", "8c7c44"), seed=101)
    rect(img, 0, 0, 159, 12, BRICK.shadow)
    bricks(img, 0, 0, 159, 11, BRICK, seed=102)
    hline(img, 0, 159, 12, OUT)
    window(img, 16, 26, 40, 32, GLASS, WHITE_PAINT)
    window(img, 104, 26, 40, 32, GLASS, WHITE_PAINT)
    sign(img, 6, 70, 148, 16, "CELULARES · CHIPS", ramp("f04a3a", "d82e24", "a02018", "681010"), rgb("ffff80"))
    rect(img, 8, 92, 151, 170, rgb("2a2430"))
    frame(img, 7, 91, 152, 171, OUT)
    # Vitrina de celulares y fundas
    bevel(img, 14, 140, 146, 166, METAL)
    rect(img, 18, 142, 142, 152, GLASS.hl)
    for x in range(20, 140, 10):
        rect(img, x, 144, x + 5, 151, BLACK_PAINT.base)
        rect(img, x + 1, 145, x + 4, 149, rgb("6ab0e8") if x % 20 else rgb("e86ab0"))
    for x in range(14, 146, 7):
        rect(img, x, 98, x + 4, 106, [RED.base, YELLOW.base, BLUE.base, GREEN.base, PINK.base][x % 5])
        vline(img, x + 2, 94, 97, IRON.hl)
    text(img, 46, 116, "ACCESORIOS", rgb("ffe080"))
    text(img, 40, 126, "REPARACIONES", rgb("80e0ff"))
    zocalo(img, 5)
    return outline(img)


def pension():
    img = new(192, 176)
    tiles_roof(img, 0, 0, 191, 12, TILE_ROOF, seed=111)
    plaster(img, 0, 14, 191, 175, ramp("d8e8c8", "bcd4a8", "98b084", "687c58"), seed=112)
    cornice(img, 14, WHITE_PAINT, 3)
    for x in (18, 80, 142):
        window(img, x, 32, 32, 34, GLASS, WHITE_PAINT, panes=4, curtain=rgb("f0e0b0"))
    sign(img, 22, 80, 148, 14, "PENSIÓN DOÑA EMMA", ramp("fff6e0", "f0e2c0", "c8b894", "8c7e60"), rgb("7a2a1a"))
    door(img, 76, 104, 40, 70, WOOD)
    # Pizarra del almuerzo
    bevel(img, 14, 108, 64, 160, ramp("4a6a50", "2e4a36", "203626", "142418"))
    frame(img, 13, 107, 65, 161, WOOD.base)
    text(img, 18, 112, "ALMUERZO", rgb("f4f4e8"))
    text(img, 18, 122, "SOPA+", rgb("f4d860"))
    text(img, 18, 131, "SEGUNDO", rgb("f4d860"))
    text(img, 22, 145, "12 Bs.", rgb("ff9a8a"))
    window(img, 128, 108, 48, 40, GLASS, WHITE_PAINT, panes=4, lit=True)
    zocalo(img, 6)
    return outline(img)


def ferreteria():
    img = new(192, 176)
    plaster(img, 0, 10, 191, 175, ramp("d0d4dc", "b4bac4", "8e96a2", "5e6672"), seed=121)
    rect(img, 0, 0, 191, 10, DARK_CONCRETE.base)
    hline(img, 0, 191, 10, OUT)
    for x in (16, 80, 144):
        window(img, x, 24, 32, 30, GLASS, WHITE_PAINT, panes=2)
    sign(img, 16, 68, 160, 16, "FERRETERÍA EL TORNILLO", ramp("f0a030", "d88218", "a46010", "6a3e0a"), rgb("2a1a10"))
    rect(img, 8, 92, 183, 170, rgb("362e2a"))
    frame(img, 7, 91, 184, 171, OUT)
    # Herramientas colgadas: llaves, martillos, sogas, baldes
    for x in range(14, 180, 12):
        kind = (x // 12) % 4
        vline(img, x + 3, 94, 97, IRON.hl)
        if kind == 0:
            vline(img, x + 3, 98, 112, METAL.base)
            rect(img, x + 1, 98, x + 5, 100, METAL.hl)
        elif kind == 1:
            vline(img, x + 3, 98, 114, WOOD.base)
            rect(img, x, 98, x + 6, 101, IRON.base)
        elif kind == 2:
            for k in range(5):
                hline(img, x + 1, x + 6, 99 + k * 3, rgb("c8a868"))
        else:
            rect(img, x, 102, x + 7, 112, [RED.base, BLUE.base, GREEN.base][x % 3])
            hline(img, x, x + 7, 102, lighter([RED.base, BLUE.base, GREEN.base][x % 3]))
    goods(img, 14, 126, 120, 164, seed=122, palette=[METAL.base, IRON.base, YELLOW.base, RED.base, rgb("c8a868")])
    door(img, 132, 120, 40, 50, ramp("c8ccd2", "a8acb4", "8a8e96", "5e626a"), glass_top=True)
    zocalo(img, 5)
    return outline(img)


# ---------------------------------------------------------------- FONDO DE LADERA

def fondo_ladera():
    """Ladera paceña de 640×192 que se repite: cielo, Illimani y casitas de ladrillo."""
    W, H = 640, 192
    img = new(W, H)
    for y in range(H):
        t = y / 70
        c = (int(150 + 60 * t), int(190 + 40 * t), int(226 + 14 * t), 255) if y < 70 else (0, 0, 0, 0)
        if y < 70:
            hline(img, 0, W - 1, y, (min(c[0], 220), min(c[1], 232), min(c[2], 244), 255))
    # Illimani (tres picos nevados)
    snow, snow_s, rock = rgb("f6f8fc"), rgb("c8d4e4"), rgb("8a96aa")
    for cx, peak, half in ((140, 12, 70), (210, 6, 80), (290, 16, 66)):
        for y in range(peak, 72):
            span = int((y - peak) * half / 60)
            for x in range(cx - span, cx + span + 1):
                c = snow if y < peak + 30 or (x + y) % 7 else snow_s
                if x > cx and (x - cx) > span * 0.4:
                    c = snow_s if y < peak + 34 else rock
                px(img, x % W, y, c)
    rng = random.Random(7)
    # Cerros pardos
    for x in range(W):
        top = 52 + int(10 * __import__("math").sin(x / 53.0) + 6 * __import__("math").sin(x / 17.0))
        vline(img, x, top, H - 1, rgb("a07a5a") if top % 2 else rgb("98724f"))
    # Casitas de ladrillo apiladas en la ladera (más densas abajo)
    bricks_cols = [rgb("b0603e"), rgb("a2563a"), rgb("c06c48"), rgb("965034"), rgb("b4805c")]
    for row in range(12):
        y = 62 + row * 11
        n = 22 + row * 3
        for _ in range(n):
            w = rng.randint(10, 18)
            h = rng.randint(7, 11)
            x = rng.randint(0, W - 1)
            c = rng.choice(bricks_cols)
            if rng.random() < 0.15:
                c = rng.choice([rgb("d8c8a8"), rgb("8ab0c8"), rgb("e0b070")])
            for xx in range(x, x + w):
                rect(img, xx % W, y, xx % W, y + h, c)
                if (xx - x) % 4 == 0:
                    px(img, xx % W, y + h // 2, darker(c, 0.8))
            # Ventanita y techo de calamina
            wx = x + rng.randint(2, w - 4)
            rect(img, wx % W, y + 3, (wx + 2) % W, y + 5, rgb("2e3440"))
            for xx in range(x - 1, x + w + 1):
                px(img, xx % W, y - 1, rgb("b8bcc0") if xx % 2 else rgb("8a8e94"))
                px(img, xx % W, y + h + 1, darker(c, 0.6))
    # Bruma inferior para que se lea como fondo
    for y in range(140, H):
        a = int(140 * (y - 140) / 52)
        for x in range(W):
            r, g, b, al = img.getpixel((x, y))
            k = a / 255
            img.putpixel((x, y), (int(r * (1 - k) + 150 * k), int(g * (1 - k) + 140 * k), int(b * (1 - k) + 132 * k), al))
    return img


def main():
    items = {
        "mercado_rodriguez": mercado_rodriguez, "salteneria": salteneria, "casa_balcon": casa_balcon,
        "abarrotes": abarrotes, "edificio_oficinas": edificio_oficinas, "casa_cambio": casa_cambio,
        "banco": banco, "hotel": hotel, "galeria": galeria, "celulares": celulares, "pension": pension,
        "ferreteria": ferreteria,
    }
    for name, fn in items.items():
        save(fn(), D + name + ".png", 2)
    save(fondo_ladera(), D + "fondo_ladera.png", 1)


if __name__ == "__main__":
    main()
