"""Genera los sprites de Méndez sin saco (en camisa manchada) y el saco plegado con llavero sobre el mostrador.
"""
import os
import sys
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (
    W, H, SHEET_W, SHEET_H, OUTLINE, Ramp,
    SKIN_ELDER, RAMP_HAIR_GRAY, RAMP_BEIGE_SHIRT, RAMP_BURGUNDY,
    RAMP_NAVY, RAMP_SHOES_DARK,
    load_samuel_sheet, recolor_from_samuel, enforce_outline,
    put_px, hline, vline, rect,
)
from unify_all_npcs import iter_cells, save_character
from build_week_npcs import apply_contador_face

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

RAMP_METAL = Ramp((226, 230, 236, 255), (176, 182, 192, 255), (124, 130, 142, 255), (78, 82, 92, 255))
GOLD_TOOTH = (250, 206, 84, 255)
GOLD_GLINT = (255, 246, 196, 255)
COFFEE_DARK = (78, 42, 20, 255)
COFFEE_LIGHT = (112, 64, 32, 255)


def is_up(row: int) -> bool:
    return row in (1, 5)


def is_side(row: int) -> bool:
    return row in (2, 6)


def front_idle_cell(sam: Image.Image, c: int):
    bx = (c % 4) * W
    by = 4 * H
    return sam.crop((bx, by, bx + W, by + H)), 0


