"""Masterpiece Yatiri (Sabio Andino) for Contra-Ruta.
Crafts an authentic, beautifully shaded 32x48 pixel art character sheet:
- Expressive, dignified Andean elder face with deep warm eyes and silver mustache.
- Naturally draped woven poncho with authentic aguayo pallay motifs.
- Masterful cross-legged coca-reading pose (Row 7) with woven tari, coca leaves, and sahumerio.
- Dignified, weighted elder walk cycle.
"""
from __future__ import annotations
import os
import sys
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (
    W, H, SHEET_W, SHEET_H, OUTLINE, OUTLINE_SOFT,
    Ramp,
    load_samuel_sheet, get_frame_bob, enforce_outline,
    put_px, hline, vline, rect,
    draw_hat_fedora,
)
from unify_all_npcs import iter_cells, save_character

CHAR_DIR = "assets/sprites/characters"

# --- PALETA ANDINA TRADICIONAL ---
OUT = OUTLINE
OUT_S = OUTLINE_SOFT

# Piel sabia / anciano andino
SKIN_HL = (202, 138, 92, 255)
SKIN_BASE = (168, 104, 64, 255)
SKIN_SHADOW = (132, 74, 44, 255)
SKIN_DARK = (96, 48, 28, 255)

# Ojos humanos y dignos (cálidos, sin blancos estridentes)
EYE_DARK = (28, 18, 14, 255)
EYE_CREASE = (90, 48, 28, 255)
EYE_LID = (186, 122, 78, 255)

# Cabello y bigote canoso plateado
HAIR_HL = (226, 228, 234, 255)
HAIR_BASE = (178, 182, 190, 255)
HAIR_SHADOW = (126, 130, 138, 255)

# Sombrero de paño negro (Borsalino / fieltro)
HAT_RAMP = Ramp((72, 70, 74, 255), (48, 46, 50, 255), (32, 30, 34, 255), (18, 16, 20, 255))
HAT_BAND_RED = (168, 38, 34, 255)

# Poncho andino tradicional (vino, terracota, oro y aguayo)
PONCHO_HL = (182, 54, 46, 255)
PONCHO_BASE = (146, 36, 32, 255)
PONCHO_SHADOW = (106, 24, 24, 255)
PONCHO_DARK = (74, 16, 18, 255)

PALLAY_GOLD_HL = (248, 202, 86, 255)
PALLAY_GOLD = (218, 164, 48, 255)
PALLAY_GOLD_S = (164, 118, 32, 255)

PALLAY_TEAL = (36, 112, 98, 255)
PALLAY_TEAL_HL = (56, 148, 130, 255)

# Pantalón y calzado
PANTS_BASE = (52, 54, 60, 255)
PANTS_HL = (74, 76, 84, 255)
PANTS_SHADOW = (32, 34, 38, 255)

SHOE_BASE = (88, 56, 38, 255)
SHOE_HL = (118, 78, 54, 255)
SHOE_SHADOW = (56, 34, 22, 255)

SIDE = (2, 6)
UP = (1, 5)


def draw_yatiri_hat(img: Image.Image, row: int, bob: int) -> None:
    """Sombrero Borsalino tradicional de paño negro con cinta ceremonial roja."""
    y0 = max(0, 1 + bob)
    is_side = row in SIDE
    ramp = HAT_RAMP
    band_col = HAT_BAND_RED
    if not is_side:
        # Sombrero frontal Borsalino
        hline(img, 12, 20, y0, OUT)
        hline(img, 11, 21, y0 + 1, ramp.hl)
        put_px(img, 15, y0 + 1, ramp.shadow)
        put_px(img, 16, y0 + 1, ramp.shadow)
        put_px(img, 10, y0 + 1, OUT)
        put_px(img, 22, y0 + 1, OUT)
        hline(img, 11, 21, y0 + 2, ramp.base)
        hline(img, 12, 16, y0 + 2, ramp.hl)
        put_px(img, 10, y0 + 2, OUT)
        put_px(img, 22, y0 + 2, OUT)
        hline(img, 11, 21, y0 + 3, ramp.base)
        put_px(img, 10, y0 + 3, OUT)
        put_px(img, 22, y0 + 3, OUT)
        # Cinta roja ceremonial
        hline(img, 10, 22, y0 + 4, band_col)
        put_px(img, 9, y0 + 4, OUT)
        put_px(img, 23, y0 + 4, OUT)
        # Ala ancha curvada
        hline(img, 7, 25, y0 + 5, ramp.shadow)
        hline(img, 9, 22, y0 + 5, ramp.base)
        put_px(img, 6, y0 + 5, OUT)
        put_px(img, 26, y0 + 5, OUT)
        hline(img, 7, 25, y0 + 6, OUT)
    else:
        # Sombrero de perfil con ala estilizada y copa hendida
        hline(img, 12, 19, y0, OUT)
        hline(img, 11, 20, y0 + 1, ramp.hl)
        put_px(img, 10, y0 + 1, OUT)
        put_px(img, 21, y0 + 1, OUT)
        hline(img, 11, 20, y0 + 2, ramp.base)
        put_px(img, 10, y0 + 2, OUT)
        put_px(img, 21, y0 + 2, OUT)
        hline(img, 11, 20, y0 + 3, ramp.base)
        put_px(img, 10, y0 + 3, OUT)
        put_px(img, 21, y0 + 3, OUT)
        # Cinta roja
        hline(img, 10, 21, y0 + 4, band_col)
        put_px(img, 9, y0 + 4, OUT)
        put_px(img, 22, y0 + 4, OUT)
        # Ala de perfil
        hline(img, 8, 23, y0 + 5, ramp.base)
        put_px(img, 7, y0 + 5, OUT)
        put_px(img, 24, y0 + 5, OUT)
        hline(img, 8, 23, y0 + 6, OUT)


