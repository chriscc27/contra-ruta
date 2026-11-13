"""Generador de spritesheets para el grupo folklórico andino 'Los Masis' (Contra-Ruta).

Genera 5 músicos folklóricos andinos en cuadrícula 4x8 (32x48 por celda):
1. musico_zampona_32x48.png: Toca la zampoña / siku (doble fila de cañas), balanceándose.
2. musico_quena_32x48.png: Toca la quena andina, digitando notas y ladeando la cabeza.
3. musico_charango_32x48.png: Toca el charango con rasgueo rápido y canta el coro.
4. musico_guitarra_32x48.png: Toca guitarra criolla acústica y canta la primera voz.
5. musico_bombo_32x48.png: Toca el bombo legüero con mazo al ritmo del huayño y la cueca.

Y el prop del estuche abierto para propinas:
- assets/sprites/props/linares/estuche_musica.png
"""
import os
import sys
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (
    W, H, SHEET_W, SHEET_H, OUTLINE, OUTLINE_SOFT, Ramp,
    SKIN_DEFAULT, SKIN_WARM, RAMP_HAIR_BLACK, RAMP_DARK_PANTS, RAMP_SHOES_DARK,
    RAMP_PONCHO_RED, RAMP_OCHRE_TRIM, RAMP_CHARCOAL, RAMP_WOOD,
    load_samuel_sheet, recolor_from_samuel, enforce_outline, get_frame_bob,
    put_px, hline, vline, rect,
)
from unify_all_npcs import iter_cells, save_character

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHAR_DIR = os.path.join(ROOT, "assets", "sprites", "characters")
PROPS_DIR = os.path.join(ROOT, "assets", "sprites", "props", "linares")
os.makedirs(CHAR_DIR, exist_ok=True)
os.makedirs(PROPS_DIR, exist_ok=True)

# Paleta del Poncho Tradicional Tarabuco / Andino (como Los Masis en la foto)
BURGUNDY_BASE = (118, 28, 38, 255)
BURGUNDY_HL = (146, 38, 48, 255)
BURGUNDY_SHADOW = (84, 18, 26, 255)
STRIPE_BLACK = (22, 18, 24, 255)
STRIPE_OCHRE = (212, 150, 48, 255)
STRIPE_ORANGE = (228, 96, 36, 255)
BAMBOO_BASE = (224, 196, 138, 255)
BAMBOO_HL = (244, 222, 172, 255)
BAMBOO_DARK = (160, 126, 74, 255)
STRING_SILVER = (235, 240, 248, 255)

SIDE = (2, 3, 6, 7)
UP = (1, 5)


def front_idle(sam, c):
    src = sam.crop((c * W, 4 * H, (c + 1) * W, 5 * H))
    return src, get_frame_bob(src)


def draw_andean_poncho(f, dr, bob, step_frame=0):
    """Dibuja el poncho andino tradicional de lana con franjas sobre el torso."""
    up = dr in UP
    side = dr in SIDE
    sway = 1 if step_frame in (1, 2) else 0

    if not up and not side:
        # Poncho frontal caído en campana sobre los hombros (Y=18..32)
        top_y = 18 + bob
        bot_y = 32 + bob

        # Capa base del poncho
        for y in range(top_y, bot_y + 1):
            width_half = 6 + (y - top_y) // 3
            rect(f, 16 - width_half, y, 16 + width_half, y, BURGUNDY_BASE)
            # Sombras y luces en pliegues
            put_px(f, 16 - width_half, y, BURGUNDY_SHADOW)
            put_px(f, 16 + width_half, y, BURGUNDY_SHADOW)

        # Franjas horizontales tejidas (aguayo / tarabuco)
        for fy in (top_y + 3, top_y + 7, top_y + 11):
            if fy <= bot_y:
                hline(f, 10, 22, fy, STRIPE_BLACK)
                hline(f, 11, 21, fy + 1, STRIPE_OCHRE)
                put_px(f, 16, fy + 1, STRIPE_ORANGE)

        # Cuello en V negro
        rect(f, 14, top_y, 17, top_y + 2, (18, 16, 20, 255))

        # Flecos en el borde inferior
        for fx in range(9, 24, 2):
            put_px(f, fx, bot_y + 1, STRIPE_OCHRE if fx % 4 == 1 else BURGUNDY_HL)
    elif side:
        # Poncho visto de perfil
        top_y = 18 + bob
        bot_y = 31 + bob
        rect(f, 11, top_y, 21, bot_y, BURGUNDY_BASE)
        hline(f, 12, 20, top_y + 5, STRIPE_BLACK)
        hline(f, 12, 20, top_y + 6, STRIPE_OCHRE)
        hline(f, 11, 21, top_y + 10, STRIPE_BLACK)
    else:
        # Poncho visto de espaldas
        top_y = 18 + bob
        bot_y = 32 + bob
        rect(f, 10, top_y, 22, bot_y, BURGUNDY_BASE)
        for fy in (top_y + 4, top_y + 8, top_y + 12):
            if fy <= bot_y:
                hline(f, 10, 22, fy, STRIPE_BLACK)
                hline(f, 11, 21, fy + 1, STRIPE_OCHRE)


