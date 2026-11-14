"""Arte de G. Gonzales y Plaza Sucre a partir de las referencias del barrio.

Reutiliza las primitivas y la escala de pixel art de la ciudad.
Ejecutar desde la raíz con python tools/build_san_pedro_art.py.
"""
import math
import random

from PIL import ImageDraw

from city_art_lib import (
    OUT, WHITE_PAINT, STONE, IRON, WOOD_DARK, GLASS_DARK, TILE_ROOF,
    new, rgb, ramp, rect, hline, vline, frame, bevel, plaster, tiles_roof,
    window, iron_balcony, door, sign, text, save,
)

DEST = "assets/sprites/props/city/"
YELLOW = ramp("e2ca91", "cbb27b", "ab9366", "756348")
SALMON = ramp("d59e87", "bc806d", "985f53", "68443e")
GREY = ramp("dddcd0", "bbbeb3", "929b92", "656e68")
GREEN = ramp("8d9f82", "59775c", "3c5645", "293e35")
GLASS = ramp("91a5a0", "627d7b", "465c5d", "303e42")


def cornice(img, y, width):
    rect(img, 0, y, width - 1, y + 4, WHITE_PAINT.base)
    hline(img, 0, width - 1, y, WHITE_PAINT.hl)
    hline(img, 0, width - 1, y + 5, STONE.shadow)


def arch_window(img, x, y, width, height, bars=False):
    draw = ImageDraw.Draw(img)
    radius = width // 2
    draw.rectangle((x, y + radius, x + width, y + height), fill=WHITE_PAINT.base)
    draw.ellipse((x, y, x + width, y + width), fill=WHITE_PAINT.base)
    draw.rectangle((x + 3, y + radius, x + width - 3, y + height - 3), fill=GLASS.dark)
    draw.ellipse((x + 3, y + 3, x + width - 3, y + width - 3), fill=GLASS.dark)
    rect(img, x + 5, y + radius, x + width - 5, y + height - 5, GLASS.base)
    vline(img, x + radius, y + 4, y + height - 3, GREEN.dark)
    for yy in range(y + radius, y + height - 2, 10):
        hline(img, x + 4, x + width - 4, yy, GREEN.dark)
    for angle in (40, 70, 110, 140):
        a = math.radians(angle)
        draw.line((x + radius, y + radius, x + radius + int(math.cos(a) * (radius - 4)),
                   y + radius - int(math.sin(a) * (radius - 4))), fill=GREEN.dark)
    if bars:
        for xx in range(x + 5, x + width - 2, 5):
            vline(img, xx, y + radius, y + height - 1, WHITE_PAINT.hl)
        hline(img, x + 2, x + width - 2, y + height - 1, WHITE_PAINT.shadow)


def school():
    img = new(352, 192)
    tiles_roof(img, 0, 0, 351, 10, TILE_ROOF, seed=410)
    plaster(img, 0, 12, 351, 191, YELLOW, seed=411, stains=0.025)
    cornice(img, 12, 352)
    rect(img, 0, 164, 351, 191, rgb("624744"))
    for x in (20, 86, 152, 218, 284):
        arch_window(img, x, 30, 32, 55)
        iron_balcony(img, x - 7, 74, 47)
    cornice(img, 99, 352)
    for x in (20, 86, 218, 284):
        arch_window(img, x, 117, 36, 44, bars=True)
    door(img, 151, 121, 37, 70, WOOD_DARK)
    # Letrero oficial U.E. GRAN BRETAÑA nítido, sin cortes ni interferencias
    rect(img, 100, 93, 252, 111, WHITE_PAINT.hl)
    frame(img, 99, 92, 253, 112, OUT)
    frame(img, 100, 93, 252, 111, ramp("d89848", "b87830", "885018", "58300c").base)
    text(img, 106, 97, "U.E. GRAN BRETAÑA", rgb("6c1818"))
    for x in (136, 202):
        bevel(img, x, 122, x + 6, 131, GLASS_DARK)
    for x, y in ((75, 169), (260, 173), (211, 166)):
        rect(img, x, y, x + 6, y + 8, WHITE_PAINT.base)
        hline(img, x + 1, x + 5, y + 3, rgb("6a7984"))
    # Baranda amarilla de protección frente al colegio, como en la referencia.
    for x in range(110, 245, 33):
        vline(img, x, 179, 191, YELLOW.hl)
    hline(img, 110, 242, 179, YELLOW.hl)
    return img


