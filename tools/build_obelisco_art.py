"""Fachadas de Mariscal Santa Cruz y mobiliario del paseo del Obelisco.

Usa las primitivas de la ciudad y la proyección frontal 3/4 del proyecto.
Ejecutar desde la raíz con python tools/build_obelisco_art.py.
"""
import random
from PIL import ImageDraw

from city_art_lib import (
    new, rgb, ramp, rect, hline, vline, bevel, plaster, window, door,
    sign, save, WHITE_PAINT, STONE, IRON, GLASS_DARK, WOOD_DARK,
)

DEST = "assets/sprites/props/city/"
CONCRETE = ramp("d6d3c4", "b9b7a9", "92978f", "676f6c")
CREAM = ramp("e0d7b8", "c9c0a1", "a39c85", "757465")
GLASS = ramp("a6b4ae", "7a8e8b", "536968", "354a4d")
GREEN = ramp("81a392", "527e70", "3c6258", "2a4540")
RED = ramp("be8c79", "a9695d", "82534c", "593f3c")


def camacho():
    img = new(448, 192)
    plaster(img, 0, 8, 447, 191, CONCRETE, seed=510, stains=0.012)
    rect(img, 0, 0, 447, 13, GREEN.base)
    sign(img, 88, 1, 272, 12, "CENTRO DE COMUNICACIONES", GREEN, WHITE_PAINT.base)
    for y in range(20, 141, 24):
        for x in range(7, 442, 22):
            window(img, x, y, 18, 17, GLASS, CONCRETE, panes=4)
        rect(img, 0, y + 19, 447, y + 23, GREEN.base)
        hline(img, 0, 447, y + 19, GREEN.hl)
    for x in range(0, 448, 56):
        rect(img, x, 15, x + 4, 191, RED.base)
        vline(img, x, 15, 191, RED.hl)
    for x in range(11, 440, 56):
        window(img, x, 165, 38, 25, GLASS, CONCRETE, panes=4)
    rect(img, 0, 190, 447, 191, STONE.dark)
    return img


def telecom():
    img = new(320, 192)
    plaster(img, 0, 19, 319, 191, CREAM, seed=520, stains=0.014)
    rect(img, 0, 16, 319, 20, CREAM.hl)
    # Estructura metálica de la cartelera sobre la cubierta.
    for x in (40, 264):
        rect(img, x, 0, x + 2, 17, IRON.shadow)
    bevel(img, 34, 0, 273, 13, IRON)
    sign(img, 86, 2, 140, 10, "LA PAZ", GLASS_DARK, WHITE_PAINT.base)
    for y in (29, 54, 79, 104):
        for x in (14, 46, 78, 174, 206, 238, 278):
            window(img, x, y, 16, 17, GLASS, CREAM, panes=2)
    # El paño vertical del frente conserva el relieve del edificio de la referencia.
    rect(img, 113, 24, 152, 151, CONCRETE.base)
    for x in (119, 131, 143):
        window(img, x, 31, 6, 98, GLASS, CONCRETE, panes=2)
    rect(img, 0, 135, 319, 139, CREAM.hl)
    hline(img, 0, 319, 140, CREAM.shadow)
    for x in (18, 64, 208, 260):
        window(img, x, 154, 27, 35, GLASS, CREAM, panes=2)
    door(img, 114, 151, 42, 40, WOOD_DARK)
    for x in (108, 160):
        rect(img, x, 149, x + 5, 191, CONCRETE.base)
    return img


def blue_tower():
    img = new(192, 192)
    rect(img, 0, 4, 191, 191, CONCRETE.shadow)
    for y in range(10, 154, 19):
        for x in range(5, 190, 19):
            window(img, x, y, 15, 13, GLASS, CONCRETE, panes=2)
        rect(img, 0, y + 14, 191, y + 18, rgb("53829e"))
        hline(img, 0, 191, y + 14, rgb("80a4b8"))
    for x in range(0, 192, 19):
        vline(img, x, 4, 169, CONCRETE.hl)
    for x in (10, 74, 138):
        door(img, x, 168, 44, 23, WOOD_DARK)
    sign(img, 32, 155, 130, 11, "GALERÍA · LIBRERÍA", CREAM, IRON.dark)
    return img


def shops():
    img = new(128, 192)
    plaster(img, 0, 7, 127, 191, CREAM, seed=530, stains=0.025)
    for y in (23, 61, 99):
        for x in (11, 48, 85):
            window(img, x, y, 26, 24, GLASS, CONCRETE, panes=4)
        hline(img, 0, 127, y + 29, CREAM.hl)
    for x in (11, 73):
        door(img, x, 153, 44, 38, WOOD_DARK)
    sign(img, 8, 137, 112, 12, "FOTOCOPIAS", GREEN, WHITE_PAINT.hl)
    return img


def ministry():
    img = new(256, 192)
    plaster(img, 0, 12, 255, 191, CONCRETE, seed=540, stains=0.02)
    rect(img, 0, 5, 255, 11, CONCRETE.hl)
    rect(img, 0, 15, 255, 18, CONCRETE.shadow)
    for y in (31, 62, 93):
        for x in (29, 77, 125, 173, 221):
            window(img, x - 12, y, 25, 22, GLASS, CONCRETE, panes=4)
    for x in (7, 55, 103, 151, 199, 247):
        rect(img, x, 29, x + 6, 119, CONCRETE.shadow)
        rect(img, x, 29, x + 3, 117, CONCRETE.hl)
        rect(img, x - 2, 25, min(x + 8, 255), 30, CONCRETE.hl)
    rect(img, 0, 119, 255, 124, CONCRETE.hl)
    rect(img, 0, 125, 255, 191, rgb("8c9893"))
    for x in (18, 67, 174, 220):
        window(img, x, 140, 24, 28, GLASS_DARK, CONCRETE, panes=4)
    door(img, 111, 150, 37, 41, IRON)
    sign(img, 84, 130, 88, 15, "MINISTERIO", IRON, rgb("d4c593"))
    return img