def build_musician(sam, decorate_fn):
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        draw_row = r
        if r in (3, 7):
            src, bob = front_idle(sam, c)
            draw_row = 4
        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_PONCHO_RED,
            pants_ramp=RAMP_DARK_PANTS,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        draw_andean_poncho(f, draw_row, bob, step_frame=c)
        decorate_fn(f, r, draw_row, c, bob)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


# ------------------------------------------------------------------------------
# 1. ZAMPOÑA / SIKU
# ------------------------------------------------------------------------------
def deco_zampona(f, r, dr, c, bob):
    if dr in UP or dr in SIDE:
        return
    # Balanceo suave al tocar
    tilt = -1 if c == 1 else (1 if c == 2 else 0)
    zx = 12 + tilt
    zy = 15 + bob
    # 7 cañas de zampoña de longitud decreciente
    lengths = [10, 9, 8, 7, 6, 5, 4]
    for i, length in enumerate(lengths):
        cx = zx + i
        for y in range(zy, zy + length):
            col = BAMBOO_HL if i % 2 == 0 else BAMBOO_BASE
            if y == zy:
                col = BAMBOO_DARK
            put_px(f, cx, y, col)
        put_px(f, cx, zy + length, OUTLINE)

    # Cinta roja tejida que ata las cañas
    hline(f, zx, zx + len(lengths) - 1, zy + 3, (220, 40, 50, 255))

    # Manos sosteniendo la zampoña a la altura de la boca
    rect(f, zx - 2, zy + 4, zx - 1, zy + 7, SKIN_WARM[2])
    rect(f, zx + len(lengths), zy + 4, zx + len(lengths) + 1, zy + 7, SKIN_WARM[2])