def hotel():
    img = new(288, 192)
    plaster(img, 0, 8, 287, 191, SALMON, seed=420, stains=0.035)
    cornice(img, 8, 288)
    rect(img, 0, 147, 287, 191, rgb("42474b"))
    for y in (27, 82):
        for x in (22, 86, 150, 214):
            arch_window(img, x, y, 29, 42)
            iron_balcony(img, x - 5, y + 31, 40)
    for x in (22, 110, 204):
        arch_window(img, x, 137, 51, 54)
    door(img, 110, 158, 51, 33, WOOD_DARK)
    sign(img, 102, 127, 68, 10, "EL ZITIO", IRON, WHITE_PAINT.hl)
    for x in (9, 96, 191, 275):
        rect(img, x, 145, x + 3, 188, WHITE_PAINT.base)
        hline(img, x - 2, x + 5, 146, WHITE_PAINT.hl)
        hline(img, x - 2, x + 5, 188, WHITE_PAINT.hl)
    return img


def corner_house():
    img = new(288, 192)
    tiles_roof(img, 0, 1, 287, 14, STONE, seed=430)
    plaster(img, 0, 16, 287, 191, GREY, seed=431, stains=0.02)
    cornice(img, 18, 288)
    cornice(img, 98, 288)
    rect(img, 0, 172, 287, 191, GREY.shadow)
    for x in (27, 106, 214):
        window(img, x, 39, 29, 47, GLASS, WHITE_PAINT, panes=4)
        iron_balcony(img, x - 5, 76, 39)
    door(img, 26, 123, 48, 68, WOOD_DARK)
    window(img, 215, 124, 35, 36, GLASS, WHITE_PAINT, panes=4)
    # Grafitis discretos y bajantes, propios de la casa de esquina de las fotos.
    text(img, 101, 170, "SAN PEDRO", rgb("697a75"))
    vline(img, 280, 22, 191, GREEN.shadow)
    vline(img, 282, 22, 191, GREEN.hl)
    return img


