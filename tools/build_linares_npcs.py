"""Generador de spritesheets para los nuevos NPCs de Calle Linares (Contra-Ruta).

Crea:
- mascarero_32x48.png (Don Saturnino, maestro mascarero)
- casera_api_32x48.png (Doña Tomasa, casera de api y buñuelos)
- barista_32x48.png (Matea, barista de café de especialidad)
- turista_mochilero_32x48.png (Gareth / Mateo, mochilero internacional con gran mochila y chullo)
- turista_fotografo_32x48.png (Sébastien, fotógrafo con boina, gabardina y cámara)
- turista_viajero_32x48.png (Takashi / Valerie, viajero con bolso de aguayo)

Salida: assets/sprites/characters/*_32x48.png
"""
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (
    W, H, SHEET_W, SHEET_H, OUTLINE, Ramp,
    SKIN_DEFAULT, SKIN_WARM, SKIN_ELDER, RAMP_HAIR_BLACK, RAMP_HAIR_DARK_BROWN, RAMP_HAIR_WHITE,
    RAMP_NAVY, RAMP_SLATE_DENIM, RAMP_BEIGE_SHIRT, RAMP_CHARCOAL, RAMP_SLATE_PANTS, RAMP_DARK_PANTS,
    RAMP_SHOES_DARK, RAMP_SHOES_BROWN, RAMP_BURGUNDY, RAMP_OCHRE_TRIM, RAMP_BROWN_HAT, RAMP_TEAL_SWEATER,
    RAMP_HV_ORANGE, RAMP_WOOD, RAMP_OLIVE_VEST,
    EYE_WHITE, EYE_PUPIL,
    load_samuel_sheet, recolor_from_samuel, enforce_outline, get_frame_bob,
    put_px, hline, vline, rect, draw_hat_fedora, draw_baseball_cap, draw_pollera_and_legs,
)
from unify_all_npcs import iter_cells, save_character, apply_elder_face, apply_female_face_polish

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

CHAR_DIR = os.path.join(ROOT, "assets", "sprites", "characters")
os.makedirs(CHAR_DIR, exist_ok=True)

RAMP_SUIT_GRAY = Ramp((150, 150, 158, 255), (118, 118, 128, 255), (88, 88, 98, 255), (58, 58, 66, 255))
RAMP_KHAKI = Ramp((196, 176, 132, 255), (166, 146, 104, 255), (128, 110, 76, 255), (88, 74, 50, 255))
RAMP_RED_HOODIE = Ramp((214, 92, 82, 255), (182, 62, 58, 255), (138, 42, 42, 255), (92, 26, 28, 255))
RAMP_WHITE_SHIRT = Ramp((246, 246, 242, 255), (226, 226, 220, 255), (192, 192, 186, 255), (140, 140, 134, 255))
RAMP_SCHOOL_GRAY = Ramp((168, 170, 176, 255), (136, 138, 146, 255), (104, 106, 114, 255), (70, 72, 80, 255))
RAMP_YELLOW_MUSTARD = Ramp((240, 200, 70, 255), (210, 165, 40, 255), (170, 125, 25, 255), (110, 80, 15, 255))
RAMP_LEATHER_DARK = Ramp((110, 75, 50, 255), (85, 55, 35, 255), (60, 38, 24, 255), (38, 22, 14, 255))
RAMP_POLLERA_VIOLET = Ramp((160, 100, 190, 255), (125, 70, 155, 255), (90, 45, 115, 255), (55, 25, 75, 255))
RAMP_BARISTA_APRON = Ramp((80, 56, 42, 255), (60, 40, 30, 255), (42, 28, 20, 255), (26, 16, 12, 255))

SKIN_PALE = (
    (240, 195, 170, 255),
    (225, 175, 150, 255),
    (200, 150, 125, 255),
    (160, 115, 95, 255),
    (120, 80, 65, 255),
)

SIDE = (2, 3, 6, 7)
UP = (1, 5)


def frame(img, x0, y0, x1, y1, c):
    hline(img, x0, x1, y0, c)
    hline(img, x0, x1, y1, c)
    vline(img, x0, y0, y1, c)
    vline(img, x1, y0, y1, c)


def front_idle(sam, c):
    src = sam.crop((c * W, 4 * H, (c + 1) * W, 5 * H))
    return src, get_frame_bob(src)


def build(sam, *, skin, hair, torso, pants, shoes, decorate, action_rows=True):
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