def draw_face(f: Image.Image, row: int, bob: int) -> None:
    side = row in SIDE
    up = row in UP
    y0 = bob

    if up:
        # Pelo canoso posterior
        rect(f, 11, 8 + y0, 20, 14 + y0, HAIR_BASE)
        hline(f, 12, 19, 9 + y0, HAIR_HL)
        hline(f, 11, 20, 14 + y0, HAIR_SHADOW)
        vline(f, 10, 8 + y0, 14 + y0, OUT)
        vline(f, 21, 8 + y0, 14 + y0, OUT)
        return

    y = 11 + y0
    if not side:
        # Base rostro frontal
        rect(f, 10, y - 3, 21, y + 4, SKIN_BASE)
        hline(f, 10, 21, y - 3, SKIN_SHADOW) # Sombra ala sombrero

        # Cejas plateadas
        hline(f, 11, 14, y - 2, HAIR_BASE)
        put_px(f, 12, y - 2, HAIR_HL)
        hline(f, 17, 20, y - 2, HAIR_BASE)
        put_px(f, 19, y - 2, HAIR_HL)

        # Ojos andinos: mirada sabia, profunda y perfectamente simétrica
        # Ojo izquierdo (x=12..13)
        put_px(f, 11, y - 1, EYE_CREASE)
        put_px(f, 12, y - 1, EYE_LID)
        put_px(f, 13, y - 1, EYE_DARK)
        put_px(f, 12, y, EYE_DARK)
        put_px(f, 13, y, EYE_CREASE)

        # Ojo derecho (x=18..19)
        put_px(f, 18, y - 1, EYE_DARK)
        put_px(f, 19, y - 1, EYE_LID)
        put_px(f, 20, y - 1, EYE_CREASE)
        put_px(f, 18, y, EYE_CREASE)
        put_px(f, 19, y, EYE_DARK)

        # Nariz andina aguileña
        put_px(f, 15, y - 1, SKIN_HL)
        put_px(f, 16, y - 1, SKIN_BASE)
        put_px(f, 15, y, SKIN_HL)
        put_px(f, 16, y, SKIN_BASE)
        put_px(f, 14, y + 1, SKIN_SHADOW)
        put_px(f, 15, y + 1, SKIN_BASE)
        put_px(f, 16, y + 1, SKIN_BASE)
        put_px(f, 17, y + 1, SKIN_SHADOW)

        # Bigote plateado pulcro
        hline(f, 13, 18, y + 2, HAIR_BASE)
        put_px(f, 14, y + 2, HAIR_HL)
        put_px(f, 17, y + 2, HAIR_HL)
        put_px(f, 12, y + 3, HAIR_SHADOW)
        put_px(f, 19, y + 3, HAIR_SHADOW)

        # Mentón
        hline(f, 14, 17, y + 4, SKIN_SHADOW)
    else:
        # Rostro de perfil andino digno (Rows 2, 6)
        # Cabeza orgánica y redondeada (x=11..20, y-3..y+4)
        rect(f, 12, y - 3, 19, y + 4, SKIN_BASE)
        hline(f, 12, 19, y - 3, SKIN_SHADOW)

        # Cabello canoso posterior y patilla plateada
        rect(f, 10, y - 2, 12, y + 2, HAIR_BASE)
        put_px(f, 11, y - 1, HAIR_HL)
        put_px(f, 10, y + 3, HAIR_SHADOW)

        # Ceja plateada
        hline(f, 16, 19, y - 2, HAIR_BASE)
        put_px(f, 18, y - 2, HAIR_HL)

        # Ojo de perfil sereno con párpado suave
        put_px(f, 16, y - 1, EYE_LID)
        put_px(f, 17, y - 1, EYE_DARK)
        put_px(f, 17, y, EYE_CREASE)

        # Nariz andina esculpida (curva natural integrada, sin píxel salido)
        put_px(f, 20, y - 1, SKIN_SHADOW)
        put_px(f, 20, y, SKIN_HL)
        put_px(f, 21, y, SKIN_BASE)
        put_px(f, 20, y + 1, SKIN_BASE)
        put_px(f, 19, y + 1, SKIN_SHADOW)

        # Bigote plateado pulcro
        hline(f, 17, 21, y + 2, HAIR_BASE)
        put_px(f, 19, y + 2, HAIR_HL)
        put_px(f, 18, y + 3, HAIR_SHADOW)

        # Labio y mentón firme
        put_px(f, 18, y + 3, SKIN_BASE)
        hline(f, 16, 19, y + 4, SKIN_SHADOW)