def prison_wall():
    img = new(256, 192)
    plaster(img, 0, 18, 255, 191, GREY, seed=440, stains=0.018)
    cornice(img, 17, 256)
    cornice(img, 35, 256)
    rect(img, 0, 166, 255, 191, STONE.shadow)
    for y in range(170, 192, 8):
        hline(img, 0, 255, y, STONE.dark)
        for x in range((y // 8 % 2) * 12, 256, 24):
            vline(img, x, y, y + 7, STONE.dark)
    for x in range(18, 256, 42):
        rect(img, x, 46, x + 5, 57, GREY.shadow)
        vline(img, x + 3, 46, 57, IRON.dark)
    sign(img, 52, 91, 150, 15, "PENAL DE SAN PEDRO", GREY, IRON.shadow)
    door(img, 98, 124, 59, 67, IRON)
    for x in range(102, 155, 6):
        vline(img, x, 130, 186, IRON.dark)
    return img


def church_garden():
    img = new(320, 192)
    draw = ImageDraw.Draw(img)
    stucco = ramp("e3e1d4", "cacbbd", "a6ac9f", "7d887c")
    carved = ramp("c7bfa5", "a79f85", "847e68", "585a4f")
    # Muro largo de la nave y anexo del propio recinto, dentro de la misma manzana.
    plaster(img, 0, 67, 111, 165, stucco, seed=450, stains=0.055)
    rect(img, 0, 64, 112, 67, STONE.shadow)
    hline(img, 0, 112, 64, STONE.hl)
    plaster(img, 251, 69, 319, 147, stucco, seed=451, stains=0.014)
    for y in (82, 109, 133):
        for x in (260, 278, 296):
            window(img, x, y, 13, 11, GLASS, stucco, panes=2)
    hline(img, 251, 319, 73, stucco.hl)

    # Campanario de dos vanos y cúpula envejecida, a la izquierda de la portada.
    plaster(img, 109, 36, 149, 145, stucco, seed=452, stains=0.022)
    draw.ellipse((111, 10, 147, 45), fill=carved.shadow)
    draw.ellipse((112, 11, 145, 43), fill=carved.base)
    rect(img, 109, 32, 149, 37, carved.base)
    hline(img, 109, 149, 32, carved.hl)
    vline(img, 128, 3, 12, IRON.dark)
    hline(img, 125, 131, 6, IRON.dark)
    vline(img, 120, 15, 30, carved.hl)
    vline(img, 138, 18, 30, carved.shadow)
    for x in (115, 133):
        draw.ellipse((x, 45, x + 10, 60), fill=carved.shadow)
        rect(img, x, 52, x + 10, 72, carved.shadow)
        draw.ellipse((x + 2, 48, x + 8, 61), fill=IRON.dark)
        rect(img, x + 2, 54, x + 8, 70, IRON.dark)
        rect(img, x + 4, 58, x + 6, 66, carved.base)
        hline(img, x + 3, x + 7, 67, carved.shadow)
    for y in (75, 81, 101):
        rect(img, 106, y, 152, y + 2, carved.base)
        hline(img, 106, 152, y, carved.hl)
    vline(img, 109, 39, 144, stucco.hl)
    vline(img, 148, 39, 144, stucco.shadow)

    # Frontis curvo de San Pedro. La entrada conserva el eje frontal de la vista 3/4.
    profile = [(143, 75), (145, 64), (152, 52), (164, 43), (179, 38),
               (197, 37), (215, 41), (231, 49), (242, 61), (248, 75)]
    draw.polygon(profile + [(248, 148), (143, 148)], fill=stucco.base)
    draw.line(profile, fill=carved.shadow, width=3)
    draw.line([(x, y + 3) for x, y in profile], fill=stucco.hl, width=2)
    for x in (150, 239):
        rect(img, x, 78, x + 5, 147, stucco.hl)
        vline(img, x + 5, 80, 147, stucco.shadow)
        rect(img, x - 2, 144, x + 7, 148, carved.base)
    # Hornacina, imagen y pequeños relieves sobre el arco de piedra.
    arch_window(img, 186, 65, 21, 25)
    rect(img, 190, 75, 204, 88, carved.dark)
    draw.ellipse((196, 73, 200, 77), fill=carved.hl)
    draw.polygon(((198, 77), (194, 86), (202, 86)), fill=carved.base)
    for x in (182, 209):
        rect(img, x, 68, x + 2, 91, carved.base)
        draw.ellipse((x - 2, 62, x + 4, 68), outline=carved.shadow)
    draw.polygon(((188, 64), (198, 55), (208, 64)), fill=carved.base)
    draw.line(((191, 63), (198, 58), (205, 63)), fill=carved.hl)
    rect(img, 182, 91, 211, 94, carved.base)
    hline(img, 184, 212, 96, carved.hl)
    for x in (173, 216):
        bevel(img, x, 108, x + 6, 148, carved)
        vline(img, x + 2, 112, 143, carved.shadow)
        rect(img, x - 2, 106, x + 8, 109, carved.hl)
        rect(img, x - 2, 145, x + 8, 149, carved.base)
    draw.arc((174, 96, 221, 134), 180, 360, fill=carved.shadow, width=5)
    draw.arc((176, 99, 219, 133), 180, 360, fill=carved.hl, width=2)
    door(img, 184, 117, 28, 31, WOOD_DARK)
    for y in (149, 152):
        rect(img, 177, y, 220, y + 2, STONE.base)
        hline(img, 177, 220, y, STONE.hl)

    # Atrio de losas, macizos recortados y flores. Todo queda detrás de la verja.
    rect(img, 0, 155, 319, 191, rgb("b6b4a5"))
    rect(img, 4, 157, 152, 178, rgb("687653"))
    rect(img, 245, 157, 314, 178, rgb("687653"))
    for y in (162, 172):
        hline(img, 154, 243, y, STONE.shadow)
    for x in (170, 192, 214, 236):
        vline(img, x, 156, 179, STONE.shadow)
    for x in (29, 63, 99):
        draw.ellipse((x - 12, 125, x + 12, 169), fill=GREEN.dark)
        draw.ellipse((x - 11, 124, x + 9, 165), fill=GREEN.base)
        draw.ellipse((x - 7, 126, x + 1, 149), fill=GREEN.hl)
    # Palmera del extremo derecho, con hojas en abanico sobre el anexo.
    rect(img, 285, 88, 289, 169, WOOD_DARK.base)
    for y in range(93, 168, 5):
        hline(img, 285, 288, y, STONE.shadow)
    for dx, dy in [(-34, -1), (-29, -16), (-20, -25), (-5, -34),
                   (13, -28), (27, -16), (30, 2), (20, 14), (-18, 13)]:
        draw.line((287, 88, 287 + dx, 88 + dy), fill=GREEN.dark, width=3)
        draw.line((286, 87, 286 + dx, 87 + dy), fill=GREEN.base, width=2)
        for step in (0.25, 0.4, 0.55, 0.7, 0.85):
            xx, yy = int(287 + dx * step), int(88 + dy * step)
            draw.line((xx, yy, xx + (6 if dx > 0 else -6), yy + 9), fill=GREEN.dark, width=2)
            draw.line((xx, yy, xx + (5 if dx > 0 else -5), yy + 7), fill=GREEN.base, width=2)
            draw.line((xx, yy, xx - (4 if dx > 0 else -4), yy + 5), fill=GREEN.shadow, width=2)
    draw.ellipse((281, 83, 292, 94), fill=GREEN.dark)
    draw.ellipse((282, 83, 290, 90), fill=GREEN.base)
    rng = random.Random(453)
    for _ in range(35):
        x = rng.choice(list(range(7, 145)) + list(range(247, 313)))
        rect(img, x, rng.randint(172, 178), x + 1, 179, rng.choice([rgb("ad6966"), rgb("bca874"), GREEN.hl]))

    # Zócalo de piedra, puntas de lanza y pilares de concreto con remates anchos.
    rect(img, 0, 180, 319, 191, STONE.base)
    for y in (185, 190):
        hline(img, 0, 319, y, STONE.shadow)
        for x in range((y % 2) * 9, 320, 18):
            vline(img, x, y - 4, y, STONE.shadow)
    for x in range(3, 320, 6):
        vline(img, x, 156, 180, IRON.dark)
        draw.polygon(((x - 1, 156), (x, 152), (x + 1, 156)), fill=IRON.dark)
    for y in (162, 175):
        hline(img, 0, 319, y, IRON.dark)
    for x in (0, 150, 240, 307):
        plaster(img, x, 155, min(x + 11, 319), 191, STONE, seed=454 + x, stains=0.035)
        rect(img, max(0, x - 3), 151, min(x + 14, 319), 155, STONE.shadow)
        hline(img, max(0, x - 3), min(x + 14, 319), 151, STONE.hl)
        vline(img, x, 157, 190, STONE.hl)
    return img


def kiosk():
    img = new(48, 76)
    draw = ImageDraw.Draw(img)
    rect(img, 7, 23, 40, 72, WHITE_PAINT.base)
    rect(img, 36, 24, 40, 71, WHITE_PAINT.shadow)
    for y in range(29, 73, 10):
        hline(img, 8, 39, y, WHITE_PAINT.shadow)
        hline(img, 8, 35, y + 1, WHITE_PAINT.hl)
    for x in (7, 19, 36, 40):
        vline(img, x, 22, 72, GREEN.shadow)
        vline(img, x + 1, 24, 70, GREEN.hl)
    draw.polygon(((3, 23), (8, 12), (18, 7), (30, 7), (40, 12), (45, 23)), fill=WHITE_PAINT.base)
    for x in (10, 20, 31, 39):
        draw.line((24, 7, x, 22), fill=WHITE_PAINT.shadow)
    bevel(img, 2, 21, 45, 25, GREEN)
    rect(img, 5, 23, 42, 28, rgb("647d93"))
    text(img, 9, 21, "DIARIOS", WHITE_PAINT.hl)
    vline(img, 24, 3, 7, GREEN.shadow)
    rect(img, 8, 72, 41, 74, GREEN.dark)
    # Una hoja del cierre metálico entreabierta, prensa en la ventanilla.
    rect(img, 22, 34, 34, 45, IRON.dark)
    rect(img, 23, 42, 34, 46, WHITE_PAINT.hl)
    hline(img, 24, 32, 43, GLASS_DARK.shadow)
    return img


def tree(seed, narrow=False):
    img = new(80, 120)
    draw = ImageDraw.Draw(img)
    rng = random.Random(seed)
    draw.ellipse((18, 110, 68, 118), fill=(24, 35, 30, 55))
    rect(img, 37, 65, 44, 115, rgb("675648"))
    vline(img, 38, 73, 113, rgb("97846a"))
    vline(img, 44, 74, 114, rgb("433e36"))
    draw.line((40, 88, 23, 65), fill=rgb("675648"), width=3)
    draw.line((42, 80, 58, 54), fill=rgb("675648"), width=3)
    colors = [rgb(c) for c in ("304638", "40583e", "516b47", "647c51", "7c8e5c")]
    for _ in range(64):
        cx = rng.randint(25, 54) if narrow else rng.randint(15, 64)
        cy = rng.randint(16, 68)
        radius = rng.randint(8, 16)
        draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=colors[0])
        draw.ellipse((cx - radius + 1, cy - radius + 1, cx + radius - 3, cy + radius - 4), fill=rng.choice(colors[1:4]))
    for _ in range(330):
        x, y = rng.randrange(8, 72), rng.randrange(5, 78)
        if img.getpixel((x, y)) in colors[1:]:
            rect(img, x, y, x + 2, y + 1, rng.choice(colors[1:]))
    return img


def fence():
    img = new(64, 24)
    rect(img, 0, 20, 63, 23, STONE.base)
    hline(img, 0, 63, 20, STONE.hl)
    for x in range(3, 64, 6):
        vline(img, x, 4, 20, GREEN.dark)
        vline(img, x + 1, 5, 19, GREEN.base)
        rect(img, x, 2, x + 1, 3, GREEN.dark)
    for y in (8, 17):
        hline(img, 0, 63, y, GREEN.shadow)
    return img


def main():
    assets = {
        "colegio_gran_bretana": school(), "hotel_gonzales": hotel(),
        "casona_esquina_gonzales": corner_house(), "muro_penal_san_pedro": prison_wall(),
        "atrio_san_pedro": church_garden(), "caseta_sucre": kiosk(),
        "arbol_sucre": tree(461), "arbol_sucre_alto": tree(462, narrow=True),
        "reja_sucre": fence(),
    }
    for name, img in assets.items():
        save(img, DEST + name + ".png")


if __name__ == "__main__":
    main()