def build_contador_sin_saco(sam: Image.Image) -> Image.Image:
    """Méndez en camisa de vestir blanca/crema, corbata borgoña, pantalón azul marino y manga derecha manchada de café."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        if r in (3, 7):
            src, bob = front_idle_cell(sam, c)
            draw_row = 4
        else:
            draw_row = r

        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_ELDER,
            hair_ramp=RAMP_HAIR_GRAY,
            torso_ramp=RAMP_BEIGE_SHIRT,
            pants_ramp=RAMP_NAVY,
            shoe_ramp=RAMP_SHOES_DARK,
        )

        # Lentes y corbata borgoña completa
        if draw_row in (0, 4):
            # Corbata borgoña prominente sobre la camisa clara
            vline(f, 16, 18 + bob, 27 + bob, RAMP_BURGUNDY.hl)
            vline(f, 15, 19 + bob, 25 + bob, RAMP_BURGUNDY.base)
            put_px(f, 16, 28 + bob, RAMP_BURGUNDY.shadow)
            # Cuello de camisa
            put_px(f, 14, 18 + bob, RAMP_BEIGE_SHIRT.hl)
            put_px(f, 17, 18 + bob, RAMP_BEIGE_SHIRT.hl)
            # Mancha de café en el puño/manga derecha (x=21..24, y=25..29)
            rect(f, 21, 26 + bob, 23, 28 + bob, COFFEE_DARK)
            put_px(f, 22, 25 + bob, COFFEE_LIGHT)
            put_px(f, 24, 27 + bob, COFFEE_LIGHT)
        elif is_side(draw_row):
            put_px(f, 17, 18 + bob, RAMP_BURGUNDY.base)
            vline(f, 18, 19 + bob, 26 + bob, RAMP_BURGUNDY.hl)
            # Mancha de café en la manga
            rect(f, 18, 26 + bob, 20, 28 + bob, COFFEE_DARK)
        elif is_up(draw_row):
            # Espalda de la camisa clara con costura sutil
            vline(f, 16, 19 + bob, 28 + bob, RAMP_BEIGE_SHIRT.shadow)
            # Mancha en la manga trasera derecha
            rect(f, 22, 26 + bob, 24, 28 + bob, COFFEE_DARK)

        apply_contador_face(f, draw_row, bob)
        enforce_outline(f)
        bx = c * W
        by = r * H
        sheet.paste(f, (bx, by), f)

    return sheet


def build_saco_mostrador() -> Image.Image:
    """Saco de alpaca azul marino finamente doblado sobre el mostrador, con caída orgánica y llavero asomando."""
    sw, sh = 38, 20
    img = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))

    C_DARK_SHADOW = (18, 24, 38, 255)
    C_SHADOW = (28, 38, 58, 255)
    C_BASE = (42, 58, 86, 255)
    C_HL = (62, 82, 116, 255)
    C_LIGHT = (84, 108, 148, 255)
    C_LINING = (72, 28, 36, 255)
    C_LINING_HL = (108, 42, 54, 255)
    C_GOLD = (248, 200, 72, 255)
    C_GOLD_HL = (255, 242, 180, 255)
    C_GOLD_DARK = (180, 130, 30, 255)
    C_CONTACT_SHADOW = (30, 20, 15, 110)

    # Sombra de contacto en la madera del mostrador
    for x in range(3, 35):
        img.putpixel((x, 19), C_CONTACT_SHADOW)
    for x in range(5, 33):
        img.putpixel((x, 18), (30, 20, 15, 60))

    # Base orgánica del saco plegado (curvas suaves de tela)
    for y in range(4, 18):
        for x in range(4, 34):
            img.putpixel((x, y), C_BASE)

    # Redondeo de hombros y esquinas
    for p in [(4,4), (5,4), (32,4), (33,4), (4,5), (33,5), (4,17), (33,17)]:
        img.putpixel(p, (0,0,0,0))

    # Cuello doblado
    for y in range(2, 5):
        for x in range(12, 26):
            img.putpixel((x, y), C_SHADOW)
    for x in range(14, 24):
        img.putpixel((x, 1), C_SHADOW)

    # Forro interior visible en el cuello
    for x in range(17, 21):
        img.putpixel((x, 2), C_LINING)
        img.putpixel((x, 3), C_LINING_HL)

    # Solapa izquierda y derecha (lapels en V)
    for y in range(3, 11):
        img.putpixel((14 - (y-3)//2, y), C_LIGHT)
        img.putpixel((15 - (y-3)//2, y), C_HL)
    for y in range(5, 13):
        img.putpixel((16, y), C_DARK_SHADOW)

    # Manga izquierda plegada a lo largo del borde
    for y in range(6, 17):
        img.putpixel((4, y), C_SHADOW)
        img.putpixel((5, y), C_HL)
        img.putpixel((6, y), C_BASE)
    img.putpixel((5, 16), C_SHADOW)
    img.putpixel((6, 16), C_SHADOW)

    # Pliegues horizontales de la tela
    for x in range(8, 30):
        img.putpixel((x, 16), C_SHADOW)
        img.putpixel((x, 17), C_DARK_SHADOW)
    for x in range(10, 28):
        img.putpixel((x, 15), C_HL)

    # Pliegue suave central
    for x in range(18, 29):
        img.putpixel((x, 9), C_HL)
        img.putpixel((x, 10), C_SHADOW)

    # Manga derecha con sutil mancha de café
    for y in range(6, 16):
        img.putpixel((32, y), C_SHADOW)
        img.putpixel((31, y), C_BASE)
        img.putpixel((30, y), C_HL)
    img.putpixel((31, 13), (90, 48, 24, 255))
    img.putpixel((32, 13), (70, 36, 18, 255))
    img.putpixel((31, 14), (70, 36, 18, 255))

    # Bolsillo ojal del pecho
    for x in range(9, 15):
        img.putpixel((x, 7), C_DARK_SHADOW)
        img.putpixel((x, 8), C_HL)

    # Botones oscuros
    img.putpixel((18, 12), C_DARK_SHADOW)
    img.putpixel((18, 13), C_HL)

    # Llavero dorado asomando del bolsillo
    img.putpixel((11, 6), C_GOLD_HL)
    img.putpixel((12, 6), C_GOLD)
    img.putpixel((11, 7), C_GOLD_DARK)
    img.putpixel((12, 7), C_GOLD)
    img.putpixel((12, 8), C_GOLD)
    img.putpixel((12, 9), C_GOLD_HL)
    img.putpixel((13, 9), C_GOLD)
    img.putpixel((12, 10), C_GOLD_DARK)
    img.putpixel((13, 10), C_GOLD)

    # Borde exterior suave
    w, h = img.size
    pixels = img.load()
    outline_img = img.copy()
    for y in range(h):
        for x in range(w):
            if pixels[x, y][3] == 0:
                has_solid = False
                for dx, dy in [(-1,0),(1,0),(0,-1),(0,1)]:
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and pixels[nx, ny][3] > 150:
                        has_solid = True
                        break
                if has_solid:
                    outline_img.putpixel((x, y), (14, 18, 28, 255))

    return outline_img
    return img


if __name__ == "__main__":
    sam = load_samuel_sheet()
    contador_sin_saco = build_contador_sin_saco(sam)
    save_character("contador_sin_saco", contador_sin_saco)
    print("Guardado: assets/sprites/characters/contador_sin_saco_32x48.png")

    saco_img = build_saco_mostrador()
    saco_path = "assets/sprites/items/saco_mostrador.png"
    saco_img.save(saco_path)
    # Preview x2
    p_w, p_h = saco_img.width * 2, saco_img.height * 2
    preview = saco_img.resize((p_w, p_h), Image.Resampling.NEAREST)
    preview.save("assets/sprites/items/saco_mostrador_preview.png")
    print("Guardado:", saco_path)
