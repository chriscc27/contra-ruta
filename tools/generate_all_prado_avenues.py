"""Generador de las 3 Bocacalles y Plazoletas Reales de El Prado (Loayza, Bueno, Reyes Ortiz).

Dimensiones exactas:
- bocacalle_loayza.png (160x200): Cruce Loayza (5 tiles = 160 px)
- bocacalle_bueno.png (192x200): Cruce Bueno central (6 tiles = 192 px)
- bocacalle_reyes.png (160x200): Cruce Reyes Ortiz (5 tiles = 160 px)
- plazoleta_loayza_sur.png (160x174): Acera Sur frente a Loayza
- plazoleta_bueno_sur.png (192x174): Acera Sur frente a Bueno
- plazoleta_reyes_sur.png (160x174): Acera Sur frente a Reyes Ortiz
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (
    OUT, ramp, rgb, new, px, rect, hline, vline, frame, bevel, plaster,
    window, shutters, door, awning, sign, text, text_size,
    darker, lighter, outline, save,
    WHITE_PAINT, CREAM, OCHRE, TERRACOTTA, COLONIAL_BLUE, COLONIAL_GREEN,
    CONCRETE, DARK_CONCRETE, GLASS, GLASS_DARK, WOOD, WOOD_DARK, IRON,
    STONE, METAL, RED, BLUE, YELLOW, GREEN, ORANGE, TEAL, BLACK_PAINT
)

D = "assets/sprites/props/city/"


def zocalo(img, h=8, r=STONE):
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


def goods(img, x0, y0, x1, y1, seed, palette=None):
    rng = random.Random(seed)
    palette = palette or [RED.base, YELLOW.base, BLUE.base, GREEN.base, ORANGE.base, WHITE_PAINT.hl]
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


def draw_sky_and_city(img, w, h, illimani=True):
    sky_top = rgb("6484a6")
    sky_mid = rgb("7e9ab8")
    sky_bot = rgb("98b0c4")
    for y in range(0, 18):
        hline(img, 0, w - 1, y, sky_top)
    for y in range(18, 38):
        hline(img, 0, w - 1, y, sky_mid)
    for y in range(38, 62):
        hline(img, 0, w - 1, y, sky_bot)

    if illimani:
        cx = w // 2
        for dy in range(14):
            ww = int(dy * 1.4)
            hline(img, cx - ww, cx + ww, 14 + dy, rgb("f4f8fc"))
            px(img, cx - ww, 14 + dy, rgb("b8c8d8"))
            px(img, cx + ww, 14 + dy, rgb("8ea2b8"))

    # Rascacielos y torres del skyline paceño
    # Torre 1
    rect(img, int(w * 0.22), 22, int(w * 0.44), 74, rgb("3c5464"))
    rect(img, int(w * 0.24), 24, int(w * 0.42), 74, rgb("527488"))
    for fy in range(26, 70, 7):
        hline(img, int(w * 0.24), int(w * 0.42), fy, rgb("344856"))
    vline(img, int(w * 0.33), 8, 21, rgb("d8e0e8"))
    px(img, int(w * 0.33), 7, rgb("e83030"))

    # Torre 2
    rect(img, int(w * 0.56), 28, int(w * 0.78), 74, rgb("34363e"))
    rect(img, int(w * 0.58), 30, int(w * 0.76), 74, rgb("484a54"))
    for fy in range(32, 70, 8):
        hline(img, int(w * 0.58), int(w * 0.76), fy, rgb("2b2d34"))
    vline(img, int(w * 0.67), 18, 27, rgb("c0c4ce"))

    # Edificios intermedios
    rect(img, int(w * 0.42), 52, int(w * 0.58), 76, rgb("444e5a"))


def draw_avenue_perspective(img, w, h, flank_l_w=24, flank_r_w=24):
    asphalt = rgb("383c44")
    asphalt_dark = rgb("2c2e34")
    curb_hl = rgb("c8ccd4")
    curb_sh = rgb("6e727a")
    walk_base = rgb("8a8e96")

    for y in range(74, h):
        t = (y - 74) / float(h - 74)
        x_left_curb = int((flank_l_w + 12) - t * 10)
        x_right_curb = int((w - flank_r_w - 12) + t * 10)

        # Vereda izquierda
        rect(img, flank_l_w, y, max(flank_l_w, x_left_curb - 2), y, walk_base)
        px(img, x_left_curb - 1, y, curb_hl)
        px(img, x_left_curb, y, curb_sh)

        # Calzada de asfalto
        rect(img, x_left_curb + 1, y, x_right_curb - 2, y, asphalt if y % 3 else asphalt_dark)

        # Bordillo y vereda derecha
        px(img, x_right_curb - 1, y, curb_sh)
        px(img, x_right_curb, y, curb_hl)
        rect(img, min(w - flank_r_w, x_right_curb + 1), y, w - flank_r_w - 1, y, walk_base)

    # Línea central discontinua de la avenida
    cx = w // 2
    for y in range(78, h - 14, 12):
        vline(img, cx, y, min(y + 6, h - 16), rgb("e8eaee"))


def bocacalle_loayza():
    """Calle Loayza (160x200): corta El Prado hacia Camacho y Mercado."""
    img = new(160, 200)
    draw_sky_and_city(img, 160, 200, illimani=False)
    draw_avenue_perspective(img, 160, 200, flank_l_w=24, flank_r_w=24)

    # Flanco izquierdo (Multicentro cristal turquesa)
    for y in range(40, 200):
        rect(img, 0, y, 23, y, CONCRETE.base if y % 2 == 0 else CONCRETE.hl)
    vline(img, 24, 40, 199, OUT)
    for fy in range(46, 150, 24):
        rect(img, 2, fy, 20, fy + 16, TEAL.shadow)
        rect(img, 2, fy, 20, fy + 8, TEAL.base)

    # Flanco derecho (Edificio 16 de Julio nervaduras ocre)
    for y in range(42, 200):
        rect(img, 136, y, 159, y, OCHRE.base if y % 2 == 0 else OCHRE.hl)
    vline(img, 135, 42, 199, OUT)
    for fy in range(48, 140, 24):
        rect(img, 139, fy, 156, fy + 16, GLASS_DARK.base)

    # Farol urbano en la vereda derecha
    vline(img, 130, 114, 148, rgb("2c4e36"))
    rect(img, 128, 110, 132, 114, rgb("223e2a"))
    rect(img, 129, 112, 131, 113, rgb("fff4b8"))

    return outline(img)


def bocacalle_bueno():
    """Calle Bueno (192x200): gran cruce central hacia Camacho/Alcaldía."""
    img = new(192, 200)
    draw_sky_and_city(img, 192, 200, illimani=True)
    draw_avenue_perspective(img, 192, 200, flank_l_w=26, flank_r_w=26)

    # Flanco izquierdo (Casa Machicado neoclásico piedra & crema)
    for y in range(44, 200):
        rect(img, 0, y, 25, y, CREAM.base if y % 2 == 0 else CREAM.hl)
    # Almohadillado esquinero en arista
    for y in range(46, 200, 10):
        c = STONE.hl if (y // 10) % 2 == 0 else STONE.base
        rect(img, 20, y, 26, min(y + 8, 199), c)
    vline(img, 26, 44, 199, OUT)
    for wy in (58, 104):
        rect(img, 3, wy, 16, wy + 26, rgb("2a382c"))
        rect(img, 5, wy + 2, 14, wy + 24, GLASS_DARK.base)
        frame(img, 3, wy, 16, wy + 26, WHITE_PAINT.base)

    # Flanco derecho (Galería El Prado ladrillo y cristal)
    for y in range(42, 200):
        rect(img, 166, y, 191, y, DARK_CONCRETE.base if y % 2 == 0 else DARK_CONCRETE.shadow)
    vline(img, 165, 42, 199, OUT)
    for fy in range(48, 130, 24):
        rect(img, 169, fy, 188, fy + 16, TEAL.shadow)
    # Vitrina comercial iluminada
    rect(img, 168, 148, 189, 188, rgb("30221a"))
    rect(img, 170, 151, 187, 185, rgb("f4e8c8"))

    # Farol urbano verde en la vereda derecha
    vline(img, 158, 112, 148, rgb("2c4e36"))
    rect(img, 156, 108, 160, 112, rgb("223e2a"))
    rect(img, 157, 110, 159, 111, rgb("fff4b8"))

    return outline(img)


def bocacalle_reyes():
    """Calle Reyes Ortiz (160x200): cruce este hacia Federico Zuazo y San Pablo."""
    img = new(160, 200)
    draw_sky_and_city(img, 160, 200, illimani=False)
    draw_avenue_perspective(img, 160, 200, flank_l_w=24, flank_r_w=24)

    # Flanco izquierdo (Banco BISA concreto oscuro)
    for y in range(44, 200):
        rect(img, 0, y, 23, y, DARK_CONCRETE.base if y % 2 == 0 else DARK_CONCRETE.shadow)
    vline(img, 24, 44, 199, OUT)
    for fy in range(48, 140, 26):
        rect(img, 3, fy, 20, fy + 18, TEAL.shadow)

    # Flanco derecho (Hotel Plaza arquitectura 1979)
    for y in range(42, 200):
        rect(img, 136, y, 159, y, CREAM.base if y % 2 == 0 else CREAM.hl)
    vline(img, 135, 42, 199, OUT)
    for fy in range(48, 140, 26):
        rect(img, 139, fy, 156, fy + 18, GLASS_DARK.base)

    # Farol urbano en la vereda izquierda
    vline(img, 30, 114, 148, rgb("2c4e36"))
    rect(img, 28, 110, 32, 114, rgb("223e2a"))
    rect(img, 29, 112, 31, 113, rgb("fff4b8"))

    return outline(img)


def plazoleta_sur(w, h, seed_val, title):
    img = new(w, h)
    plaster(img, 0, 8, w - 1, h - 1, STONE, seed=seed_val, stains=0.03)
    cornice(img, 8, WHITE_PAINT, 4)
    # Ventanales superiores
    step = 42
    for x in range(16, w - 40, step):
        window(img, x, 24, 32, 36, GLASS, WHITE_PAINT, panes=4, lit=True)
    cornice(img, 72, WHITE_PAINT, 4)
    sign(img, w // 2 - 56, 80, 112, 14, title, DARK_CONCRETE, rgb("f6e4a8"))

    # Gran arco central de paso peatonal hacia San Pedro / Sopocachi
    cx = w // 2
    rect(img, cx - 28, 98, cx + 28, h - 8, rgb("221816"))
    for k in range(28):
        yy = 98 - int((1 - ((k - 28) / 28.0) ** 2) ** 0.5 * 10)
        vline(img, cx - 28 + k, yy, 98, rgb("221816"))
        vline(img, cx + 28 - k, yy, 98, rgb("221816"))
    frame(img, cx - 29, 88, cx + 29, h - 7, WHITE_PAINT.hl)
    px(img, cx, 102, rgb("fff4b8"))
    px(img, cx, 103, rgb("ffd860"))

    # Vitrinas a los lados del arco
    goods(img, 10, 110, cx - 36, h - 12, seed=seed_val + 1)
    goods(img, cx + 36, 110, w - 10, h - 12, seed=seed_val + 2)
    zocalo(img, 6, STONE)
    return outline(img)


def main():
    save(bocacalle_loayza(), os.path.join(D, "bocacalle_loayza.png"))
    save(bocacalle_bueno(), os.path.join(D, "bocacalle_bueno.png"))
    save(bocacalle_reyes(), os.path.join(D, "bocacalle_reyes.png"))

    save(plazoleta_sur(160, 174, 501, "PASAJE LOAYZA"), os.path.join(D, "plazoleta_loayza_sur.png"))
    save(plazoleta_sur(192, 174, 502, "PASAJES DEL SUR"), os.path.join(D, "plazoleta_bueno_sur.png"))
    save(plazoleta_sur(160, 174, 503, "GALERÍA REYES"), os.path.join(D, "plazoleta_reyes_sur.png"))
    print("All 3 Prado avenues & south arcades successfully generated!")


if __name__ == "__main__":
    main()