def draw_poncho_standing(f: Image.Image, row: int, bob: int) -> None:
    side = row in SIDE
    up = row in UP
    y0 = 17 + bob
    y1 = 33 + bob

    if not side:
        # Silueta orgánica de poncho acampanado
        for y in range(y0, y1 + 1):
            dy = y - y0
            if dy == 0:
                hw = 6
            elif dy < 4:
                hw = 8 + dy
            elif dy < 11:
                hw = 11
            else:
                hw = 10 - (dy - 11) // 3
            x1 = 16 - hw
            x2 = 16 + hw
            for x in range(x1, x2 + 1):
                if x == x1 or x == x2 or y == y1:
                    put_px(f, x, y, OUT)
                elif not up and dy <= 2 and 14 <= x <= 17:
                    # Cuello camisero blanco / túnica
                    put_px(f, x, y, (238, 236, 230, 255) if dy < 2 else OUT_S)
                elif dy in (4, 9, 13):
                    # Franja dorada de aguayo (pallay)
                    put_px(f, x, y, PALLAY_GOLD_HL if x % 3 == 0 else PALLAY_GOLD)
                elif dy in (5, 10):
                    # Franja turquesa
                    put_px(f, x, y, PALLAY_TEAL if (x + dy) % 2 == 0 else PALLAY_TEAL_HL)
                elif x < 12:
                    put_px(f, x, y, PONCHO_HL)
                elif x > 19:
                    put_px(f, x, y, PONCHO_SHADOW)
                else:
                    put_px(f, x, y, PONCHO_BASE)

        # Chuspa (bolsita de coca tejida cruzada)
        if not up:
            for i in range(12):
                sx = 20 - i
                sy = y0 + i
                put_px(f, sx, sy, PALLAY_GOLD)
                put_px(f, sx - 1, sy, PALLAY_TEAL)
            rect(f, 7, y0 + 10, 11, y0 + 15, PONCHO_BASE)
            frame_box(f, 6, y0 + 9, 12, y0 + 16, OUT)
            hline(f, 7, 11, y0 + 12, PALLAY_GOLD)
            put_px(f, 9, y0 + 16, PALLAY_GOLD_HL)
    else:
        # Poncho lateral
        for y in range(y0, y1 + 1):
            dy = y - y0
            x1 = max(8, 12 - dy // 2) if dy < 5 else 9
            x2 = min(23, 17 + dy // 3)
            for x in range(x1, x2 + 1):
                if x == x1 or x == x2 or y == y1:
                    put_px(f, x, y, OUT)
                elif dy in (4, 9, 13):
                    put_px(f, x, y, PALLAY_GOLD_HL if x % 2 == 0 else PALLAY_GOLD)
                elif dy in (5, 10):
                    put_px(f, x, y, PALLAY_TEAL)
                elif x >= 17:
                    put_px(f, x, y, PONCHO_HL)
                else:
                    put_px(f, x, y, PONCHO_SHADOW)


def frame_box(f: Image.Image, x1: int, y1: int, x2: int, y2: int, col: tuple) -> None:
    hline(f, x1, x2, y1, col)
    hline(f, x1, x2, y2, col)
    vline(f, x1, y1, y2, col)
    vline(f, x2, y1, y2, col)


def draw_legs_standing(f: Image.Image, row: int, bob: int, frame: int) -> None:
    side = row in SIDE
    up = row in UP
    if not side:
        # Vista frontal / trasera
        rect(f, 10, 34 + bob, 14, 43, PANTS_BASE)
        rect(f, 17, 34 + bob, 21, 43, PANTS_SHADOW)
        vline(f, 9, 34 + bob, 43, OUT)
        vline(f, 15, 34 + bob, 43, OUT)
        vline(f, 16, 34 + bob, 43, OUT)
        vline(f, 22, 34 + bob, 43, OUT)
        # Zapatos / abarcas
        rect(f, 9, 44, 14, 46, SHOE_BASE)
        hline(f, 9, 14, 46, OUT)
        rect(f, 17, 44, 22, 46, SHOE_SHADOW)
        hline(f, 17, 22, 46, OUT)
    else:
        # Paso lateral fluido y digno
        if frame == 0:
            rect(f, 15, 34 + bob, 19, 43, PANTS_BASE)
            rect(f, 15, 44, 21, 46, SHOE_BASE)
            rect(f, 9, 34 + bob, 13, 42, PANTS_SHADOW)
            rect(f, 9, 43, 13, 45, SHOE_SHADOW)
        elif frame == 2:
            rect(f, 9, 34 + bob, 13, 43, PANTS_BASE)
            rect(f, 8, 44, 14, 46, SHOE_BASE)
            rect(f, 16, 34 + bob, 20, 42, PANTS_SHADOW)
            rect(f, 16, 43, 21, 45, SHOE_SHADOW)
        else:
            rect(f, 12, 34 + bob, 17, 43, PANTS_BASE)
            rect(f, 12, 44, 18, 46, SHOE_BASE)


def render_yatiri_sheet(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))

    # --- FILAS 0 a 6: Movimiento y poses estándar ---
    for r, c, src, bob in iter_cells(sam):
        if r == 7:
            continue # Fila 7 se crea especialmente abajo (sentado leyendo coca)

        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        draw_legs_standing(f, r, bob, c)
        draw_poncho_standing(f, r, bob)
        draw_face(f, r, bob)
        draw_yatiri_hat(f, r, bob)

        # Fila 3: Rito sagrado de Ch'alla frontal (bendición a la Pachamama)
        if r == 3:
            # Manos sosteniendo el k'ero ritual andino en el pecho (frontal)
            k_y = 22 + bob
            # Vasija de greda cocida (k'ero)
            rect(f, 14, k_y, 18, k_y + 5, (168, 96, 54, 255))
            hline(f, 14, 18, k_y, PALLAY_GOLD)
            # Manos sabias sosteniendo el k'ero
            rect(f, 12, k_y + 1, 13, k_y + 4, SKIN_BASE)
            rect(f, 19, k_y + 1, 20, k_y + 4, SKIN_BASE)
            # Gotas de alcohol bendiciendo la tierra (ch'alla)
            if c in (1, 2):
                drop_y = k_y + 7 + c * 2
                put_px(f, 16, drop_y, (220, 240, 255, 255))
                put_px(f, 15, drop_y + 2, (160, 210, 255, 220))
                put_px(f, 17, drop_y + 3, (160, 210, 255, 180))

        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    # --- FILA 7: SABIO SENTADO EN AGUAYO LEYENDO LA COCA ---
    # La vista principal del juego en la Plaza San Francisco
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))

        # 1. Aguayo ceremonial extendido en el suelo de piedra (y=37..45, x=2..29)
        # Tejido tradicional paceño con pallay multicolor
        for y in range(38, 46):
            dy = y - 38
            for x in range(3, 29):
                if y == 45 or x == 3 or x == 28:
                    put_px(f, x, y, OUT)
                elif dy in (1, 5):
                    put_px(f, x, y, PALLAY_GOLD_HL if x % 3 == 0 else PALLAY_GOLD)
                elif dy == 3:
                    put_px(f, x, y, PALLAY_TEAL if x % 2 == 0 else PALLAY_TEAL_HL)
                elif dy in (2, 4):
                    put_px(f, x, y, (138, 32, 32, 255))
                else:
                    put_px(f, x, y, (168, 42, 38, 255))
        # Flecos laterales de lana
        for fy in (39, 41, 43):
            put_px(f, 2, fy, PALLAY_GOLD)
            put_px(f, 29, fy, PALLAY_GOLD)

        # 2. Piernas cruzadas con pliegues naturales (y=32..38)
        rect(f, 4, 33, 9, 37, PANTS_BASE)
        put_px(f, 5, 33, PANTS_HL); put_px(f, 6, 33, PANTS_HL)
        vline(f, 3, 33, 37, OUT)
        rect(f, 22, 33, 27, 37, PANTS_SHADOW)
        vline(f, 28, 33, 37, OUT)
        # Calzado de cuero asomando bajo el cruce
        rect(f, 5, 37, 8, 39, SHOE_BASE)
        rect(f, 23, 37, 26, 39, SHOE_SHADOW)

        # 3. Poncho caído en pliegues envolventes sobre el regazo (y=17..34)
        for y in range(17, 35):
            dy = y - 17
            if dy < 3:
                hw = 6 + dy
            elif dy < 8:
                hw = 9 + (dy - 3) // 2
            elif dy < 13:
                hw = 11 + (dy - 8) // 3
            else:
                hw = 12 # Extensión amplia sobre rodillas
            x1 = 16 - hw
            x2 = 16 + hw
            for x in range(x1, x2 + 1):
                if x == x1 or x == x2 or y == 34:
                    put_px(f, x, y, OUT)
                elif dy == 0 and 14 <= x <= 17:
                    put_px(f, x, y, (238, 236, 230, 255))
                elif dy in (3, 8, 12):
                    put_px(f, x, y, PALLAY_GOLD_HL if x % 3 == 0 else PALLAY_GOLD)
                elif dy in (4, 9):
                    put_px(f, x, y, PALLAY_TEAL if (x + dy) % 2 == 0 else PALLAY_TEAL_HL)
                elif x < 12:
                    put_px(f, x, y, PONCHO_HL)
                elif x > 19:
                    put_px(f, x, y, PONCHO_SHADOW)
                else:
                    put_px(f, x, y, PONCHO_BASE)

        # 4. Manos sabias sobre el regazo ordenando la coca
        rect(f, 10, 32, 13, 35, SKIN_BASE)
        put_px(f, 11, 32, SKIN_HL); put_px(f, 12, 32, SKIN_HL)
        vline(f, 9, 32, 35, OUT)
        rect(f, 18, 32, 21, 35, SKIN_BASE)
        put_px(f, 19, 32, SKIN_HL); put_px(f, 20, 32, SKIN_HL)
        vline(f, 22, 32, 35, OUT)

        # 5. Hojas sagradas de coca verdes sobre el aguayo
        put_px(f, 14, 38, (86, 172, 78, 255))
        put_px(f, 15, 38, (58, 142, 52, 255))
        put_px(f, 17, 39, (86, 172, 78, 255))
        put_px(f, 13, 40, (58, 142, 52, 255))
        put_px(f, 14, 40, (102, 192, 92, 255))
        put_px(f, 16, 41, (58, 142, 52, 255))
        put_px(f, 17, 41, (86, 172, 78, 255))
        put_px(f, 15, 42, (102, 192, 92, 255))
        put_px(f, 18, 43, (58, 142, 52, 255))

        # 6. Sahumerio humeante de greda andina (incensario con carbón y k'owa)
        rect(f, 24, 37, 27, 40, (148, 88, 54, 255))
        put_px(f, 24, 37, (178, 114, 72, 255))
        put_px(f, 27, 37, (112, 64, 38, 255))
        put_px(f, 25, 36, (255, 118, 38, 255)) # Brasa viva
        put_px(f, 26, 36, (255, 172, 52, 255))
        # Humo aromático ascendente
        smoke_x = 25 + (c % 2)
        smoke_y = 33 - c * 2
        put_px(f, smoke_x, smoke_y, (228, 230, 240, 220))
        put_px(f, smoke_x + 1, smoke_y - 1, (244, 246, 252, 170))

        # 7. Cabeza inclinada con sombrero contemplando la suerte en la coca
        draw_face(f, 4, 1) # Vista frontal con bob=1
        draw_hat_fedora(f, 4, 1, HAT_RAMP, band_col=HAT_BAND_RED)

        enforce_outline(f)
        sheet.paste(f, (c * W, 7 * H))

    return sheet


if __name__ == "__main__":
    sam = load_samuel_sheet()
    sheet = render_yatiri_sheet(sam)
    save_character("yatiri", sheet, export_idle=False)
    print("Masterpiece Yatiri regenerated and saved successfully!")