# ------------------------------------------------------------------------------
# 2. QUENA
# ------------------------------------------------------------------------------
def deco_quena(f, r, dr, c, bob):
    if dr in UP or dr in SIDE:
        return
    qy = 15 + bob
    qx = 15
    # Tubo de quena diagonal desde la boca hacia abajo a la derecha
    for step in range(12):
        x = qx + (step // 3)
        y = qy + step
        put_px(f, x, y, BAMBOO_BASE)
        put_px(f, x + 1, y, BAMBOO_HL)
        # Orificios tonales
        if step in (4, 7, 10):
            put_px(f, x, y, (40, 30, 20, 255))
    # Boquilla
    put_px(f, qx, qy, BAMBOO_DARK)
    # Manos digitando la quena
    finger_lift = 1 if c in (1, 3) else 0
    # Mano izquierda arriba
    rect(f, qx - 2, qy + 3 - finger_lift, qx - 1, qy + 5 - finger_lift, SKIN_WARM[2])
    # Mano derecha abajo
    rect(f, qx + 2, qy + 8, qx + 4, qy + 10, SKIN_WARM[2])


# ------------------------------------------------------------------------------
# 3. CHARANGO
# ------------------------------------------------------------------------------
def deco_charango(f, r, dr, c, bob):
    if dr in UP or dr in SIDE:
        return
    cy = 21 + bob
    cx = 12
    # Caja de resonancia ovalada pequeña (caja de armadillo / madera)
    rect(f, cx, cy, cx + 5, cy + 6, RAMP_WOOD.base)
    rect(f, cx + 1, cy + 1, cx + 4, cy + 5, RAMP_WOOD.hl)
    # Boca del charango
    rect(f, cx + 2, cy + 2, cx + 3, cy + 3, (28, 20, 16, 255))
    # Mástil inclinado hacia arriba a la derecha
    for i in range(7):
        put_px(f, cx + 4 + i, cy - i, RAMP_WOOD.base)
        put_px(f, cx + 4 + i, cy - i - 1, STRING_SILVER)
    # Clavijero
    rect(f, cx + 10, cy - 8, cx + 12, cy - 6, RAMP_WOOD.dark)

    # Mano izquierda en el mástil
    rect(f, cx + 7, cy - 5, cx + 8, cy - 3, SKIN_WARM[2])

    # Mano derecha rasgueando sobre las cuerdas (animación de rasgueo vivo)
    strum_offset = 2 if c % 2 == 1 else 0
    rect(f, cx + 1, cy + 1 + strum_offset, cx + 3, cy + 3 + strum_offset, SKIN_WARM[1])


# ------------------------------------------------------------------------------
# 4. GUITARRA CRIOLLA
# ------------------------------------------------------------------------------
def deco_guitarra(f, r, dr, c, bob):
    if dr in UP or dr in SIDE:
        return
    gy = 22 + bob
    gx = 10
    # Cuerpo en forma de 8 de la guitarra acústica
    rect(f, gx, gy + 3, gx + 7, gy + 8, RAMP_WOOD.base)
    rect(f, gx + 1, gy, gx + 6, gy + 3, RAMP_WOOD.base)
    rect(f, gx + 2, gy + 1, gx + 5, gy + 7, RAMP_WOOD.hl)
    # Boca con roseta
    rect(f, gx + 3, gy + 2, gx + 4, gy + 3, (24, 18, 14, 255))
    # Mástil
    for i in range(8):
        put_px(f, gx + 6 + i, gy - i, RAMP_WOOD.base)
        put_px(f, gx + 6 + i, gy - i - 1, STRING_SILVER)
    # Clavijero
    rect(f, gx + 13, gy - 9, gx + 15, gy - 7, RAMP_WOOD.dark)

    # Manos tocando
    rect(f, gx + 10, gy - 6, gx + 11, gy - 4, SKIN_WARM[2])
    rect(f, gx + 2, gy + 2, gx + 4, gy + 4, SKIN_WARM[1])

    # Animación de boca cantando en coro
    if c in (1, 3):
        put_px(f, 16, 14 + bob, (30, 20, 22, 255))


# ------------------------------------------------------------------------------
# 5. BOMBO LEGÜERO
# ------------------------------------------------------------------------------
def deco_bombo(f, r, dr, c, bob):
    if dr in UP or dr in SIDE:
        return
    by = 22 + bob
    bx = 12
    # Cuerpo cilíndrico de madera
    rect(f, bx, by + 2, bx + 9, by + 10, RAMP_WOOD.base)
    # Parche de cuero blanco/oveja en el frente
    rect(f, bx + 1, by, bx + 8, by + 3, (240, 236, 224, 255))
    # Aros de madera y tientos de cuero en zigzag
    hline(f, bx, bx + 9, by, RAMP_WOOD.dark)
    hline(f, bx, bx + 9, by + 10, RAMP_WOOD.dark)
    for tx in (bx + 2, bx + 5, bx + 8):
        put_px(f, tx, by + 5, (180, 130, 60, 255))

    # Mazo y brazo tocando
    hit = c in (1, 2)
    mazo_y = by + 1 if hit else by - 4
    put_px(f, bx + 4, mazo_y, (240, 240, 240, 255))  # Cabeza del mazo
    put_px(f, bx + 5, mazo_y + 1, (130, 90, 50, 255))  # Palo
    put_px(f, bx + 6, mazo_y + 2, SKIN_WARM[2])  # Mano derecha


def make_estuche_charango():
    """Crea el estuche abierto de charango con monedas de propina (32x16)."""
    img = Image.new("RGBA", (32, 16), (0, 0, 0, 0))
    # Estuche de cuero negro abierto
    rect(img, 2, 4, 29, 13, (30, 28, 34, 255))
    # Forro interior de terciopelo borravino
    rect(img, 4, 6, 27, 12, (120, 24, 38, 255))
    # Silueta donde descansa el charango
    rect(img, 7, 7, 13, 11, (80, 16, 26, 255))
    # Monedas brillantes de Bs. tiradas adentro
    put_px(img, 17, 8, (255, 220, 80, 255))
    put_px(img, 18, 9, (255, 240, 140, 255))
    put_px(img, 21, 8, (220, 225, 235, 255))
    put_px(img, 22, 10, (255, 210, 70, 255))
    put_px(img, 24, 9, (220, 225, 235, 255))
    # Letrerito 'LOS MASIS'
    rect(img, 10, 1, 22, 4, (240, 235, 220, 255))
    hline(img, 11, 21, 2, (180, 20, 30, 255))
    hline(img, 12, 20, 3, (20, 20, 20, 255))
    enforce_outline(img)
    return img


def main():
    print("=== Generando Spritesheets de Grupo Folklórico Andino ===")
    sam = load_samuel_sheet()

    print("- Músico Zampoña...")
    save_character("musico_zampona", build_musician(sam, deco_zampona), export_idle=False)

    print("- Músico Quena...")
    save_character("musico_quena", build_musician(sam, deco_quena), export_idle=False)

    print("- Músico Charango...")
    save_character("musico_charango", build_musician(sam, deco_charango), export_idle=False)

    print("- Músico Guitarra...")
    save_character("musico_guitarra", build_musician(sam, deco_guitarra), export_idle=False)

    print("- Músico Bombo...")
    save_character("musico_bombo", build_musician(sam, deco_bombo), export_idle=False)

    print("- Estuche de música con monedas...")
    estuche = make_estuche_charango()
    estuche_path = os.path.join(PROPS_DIR, "estuche_musica.png")
    estuche.save(estuche_path)
    print("Guardado:", estuche_path)

    print("=== Generación completada con éxito ===")


if __name__ == "__main__":
    main()
