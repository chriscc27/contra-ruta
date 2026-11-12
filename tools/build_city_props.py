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
    OUT, ramp, rgb, new, px, rect, hline, vline, frame, bevel, awning, text, text_size, darker, lighter,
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


def main():
    save(obelisco_grande(), D + "obelisco_grande.png", 2)
    save(puesto_frutas(), D + "puesto_frutas.png", 3)
    save(puesto_periodicos(), D + "puesto_periodicos.png", 3)
    save(carrito("helados", ramp("f8f8f4", "e4e8ec", "c0c6cc", "8a9098"), "HELADOS"), D + "carrito_helados.png", 3)
    save(carrito("salchi", ramp("f08a4a", "d86a2a", "a84e1e", "703414"), "SALCHI", w=56, h=60, glass=True), D + "carrito_salchipapas.png", 3)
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