def post_office():
    img = new(384, 192)
    # Torre del Palacio de Comunicaciones y basamento bajo de Correos.
    rect(img, 105, 0, 294, 143, CONCRETE.base)
    for y in range(8, 140, 14):
        window(img, 138, y, 66, 10, GLASS_DARK, CONCRETE, panes=4)
        window(img, 224, y, 62, 10, GLASS, CONCRETE, panes=4)
    for x in (107, 119, 208, 216, 290):
        rect(img, x, 0, x + 5, 143, CONCRETE.hl)
        vline(img, x + 5, 0, 143, CONCRETE.shadow)
    plaster(img, 0, 129, 383, 191, CONCRETE, seed=550, stains=0.015)
    for x in range(0, 384, 24):
        vline(img, x, 130, 162, CONCRETE.shadow)
        vline(img, x + 1, 130, 162, CONCRETE.hl)
    rect(img, 0, 159, 383, 163, CONCRETE.hl)
    for x in range(10, 378, 40):
        window(img, x, 170, 30, 20, GLASS_DARK, CONCRETE, panes=2)
    sign(img, 112, 147, 170, 14, "CORREOS DE BOLIVIA", CONCRETE, rgb("77704d"))
    for x in (29, 45, 61):
        vline(img, x, 109, 128, IRON.base)
        rect(img, x + 1, 111, x + 7, 114, RED.base)
        rect(img, x + 1, 115, x + 7, 117, rgb("cbb86d"))
        rect(img, x + 1, 118, x + 7, 121, GREEN.base)
    return img


def median_planter():
    img = new(96, 32)
    bevel(img, 1, 20, 94, 29, GREEN)
    rect(img, 4, 18, 91, 20, rgb("aeb49b"))
    for x in range(7, 90, 11):
        for dx, height in ((0, 8), (3, 13), (5, 9)):
            vline(img, x + dx, 20 - height, 18, GREEN.shadow)
            rect(img, x + dx, 20 - height, x + dx + 1, 23 - height, GREEN.hl)
    return img


def trimmed_shrub():
    img = new(32, 48)
    draw = ImageDraw.Draw(img)
    rect(img, 14, 23, 17, 40, WOOD_DARK.base)
    draw.ellipse((5, 2, 27, 31), fill=GREEN.dark)
    draw.ellipse((5, 2, 25, 28), fill=GREEN.base)
    draw.ellipse((7, 4, 18, 18), fill=GREEN.hl)
    rng = random.Random(560)
    for _ in range(55):
        x, y = rng.randint(7, 24), rng.randint(5, 26)
        if img.getpixel((x, y))[3]:
            rect(img, x, y, x + 1, y + 1, rng.choice([GREEN.base, GREEN.shadow, GREEN.hl]))
    bevel(img, 2, 39, 29, 46, GREEN)
    return img


def obelisco():
    img = new(128, 240)
    draw = ImageDraw.Draw(img)
    stone = ramp("e2decb", "c8c5b0", "a7aa96", "727e72")
    bronze = ramp("788878", "526a5e", "374c45", "273b37")
    # Aguja blanca y pedestal bajo del monumento, con relieve de bronce al pie.
    draw.polygon(((65, 2), (73, 37), (78, 201), (51, 201), (57, 37)), fill=stone.shadow)
    draw.polygon(((65, 4), (68, 38), (70, 200), (54, 200), (59, 38)), fill=stone.base)
    draw.line(((65, 4), (59, 38), (54, 200)), fill=stone.hl, width=2)
    bevel(img, 46, 197, 84, 204, stone)
    bevel(img, 21, 205, 107, 222, stone)
    bevel(img, 10, 223, 118, 230, STONE)
    bevel(img, 4, 231, 123, 236, STONE)
    # Figura recostada sobre la roca junto al fuste, visible en las referencias.
    draw.polygon(((22, 204), (27, 192), (40, 188), (49, 194), (61, 197), (62, 205)), fill=stone.shadow)
    draw.ellipse((35, 176, 44, 185), fill=bronze.dark)
    draw.ellipse((35, 175, 42, 182), fill=bronze.base)
    draw.polygon(((35, 183), (43, 182), (50, 193), (45, 199), (31, 193)), fill=bronze.base)
    draw.line(((37, 185), (27, 191), (20, 198)), fill=bronze.shadow, width=4)
    draw.line(((45, 193), (58, 196), (60, 203)), fill=bronze.shadow, width=5)
    draw.line(((32, 192), (25, 202), (16, 204)), fill=bronze.dark, width=4)
    draw.line(((35, 184), (41, 184), (47, 193)), fill=bronze.hl, width=2)
    return img


if __name__ == "__main__":
    for name, image in {
        "comunicaciones_camacho": camacho(), "esquina_telecom_obelisco": telecom(),
        "torre_azul_obelisco": blue_tower(), "comercios_obelisco": shops(),
        "ministerio_obelisco": ministry(), "correos_obelisco": post_office(),
        "jardinera_paseo_obelisco": median_planter(),
        "arbusto_paseo_obelisco": trimmed_shrub(),
        "monumento_obelisco": obelisco(),
    }.items():
        save(image, DEST + name + ".png")
