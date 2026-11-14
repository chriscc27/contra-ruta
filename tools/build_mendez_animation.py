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
            # Armazón metálico fino de lentes
            hline(f, 11, 13, 11 + bob, RAMP_METAL.base)
            hline(f, 19, 21, 11 + bob, RAMP_METAL.base)
            hline(f, 14, 18, 12 + bob, RAMP_METAL.shadow)
            # Mancha de café en el puño/manga derecha (x=21..24, y=25..29)
            rect(f, 21, 26 + bob, 23, 28 + bob, COFFEE_DARK)
            put_px(f, 22, 25 + bob, COFFEE_LIGHT)
            put_px(f, 24, 27 + bob, COFFEE_LIGHT)
        elif is_side(draw_row):
            put_px(f, 17, 18 + bob, RAMP_BURGUNDY.base)
            vline(f, 18, 19 + bob, 26 + bob, RAMP_BURGUNDY.hl)
            hline(f, 19, 21, 11 + bob, RAMP_METAL.base)
            # Mancha de café en la manga
            rect(f, 18, 26 + bob, 20, 28 + bob, COFFEE_DARK)
        elif is_up(draw_row):
            # Espalda de la camisa clara con costura sutil
            vline(f, 16, 19 + bob, 28 + bob, RAMP_BEIGE_SHIRT.shadow)
            # Mancha en la manga trasera derecha
            rect(f, 22, 26 + bob, 24, 28 + bob, COFFEE_DARK)

        enforce_outline(f)
        bx = c * W
        by = r * H
        sheet.paste(f, (bx, by), f)

    return sheet


def build_saco_mostrador() -> Image.Image:
    """Saco de alpaca azul marino finamente doblado sobre el mostrador, con el llavero dorado asomando."""
    # Tamaño 36 de ancho x 22 de alto
    sw, sh = 36, 22
    img = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))

    # Sombra de contacto suave en el mármol
    rect(img, 3, 19, 33, 21, (40, 25, 15, 90))

    # Silueta del saco plegado (cuerpo principal de alpaca)
    # RAMP_NAVY: hl=(58, 76, 108), base=(40, 54, 82), shadow=(26, 36, 58), dark=(16, 22, 36)
    rect(img, 4, 4, 31, 18, RAMP_NAVY.base)
    # Solapas y pliegues del saco
    rect(img, 6, 2, 29, 6, RAMP_NAVY.hl)
    hline(img, 8, 27, 2, RAMP_NAVY.hl)
    hline(img, 6, 29, 6, RAMP_NAVY.shadow)
    # Cuello de alpaca con textura
    rect(img, 12, 1, 23, 4, RAMP_NAVY.base)
    hline(img, 13, 22, 1, RAMP_NAVY.hl)

    # Pliegue izquierdo (manga doblada hacia adentro)
    rect(img, 3, 6, 8, 17, RAMP_NAVY.shadow)
    vline(img, 4, 7, 16, RAMP_NAVY.base)
    vline(img, 8, 6, 17, OUTLINE)

    # Pliegue derecho (manga con mancha de café caliente en el puño)
    rect(img, 27, 6, 32, 17, RAMP_NAVY.shadow)
    vline(img, 31, 7, 16, RAMP_NAVY.base)
    vline(img, 27, 6, 17, OUTLINE)
    # Mancha de café en el puño de la manga derecha
    rect(img, 28, 13, 31, 16, COFFEE_DARK)
    put_px(img, 29, 12, COFFEE_LIGHT)
    put_px(img, 30, 14, COFFEE_LIGHT)

    # Bolsillo del pecho con abertura elegante
    hline(img, 10, 20, 10, OUTLINE)
    hline(img, 10, 20, 11, RAMP_NAVY.dark)

    # LLAVERO DORADO asomando del bolsillo (placa y argolla doradas + llave)
    # Argolla dorada
    put_px(img, 14, 8, GOLD_GLINT)
    put_px(img, 15, 8, GOLD_TOOTH)
    put_px(img, 13, 9, GOLD_TOOTH)
    put_px(img, 16, 9, GOLD_TOOTH)
    put_px(img, 14, 10, GOLD_TOOTH)
    put_px(img, 15, 10, GOLD_GLINT)
    # Dientes de la llave asomando sobre la tela
    put_px(img, 15, 11, GOLD_TOOTH)
    put_px(img, 16, 11, GOLD_GLINT)
    put_px(img, 15, 12, GOLD_TOOTH)
    put_px(img, 17, 12, GOLD_TOOTH)
    put_px(img, 15, 13, GOLD_TOOTH)
    # Destello de brillo
    put_px(img, 14, 9, (255, 255, 255, 240))

    # Botones dorados del saco
    put_px(img, 23, 8, GOLD_TOOTH)
    put_px(img, 23, 14, GOLD_TOOTH)

    # Contorno limpio
    enforce_outline(img)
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
