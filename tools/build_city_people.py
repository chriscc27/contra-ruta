"""Personajes de calle nuevos + abuelito de las palomas rediseñado + Samuel sentado.

Todos parten de la plantilla de Samuel (32x48, hoja 4x8) para mantener proporciones,
contorno y luz. Filas: 0-2 caminar · 3 ACCIÓN · 4-6 quieto · 7 ACCIÓN 2.

Uso: python tools/build_city_people.py
"""
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (  # noqa: E402
    W, H, SHEET_W, SHEET_H, OUTLINE, Ramp,
    SKIN_DEFAULT, SKIN_WARM, SKIN_ELDER, RAMP_HAIR_BLACK, RAMP_HAIR_DARK_BROWN, RAMP_HAIR_WHITE,
    RAMP_NAVY, RAMP_SLATE_DENIM, RAMP_BEIGE_SHIRT, RAMP_CHARCOAL, RAMP_SLATE_PANTS, RAMP_DARK_PANTS,
    RAMP_SHOES_DARK, RAMP_SHOES_BROWN, RAMP_BURGUNDY, RAMP_OCHRE_TRIM, RAMP_BROWN_HAT, RAMP_TEAL_SWEATER,
    RAMP_HV_ORANGE, RAMP_WOOD, RAMP_OLIVE_VEST,
    EYE_WHITE, EYE_PUPIL,
    load_samuel_sheet, recolor_from_samuel, enforce_outline, get_frame_bob,
    put_px, hline, vline, rect, draw_hat_fedora, draw_baseball_cap, draw_pollera_and_legs,
)
from unify_all_npcs import iter_cells, save_character, apply_elder_face, apply_female_face_polish  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

RAMP_SUIT_GRAY = Ramp((150, 150, 158, 255), (118, 118, 128, 255), (88, 88, 98, 255), (58, 58, 66, 255))
RAMP_SKY_SHIRT = Ramp((196, 220, 240, 255), (160, 192, 222, 255), (120, 152, 186, 255), (80, 104, 134, 255))
RAMP_KHAKI = Ramp((196, 176, 132, 255), (166, 146, 104, 255), (128, 110, 76, 255), (88, 74, 50, 255))
RAMP_RED_HOODIE = Ramp((214, 92, 82, 255), (182, 62, 58, 255), (138, 42, 42, 255), (92, 26, 28, 255))
RAMP_SCHOOL_GRAY = Ramp((168, 170, 176, 255), (136, 138, 146, 255), (104, 106, 114, 255), (70, 72, 80, 255))
RAMP_WHITE_SHIRT = Ramp((246, 246, 242, 255), (226, 226, 220, 255), (192, 192, 186, 255), (140, 140, 134, 255))
RAMP_PINK_CARDIGAN = Ramp((236, 168, 180, 255), (212, 132, 150, 255), (170, 98, 116, 255), (118, 64, 80, 255))
RAMP_PLAID = Ramp((196, 84, 72, 255), (156, 60, 54, 255), (116, 42, 40, 255), (76, 26, 26, 255))
RAMP_GREEN_VEST = Ramp((120, 190, 110, 255), (86, 158, 80, 255), (62, 120, 58, 255), (40, 82, 38, 255))
RAMP_SKIRT_NAVY = Ramp((96, 104, 140, 255), (72, 78, 112, 255), (52, 56, 84, 255), (34, 36, 56, 255))
YELLOW_HELMET = Ramp((250, 214, 80, 255), (232, 184, 40, 255), (190, 142, 28, 255), (126, 92, 18, 255))
CORN = (246, 210, 90, 255)

SIDE = (2, 3, 6, 7)
UP = (1, 5)


def front_idle(sam, c):
    src = sam.crop((c * W, 4 * H, (c + 1) * W, 5 * H))
    return src, get_frame_bob(src)


