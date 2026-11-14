"""Props de plaza y acera (puestos, carritos, mobiliario urbano) en vista 3/4 frontal.

El borde inferior del PNG es el punto donde el objeto toca el suelo.
Salida: assets/sprites/props/city/*.png

Uso: python tools/build_city_props.py
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (  # noqa: E402
    OUT, ramp, rgb, new, px, rect, hline, vline, frame, bevel, awning, sign, text, text_size, darker, lighter,
    outline, save, wheel, WHITE_PAINT, CREAM, STONE, WOOD, WOOD_DARK, IRON, METAL, GLASS, RED, BLUE, YELLOW,
    GREEN, ORANGE, TEAL, PINK, CONCRETE, BRICK, SILVER, BLACK_PAINT,
)

D = "assets/sprites/props/city/"
SHADOW = (20, 16, 18, 70)


def ground_shadow(img, x0, x1, y):
    for x in range(x0, x1 + 1):
        for yy in (y, y - 1):
            if img.getpixel((x, yy))[3] == 0:
                img.putpixel((x, yy), SHADOW)


def umbrella(img, cx, top, half, c1, c2, pole_to):
    """Sombrilla de mercado vista en 3/4 (gajos alternos)."""
    for row in range(10):
        span = int(half * (row + 2) / 11)
        y = top + row
        for x in range(cx - span, cx + span + 1):
            c = c1 if ((x - cx + 64) // 6) % 2 == 0 else c2
            if row < 2:
                c = lighter(c, 1.15)
            px(img, x, y, c)
    for x in range(cx - half, cx + half + 1, 6):
        px(img, x, top + 10, darker(c1, 0.7))
    vline(img, cx, top + 10, pole_to, IRON.base)
    px(img, cx, top - 1, IRON.base)


def table(img, x0, y0, x1, y1, r=WOOD):
    bevel(img, x0, y0, x1, y0 + 3, r)
    for x in (x0 + 1, x1 - 1):
        vline(img, x, y0 + 4, y1, r.shadow)


def fruit_pile(img, x0, y0, x1, c, seed):
    rng = random.Random(seed)
    for x in range(x0, x1 + 1):
        h = 3 + int(2 * math.sin((x - x0) / max(1, x1 - x0) * math.pi))
        for y in range(y0 - h, y0 + 1):
            if rng.random() < 0.9:
                px(img, x, y, c if (x + y) % 3 else lighter(c, 1.3))


def puesto_frutas():
    img = new(64, 76)
    umbrella(img, 32, 4, 30, rgb("e85a3a"), rgb("f6eedc"), 46)
    table(img, 6, 48, 57, 72)
    rect(img, 7, 52, 56, 70, rgb("6a8ac8"))  # mantel/aguayo
    for x in range(7, 57, 4):
        vline(img, x, 52, 70, rgb("e8c84a") if (x // 4) % 3 == 0 else rgb("c84a5a") if (x // 4) % 3 == 1 else rgb("6a8ac8"))
    fruit_pile(img, 8, 47, 20, rgb("f08a24"), 1)
    fruit_pile(img, 22, 47, 34, rgb("f4d23a"), 2)
    fruit_pile(img, 36, 47, 46, rgb("d63a2a"), 3)
    fruit_pile(img, 48, 47, 56, rgb("6aaa3a"), 4)
    ground_shadow(img, 4, 60, 75)
    return outline(img)


def puesto_periodicos():
    img = new(48, 68)
    bevel(img, 4, 14, 43, 66, WOOD_DARK)
    rect(img, 2, 10, 45, 14, rgb("2a5a9a"))
    text(img, 5, 9, "DIARIOS", rgb("f4f0e0"))
    cols = [rgb("f4f0e0"), rgb("e8d8a8"), rgb("f4f4f4")]
    for row in range(4):
        for k in range(4):
            x = 7 + k * 9
            y = 18 + row * 11
            rect(img, x, y, x + 7, y + 9, cols[(row + k) % 3])
            hline(img, x + 1, x + 6, y + 2, rgb("2a2a2a"))
            hline(img, x + 1, x + 4, y + 5, rgb("9a9a9a"))
            rect(img, x + 1, y + 6, x + 3, y + 8, [RED.base, BLUE.base, GREEN.base][(row * 4 + k) % 3])
            frame(img, x - 1, y - 1, x + 8, y + 10, OUT)
    ground_shadow(img, 2, 45, 67)
    return outline(img)


def carrito(name: str, body, sign_txt: str, w=48, h=58, glass=False):
    img = new(w, h)
    umbrella(img, w // 2, 2, w // 2 - 2, body.hl, rgb("f6f2e8"), 26)
    bevel(img, 4, 26, w - 9, h - 12, body)
    if glass:
        rect(img, 7, 28, w - 12, 36, GLASS.hl)
        for x in range(9, w - 13, 5):
            rect(img, x, 32, x + 2, 35, rgb("e8c060"))
    tw, _ = text_size(sign_txt)
    text(img, 4 + (w - 13 - tw) // 2, 40, sign_txt, rgb("fffaf0") if body.base[0] < 200 else rgb("c03c32"))
    # Manubrio y rueda
    hline(img, w - 8, w - 2, 30, METAL.base)
    vline(img, w - 8, 30, 40, METAL.base)
    wheel(img, 12, h - 7, 5)
    wheel(img, w - 16, h - 7, 5)
    ground_shadow(img, 4, w - 4, h - 1)
    return outline(img)


def fuente():
    img = new(128, 72)
    # Taza exterior (elipse en 3/4)
    for y in range(40, 70):
        for x in range(2, 126):
            dx, dy = (x - 64) / 62, (y - 55) / 15
            d = dx * dx + dy * dy
            if d <= 1:
                px(img, x, y, STONE.base if d > 0.72 else rgb("5a9ac8") if y > 48 else rgb("7ab8e0"))
                if 0.72 < d <= 1 and y < 52:
                    px(img, x, y, STONE.hl)
    # Brillos de agua
    for x in range(20, 108, 9):
        px(img, x, 54 + (x % 3), rgb("d8f0ff"))
        px(img, x + 1, 54 + (x % 3), rgb("d8f0ff"))
    # Columna central y plato
    bevel(img, 58, 18, 69, 54, STONE)
    for x in range(44, 84):
        px(img, x, 18, STONE.hl)
        px(img, x, 19, STONE.base)
        px(img, x, 20, STONE.shadow)
    # Chorros
    for x in (46, 81):
        for y in range(20, 48):
            px(img, x + (y - 20) // 14 * (1 if x > 64 else -1), y, rgb("bfe4ff"))
    vline(img, 64, 6, 17, rgb("bfe4ff"))
    vline(img, 63, 8, 17, rgb("8ac8f0"))
    return outline(img)


def monumento():
    img = new(64, 148)
    # Pedestal escalonado
    bevel(img, 4, 126, 59, 145, STONE)
    bevel(img, 12, 70, 51, 125, STONE)
    rect(img, 16, 92, 47, 104, rgb("a88848"))
    text(img, 19, 95, "1825", rgb("fff2c0"))
    bevel(img, 9, 66, 54, 70, STONE)
    # Estatua de bronce (prócer con capa)
    bronze = ramp("8a9a6a", "6a7a4e", "4e5c3a", "323c26")
    # Piernas y botas
    rect(img, 27, 50, 30, 65, bronze.shadow)
    rect(img, 33, 50, 36, 65, bronze.base)
    rect(img, 26, 62, 31, 65, bronze.dark)
    rect(img, 32, 62, 37, 65, bronze.dark)
    # Casaca con faldones que se abren
    rect(img, 25, 30, 38, 50, bronze.base)
    for i in range(8):
        hline(img, 24 - i // 3, 25, 44 + i, bronze.shadow)
        hline(img, 38, 39 + i // 3, 44 + i, bronze.base)
    vline(img, 25, 30, 50, bronze.hl)
    vline(img, 31, 32, 50, bronze.dark)
    # Hombros y charreteras
    rect(img, 23, 29, 40, 32, bronze.base)
    hline(img, 23, 26, 29, bronze.hl)
    hline(img, 37, 40, 29, bronze.hl)
    # Brazo izquierdo al costado, derecho alzando la espada
    rect(img, 22, 31, 24, 45, bronze.shadow)
    rect(img, 39, 22, 41, 31, bronze.base)
    vline(img, 40, 6, 21, rgb("c8d0b8"))
    hline(img, 38, 42, 21, bronze.dark)
    # Cabeza y bicornio
    rect(img, 28, 21, 35, 28, bronze.base)
    rect(img, 29, 22, 31, 25, bronze.hl)
    rect(img, 25, 17, 38, 20, bronze.dark)
    rect(img, 29, 15, 34, 17, bronze.dark)
    return outline(img)


def farol():
    img = new(16, 84)
    vline(img, 7, 18, 80, IRON.base)
    vline(img, 8, 18, 80, IRON.shadow)
    rect(img, 4, 78, 11, 82, IRON.base)
    rect(img, 3, 6, 12, 16, IRON.base)
    rect(img, 4, 7, 11, 15, rgb("f8e6a0"))
    vline(img, 7, 7, 15, IRON.base)
    rect(img, 2, 3, 13, 5, IRON.base)
    px(img, 7, 1, IRON.base)
    px(img, 7, 2, IRON.base)
    return outline(img)


def maceta():
    img = new(32, 40)
    rng = random.Random(9)
    for _ in range(60):
        x, y = rng.randint(6, 25), rng.randint(4, 22)
        px(img, x, y, rng.choice([GREEN.base, GREEN.hl, GREEN.shadow]))
    for _ in range(10):
        x, y = rng.randint(7, 24), rng.randint(4, 16)
        px(img, x, y, rng.choice([rgb("f05a7a"), rgb("f8d040"), rgb("ffffff")]))
    bevel(img, 6, 22, 25, 37, ramp("d0845a", "b06a44", "8a5034", "5c3422"))
    hline(img, 5, 26, 22, ramp("d0845a", "b06a44", "8a5034", "5c3422").hl)
    return outline(img)


def telefono():
    img = new(32, 66)
    bevel(img, 6, 6, 25, 62, ramp("f0b040", "d89428", "a8701e", "704a14"))
    rect(img, 9, 14, 22, 30, GLASS.base)
    rect(img, 11, 32, 20, 44, BLACK_PAINT.base)
    rect(img, 13, 34, 18, 37, rgb("8ac88a"))
    for y in range(39, 44, 2):
        hline(img, 12, 19, y, SILVER.base)
    text(img, 7, 6, "TEL", rgb("2a2020"))
    return outline(img)


def senal_parada():
    img = new(24, 74)
    vline(img, 11, 20, 72, METAL.base)
    vline(img, 12, 20, 72, METAL.shadow)
    bevel(img, 2, 4, 21, 22, ramp("5a9ae0", "3a7ac8", "2a5a9a", "1c3e6a"))
    # Iconito de minibús
    rect(img, 5, 9, 18, 15, rgb("f4f4f4"))
    rect(img, 6, 10, 9, 12, rgb("3a7ac8"))
    rect(img, 11, 10, 14, 12, rgb("3a7ac8"))
    px(img, 7, 16, OUT)
    px(img, 16, 16, OUT)
    text(img, 3, 17, "PARE", rgb("ffffff")) if False else None
    return outline(img)


def toldo_ropa():
    img = new(96, 90)
    blue = rgb("3a7ac8")
    for y in range(4, 22):
        span = 46 if y > 8 else 40 + (y - 4)
        for x in range(48 - span, 48 + span):
            px(img, x, y, blue if (x // 8) % 2 else lighter(blue, 1.15))
    for x in (4, 91):
        vline(img, x, 22, 86, WOOD.shadow)
    hline(img, 4, 91, 26, IRON.base)
    rng = random.Random(4)
    for x in range(8, 86, 9):
        c = rng.choice([RED.base, YELLOW.base, GREEN.base, PINK.base, rgb("2a2a3a"), ORANGE.base, TEAL.base])
        rect(img, x, 28, x + 7, 30, c)
        rect(img, x + 2, 28, x + 5, 44, c)
        vline(img, x + 5, 30, 44, darker(c))
        frame(img, x + 1, 27, x + 6, 45, OUT)
    table(img, 6, 60, 89, 86)
    for x in range(8, 88, 7):
        rect(img, x, 54, x + 5, 59, rng.choice([RED.base, BLUE.base, WHITE_PAINT.hl, rgb("2a2a2a"), YELLOW.base]))
    ground_shadow(img, 4, 92, 89)
    return outline(img)


def aguayo_venta():
    """Aguayo tendido en el suelo con papas, habas y ajíes (no sólido)."""
    img = new(64, 26)
    stripes = [rgb("d83a4a"), rgb("f0c040"), rgb("3a8a5a"), rgb("e86a2a"), rgb("6a3a9a")]
    for y in range(10, 25):
        for x in range(2, 62):
            c = stripes[(y // 2) % len(stripes)]
            if (x + y) % 6 == 0:
                c = lighter(c, 1.3)
            px(img, x, y, c)
    rng = random.Random(6)
    for cx, col in ((14, rgb("c8a060")), (30, rgb("7aa04a")), (46, rgb("e04a2a"))):
        for _ in range(40):
            x = cx + rng.randint(-6, 6)
            y = 12 + rng.randint(-6, 4)
            px(img, x, y, col if rng.random() < 0.8 else lighter(col, 1.3))
    return outline(img)


def cajas_fruta():
    img = new(32, 30)
    bevel(img, 3, 17, 28, 27, WOOD)
    bevel(img, 6, 7, 25, 16, WOOD)
    fruit_pile(img, 7, 6, 24, rgb("f08a24"), 11)
    fruit_pile(img, 4, 16, 27, rgb("d63a2a"), 12)
    return outline(img)


def jardinera_flores():
    img = new(64, 42)
    rng = random.Random(3)
    bevel(img, 3, 24, 60, 39, STONE)
    for _ in range(220):
        x, y = rng.randint(5, 58), rng.randint(6, 24)
        px(img, x, y, rng.choice([GREEN.base, GREEN.shadow, GREEN.hl]))
    for _ in range(40):
        x, y = rng.randint(6, 57), rng.randint(6, 20)
        px(img, x, y, rng.choice([rgb("f05a7a"), rgb("f8d040"), rgb("ffffff"), rgb("c070e0")]))
    return outline(img)


def baranda():
    """Baranda baja de la pasarela/plaza (32 px, se repite)."""
    img = new(32, 22)
    hline(img, 0, 31, 4, METAL.hl)
    hline(img, 0, 31, 5, METAL.base)
    hline(img, 0, 31, 14, METAL.base)
    for x in (2, 16, 30):
        vline(img, x, 4, 21, METAL.base)
        vline(img, x + 1, 4, 21, METAL.shadow)
    return outline(img)


def obelisco_grande():
    """Obelisco de La Paz (~15 m): pedestal escalonado, fuste que se angosta y piramidión."""
    W, H = 88, 236
    img = new(W, H)
    stone = ramp("ece4d2", "d2c8b2", "aaa08a", "746c5c")
    cx = W // 2
    # Escalinata y pedestal
    for i, (w, h) in enumerate(((84, 8), (74, 8), (62, 10))):
        y1 = H - 1 - sum(hh for _, hh in ((84, 8), (74, 8), (62, 10))[:i])
        y0 = y1 - h + 1
        bevel(img, cx - w // 2, y0, cx + w // 2 - 1, y1, stone)
    ped_top = H - 26 - 34
    bevel(img, cx - 24, ped_top, cx + 23, H - 27, stone)
    rect(img, cx - 14, ped_top + 10, cx + 13, ped_top + 22, rgb("8a6a3a"))
    rect(img, cx - 13, ped_top + 11, cx + 12, ped_top + 21, rgb("b08a48"))
    text(img, cx - 11, ped_top + 13, "1825", rgb("fff2c8"))
    bevel(img, cx - 27, ped_top - 4, cx + 26, ped_top - 1, stone)
    # Fuste: se angosta de 30 px a 16 px
    top_y = 22
    base_y = ped_top - 5
    for y in range(top_y, base_y + 1):
        t = (y - top_y) / (base_y - top_y)
        half = int(8 + 7 * t)
        for x in range(cx - half, cx + half + 1):
            c = stone.base
            if x < cx - half + 3:
                c = stone.hl
            elif x > cx + half - 5:
                c = stone.shadow
            if (y % 14 == 0):
                c = stone.shadow if x > cx else stone.base
            px(img, x, y, c)
    # Piramidión
    for y in range(4, top_y):
        half = int((y - 4) * 8 / (top_y - 4))
        for x in range(cx - half, cx + half + 1):
            px(img, x, y, stone.hl if x <= cx else stone.shadow)
    # Escudo/medallón de bronce
    rect(img, cx - 4, 100, cx + 3, 108, rgb("8a6a3a"))
    rect(img, cx - 3, 101, cx + 2, 107, rgb("c09a52"))
    return outline(img)


def quiosco_julia():
    """Quiosco tradicional de Doña Julia en El Prado: verde botella, termo, vitrina y prensa."""
    W, H = 96, 84
    img = new(W, H)
    green_k = ramp("4a8458", "326640", "204a2c", "122c1a")
    cream_k = ramp("f6ecd0", "e2d2ae", "b8a682", "807254")
    brass = ramp("f2cc64", "d2a238", "9e7420", "664810")
    # Techo inclinado con visera metálica rayada verde/crema
    bevel(img, 8, 6, W - 9, 17, green_k)
    awning(img, 5, 16, W - 10, 7, green_k.base, cream_k.base, stripe=6)
    sign(img, 14, 7, W - 28, 9, "EL PRADO", green_k, rgb("f6e8b8"))
    # Marco del mostrador y tablero lateral
    bevel(img, 10, 25, W - 11, 52, WOOD_DARK)
    rect(img, 14, 27, W - 15, 50, rgb("28201e"))
    # Estación derecha: prensa y revistas colgadas
    for rx in (62, 72):
        rect(img, rx, 28, rx + 7, 41, cream_k.hl)
        hline(img, rx + 1, rx + 6, 30, rgb("282828"))
        rect(img, rx + 1, 33, rx + 4, 38, RED.base if rx == 62 else BLUE.base)
        frame(img, rx - 1, 27, rx + 8, 42, OUT)
    # Estación izquierda: Termo metálico brillante de café caliente
    bevel(img, 17, 29, 29, 49, METAL)
    rect(img, 19, 26, 27, 29, brass.base)  # tapa térmica
    px(img, 20, 32, rgb("fff8e0"))  # vapor/brillo
    px(img, 22, 24, rgb("eaeef4"))
    # Estación centro: Vitrina iluminada de salteñas y llauchas
    bevel(img, 34, 32, 57, 49, brass)
    rect(img, 36, 34, 55, 47, GLASS.hl)
    rect(img, 36, 42, 55, 47, rgb("e8c474"))
    for sx in (38, 44, 50):
        rect(img, sx, 38, sx + 3, 41, rgb("d88a38"))
        px(img, sx + 1, 37, rgb("f2b658"))
    # Cuerpo inferior del quiosco verde botella con zócalo y pizarrita
    bevel(img, 8, 50, W - 9, 80, green_k)
    bevel(img, 10, 48, W - 11, 51, WOOD)  # tabla de atención / mostrador
    frame(img, 14, 55, 48, 76, cream_k.shadow)
    bevel(img, 54, 55, 81, 76, ramp("3e5244", "2a3a2e", "1c2820", "101812"))
    text(img, 57, 58, "CAFE", rgb("f6df88"))
    text(img, 57, 67, "4 Bs", rgb("9cf0a4"))
    ground_shadow(img, 6, W - 6, H - 1)
    return outline(img)


def puesto_flores():
    """Puesto tradicional de flores del Paseo del Prado con sombrilla coral/crema."""
    img = new(68, 76)
    umbrella(img, 34, 4, 30, rgb("e4687a"), rgb("faf2e4"), 46)
    table(img, 7, 48, 60, 72, WOOD_DARK)
    # Baldes con ramos coloridos de kantutas, rosas y margaritas
    rng = random.Random(42)
    buckets = [(10, rgb("f0506a")), (24, rgb("f6d438")), (38, rgb("e87838")), (50, rgb("c46ae0"))]
    for bx, col in buckets:
        bevel(img, bx, 46, bx + 9, 57, SILVER)
        for _ in range(18):
            fx = bx + rng.randint(-1, 10)
            fy = rng.randint(36, 46)
            px(img, fx, fy, GREEN.base if fy > 42 else col)
            if rng.random() < 0.45:
                px(img, fx, fy - 1, lighter(col, 1.25))
    # Baldes en el piso frente a la mesa
    for bx, col in ((14, rgb("ffffff")), (44, rgb("f04850"))):
        bevel(img, bx, 59, bx + 11, 72, METAL)
        for _ in range(14):
            px(img, bx + rng.randint(0, 11), rng.randint(52, 59), col if rng.random() < 0.7 else GREEN.hl)
    ground_shadow(img, 6, 62, 75)
    return outline(img)


def cajas_archivo():
    """Cajas mal estibadas junto a la rampa de carga de Valdivia (siembra del Viernes)."""
    img = new(44, 38)
    carton = ramp("d8b888", "be9866", "947248", "60482c")
    white_box = ramp("f2eee4", "dcd6c8", "b4ad9e", "7e776c")
    bevel(img, 3, 18, 26, 35, carton)
    bevel(img, 20, 20, 41, 36, carton)
    bevel(img, 9, 6, 31, 21, white_box)
    text(img, 14, 10, "DOC", rgb("b03030"))
    hline(img, 22, 39, 25, rgb("b03030"))
    ground_shadow(img, 3, 41, 37)
    return outline(img)


def semaforo_hoja():
    """Semáforo vehicular tricolor + caja peatonal (4 frames horizontales de 24x72)."""
    FW, FH = 24, 72
    out = new(FW * 4, FH)
    pole = IRON
    housing = BLACK_PAINT
    # Frame 0: Av VERDE, Peon ROJO | 1: Av AMBAR, Peon ROJO | 2: Av ROJO, Peon VERDE | 3: Av ROJO, Peon VERDE brillo
    states = [
        ("green", "red", False),
        ("amber", "red", False),
        ("red", "green", False),
        ("red", "green", True),
    ]
    for idx, (veh_s, ped_s, pulse) in enumerate(states):
        f = new(FW, FH)
        # Poste y base metálica
        bevel(f, 8, 64, 15, 70, pole)
        vline(f, 11, 16, 65, pole.hl)
        vline(f, 12, 16, 65, pole.base)
        vline(f, 13, 16, 65, pole.shadow)
        # Caja tricolor superior (Rojo, Ámbar, Verde)
        bevel(f, 5, 3, 18, 30, housing)
        red_c = rgb("ff4438") if veh_s == "red" else rgb("4a1a18")
        amb_c = rgb("ffd838") if veh_s == "amber" else rgb("4a3c16")
        grn_c = rgb("44ee68") if veh_s == "green" else rgb("163e22")
        for lx, ly, col in ((9, 6, red_c), (9, 14, amb_c), (9, 22, grn_c)):
            rect(f, lx, ly, lx + 5, ly + 5, col)
            if col[0] > 100 or col[1] > 100:
                px(f, lx + 2, ly + 1, rgb("ffffff"))
        # Caja peatonal media (muñeco rojo o verde)
        bevel(f, 6, 35, 17, 48, housing)
        rect(f, 8, 37, 15, 46, rgb("14161a"))
        if ped_s == "red":
            pc = rgb("ff483a")
            rect(f, 11, 38, 12, 39, pc)
            rect(f, 10, 40, 13, 43, pc)
            vline(f, 10, 44, 45, pc)
            vline(f, 13, 44, 45, pc)
        else:
            pc = rgb("9effaa") if pulse else rgb("42ea66")
            rect(f, 11, 38, 12, 39, pc)
            rect(f, 10, 40, 13, 42, pc)
            px(f, 9, 44, pc)
            px(f, 10, 43, pc)
            px(f, 13, 44, pc)
            px(f, 14, 45, pc)
        # Pulsador peatonal amarillo en poste
        bevel(f, 7, 51, 16, 58, YELLOW)
        rect(f, 10, 53, 13, 56, RED.base)
        outline(f)
        out.alpha_composite(f, (idx * FW, 0))
    return out


def palmera_prado():
    """Palmera característica del Paseo Central de El Prado."""
    W, H = 56, 98
    img = new(W, H)
    cx = W // 2
    trunk = ramp("987654", "7c5c3e", "5e442c", "3e2a1a")
    for y in range(28, H - 5):
        sway = int(2.2 * (1 - (y - 28) / (H - 33)))
        w = 3 if y < 60 else 4
        c = trunk.hl if y % 6 < 2 else (trunk.shadow if y % 6 == 5 else trunk.base)
        rect(img, cx - w // 2 + sway, y, cx + w // 2 + sway, y, c)
    # Copa de hojas arqueadas
    palm_g = ramp("7ec458", "569a38", "3a7026", "224616")
    top_x, top_y = cx + 2, 26
    fronds = [
        (-22, -6), (-18, -16), (-8, -20), (0, -22), (10, -18), (20, -12), (24, -2),
        (-20, 6), (-12, 10), (14, 10), (22, 6),
    ]
    for dx, dy in fronds:
        steps = 20
        for i in range(steps + 1):
            t = i / steps
            fx = int(top_x + dx * t)
            fy = int(top_y + dy * t + (t * t) * 8)
            col = palm_g.hl if t < 0.35 else (palm_g.base if t < 0.75 else palm_g.shadow)
            rect(img, fx - 1, fy - 1, fx + 1, fy + 1, col)
    ground_shadow(img, cx - 10, cx + 10, H - 2)
    return outline(img)


def pino_prado():
    """Ciprés/pino cónico tupido de las jardineras centrales del Prado."""
    W, H = 52, 98
    img = new(W, H)
    cx = W // 2
    pine = ramp("588e42", "3c6c2c", "284c1e", "183012")
    bevel(img, cx - 4, H - 18, cx + 3, H - 5, WOOD_DARK)
    rng = random.Random(71)
    for y in range(6, H - 16):
        t = (y - 6) / (H - 22)
        half = int(2 + t * 18 - (t ** 3) * 5)
        for x in range(cx - half, cx + half + 1):
            if (x - cx) < -half * 0.25 and rng.random() < 0.65:
                c = pine.hl
            elif (x - cx) > half * 0.35:
                c = pine.shadow
            else:
                c = pine.base if rng.random() < 0.75 else pine.dark
            px(img, x, y, c)
    ground_shadow(img, cx - 14, cx + 14, H - 2)
    return outline(img)


def monumento_colon():
    """Monumento de mármol blanco de Cristóbal Colón (Paseo Central de El Prado)."""
    W, H = 84, 114
    img = new(W, H)
    marble = ramp("faf8f2", "e4dfd4", "bdb6a8", "847e72")
    cx = W // 2
    # Gradas de base de mármol blanco
    for i, (w, h, yy) in enumerate(((76, 8, 102), (62, 8, 94), (48, 8, 86))):
        bevel(img, cx - w // 2, yy, cx + w // 2 - 1, yy + h - 1, marble)
    # Pedestal alto y placa frontal
    bevel(img, cx - 18, 48, cx + 17, 85, marble)
    bevel(img, cx - 21, 44, cx + 20, 48, marble)
    rect(img, cx - 14, 58, cx + 13, 72, rgb("786442"))
    rect(img, cx - 13, 59, cx + 12, 71, rgb("a6884e"))
    tw_yr, _ = text_size("1926")
    text(img, cx - tw_yr // 2, 60, "1926", rgb("fff6d2"))
    # Estatua blanca/bronce claro en lo alto
    rect(img, cx - 6, 18, cx + 5, 43, marble.base)
    vline(img, cx - 6, 18, 43, marble.hl)
    vline(img, cx + 5, 18, 43, marble.shadow)
    rect(img, cx - 4, 8, cx + 3, 17, marble.hl)
    # Brazo extendido señalando
    rect(img, cx + 5, 22, cx + 11, 25, marble.hl)
    ground_shadow(img, cx - 36, cx + 36, H - 2)
    return outline(img)


def jardinera_prado():
    """Parterre ancho del Paseo Central con seto amarillo-verdoso recortado y flores."""
    W, H = 112, 48
    img = new(W, H)
    hedge = ramp("a2ce48", "7ca834", "567a22", "385214")
    bevel(img, 4, 14, W - 5, H - 5, STONE)
    bevel(img, 6, 8, W - 7, H - 8, hedge)
    rect(img, 14, 13, W - 15, H - 14, rgb("4a7a36"))
    rng = random.Random(88)
    cols = [rgb("e84858"), rgb("f6d63c"), rgb("f4943e"), rgb("ffffff")]
    for _ in range(90):
        px(img, rng.randint(15, W - 16), rng.randint(14, H - 15), cols[rng.randint(0, 3)] if rng.random() < 0.45 else rgb("588e42"))
    ground_shadow(img, 4, W - 5, H - 3)
    return outline(img)


def farol_doble():
    """Farol ornamental clásico de doble globo del Paseo del Prado."""
    W, H = 36, 68
    img = new(W, H)
    cx = W // 2
    bevel(img, cx - 4, H - 8, cx + 3, H - 3, IRON)
    vline(img, cx - 1, 14, H - 8, IRON.hl)
    vline(img, cx, 14, H - 8, IRON.base)
    vline(img, cx + 1, 14, H - 8, IRON.shadow)
    # Brazos curvos dobles
    hline(img, 6, W - 7, 16, IRON.base)
    hline(img, 6, W - 7, 15, IRON.hl)
    for gx in (7, W - 8):
        rect(img, gx - 3, 5, gx + 3, 13, rgb("fff6cc"))
        rect(img, gx - 2, 7, gx + 2, 11, rgb("ffffff"))
        frame(img, gx - 4, 4, gx + 4, 14, OUT)
    return outline(img)


def algodon_dulce():
    """Carrito/puesto de algodón de azúcar y manzanas acarameladas del Prado."""
    W, H = 40, 62
    img = new(W, H)
    bevel(img, 4, 34, 35, 56, ramp("f6a8c0", "de7496", "aa4c6c", "6e2a42"))
    bevel(img, 6, 32, 33, 35, WHITE_PAINT)
    vline(img, 19, 10, 32, WOOD.base)
    # Copos de algodón rosa y blanco en el palo
    for dx, dy, col in ((-7, -4, rgb("ff9ebe")), (0, -8, rgb("fff8fa")), (6, -3, rgb("ffa6c8"))):
        for yy in range(18 + dy - 5, 18 + dy + 6):
            for xx in range(20 + dx - 5, 20 + dx + 6):
                if (xx - (20 + dx)) ** 2 + (yy - (18 + dy)) ** 2 <= 25:
                    px(img, xx, yy, col)
    # Rueditas
    rect(img, 6, 56, 11, 60, BLACK_PAINT.base)
    rect(img, 28, 56, 33, 60, BLACK_PAINT.base)
    ground_shadow(img, 4, 36, 61)
    return outline(img)


def corner_sign(label: str):
    """Poste de esquina paceño con placa azul y nombre de calle."""
    W, H = 56, 56
    img = new(W, H)
    cx = W // 2
    vline(img, cx - 1, 18, H - 3, METAL.hl)
    vline(img, cx, 18, H - 3, METAL.base)
    vline(img, cx + 1, 18, H - 3, METAL.shadow)
    bevel(img, cx - 4, H - 5, cx + 3, H - 2, IRON)
    plate = ramp("3e70b8", "28508c", "1a3660", "0e1e38")
    sign(img, 2, 4, W - 4, 14, label, plate, rgb("ffffff"), border=WHITE_PAINT.hl)
    return outline(img)


def main():
    save(obelisco_grande(), D + "obelisco_grande.png", 2)
    save(puesto_frutas(), D + "puesto_frutas.png", 3)
    save(puesto_periodicos(), D + "puesto_periodicos.png", 3)
    save(quiosco_julia(), D + "quiosco_julia.png", 3)
    save(puesto_flores(), D + "puesto_flores.png", 3)
    save(cajas_archivo(), D + "cajas_archivo.png", 3)
    save(semaforo_hoja(), D + "semaforo_hoja.png", 2)
    save(palmera_prado(), D + "palmera_prado.png", 2)
    save(pino_prado(), D + "pino_prado.png", 2)
    save(monumento_colon(), D + "monumento_colon.png", 2)
    save(jardinera_prado(), D + "jardinera_prado.png", 2)
    save(farol_doble(), D + "farol_doble.png", 2)
    save(algodon_dulce(), D + "algodon_dulce.png", 2)
    save(corner_sign("LOAYZA"), D + "esquina_loayza.png", 2)
    save(corner_sign("BUENO"), D + "esquina_bueno.png", 2)
    save(corner_sign("R. ORTIZ"), D + "esquina_reyes.png", 2)
    from build_authentic_paceño_food_props import build_carrito_helados, build_carrito_empanadas
    save(build_carrito_helados(), D + "carrito_helados.png", 3)
    save(build_carrito_empanadas(), D + "carrito_salchipapas.png", 3)
    save(build_carrito_empanadas(), D + "carrito_empanadas.png", 3)
    save(fuente(), D + "fuente.png", 3)
    save(monumento(), D + "monumento.png", 3)
    save(farol(), D + "farol.png", 3)
    save(maceta(), D + "maceta.png", 3)
    save(telefono(), D + "telefono.png", 3)
    save(senal_parada(), D + "senal_parada.png", 3)
    save(toldo_ropa(), D + "toldo_ropa.png", 3)
    save(aguayo_venta(), D + "aguayo_venta.png", 3)
    save(cajas_fruta(), D + "cajas_fruta.png", 3)
    save(jardinera_flores(), D + "jardinera_flores.png", 3)
    save(baranda(), D + "baranda.png", 3)


if __name__ == "__main__":
    main()