# ---------------------------------------------------------------- MASCARERO (Don Saturnino)
def apply_saturnino_face(f, dr, bob):
    """Render crisp, dignified artisan elder face with clear eyes, silver brows, and mustache."""
    is_down = dr in (0, 4)
    is_side = dr in SIDE

    SKIN_BASE = SKIN_ELDER[1]        # (215, 150, 120, 255)
    SKIN_SHADOW = SKIN_ELDER[2]      # (180, 115, 90, 255)
    SKIN_HL = SKIN_ELDER[0]          # (238, 185, 150, 255)
    SILVER_HL = RAMP_HAIR_WHITE.hl   # (224, 222, 228, 255)
    SILVER_MID = RAMP_HAIR_WHITE.base# (188, 186, 194, 255)
    SILVER_DARK = RAMP_HAIR_WHITE.shadow # (138, 134, 144, 255)
    PUPIL = (22, 20, 26, 255)
    PUPIL_SOFT = (45, 38, 45, 255)
    EYE_WHITE_COL = (248, 248, 252, 255)
    EYE_WHITE_SOFT = (215, 215, 225, 255)

    if is_down:
        # 1. Clean forehead / skin base
        for y in range(8 + bob, 10 + bob):
            for x in range(12, 20):
                put_px(f, x, y, SKIN_BASE)

        # 2. Eyebrows (thick distinguished artisan silver brows)
        # Left brow (viewer's left: x=11..14)
        put_px(f, 11, 10 + bob, SILVER_DARK)
        put_px(f, 12, 10 + bob, SILVER_HL)
        put_px(f, 13, 10 + bob, SILVER_HL)
        put_px(f, 14, 10 + bob, SILVER_MID)

        put_px(f, 15, 10 + bob, SKIN_BASE)
        put_px(f, 16, 10 + bob, SKIN_BASE)

        # Right brow (viewer's right: x=17..20)
        put_px(f, 17, 10 + bob, SILVER_MID)
        put_px(f, 18, 10 + bob, SILVER_HL)
        put_px(f, 19, 10 + bob, SILVER_HL)
        put_px(f, 20, 10 + bob, SILVER_DARK)

        # 3. Eyelids / crease at y=11
        put_px(f, 11, 11 + bob, SKIN_SHADOW)
        put_px(f, 12, 11 + bob, (50, 35, 35, 255))
        put_px(f, 13, 11 + bob, (50, 35, 35, 255))
        put_px(f, 14, 11 + bob, SKIN_SHADOW)

        put_px(f, 15, 11 + bob, SKIN_BASE)
        put_px(f, 16, 11 + bob, SKIN_BASE)

        put_px(f, 17, 11 + bob, SKIN_SHADOW)
        put_px(f, 18, 11 + bob, (50, 35, 35, 255))
        put_px(f, 19, 11 + bob, (50, 35, 35, 255))
        put_px(f, 20, 11 + bob, SKIN_SHADOW)

        # 4. Eyes at y=12 (crisp, beautiful contrast, perfectly symmetric)
        # Left eye: white at 12, dark pupil at 13, shadow at 14
        put_px(f, 11, 12 + bob, SKIN_BASE)
        put_px(f, 12, 12 + bob, EYE_WHITE_COL)
        put_px(f, 13, 12 + bob, PUPIL)
        put_px(f, 14, 12 + bob, SKIN_SHADOW)

        # Center nose bridge
        put_px(f, 15, 12 + bob, SKIN_BASE)
        put_px(f, 16, 12 + bob, SKIN_SHADOW)

        # Right eye: shadow at 18, dark pupil at 19, white at 20
        put_px(f, 17, 12 + bob, SKIN_BASE)
        put_px(f, 18, 12 + bob, SKIN_SHADOW)
        put_px(f, 19, 12 + bob, PUPIL)
        put_px(f, 20, 12 + bob, EYE_WHITE_COL)
        put_px(f, 21, 12 + bob, SKIN_BASE)

        # 5. Nose & upper lip / cheeks at y=13
        for x in range(11, 21):
            put_px(f, x, 13 + bob, SKIN_BASE)
        put_px(f, 15, 13 + bob, SKIN_HL)
        put_px(f, 16, 13 + bob, SKIN_SHADOW)

        # 6. Silver artisan mustache at y=14
        put_px(f, 12, 14 + bob, SILVER_DARK)
        put_px(f, 13, 14 + bob, SILVER_MID)
        put_px(f, 14, 14 + bob, SILVER_HL)
        put_px(f, 15, 14 + bob, SILVER_MID)
        put_px(f, 16, 14 + bob, SILVER_MID)
        put_px(f, 17, 14 + bob, SILVER_HL)
        put_px(f, 18, 14 + bob, SILVER_MID)
        put_px(f, 19, 14 + bob, SILVER_DARK)

        # 7. Chin at y=15
        for x in range(13, 19):
            put_px(f, x, 15 + bob, SKIN_BASE)
        put_px(f, 15, 15 + bob, SKIN_SHADOW)
        put_px(f, 16, 15 + bob, SKIN_SHADOW)

    elif is_side:
        # Forehead at y=8
        put_px(f, 18, 8 + bob, SKIN_BASE)
        put_px(f, 19, 8 + bob, SKIN_BASE)

        # Eyebrow at y=9
        put_px(f, 18, 9 + bob, SILVER_DARK)
        put_px(f, 19, 9 + bob, SILVER_HL)
        put_px(f, 20, 9 + bob, SILVER_HL)

        # Eye upper at y=10
        put_px(f, 18, 10 + bob, SKIN_BASE)
        put_px(f, 19, 10 + bob, EYE_WHITE_COL)
        put_px(f, 20, 10 + bob, PUPIL)
        put_px(f, 21, 10 + bob, SKIN_SHADOW)

        # Eye lower at y=11
        put_px(f, 18, 11 + bob, SKIN_BASE)
        put_px(f, 19, 11 + bob, EYE_WHITE_SOFT)
        put_px(f, 20, 11 + bob, PUPIL_SOFT)
        put_px(f, 21, 11 + bob, SKIN_BASE)

        # Nose profile at y=12
        put_px(f, 18, 12 + bob, SKIN_BASE)
        put_px(f, 19, 12 + bob, SKIN_BASE)
        put_px(f, 20, 12 + bob, SKIN_BASE)
        put_px(f, 21, 12 + bob, SKIN_SHADOW)
        put_px(f, 22, 12 + bob, SKIN_BASE)

        # Mustache profile at y=13
        put_px(f, 19, 13 + bob, SILVER_DARK)
        put_px(f, 20, 13 + bob, SILVER_MID)
        put_px(f, 21, 13 + bob, SILVER_HL)
        put_px(f, 22, 13 + bob, SILVER_MID)

        # Chin at y=14
        put_px(f, 19, 14 + bob, SKIN_BASE)
        put_px(f, 20, 14 + bob, SKIN_BASE)
        put_px(f, 21, 14 + bob, SKIN_SHADOW)


