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


# ---------------------------------------------------------------- EL PRADO

def casa_prado():
    """Casona señorial ecléctica de principios s. XX (estilo Machicado / Núñez del Arco)."""
    img = new(224, 192)
    wall = ramp("f0dcd4", "dcc0b6", "b6968c", "7c625a")
    plaster(img, 0, 14, 223, 191, wall, seed=131, stains=0.04)
    # Remate republicano con frontón central y balaustrada
    rect(img, 0, 6, 223, 14, WHITE_PAINT.base)
    cornice(img, 14, WHITE_PAINT, 4)
    for x in range(8, 218, 12):
        rect(img, x, 8, x + 5, 13, wall.shadow)
    bevel(img, 76, 2, 147, 13, WHITE_PAINT)
    text(img, 88, 4, "CASA 1918", CREAM.dark)
    pilasters(img, [0, 70, 150, 220], 18, 184, WHITE_PAINT, 4)
    # Piso superior: ventanales franceses y balcones de fierro forjado
    for x in (18, 92, 168):
        window(img, x, 26, 38, 44, GLASS, WHITE_PAINT, panes=4, curtain=rgb("e8dcc4"))
        iron_balcony(img, x - 2, 62, 42)
    cornice(img, 84, WHITE_PAINT, 4)
    # Planta baja: Café Literario tradicional y zaguán señorial
    sign(img, 14, 96, 128, 14, "CAFÉ LITERARIO", ramp("4a3228", "36221a", "241610", "160c08"), rgb("f6df98"))
    awning(img, 12, 112, 132, 9, rgb("7e2830"), rgb("f0e4cc"), stripe=8)
    window(img, 16, 126, 54, 42, GLASS, WOOD, panes=4, lit=True)
    door(img, 86, 124, 44, 60, WOOD_DARK, arch=True, glass_top=True)
    window(img, 164, 110, 40, 48, GLASS, WHITE_PAINT, panes=4, curtain=rgb("d6a498"))
    zocalo(img, 8, STONE)
    return outline(img)