def build(sam, *, skin, hair, torso, pants, shoes, decorate, action_rows=True):
    """Hoja completa; las filas 3 y 7 parten del quieto de frente para mostrar acciones."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        draw_row = r
        if action_rows and r in (3, 7):
            src, bob = front_idle(sam, c)
            draw_row = 4
        f = recolor_from_samuel(src, draw_row, c, skin_ramp=skin, hair_ramp=hair, torso_ramp=torso,
                                pants_ramp=pants, shoe_ramp=shoes)
        decorate(f, r, draw_row, c, bob)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


# ---------------------------------------------------------------- ABUELITO DE LAS PALOMAS

GLASSES = (58, 40, 34, 255)
GRAY_HAIR = (150, 146, 152, 255)
GRAY_HAIR_D = (108, 104, 112, 255)
MUSTACHE = (226, 224, 228, 255)
MUSTACHE_S = (176, 172, 180, 255)


def abuelito_face(f, row, bob):
    """Cara legible: canas grises (no blancas), cejas marcadas, lentes redondos y bigote."""
    side = row in SIDE
    up = row in UP
    # Canas: todo lo que quedó blanco/gris claro en la cabeza pasa a gris medio
    for y in range(0, 17):
        for x in range(32):
            p = f.getpixel((x, y))
            if p[3] > 0 and p[0] > 170 and p[1] > 170 and p[2] > 170 and abs(p[0] - p[2]) < 20:
                if not (not side and not up and y in (11, 12, 13) and x in (11, 12, 13, 19, 20, 21)):
                    f.putpixel((x, y), GRAY_HAIR if y < 9 or x < 10 or x > 21 else GRAY_HAIR_D)
    if up:
        return
    y = 12 + bob
    if not side:
        for ex in (11, 19):
            # Ojo: blanco + pupila oscura
            put_px(f, ex, y, EYE_WHITE)
            put_px(f, ex + 1, y, EYE_PUPIL)
            put_px(f, ex + 1, y - 1, EYE_PUPIL)
            put_px(f, ex, y - 1, SKIN_ELDER[2])
            put_px(f, ex + 2, y, SKIN_ELDER[2])
            put_px(f, ex + 2, y - 1, SKIN_ELDER[2])
            # Lentes redondos de marco oscuro
            hline(f, ex - 1, ex + 3, y - 2, GLASSES)
            hline(f, ex - 1, ex + 3, y + 1, GLASSES)
            vline(f, ex - 1, y - 1, y, GLASSES)
            vline(f, ex + 3, y - 1, y, GLASSES)
            # Ceja gris oscura
            hline(f, ex - 1, ex + 2, y - 3, GRAY_HAIR_D)
        hline(f, 15, 17, y - 1, GLASSES)  # puente
        # Bigote canoso
        hline(f, 13, 18, y + 3, MUSTACHE)
        hline(f, 14, 17, y + 4, MUSTACHE_S)
        put_px(f, 15, y + 5, (150, 90, 80, 255))
        put_px(f, 16, y + 5, (150, 90, 80, 255))
    else:
        put_px(f, 20, y - 1, EYE_WHITE)
        put_px(f, 21, y - 1, EYE_PUPIL)
        put_px(f, 21, y - 2, EYE_PUPIL)
        hline(f, 18, 22, y - 3, GLASSES)
        hline(f, 18, 22, y, GLASSES)
        vline(f, 18, y - 2, y - 1, GLASSES)
        vline(f, 22, y - 2, y - 1, GLASSES)
        hline(f, 18, 21, y - 4, GRAY_HAIR_D)
        hline(f, 20, 23, y + 2, MUSTACHE)
        put_px(f, 22, y + 3, MUSTACHE_S)


def deco_abuelito(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    if not side and not up:
        # Chompa burdeos bajo el saco abierto + chalina ocre
        rect(f, 13, 18 + bob, 18, 27 + bob, RAMP_BURGUNDY.base)
        vline(f, 15, 19 + bob, 27 + bob, RAMP_BURGUNDY.shadow)
        hline(f, 11, 20, 17 + bob, RAMP_OCHRE_TRIM.hl)
        hline(f, 12, 19, 18 + bob, RAMP_OCHRE_TRIM.base)
        vline(f, 18, 18 + bob, 25 + bob, RAMP_OCHRE_TRIM.base)
        vline(f, 19, 19 + bob, 24 + bob, RAMP_OCHRE_TRIM.shadow)
        # Botones del saco
        put_px(f, 12, 22 + bob, RAMP_SUIT_GRAY.dark)
        put_px(f, 12, 26 + bob, RAMP_SUIT_GRAY.dark)
    elif side:
        hline(f, 16, 20, 17 + bob, RAMP_OCHRE_TRIM.base)
        vline(f, 19, 18 + bob, 24 + bob, RAMP_OCHRE_TRIM.base)
    abuelito_face(f, dr, bob)
    draw_hat_fedora(f, dr, bob, RAMP_BROWN_HAT)
    # Bolsita de maíz en la mano
    if not up:
        bx = 4 if not side else 12
        rect(f, bx, 30 + bob, bx + 4, 35 + bob, (226, 214, 180, 255))
        hline(f, bx, bx + 4, 30 + bob, (196, 180, 140, 255))
        put_px(f, bx + 2, 31 + bob, CORN)
    if r == 3:
        # Echa maíz: brazo adelante y granos cayendo
        rect(f, 21, 24 + bob, 26, 27 + bob, RAMP_SUIT_GRAY.base)
        rect(f, 26, 24 + bob, 28, 26 + bob, SKIN_ELDER[2])
        for k in range(3):
            put_px(f, 26 + (k + c) % 3, 30 + bob + ((k + c) * 4) % 12, CORN)
            put_px(f, 24 + (k * 2 + c) % 4, 36 + bob + ((k + c) * 3) % 8, CORN)
    if r == 7:
        # Manos atrás, mira tranquilo; un leve cabeceo
        if c in (1, 2):
            hline(f, 13, 18, 13 + bob, (110, 84, 72, 255))


# ---------------------------------------------------------------- TRANSEÚNTES

def deco_oficinista(f, r, dr, c, bob):
    if dr not in SIDE and dr not in UP:
        vline(f, 15, 18 + bob, 26 + bob, (60, 70, 120, 255))
        vline(f, 16, 18 + bob, 25 + bob, (80, 90, 150, 255))
    if dr not in UP:
        bx = 24 if dr not in SIDE else 15
        rect(f, bx, 27 + bob, bx + 4, 33 + bob, (232, 214, 140, 255))  # carpeta manila
        hline(f, bx, bx + 4, 27 + bob, (250, 236, 170, 255))
    apply_elder_face(f, dr, bob, RAMP_HAIR_DARK_BROWN, SKIN_DEFAULT, mustache=False, brows=True)
    if r == 7:
        rect(f, 21, 12 + bob, 23, 18 + bob, RAMP_SKY_SHIRT.base)  # habla por celular
        rect(f, 20, 10 + bob, 22, 13 + bob, SKIN_DEFAULT[2])
        put_px(f, 21, 9 + bob, (40, 44, 56, 255))


def deco_estudiante(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    pack = (190, 60, 60, 255)
    if up:
        rect(f, 10, 19 + bob, 21, 31 + bob, pack)
        hline(f, 11, 20, 20 + bob, (220, 96, 90, 255))
    elif side:
        rect(f, 6, 19 + bob, 10, 30 + bob, pack)
    else:
        vline(f, 10, 18 + bob, 27 + bob, pack)
        vline(f, 21, 18 + bob, 27 + bob, pack)
        # Chompa gris del colegio con camisa blanca al cuello
        hline(f, 14, 17, 17 + bob, RAMP_WHITE_SHIRT.hl)
    if r == 3:
        rect(f, 12, 24 + bob, 19, 29 + bob, (240, 236, 220, 255))  # cuaderno abierto
        vline(f, 15, 24 + bob, 29 + bob, (180, 170, 150, 255))


def deco_senora(f, r, dr, c, bob):
    draw_pollera_and_legs(f, dr, c, bob, pollera_ramp=RAMP_SKIRT_NAVY, skin_ramp=SKIN_WARM,
                          shoe_ramp=RAMP_SHOES_BROWN, apron_ramp=None, sleeve_ramp=RAMP_PINK_CARDIGAN, lace_trim=False)
    apply_female_face_polish(f, dr, bob, SKIN_WARM, earring_col=(230, 200, 90, 255))
    # Pelo corto ondulado con algo de canas
    if dr not in SIDE:
        hline(f, 11, 20, 3 + bob, (90, 70, 66, 255))
        put_px(f, 13, 4 + bob, (170, 160, 160, 255))
        put_px(f, 18, 4 + bob, (170, 160, 160, 255))
    # Cartera al hombro
    if dr not in UP:
        bx = 22 if dr not in SIDE else 9
        rect(f, bx, 25 + bob, bx + 5, 30 + bob, (120, 60, 40, 255))
        hline(f, bx, bx + 5, 25 + bob, (150, 82, 56, 255))
        vline(f, bx + 2, 18 + bob, 24 + bob, (90, 44, 30, 255))


def deco_joven(f, r, dr, c, bob):
    draw_baseball_cap(f, dr, bob, crown_ramp=RAMP_NAVY, front_ramp=RAMP_NAVY, visor_col=(30, 34, 50, 255))
    if dr not in SIDE and dr not in UP:
        # Cordones de la chompa y bolsillo canguro
        put_px(f, 14, 19 + bob, (240, 240, 240, 255))
        put_px(f, 17, 19 + bob, (240, 240, 240, 255))
        hline(f, 12, 19, 27 + bob, RAMP_RED_HOODIE.shadow)
    if r == 7:
        # Audífonos y celular
        rect(f, 14, 23 + bob, 17, 27 + bob, (40, 44, 56, 255))
        rect(f, 15, 24 + bob, 16, 26 + bob, (110, 190, 240, 255))


def deco_obrero(f, r, dr, c, bob):
    # Casco amarillo
    y0 = max(0, 1 + bob)
    if dr not in SIDE:
        hline(f, 11, 20, y0, OUTLINE)
        rect(f, 10, y0 + 1, 21, y0 + 4, YELLOW_HELMET.base)
        hline(f, 10, 21, y0 + 1, YELLOW_HELMET.hl)
        hline(f, 8, 23, y0 + 5, YELLOW_HELMET.shadow)
        hline(f, 8, 23, y0 + 6, OUTLINE)
    else:
        hline(f, 11, 19, y0, OUTLINE)
        rect(f, 10, y0 + 1, 20, y0 + 4, YELLOW_HELMET.base)
        hline(f, 9, 24, y0 + 5, YELLOW_HELMET.shadow)
        hline(f, 9, 24, y0 + 6, OUTLINE)
    # Chaleco naranja con cintas reflectivas
    for y in (24 + bob, 28 + bob):
        for x in range(9, 23):
            p = f.getpixel((x, y))
            if p[3] > 0 and p != OUTLINE and not (p[0] > 150 and p[1] > 90 and p[2] < 120 and p[0] - p[2] > 60 and dr in SIDE and 12 <= x <= 16):
                f.putpixel((x, y), (226, 230, 232, 255))
    if r == 3:
        rect(f, 20, 22 + bob, 22, 34 + bob, RAMP_WOOD.base)  # cargando una tabla
        hline(f, 20, 22, 22 + bob, RAMP_WOOD.hl)


def deco_cambista(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    if not side and not up:
        # Chaleco verde de cambista con letrero
        rect(f, 10, 18 + bob, 21, 30 + bob, RAMP_GREEN_VEST.base)
        rect(f, 14, 18 + bob, 17, 30 + bob, (210, 200, 180, 255))
        hline(f, 10, 21, 18 + bob, RAMP_GREEN_VEST.hl)
        put_px(f, 11, 22 + bob, (255, 255, 255, 255))
        put_px(f, 20, 22 + bob, (255, 255, 255, 255))
        # Canguro (riñonera)
        rect(f, 11, 30 + bob, 20, 32 + bob, (50, 44, 48, 255))
        put_px(f, 15, 31 + bob, (200, 200, 200, 255))
    elif up:
        rect(f, 10, 18 + bob, 21, 30 + bob, RAMP_GREEN_VEST.base)
        rect(f, 12, 21 + bob, 19, 25 + bob, (255, 255, 255, 255))
    apply_elder_face(f, dr, bob, RAMP_HAIR_BLACK, SKIN_WARM, mustache=True, brows=False)
    if r in (3, 7):
        # Calculadora en mano, con fajo de billetes
        rect(f, 12, 23 + bob, 18, 29 + bob, (60, 62, 70, 255))
        rect(f, 13, 24 + bob, 17, 25 + bob, (150, 200, 150, 255))
        if r == 7 and c % 2:
            rect(f, 19, 24 + bob, 23, 26 + bob, (130, 190, 120, 255))


# ---------------------------------------------------------------- SAMUEL SENTADO

def build_samuel_sit(sam: Image.Image) -> Image.Image:
    """Copia de la hoja de Samuel con la fila 7 = SENTADO natural con postura de banco (4 frames)."""
    sheet = sam.copy()
    rect(sheet, 0, 7 * H, SHEET_W - 1, 8 * H - 1, (0, 0, 0, 0))
    OUTLINE = (16, 16, 22, 255)
    SKIN_MID = (201, 137, 91, 255)
    SKIN_DARK = (151, 116, 95, 255)
    JEANS_LIGHT = (51, 81, 124, 255)
    JEANS_MID = (41, 63, 100, 255)
    JEANS_DARK = (34, 47, 75, 255)
    JACKET_MID = (35, 42, 60, 255)
    JACKET_DARK = (24, 28, 42, 255)

    for c in range(4):
        src = sam.crop((c * W, 4 * H, (c + 1) * W, 5 * H))
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bob = 1 if c == 1 else 0

        # Cabeza natural en su proporción real
        head = src.crop((0, 2, W, 17))
        f.paste(head, (0, 3 - bob), head)

        # Parpadeo / relajo en frame 2
        if c == 2:
            eye_y = 10 + 1 - bob
            for ex in (13, 14, 18, 19):
                f.putpixel((ex, eye_y), SKIN_DARK)
                f.putpixel((ex, eye_y + 1), SKIN_MID)

        # Torso completo
        torso = src.crop((8, 17, 24, 32))
        f.paste(torso, (8, 18 - bob), torso)

        # Brazos hacia el regazo / rodillas
        f.paste(src.crop((5, 17, 8, 25)), (5, 18 - bob))
        f.paste(src.crop((24, 17, 27, 25)), (24, 18 - bob))
        for dy in range(6):
            y = 26 - bob + dy
            f.putpixel((6 + dy // 3, y), OUTLINE)
            f.putpixel((7 + dy // 3, y), JACKET_MID)
            f.putpixel((8 + dy // 3, y), JACKET_DARK)
            f.putpixel((25 - dy // 3, y), OUTLINE)
            f.putpixel((24 - dy // 3, y), JACKET_MID)
            f.putpixel((23 - dy // 3, y), JACKET_DARK)

        # Manos descansando en las rodillas
        for hy in (32 - bob, 33 - bob):
            for hx in (8, 9, 10, 11):
                f.putpixel((hx, hy), SKIN_MID if hy == 32 - bob else SKIN_DARK)
            for hx in (20, 21, 22, 23):
                f.putpixel((hx, hy), SKIN_MID if hy == 32 - bob else SKIN_DARK)
        f.putpixel((7, 33 - bob), OUTLINE)
        f.putpixel((12, 33 - bob), OUTLINE)
        f.putpixel((19, 33 - bob), OUTLINE)
        f.putpixel((24, 33 - bob), OUTLINE)

        # Muslos / regazo sentado horizontal (y=32..36)
        for y in range(32, 36):
            for x in range(8, 24):
                if f.getpixel((x, y))[3] == 0:
                    color = JEANS_LIGHT if y == 32 else (JEANS_MID if y == 33 else JEANS_DARK)
                    f.putpixel((x, y), color)

        # Rodillas redondeadas
        for y in (35, 36):
            for x in range(8, 14):
                f.putpixel((x, y), JEANS_LIGHT if y == 35 and 9 <= x <= 12 else JEANS_MID)
            for x in range(18, 24):
                f.putpixel((x, y), JEANS_LIGHT if y == 35 and 19 <= x <= 22 else JEANS_MID)
        f.putpixel((7, 35), OUTLINE); f.putpixel((7, 36), OUTLINE)
        f.putpixel((14, 35), OUTLINE); f.putpixel((14, 36), OUTLINE)
        f.putpixel((17, 35), OUTLINE); f.putpixel((17, 36), OUTLINE)
        f.putpixel((24, 35), OUTLINE); f.putpixel((24, 36), OUTLINE)

        # Pantorrillas cayendo del asiento del banco (y=37..41)
        for y in range(37, 42):
            f.putpixel((8, y), OUTLINE)
            for x in range(9, 13):
                f.putpixel((x, y), JEANS_MID if x in (10, 11) else JEANS_DARK)
            f.putpixel((13, y), OUTLINE)
            f.putpixel((18, y), OUTLINE)
            for x in range(19, 23):
                f.putpixel((x, y), JEANS_MID if x in (20, 21) else JEANS_DARK)
            f.putpixel((23, y), OUTLINE)

        # Zapatillas blancas en el suelo (y=42..45)
        shoes = src.crop((0, 42, W, H))
        f.paste(shoes, (0, 42), shoes)

        sheet.paste(f, (c * W, 7 * H))
    return sheet


def main():
    sam = load_samuel_sheet()
    save_character("abuelito_palomas", build(sam, skin=SKIN_ELDER, hair=RAMP_HAIR_WHITE, torso=RAMP_SUIT_GRAY,
                                             pants=RAMP_DARK_PANTS, shoes=RAMP_SHOES_BROWN, decorate=deco_abuelito))
    save_character("oficinista", build(sam, skin=SKIN_DEFAULT, hair=RAMP_HAIR_DARK_BROWN, torso=RAMP_SKY_SHIRT,
                                       pants=RAMP_KHAKI, shoes=RAMP_SHOES_DARK, decorate=deco_oficinista))
    save_character("estudiante", build(sam, skin=SKIN_WARM, hair=RAMP_HAIR_BLACK, torso=RAMP_SCHOOL_GRAY,
                                       pants=RAMP_SLATE_PANTS, shoes=RAMP_SHOES_DARK, decorate=deco_estudiante))
    save_character("senora", build(sam, skin=SKIN_WARM, hair=RAMP_HAIR_BLACK, torso=RAMP_PINK_CARDIGAN,
                                   pants=RAMP_SKIRT_NAVY, shoes=RAMP_SHOES_BROWN, decorate=deco_senora))
    save_character("joven_chompa", build(sam, skin=SKIN_DEFAULT, hair=RAMP_HAIR_BLACK, torso=RAMP_RED_HOODIE,
                                         pants=RAMP_SLATE_DENIM, shoes=RAMP_SHOES_BROWN, decorate=deco_joven))
    save_character("obrero", build(sam, skin=SKIN_WARM, hair=RAMP_HAIR_BLACK, torso=RAMP_HV_ORANGE,
                                   pants=RAMP_SLATE_DENIM, shoes=RAMP_SHOES_BROWN, decorate=deco_obrero))
    save_character("cambista", build(sam, skin=SKIN_WARM, hair=RAMP_HAIR_BLACK, torso=RAMP_OLIVE_VEST,
                                     pants=RAMP_DARK_PANTS, shoes=RAMP_SHOES_DARK, decorate=deco_cambista))
    sit = build_samuel_sit(sam)
    sit.save("assets/sprites/characters/samuel_villca_sentado_32x48.png")
    print("Generated assets/sprites/characters/samuel_villca_sentado_32x48.png")


if __name__ == "__main__":
    main()