def deco_mascarero(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    apply_saturnino_face(f, dr, bob)
    # Delantal de cuero de artesano sobre la camisa
    if not up:
        if not side:
            rect(f, 12, 19 + bob, 19, 32 + bob, RAMP_LEATHER_DARK.base)
            # Bolsillo porta-tenazas
            rect(f, 13, 26 + bob, 18, 30 + bob, RAMP_LEATHER_DARK.shadow)
            # Tenaza metálica en el bolsillo
            put_px(f, 14, 25 + bob, (190, 195, 205, 255))
            put_px(f, 15, 24 + bob, (190, 195, 205, 255))
            # Tirantes del delantal
            vline(f, 11, 18 + bob, 22 + bob, RAMP_LEATHER_DARK.dark)
            vline(f, 20, 18 + bob, 22 + bob, RAMP_LEATHER_DARK.dark)
        else:
            rect(f, 13, 19 + bob, 19, 32 + bob, RAMP_LEATHER_DARK.base)
    # Acción (3 o 7): sosteniendo una pequeña máscara roja de diablo
    if r in (3, 7):
        mx, my = 18, 24 + bob
        rect(f, mx, my, mx + 6, my + 6, (210, 40, 40, 255))
        put_px(f, mx + 1, my - 1, (240, 200, 60, 255)) # Cuerno
        put_px(f, mx + 5, my - 1, (240, 200, 60, 255)) # Cuerno


# ---------------------------------------------------------------- CASERA DEL API (Doña Tomasa)
def deco_casera_api(f, r, dr, c, bob):
    draw_pollera_and_legs(f, dr, c, bob, pollera_ramp=RAMP_POLLERA_VIOLET, skin_ramp=SKIN_WARM,
                          shoe_ramp=RAMP_SHOES_DARK, apron_ramp=RAMP_WHITE_SHIRT, sleeve_ramp=RAMP_BURGUNDY, lace_trim=True)
    apply_female_face_polish(f, dr, bob, SKIN_WARM, earring_col=(240, 210, 80, 255))
    draw_hat_fedora(f, dr, bob, RAMP_BROWN_HAT)
    # Delantal a cuadros blancos y rojos
    if dr not in UP and dr not in SIDE:
        for y in range(23 + bob, 31 + bob, 2):
            for x in range(12, 20, 2):
                put_px(f, x, y, (220, 60, 60, 200))
    # Acción: vaso de api morado con pastel
    if r in (3, 7):
        vx, vy = 19, 24 + bob
        # Vaso de api caliente
        rect(f, vx, vy, vx + 3, vy + 4, (110, 20, 60, 255))
        put_px(f, vx + 1, vy - 1, (220, 220, 230, 180)) # Humito


# ---------------------------------------------------------------- BARISTA (Matea)
def deco_barista(f, r, dr, c, bob):
    apply_female_face_polish(f, dr, bob, SKIN_DEFAULT, earring_col=(90, 190, 170, 255))
    side = dr in SIDE
    up = dr in UP
    # Pelo negro recogido en moño alto con pin turquesa
    if not up:
        put_px(f, 15, 3 + bob, (80, 190, 180, 255)) # Pin andino
    # Mandil de barista café oscuro con pechera
    if not up:
        if not side:
            rect(f, 12, 19 + bob, 19, 31 + bob, RAMP_BARISTA_APRON.base)
            # Bolsillo frontal y logo de café
            rect(f, 13, 26 + bob, 18, 30 + bob, RAMP_BARISTA_APRON.shadow)
            put_px(f, 15, 27 + bob, (210, 165, 40, 255)) # Granito dorado
            # Tirantes cruzados
            vline(f, 11, 18 + bob, 22 + bob, RAMP_BARISTA_APRON.dark)
            vline(f, 20, 18 + bob, 22 + bob, RAMP_BARISTA_APRON.dark)
        else:
            rect(f, 13, 19 + bob, 18, 31 + bob, RAMP_BARISTA_APRON.base)
    # Acción: Taza humeante en la mano
    if r in (3, 7):
        tx, ty = 19, 24 + bob
        rect(f, tx, ty, tx + 3, ty + 3, (245, 245, 245, 255))
        put_px(f, tx + 1, ty - 1, (200, 200, 210, 180))


# ---------------------------------------------------------------- TURISTA MOCHILERO (Gareth / Mateo)
def deco_mochilero(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    # Chullo andino con orejeras y pompón
    if not side:
        # Corona del chullo
        rect(f, 10, 3 + bob, 21, 8 + bob, (210, 50, 50, 255))
        hline(f, 11, 20, 5 + bob, (240, 200, 50, 255)) # Guarda andina
        # Pompón arriba
        rect(f, 15, 1 + bob, 16, 2 + bob, (245, 245, 245, 255))
        # Orejeras colgantes
        vline(f, 10, 8 + bob, 12 + bob, (210, 50, 50, 255))
        vline(f, 21, 8 + bob, 12 + bob, (210, 50, 50, 255))
    else:
        rect(f, 10, 3 + bob, 20, 8 + bob, (210, 50, 50, 255))
        hline(f, 11, 19, 5 + bob, (240, 200, 50, 255))
        rect(f, 14, 1 + bob, 15, 2 + bob, (245, 245, 245, 255))
        vline(f, 14, 8 + bob, 12 + bob, (210, 50, 50, 255))

    # Mochila de trekking gigante (Osprey) a la espalda
    pack_col = (40, 110, 160, 255) # Azul montaña
    pack_hl = (60, 145, 200, 255)
    pack_dark = (25, 75, 110, 255)
    if up:
        # Vista de espaldas: mochila enorme que cubre casi todo el torso
        rect(f, 9, 15 + bob, 22, 31 + bob, pack_col)
        frame(f, 9, 15 + bob, 22, 31 + bob, pack_dark)
        hline(f, 10, 21, 16 + bob, pack_hl)
        # Correas y esterilla enrollada arriba
        rect(f, 10, 12 + bob, 21, 14 + bob, (230, 130, 40, 255)) # Esterilla naranja
    elif side:
        # De perfil: bulto saliente a la espalda
        rect(f, 6, 17 + bob, 11, 31 + bob, pack_col)
        frame(f, 6, 17 + bob, 11, 31 + bob, pack_dark)
        rect(f, 7, 14 + bob, 11, 16 + bob, (230, 130, 40, 255))
    else:
        # De frente: tirantes acolchados gruesos
        vline(f, 10, 17 + bob, 28 + bob, pack_col)
        vline(f, 21, 17 + bob, 28 + bob, pack_col)
        hline(f, 11, 20, 23 + bob, (20, 20, 25, 255)) # Broche de pecho


# ---------------------------------------------------------------- TURISTA FOTÓGRAFO (Sébastien)
def deco_fotografo(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    # Boina francesa oscura
    if not side:
        rect(f, 9, 3 + bob, 22, 6 + bob, (40, 42, 50, 255))
        rect(f, 11, 2 + bob, 20, 3 + bob, (55, 58, 68, 255))
        put_px(f, 15, 1 + bob, (30, 32, 40, 255))
    else:
        rect(f, 9, 3 + bob, 21, 6 + bob, (40, 42, 50, 255))
        rect(f, 10, 2 + bob, 19, 3 + bob, (55, 58, 68, 255))

    # Bufanda gruesa mostaza al cuello
    sc = RAMP_YELLOW_MUSTARD.base
    if not up:
        if not side:
            rect(f, 12, 16 + bob, 19, 18 + bob, sc)
            # Extremo que cuelga
            rect(f, 13, 19 + bob, 15, 24 + bob, sc)
        else:
            rect(f, 14, 16 + bob, 19, 18 + bob, sc)
            rect(f, 15, 19 + bob, 17, 23 + bob, sc)

    # Cámara réflex colgada al pecho
    if not up and not side:
        cx, cy = 17, 22 + bob
        rect(f, cx - 3, cy, cx + 3, cy + 3, (25, 25, 30, 255)) # Cuerpo cámara
        rect(f, cx - 1, cy + 1, cx + 1, cy + 2, (180, 200, 220, 255)) # Lente
        # Correa que va al cuello
        put_px(f, cx - 3, cy - 1, (40, 40, 45, 255))
        put_px(f, cx + 3, cy - 1, (40, 40, 45, 255))

    # Acción: sosteniendo trípode plegado
    if r in (3, 7):
        vline(f, 21, 20 + bob, 36 + bob, (180, 185, 195, 255)) # Aluminio trípode


# ---------------------------------------------------------------- TURISTA VIAJERO (Takashi / Valerie)
def deco_viajero(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    # Gorro de lana discreto gris
    if not side:
        rect(f, 10, 3 + bob, 21, 7 + bob, RAMP_SCHOOL_GRAY.base)
        hline(f, 10, 21, 7 + bob, RAMP_SCHOOL_GRAY.hl)
    else:
        rect(f, 10, 3 + bob, 20, 7 + bob, RAMP_SCHOOL_GRAY.base)

    # Bolso cruzado de aguayo tradicional
    if not up:
        if not side:
            # Correa en diagonal
            for i in range(10):
                put_px(f, 10 + i, 17 + i + bob, (210, 60, 50, 255))
            # Bolso en la cadera derecha
            rect(f, 20, 26 + bob, 24, 32 + bob, (210, 60, 50, 255))
            hline(f, 20, 24, 28 + bob, (240, 200, 40, 255)) # Franja amarilla
            hline(f, 20, 24, 30 + bob, (40, 180, 150, 255)) # Franja verde
        else:
            rect(f, 8, 26 + bob, 12, 32 + bob, (210, 60, 50, 255))


def main():
    print("=== Generando Spritesheets de Nuevos NPCs para Calle Linares ===")
    sam = load_samuel_sheet()

    npcs = [
        ("mascarero", SKIN_ELDER, RAMP_HAIR_WHITE, RAMP_OCHRE_TRIM, RAMP_DARK_PANTS, RAMP_SHOES_DARK, deco_mascarero),
        ("casera_api", SKIN_WARM, RAMP_HAIR_BLACK, RAMP_BURGUNDY, RAMP_POLLERA_VIOLET, RAMP_SHOES_DARK, deco_casera_api),
        ("barista", SKIN_DEFAULT, RAMP_HAIR_BLACK, RAMP_WHITE_SHIRT, RAMP_SLATE_DENIM, RAMP_SHOES_DARK, deco_barista),
        ("turista_mochilero", SKIN_PALE, RAMP_HAIR_DARK_BROWN, RAMP_RED_HOODIE, RAMP_KHAKI, RAMP_SHOES_BROWN, deco_mochilero),
        ("turista_fotografo", SKIN_PALE, RAMP_HAIR_DARK_BROWN, RAMP_CHARCOAL, RAMP_SLATE_PANTS, RAMP_SHOES_DARK, deco_fotografo),
        ("turista_viajero", SKIN_DEFAULT, RAMP_HAIR_BLACK, RAMP_NAVY, RAMP_DARK_PANTS, RAMP_SHOES_DARK, deco_viajero),
    ]

    for name, skin, hair, torso, pants, shoes, deco in npcs:
        print(f"- Generando {name}...")
        sheet = build(sam, skin=skin, hair=hair, torso=torso, pants=pants, shoes=shoes, decorate=deco)
        save_character(name, sheet, export_idle=True)

    print("=== Todos los NPCs generados con éxito ===")


if __name__ == "__main__":
    main()