def cine_monje():
    """Homenaje al histórico Cine Monje Campero (Art Déco 1941, El Prado)."""
    img = new(256, 192)
    cream = ramp("f6ecd4", "e4d4b4", "beaa88", "847256")
    burgundy = ramp("9a2c38", "78202a", "56141c", "380a10")
    gold_t = ramp("f4d068", "d6a838", "a07820", "684c10")
    plaster(img, 0, 12, 255, 191, cream, seed=141, stains=0.03, cracks=False)
    # Corona Art Déco escalonada en tonos crema y borgoña
    rect(img, 0, 10, 255, 18, burgundy.base)
    rect(img, 64, 3, 191, 14, burgundy.hl)
    rect(img, 96, 0, 159, 10, gold_t.base)
    tw, _ = text_size("1941")
    text(img, 128 - tw // 2, 2, "1941", burgundy.dark)
    pilasters(img, [0, 48, 204, 252], 18, 184, cream, 4)
    # Ventanales verticales Art Déco laterales
    for x in (14, 18, 220, 224):
        window(img, x if x in (14, 220) else x + 10, 26, 14, 52, GLASS, burgundy, panes=2, lit=True)
    # Marquesina luminosa central
    bevel(img, 42, 74, 213, 104, burgundy)
    frame(img, 44, 76, 211, 102, gold_t.base)
    for bx in range(46, 210, 8):
        px(img, bx, 76, gold_t.hl)
        px(img, bx, 102, gold_t.hl)
    rect(img, 48, 80, 207, 98, rgb("fff6de"))
    tw1, _ = text_size("CINE MONJE")
    text(img, 128 - tw1 // 2, 81, "CINE MONJE", burgundy.dark)
    tw2, _ = text_size("HOY ESTRENO")
    text(img, 128 - tw2 // 2, 90, "HOY ESTRENO", rgb("a03228"))
    # Carteleras de estreno iluminadas a ambos lados
    for cx, title in ((12, "HOY"), (208, "18h")):
        bevel(img, cx, 114, cx + 35, 168, gold_t)
        rect(img, cx + 3, 118, cx + 32, 164, rgb("2a3a58"))
        rect(img, cx + 6, 122, cx + 29, 146, rgb("d87a48") if cx < 100 else rgb("5a9ab8"))
        twc, _ = text_size(title)
        text(img, cx + 18 - twc // 2, 152, title, gold_t.hl)
    # Lobby oscuro, boletería central y doble puerta de bronce
    rect(img, 54, 114, 201, 184, rgb("2a1a1c"))
    door(img, 62, 126, 38, 58, burgundy, glass_top=True)
    door(img, 156, 126, 38, 58, burgundy, glass_top=True)
    bevel(img, 106, 122, 149, 184, gold_t)
    rect(img, 112, 128, 143, 148, GLASS.hl)
    twb, _ = text_size("BOLETERÍA")
    text(img, 128 - twb // 2, 112, "BOLETERÍA", rgb("fff0c8"))
    zocalo(img, 7, burgundy)
    return outline(img)


def edif_valdivia():
    """Torre corporativa ~1980 (Inversiones Valdivia S.A.) con cámara y portón de carga."""
    img = new(288, 256)
    plaster(img, 0, 0, 287, 255, DARK_CONCRETE, seed=151, stains=0.02, cracks=False)
    # Muro cortina vidriado azul oscuro en los pisos superiores (sobresale por limit_top=0)
    for fy in range(10, 150, 34):
        hline(img, 0, 287, fy - 2, CONCRETE.hl)
        for x in range(10, 276, 34):
            rect(img, x, fy, x + 28, fy + 24, GLASS_DARK.base)
            rect(img, x, fy + 12, x + 28, fy + 24, GLASS_DARK.shadow)
            for i in range(0, 18, 6):
                px(img, x + 3 + i // 2, fy + 2 + i // 3, GLASS.hl)
            frame(img, x - 1, fy - 1, x + 29, fy + 25, OUT)
    # Friso corporativo bien visible en los 180 px inferiores
    cornice(img, 148, CONCRETE, 6)
    sign(img, 26, 158, 178, 16, "INVERSIONES VALDIVIA S.A.", ramp("182840", "121e30", "0c1422", "060a12"), rgb("f0cf70"), border=rgb("9c7c32"))
    # Planta baja con columnas de hormigón visto
    rect(img, 0, 180, 287, 255, CONCRETE.base)
    for x in (0, 56, 168, 214, 280):
        rect(img, x, 180, x + 7, 255, CONCRETE.hl)
        vline(img, x + 7, 180, 255, CONCRETE.shadow)
    # Lobby de cristal polarizado + doble puerta + CCTV de seguridad
    rect(img, 68, 192, 162, 249, GLASS_DARK.shadow)
    door(img, 90, 196, 50, 53, ramp("b8c0c8", "929aa4", "68707a", "40464e"), glass_top=True)
    frame(img, 67, 191, 163, 250, OUT)
    # Cámara CCTV sobre el acceso
    bevel(img, 146, 182, 159, 188, SILVER)
    px(img, 148, 185, RED.base)  # LED rojo de vigilancia
    # Portón vehicular lateral derecho (rampa/acceso de carga donde descarga la vagoneta)
    bevel(img, 222, 168, 276, 180, ramp("d8a030", "b88220", "885e14", "52360a"))
    text(img, 232, 170, "CARGA", rgb("201810"))
    rolling_shutter(img, 224, 186, 52, 64, open_frac=0.35, r=METAL, interior=(24, 26, 32, 255))
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def galeria_prado():
    """Galería comercial de El Prado junto al quiosco, con pasaje al baño trasero."""
    img = new(224, 192)
    wall = ramp("eee2c8", "d8c8a4", "b4a27e", "7e6e52")
    teal_tr = ramp("468078", "32645e", "224844", "142e2c")
    plaster(img, 0, 12, 223, 191, wall, seed=161, stains=0.04)
    rect(img, 0, 0, 223, 12, teal_tr.base)
    cornice(img, 12, WHITE_PAINT, 4)
    for x in (16, 70, 124, 178):
        window(img, x, 28, 30, 34, GLASS, WHITE_PAINT, panes=4, curtain=rgb("e4d0b0"))
    cornice(img, 72, WHITE_PAINT, 3)
    sign(img, 24, 78, 176, 15, "GALERÍA EL PRADO", teal_tr, rgb("f8ecd0"), border=rgb("c8a85a"))
    # Izquierda: Sastrería y Librería clásica con vitrina iluminada
    rect(img, 10, 102, 114, 184, rgb("322a26"))
    frame(img, 9, 101, 115, 185, OUT)
    goods(img, 14, 106, 74, 144, seed=162, palette=[rgb("f4f0e0"), rgb("4878a8"), rgb("b84848"), rgb("d8b058"), rgb("588858")])
    door(img, 78, 114, 32, 70, WOOD, glass_top=True)
    text(img, 14, 152, "SASTRERÍA", rgb("f6e4b8"))
    text(img, 14, 162, "LIBRERÍA", rgb("a8d8d0"))
    # Derecha: Pasillo oscuro interior hacia el baño trasero (clave del plan del Viernes)
    rect(img, 134, 102, 198, 191, rgb("222026"))
    rect(img, 140, 108, 192, 188, rgb("18161c"))
    for y in range(118, 188, 12):
        hline(img, 142, 190, y, rgb("363440"))
    frame(img, 133, 101, 199, 191, teal_tr.shadow)
    sign(img, 138, 106, 56, 13, "BAÑOS ->", ramp("f0e8c8", "dcd2aa", "b0a680", "766e52"), rgb("262018"))
    zocalo(img, 6, STONE)
    return outline(img)


# ------------------------------------------- MEGA EL PRADO: EDIFICIOS REALES LA PAZ

def edif_alameda():
    """Edificio Alameda (1967): torre icónica blanca con columnas verticales naranja-terracota."""
    img = new(256, 216)
    plaster(img, 0, 0, 255, 215, WHITE_PAINT, seed=201, stains=0.02, cracks=False)
    # Bandas verticales características naranja-terracota entre nervaduras blancas
    for bx in (14, 54, 108, 148, 202):
        rect(img, bx, 12, bx + 28, 146, TERRACOTTA.base)
        vline(img, bx, 12, 146, TERRACOTTA.hl)
        vline(img, bx + 28, 12, 146, TERRACOTTA.shadow)
        for fy in range(18, 142, 22):
            window(img, bx + 3, fy, 22, 14, GLASS_DARK, WHITE_PAINT, panes=2, lit=(fy + bx) % 44 == 0)
    cornice(img, 148, CONCRETE, 6)
    sign(img, 58, 156, 140, 14, "EDIF. ALAMEDA", ramp("382622", "241816", "18100e", "0e0806"), rgb("f6e4b8"), border=TERRACOTTA.hl)
    # Planta baja comercial moderna
    rect(img, 0, 174, 255, 215, CONCRETE.base)
    goods(img, 12, 180, 92, 208, seed=202, palette=[ORANGE.base, WHITE_PAINT.hl, BLUE.base, YELLOW.base])
    door(img, 104, 178, 46, 36, GLASS_DARK, glass_top=True)
    goods(img, 162, 180, 242, 208, seed=203, palette=[TEAL.base, CREAM.hl, RED.base])
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def edif_multicentro():
    """Torre moderna de cristal turquesa/espejo sobre zócalo comercial (sector Obelisco-Alameda)."""
    img = new(288, 208)
    plaster(img, 0, 0, 287, 207, CONCRETE, seed=211, stains=0.02, cracks=False)
    for fy in range(8, 142, 26):
        hline(img, 0, 287, fy - 2, DARK_CONCRETE.hl)
        for x in range(8, 278, 34):
            rect(img, x, fy, x + 28, fy + 20, TEAL.shadow)
            rect(img, x, fy, x + 28, fy + 10, TEAL.base)
            for i in range(0, 16, 5):
                px(img, x + 3 + i, fy + 2 + i // 2, TEAL.hl)
            frame(img, x - 1, fy - 1, x + 29, fy + 21, OUT)
    cornice(img, 142, WHITE_PAINT, 5)
    sign(img, 18, 150, 118, 14, "FARMACIA PRADO", GREEN, rgb("ffffff"))
    sign(img, 152, 150, 118, 14, "MULTICENTRO", BLUE, rgb("f6e8b8"))
    rect(img, 10, 168, 134, 202, rgb("243038"))
    goods(img, 14, 172, 82, 198, seed=212, palette=[WHITE_PAINT.hl, GREEN.hl, RED.base, BLUE.hl])
    door(img, 88, 172, 42, 30, METAL, glass_top=True)
    rect(img, 150, 168, 278, 202, rgb("242a34"))
    door(img, 160, 172, 42, 30, GLASS_DARK, glass_top=True)
    goods(img, 208, 172, 272, 198, seed=213, palette=[YELLOW.base, ORANGE.base, WHITE_PAINT.hl])
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def edif_16julio_discolandia():
    """Edificio 16 de Julio con nervaduras amarillo-ocre y marquesina de DISCOLANDIA en planta baja."""
    img = new(288, 204)
    plaster(img, 0, 0, 287, 203, CREAM, seed=221, stains=0.02, cracks=False)
    # Nervaduras verticales amarillo ocre características de la foto aérea
    for bx in range(10, 270, 28):
        rect(img, bx, 8, bx + 18, 136, OCHRE.base)
        vline(img, bx, 8, 136, OCHRE.hl)
        for fy in range(14, 132, 24):
            window(img, bx + 2, fy, 14, 16, GLASS_DARK, WHITE_PAINT, panes=1, lit=(bx + fy) % 36 == 0)
    cornice(img, 138, DARK_CONCRETE, 5)
    # Marquesina negra clásica de DISCOLANDIA
    rect(img, 4, 144, 283, 162, BLACK_PAINT.base)
    frame(img, 4, 144, 283, 162, GOLD_BAR if False else rgb("d8a840"))
    sign(img, 16, 146, 132, 14, "DISCOLANDIA", BLACK_PAINT, rgb("f8e278"), border=rgb("d8a840"))
    sign(img, 164, 146, 108, 14, "EDIF. 16 DE JULIO", ramp("58462c", "3e301e", "2a2014", "18120a"), rgb("f6ecd0"))
    # Vidriera de discos LPs / folklore + entrada comercial
    rect(img, 12, 166, 146, 198, rgb("221c20"))
    for dx in range(18, 108, 14):
        rect(img, dx, 171, dx + 10, 181, [RED.base, BLUE.base, YELLOW.base, GREEN.base][(dx // 14) % 4])
        rect(img, dx + 3, 174, dx + 7, 178, BLACK_PAINT.base)
        rect(img, dx, 184, dx + 10, 194, [ORANGE.base, WHITE_PAINT.hl, TEAL.base][(dx // 14) % 3])
    door(img, 114, 168, 30, 30, WOOD_DARK, glass_top=True)
    door(img, 176, 168, 44, 30, GLASS_DARK, glass_top=True)
    goods(img, 226, 168, 276, 196, seed=222, palette=[YELLOW.base, CREAM.hl, RED.base])
    zocalo(img, 6, STONE)
    return outline(img)


def casa_machicado():
    """Casa Machicado (1915): casona señorial Belle Époque con techo rojo y balcones."""
    img = new(256, 180)
    tiles_roof(img, 0, 0, 255, 22, TILE_ROOF, seed=231)
    plaster(img, 0, 24, 255, 179, CREAM, seed=232, stains=0.05)
    cornice(img, 24, WHITE_PAINT, 4)
    pilasters(img, [6, 84, 168, 246], 28, 174, WHITE_PAINT, 6)
    for x in (24, 104, 194):
        window(img, x, 40, 32, 42, GLASS, WHITE_PAINT, panes=4, curtain=rgb("e8c8b0"))
        iron_balcony(img, x - 3, 74, 38)
    cornice(img, 96, WHITE_PAINT, 4)
    for x in (22, 192):
        window(img, x, 112, 36, 46, GLASS, WHITE_PAINT, panes=4, lit=True)
    door(img, 104, 110, 48, 64, WOOD_DARK, glass_top=True)
    sign(img, 84, 98, 88, 12, "CASA MACHICADO", STONE, rgb("241e18"))
    zocalo(img, 6, STONE)
    return outline(img)


def galeria_prado_256():
    """Galería El Prado (256 px): sastrería, librería y pasaje 'BAÑOS ->'."""
    img = new(256, 192)
    wall = ramp("eee2c8", "d8c8a4", "b4a27e", "7e6e52")
    teal_tr = ramp("468078", "32645e", "224844", "142e2c")
    plaster(img, 0, 12, 255, 191, wall, seed=161, stains=0.04)
    rect(img, 0, 0, 255, 12, teal_tr.base)
    cornice(img, 12, WHITE_PAINT, 4)
    for x in (18, 78, 138, 198):
        window(img, x, 28, 32, 34, GLASS, WHITE_PAINT, panes=4, curtain=rgb("e4d0b0"))
    cornice(img, 72, WHITE_PAINT, 3)
    sign(img, 36, 78, 184, 15, "GALERÍA EL PRADO", teal_tr, rgb("f8ecd0"), border=rgb("c8a85a"))
    rect(img, 12, 102, 128, 184, rgb("322a26"))
    frame(img, 11, 101, 129, 185, OUT)
    goods(img, 16, 106, 82, 144, seed=162, palette=[rgb("f4f0e0"), rgb("4878a8"), rgb("b84848"), rgb("d8b058"), rgb("588858")])
    door(img, 88, 114, 34, 70, WOOD, glass_top=True)
    text(img, 16, 152, "SASTRERÍA", rgb("f6e4b8"))
    text(img, 16, 162, "LIBRERÍA", rgb("a8d8d0"))
    rect(img, 152, 102, 232, 191, rgb("222026"))
    rect(img, 158, 108, 226, 188, rgb("18161c"))
    for y in range(118, 188, 12):
        hline(img, 160, 224, y, rgb("363440"))
    frame(img, 151, 101, 233, 191, teal_tr.shadow)
    sign(img, 160, 106, 64, 13, "BAÑOS ->", ramp("f0e8c8", "dcd2aa", "b0a680", "766e52"), rgb("262018"))
    zocalo(img, 6, STONE)
    return outline(img)


def banco_bisa():
    """Edificio Banco BISA (Av. 16 de Julio 1628): cristal azul petróleo y pilares de hormigón."""
    img = new(256, 204)
    plaster(img, 0, 0, 255, 203, CONCRETE, seed=241, stains=0.02, cracks=False)
    for fy in range(10, 124, 30):
        hline(img, 0, 255, fy - 2, DARK_CONCRETE.hl)
        for x in range(12, 240, 38):
            rect(img, x, fy, x + 30, fy + 22, COLONIAL_BLUE.dark)
            rect(img, x, fy, x + 30, fy + 10, COLONIAL_BLUE.shadow)
            px(img, x + 4, fy + 3, GLASS.hl)
            frame(img, x - 1, fy - 1, x + 31, fy + 23, OUT)
    cornice(img, 138, DARK_CONCRETE, 5)
    bisa_tr = ramp("2a588a", "1c3e66", "122a48", "0a1a2e")
    sign(img, 36, 146, 184, 15, "BANCO BISA · 1628", bisa_tr, rgb("f8e27a"), border=rgb("88b4e8"))
    rect(img, 0, 164, 255, 203, DARK_CONCRETE.base)
    door(img, 88, 168, 76, 34, METAL, glass_top=True)
    # Cajero automático iluminado a la izquierda
    bevel(img, 24, 170, 56, 196, SILVER)
    rect(img, 30, 174, 50, 184, GLASS.hl)
    text(img, 28, 187, "ATM", bisa_tr.base)
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def pollo_copacabana():
    """Pollo Copacabana (El Prado): toldo rojo/amarillo vibrante y salón luminoso (<= 176 px)."""
    img = new(256, 176)
    plaster(img, 0, 6, 255, 175, CREAM, seed=251, stains=0.03)
    for x in (16, 74, 146, 204):
        window(img, x, 16, 34, 34, GLASS, WHITE_PAINT, panes=4, lit=True)
    cornice(img, 62, WHITE_PAINT, 4)
    sign(img, 32, 70, 192, 16, "POLLO COPACABANA", RED, rgb("ffe870"), border=YELLOW.hl)
    awning(img, 8, 90, 240, 10, RED.base, YELLOW.base, stripe=10)
    # Ventanal luminoso de atención al cliente
    rect(img, 16, 106, 168, 168, rgb("fff2cc"))
    frame(img, 15, 105, 169, 169, OUT)
    for px_x in range(28, 156, 28):
        rect(img, px_x, 136, px_x + 16, 162, rgb("d88a3a"))
        rect(img, px_x + 2, 122, px_x + 12, 134, rgb("425068"))
    door(img, 184, 110, 54, 58, RED, glass_top=True)
    text(img, 32, 110, "POLLO · PAPAS", RED.dark)
    zocalo(img, 6, STONE)
    return outline(img)


def hotel_plaza():
    """Hotel Plaza (1979): torre hotelera crema con franjas horizontales, marquesina y sucursal de Pizza Cono en PB."""
    img = new(256, 210)
    plaster(img, 0, 0, 255, 209, CREAM, seed=261, stains=0.02, cracks=False)
    for fy in range(10, 142, 22):
        bevel(img, 8, fy, 247, fy + 16, WHITE_PAINT)
        for wx in range(14, 240, 22):
            rect(img, wx, fy + 3, wx + 14, fy + 13, OCHRE.dark if (wx + fy) % 44 else rgb("f2d896"))
    cornice(img, 144, STONE, 5)
    # Marquesina saliente de recepción hotelera
    bevel(img, 72, 150, 200, 168, ramp("4a3228", "34221a", "241610", "140c08"))
    sign(img, 84, 152, 104, 14, "HOTEL PLAZA", ramp("4a3228", "34221a", "241610", "140c08"), rgb("f8e27c"))
    door(img, 98, 170, 76, 38, WOOD_DARK, glass_top=True)
    
    # Tienda comercial derecha (souvenirs / agencia)
    window(img, 186, 172, 54, 30, GLASS_DARK, STONE, panes=2, lit=True)
    
    # TIENDA COMERCIAL IZQUIERDA (x: 10..76): SUCURSAL OFICIAL "PIZZA CONO PUERQUITO"
    rect(img, 10, 150, 76, 208, rgb("18181b"))
    frame(img, 10, 150, 76, 208, rgb("3f3f46"))
    # Marquesina negra superior con rótulo
    rect(img, 12, 152, 74, 166, rgb("09090b"))
    # Logo chanchito rosa sonriente a la izquierda (x: 14..24, y: 153..164)
    rect(img, 14, 154, 24, 164, rgb("f472b6"))
    frame(img, 14, 154, 24, 164, rgb("be185d"))
    rect(img, 17, 159, 21, 162, rgb("fbcfe8"))
    px(img, 18, 160, rgb("be185d"))
    px(img, 20, 160, rgb("be185d"))
    px(img, 15, 153, rgb("f472b6"))
    px(img, 23, 153, rgb("f472b6"))
    px(img, 16, 157, rgb("09090b"))
    px(img, 22, 157, rgb("09090b"))
    # Texto letrero
    text(img, 26, 155, "PIZZA CONO", rgb("f59e0b"))
    
    # Ventanal mostrador térmico con iluminación cálida de filamento
    rect(img, 14, 167, 72, 197, rgb("1c1917"))
    frame(img, 14, 167, 72, 197, rgb("44403c"))
    for lx in (24, 43, 62):
        vline(img, lx, 167, 169, rgb("78716c"))
        px(img, lx, 170, rgb("fbbf24"))
        rect(img, lx - 2, 171, lx + 2, 176, rgb("fef08a", 70))
    # Conos de pizza dorados con queso fundido y pepperoni
    for cx in (22, 33, 44, 55, 64):
        px(img, cx, 193, rgb("d97706"))
        px(img, cx - 1, 192, rgb("d97706"))
        px(img, cx + 1, 192, rgb("d97706"))
        px(img, cx - 2, 191, rgb("d97706"))
        px(img, cx + 2, 191, rgb("d97706"))
        rect(img, cx - 2, 188, cx + 2, 190, rgb("fef08a"))
        px(img, cx, 189, rgb("dc2626"))
        
    # Tabique frontal con precio 5 Bs
    rect(img, 14, 198, 72, 207, rgb("27272a"))
    text(img, 32, 199, "5 Bs.", rgb("facc15"))
    
    zocalo(img, 6, STONE)
    return outline(img)


def basilica_maria_aux():
    """Basílica de María Auxiliadora (1945): doble torre, rosetón, cruz y triple arco."""
    img = new(288, 216)
    brick_p = ramp("e0a484", "c88868", "a0644a", "6e4230")
    # Dos torres campanario simétricas
    for tx in (12, 220):
        plaster(img, tx, 18, tx + 55, 215, brick_p, seed=270 + tx, stains=0.03)
        rect(img, tx + 16, 4, tx + 39, 18, STONE.base)
        # Cruz en la cima de cada torre
        vline(img, tx + 27, 0, 12, STONE.hl)
        hline(img, tx + 23, tx + 31, 4, STONE.hl)
        window(img, tx + 16, 36, 24, 34, GLASS_DARK, CREAM, panes=2)
        window(img, tx + 16, 90, 24, 30, GLASS, CREAM, panes=2)
    # Cuerpo central de la nave y frontón triangular
    plaster(img, 68, 46, 219, 215, brick_p, seed=275, stains=0.03)
    for y in range(28, 48):
        span = int((y - 28) * 76 / 20)
        hline(img, 144 - span, 144 + span, y, CREAM.base)
    rect(img, 68, 48, 219, 51, CREAM.hl)
    hline(img, 68, 219, 51, CREAM.shadow)
    # Rosetón circular vitral
    for y in range(62, 102):
        for x in range(124, 164):
            d2 = (x - 144) ** 2 + (y - 82) ** 2
            if d2 <= 18 ** 2:
                px(img, x, y, YELLOW.hl if (x + y) % 5 == 0 else (BLUE.base if (x - y) % 3 == 0 else RED.base))
            elif d2 <= 21 ** 2:
                px(img, x, y, CREAM.hl)
    sign(img, 76, 112, 136, 13, "MARÍA AUXILIADORA", STONE, rgb("fff2c8"))
    # Tres arcos de ingreso
    for ax in (80, 124, 168):
        door(img, ax, 140, 38, 70, WOOD_DARK, glass_top=False)
    zocalo(img, 8, STONE)
    return outline(img)


def esquina_cultura_128():
    """Remate este (128 px): librería y rincón cultural camino a Plaza del Estudiante."""
    img = new(128, 184)
    plaster(img, 0, 8, 127, 183, COLONIAL_BLUE, seed=281, stains=0.04)
    cornice(img, 8, WHITE_PAINT, 4)
    window(img, 16, 26, 36, 40, GLASS, WHITE_PAINT, panes=4)
    window(img, 76, 26, 36, 40, GLASS, WHITE_PAINT, panes=4)
    cornice(img, 82, WHITE_PAINT, 3)
    sign(img, 12, 90, 104, 14, "LIBRERÍA UMSA", ramp("264a78", "1a365a", "10243e", "081426"), rgb("f6e8b8"))
    goods(img, 14, 112, 68, 168, seed=282, palette=[RED.base, YELLOW.base, BLUE.base, WHITE_PAINT.hl, GREEN.base])
    door(img, 76, 112, 38, 66, WOOD_DARK, glass_top=True)
    zocalo(img, 6, STONE)
    return outline(img)


def edif_herrmann_sur():
    """Edificio Herrmann (1980, Acera Sur): torre roja terracota con nervios blancos (altura <= 178 px)."""
    img = new(288, 178)
    plaster(img, 0, 0, 287, 177, TERRACOTTA, seed=301, stains=0.02, cracks=False)
    for px_x in (0, 68, 140, 212, 282):
        rect(img, px_x, 0, px_x + 5, 118, WHITE_PAINT.base)
    for fy in range(10, 110, 30):
        for wx in (14, 80, 152, 224):
            window(img, wx, fy, 46, 20, GLASS_DARK, CONCRETE, panes=2, lit=(wx + fy) % 60 == 0)
    cornice(img, 118, WHITE_PAINT, 4)
    sign(img, 54, 125, 180, 14, "EDIF. HERRMANN", ramp("582420", "401a16", "2c100e", "180806"), rgb("fff0c0"))
    rect(img, 0, 142, 287, 177, DARK_CONCRETE.base)
    door(img, 118, 144, 52, 32, GLASS_DARK, glass_top=True)
    goods(img, 16, 146, 102, 170, seed=302, palette=[CREAM.hl, RED.base, BLUE.base, YELLOW.base])
    goods(img, 184, 146, 270, 170, seed=303, palette=[TEAL.hl, ORANGE.base, WHITE_PAINT.hl])
    zocalo(img, 5, STONE)
    return outline(img)


def hotel_sucre_sur():
    """Hotel Sucre (1936, Acera Sur): fachada histórica crema con balcones (altura <= 176 px)."""
    img = new(288, 176)
    plaster(img, 0, 8, 287, 175, CREAM, seed=311, stains=0.03)
    cornice(img, 8, WHITE_PAINT, 4)
    for wx in range(18, 260, 44):
        window(img, wx, 24, 28, 36, GLASS, WHITE_PAINT, panes=4, curtain=rgb("e4d4b4"))
        iron_balcony(img, wx - 2, 54, 32)
    cornice(img, 76, WHITE_PAINT, 4)
    sign(img, 64, 86, 160, 15, "HOTEL SUCRE (1936)", ramp("44382c", "30261e", "201812", "120c08"), rgb("f8e6b4"))
    for wx in (22, 218):
        window(img, wx, 112, 48, 44, GLASS_DARK, STONE, panes=4, lit=True)
    door(img, 112, 110, 64, 62, WOOD_DARK, glass_top=True)
    zocalo(img, 6, STONE)
    return outline(img)


def confiteria_prado_sur():
    """Confitería & Casa de Cambio (Acera Sur, <= 168 px)."""
    img = new(256, 168)
    plaster(img, 0, 10, 255, 167, OCHRE, seed=321, stains=0.04)
    cornice(img, 10, WHITE_PAINT, 4)
    for wx in (22, 86, 150, 206):
        window(img, wx, 24, 30, 34, GLASS, WHITE_PAINT, panes=2, lit=True)
    cornice(img, 72, WHITE_PAINT, 3)
    sign(img, 24, 80, 208, 14, "CONFITERÍA EL PRADO", ramp("6c242e", "501a22", "381016", "20080a"), rgb("fff0c8"))
    awning(img, 10, 96, 236, 8, rgb("a83844"), rgb("f6ecd8"), stripe=10)
    rect(img, 16, 112, 156, 160, rgb("fff0d4"))
    goods(img, 22, 118, 148, 154, seed=322, palette=[rgb("d88a3a"), rgb("f4b0c0"), rgb("e8d080"), rgb("ffffff")])
    door(img, 178, 112, 52, 52, WOOD_DARK, glass_top=True)
    zocalo(img, 6, STONE)
    return outline(img)


def casa_camponovo_sur():
    """Casa Camponovo (1907, Acera Sur, <= 168 px)."""
    img = new(256, 168)
    tiles_roof(img, 0, 0, 255, 16, TILE_ROOF, seed=331)
    plaster(img, 0, 18, 255, 167, WHITE_PAINT, seed=332, stains=0.04)
    cornice(img, 18, CREAM, 3)
    for wx in (24, 106, 192):
        window(img, wx, 32, 34, 38, GLASS, WOOD, panes=4)
        shutters(img, wx, 32, 34, 38, COLONIAL_GREEN)
    cornice(img, 84, CREAM, 3)
    sign(img, 48, 92, 160, 12, "CASA CAMPONOVO · 1907", WOOD_DARK, rgb("f6ebd0"))
    door(img, 102, 110, 52, 54, WOOD_DARK, glass_top=False)
    for wx in (24, 192):
        window(img, wx, 114, 38, 40, GLASS, WOOD, panes=4, lit=True)
    zocalo(img, 6, STONE)
    return outline(img)


def edif_petrolero_sur():
    """Edificio Petrolero (1969, Acera Sur): grilla de concreto y vidrio oscuro (<= 178 px)."""
    img = new(288, 178)
    plaster(img, 0, 0, 287, 177, CONCRETE, seed=341, stains=0.02, cracks=False)
    for fy in range(8, 114, 28):
        hline(img, 0, 287, fy - 2, CONCRETE.hl)
        for wx in range(10, 274, 34):
            rect(img, wx, fy, wx + 28, fy + 20, GLASS_DARK.shadow)
            rect(img, wx, fy, wx + 28, fy + 9, GLASS_DARK.base)
            frame(img, wx - 1, fy - 1, wx + 29, fy + 21, OUT)
    cornice(img, 116, DARK_CONCRETE, 5)
    sign(img, 54, 124, 180, 14, "EDIF. PETROLERO", DARK_CONCRETE, rgb("ffe888"), border=OCHRE.base)
    rect(img, 0, 140, 287, 177, DARK_CONCRETE.base)
    door(img, 114, 142, 60, 34, METAL, glass_top=True)
    window(img, 20, 144, 72, 26, GLASS_DARK, CONCRETE, panes=4)
    window(img, 196, 144, 72, 26, GLASS_DARK, CONCRETE, panes=4)
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def club_social_sur():
    """Club Social 16 de Julio + Librería (Acera Sur, <= 172 px)."""
    img = new(256, 172)
    plaster(img, 0, 8, 255, 171, STONE, seed=351, stains=0.04)
    cornice(img, 8, WHITE_PAINT, 4)
    for wx in (20, 82, 144, 204):
        window(img, wx, 24, 32, 36, GLASS, WHITE_PAINT, panes=4, lit=True)
    cornice(img, 76, WHITE_PAINT, 4)
    sign(img, 28, 84, 200, 14, "CLUB SOCIAL 16 DE JULIO", ramp("382820", "281c16", "1a120e", "100a08"), rgb("f6d884"))
    door(img, 96, 108, 64, 60, WOOD_DARK, glass_top=True)
    goods(img, 16, 114, 80, 160, seed=352, palette=[BLUE.base, CREAM.hl, RED.base, OCHRE.base])
    goods(img, 176, 114, 240, 160, seed=353, palette=[GREEN.base, CREAM.hl, ORANGE.base])
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def cine_16_julio_sur():
    """Cine Teatro 16 de Julio (Av. 16 de Julio 1807, Acera Sur, <= 176 px)."""
    img = new(288, 176)
    plaster(img, 0, 8, 287, 175, DARK_CONCRETE, seed=361, stains=0.02)
    cornice(img, 8, GOLD_T if False else OCHRE, 4)
    bevel(img, 26, 22, 261, 56, ramp("7a242c", "581820", "3e1016", "24080a"))
    rect(img, 32, 28, 255, 50, rgb("fff4d4"))
    tw1, _ = text_size("CINE TEATRO 16 DE JULIO")
    text(img, 144 - tw1 // 2, 30, "CINE TEATRO 16 DE JULIO", rgb("7a1820"))
    tw2, _ = text_size("RECITALES · ESTRENOS")
    text(img, 144 - tw2 // 2, 40, "RECITALES · ESTRENOS", rgb("203050"))
    cornice(img, 68, OCHRE, 3)
    for px_x, label in ((20, "HOY"), (224, "20h")):
        bevel(img, px_x, 82, px_x + 42, 152, OCHRE)
        rect(img, px_x + 4, 86, px_x + 38, 134, rgb("243652"))
        twc, _ = text_size(label)
        text(img, px_x + 21 - twc // 2, 139, label, rgb("ffe888"))
    rect(img, 76, 84, 211, 168, rgb("241a1e"))
    door(img, 84, 98, 44, 70, RED, glass_top=True)
    door(img, 160, 98, 44, 70, RED, glass_top=True)
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def edificio_san_pablo_sur():
    """Edificio San Pablo / Salida hacia Plaza del Estudiante y Monoblock UMSA (<= 178 px)."""
    img = new(384, 178)
    plaster(img, 0, 8, 383, 177, CONCRETE, seed=371, stains=0.03)
    for fy in range(16, 94, 34):
        for wx in range(14, 360, 44):
            window(img, wx, fy, 32, 22, GLASS_DARK, WHITE_PAINT, panes=2, lit=(wx + fy) % 88 == 0)
    cornice(img, 96, WHITE_PAINT, 5)
    sign(img, 24, 106, 152, 14, "EDIF. SAN PABLO", DARK_CONCRETE, rgb("f4e8c0"))
    sign(img, 200, 106, 164, 14, "PLAZA ESTUDIANTE ->", ramp("2a588a", "1e4066", "142c46", "0c1a2a"), rgb("ffffff"))
    for x in (20, 140, 270):
        goods(img, x, 126, x + 76, 168, seed=372 + x, palette=[RED.base, BLUE.base, YELLOW.base, WHITE_PAINT.hl])
    door(img, 216, 128, 44, 44, METAL, glass_top=True)
    zocalo(img, 6, STONE)
    return outline(img)


def galeria_sur_256():
    """Pasaje / Galería comercial de la Acera Sur (frente a Multicentro, <= 172 px)."""
    img = new(256, 172)
    plaster(img, 0, 8, 255, 171, PINK, seed=381, stains=0.04)
    cornice(img, 8, WHITE_PAINT, 4)
    for wx in (20, 82, 144, 204):
        window(img, wx, 22, 32, 34, GLASS, WHITE_PAINT, panes=4, lit=True)
    cornice(img, 72, WHITE_PAINT, 3)
    sign(img, 36, 80, 184, 14, "GALERÍA 16 DE JULIO", ramp("582c38", "3e1e28", "2a121a", "180a0e"), rgb("fff0c8"))
    goods(img, 16, 108, 86, 162, seed=382, palette=[ORANGE.base, TEAL.hl, WHITE_PAINT.hl, RED.base])
    door(img, 104, 106, 48, 60, WOOD_DARK, glass_top=True)
    goods(img, 168, 108, 240, 162, seed=383, palette=[YELLOW.base, BLUE.base, CREAM.hl])
    zocalo(img, 6, STONE)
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
        "casa_prado": casa_prado, "cine_monje": cine_monje, "edif_valdivia": edif_valdivia,
        "galeria_prado": galeria_prado,
        "edif_alameda": edif_alameda, "edif_multicentro": edif_multicentro,
        "edif_16julio_discolandia": edif_16julio_discolandia, "casa_machicado": casa_machicado,
        "galeria_prado_256": galeria_prado_256, "banco_bisa": banco_bisa,
        "pollo_copacabana": pollo_copacabana, "hotel_plaza": hotel_plaza,
        "basilica_maria_aux": basilica_maria_aux, "esquina_cultura_128": esquina_cultura_128,
        "edif_herrmann_sur": edif_herrmann_sur, "hotel_sucre_sur": hotel_sucre_sur,
        "confiteria_prado_sur": confiteria_prado_sur, "casa_camponovo_sur": casa_camponovo_sur,
        "edif_petrolero_sur": edif_petrolero_sur, "club_social_sur": club_social_sur,
        "cine_16_julio_sur": cine_16_julio_sur, "edificio_san_pablo_sur": edificio_san_pablo_sur,
        "galeria_sur_256": galeria_sur_256,
    }
    for name, fn in items.items():
        save(fn(), D + name + ".png", 2)
    save(fondo_ladera(), D + "fondo_ladera.png", 1)


if __name__ == "__main__":
    main()
