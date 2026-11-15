import os
import sys
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (
    W, H, SHEET_W, SHEET_H, OUTLINE,
    SKIN_ELDER, RAMP_HAIR_GRAY, RAMP_CHARCOAL, RAMP_SHOES_DARK,
    load_samuel_sheet, recolor_from_samuel, enforce_outline,
    put_px, hline, vline, rect
)
from unify_all_npcs import iter_cells, save_character

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

CHAR_DIR = os.path.join(ROOT, "assets", "sprites", "characters")
os.makedirs(CHAR_DIR, exist_ok=True)


def apply_valdivia_face(f: Image.Image, dr: int, bob: int) -> None:
    """Render crisp, imposing, executive face for Fiscal/Inversor Valdivia."""
    is_down = dr in (0, 4)
    is_side = dr in (2, 3, 6, 7)
    is_up = dr in (1, 5)

    SKIN_BASE = SKIN_ELDER[1]        # (215, 150, 120, 255)
    SKIN_SHADOW = SKIN_ELDER[2]      # (180, 115, 90, 255)
    SKIN_HL = SKIN_ELDER[0]          # (238, 185, 150, 255)
    HAIR_HL = RAMP_HAIR_GRAY.hl      # (168, 168, 176, 255)
    HAIR_MID = RAMP_HAIR_GRAY.base   # (136, 136, 146, 255)
    HAIR_DARK = RAMP_HAIR_GRAY.shadow# (104, 104, 114, 255)
    PUPIL = (18, 14, 20, 255)
    PUPIL_SOFT = (38, 30, 40, 255)
    EYE_WHITE = (248, 248, 252, 255)
    EYE_WHITE_SOFT = (215, 215, 225, 255)
    SHIRT_WHITE = (245, 245, 250, 255)
    TIE_RED = (215, 45, 52, 255)
    TIE_DARK = (140, 25, 32, 255)

    if is_down:
        # Frente ejecutiva despejada
        for y in range(8 + bob, 10 + bob):
            for x in range(12, 20):
                put_px(f, x, y, SKIN_BASE)

        # Cejas afiladas e imponentes de fiscal
        put_px(f, 11, 10 + bob, HAIR_DARK)
        put_px(f, 12, 10 + bob, HAIR_HL)
        put_px(f, 13, 10 + bob, HAIR_HL)
        put_px(f, 14, 10 + bob, HAIR_MID)

        put_px(f, 17, 10 + bob, HAIR_MID)
        put_px(f, 18, 10 + bob, HAIR_HL)
        put_px(f, 19, 10 + bob, HAIR_HL)
        put_px(f, 20, 10 + bob, HAIR_DARK)

        # Pliegues de párpados
        put_px(f, 12, 11 + bob, (40, 28, 28, 255))
        put_px(f, 13, 11 + bob, (40, 28, 28, 255))
        put_px(f, 14, 11 + bob, SKIN_SHADOW)
        put_px(f, 15, 11 + bob, SKIN_BASE)
        put_px(f, 16, 11 + bob, SKIN_BASE)
        put_px(f, 17, 11 + bob, SKIN_SHADOW)
        put_px(f, 18, 11 + bob, (40, 28, 28, 255))
        put_px(f, 19, 11 + bob, (40, 28, 28, 255))

        # Ojos penetrantes de Valdivia en y=12 (simétricos y nítidos)
        put_px(f, 11, 12 + bob, SKIN_BASE)
        put_px(f, 12, 12 + bob, EYE_WHITE)
        put_px(f, 13, 12 + bob, PUPIL)
        put_px(f, 14, 12 + bob, SKIN_SHADOW)

        put_px(f, 15, 12 + bob, SKIN_BASE)
        put_px(f, 16, 12 + bob, SKIN_SHADOW)

        put_px(f, 17, 12 + bob, SKIN_BASE)
        put_px(f, 18, 12 + bob, SKIN_SHADOW)
        put_px(f, 19, 12 + bob, PUPIL)
        put_px(f, 20, 12 + bob, EYE_WHITE)
        put_px(f, 21, 12 + bob, SKIN_BASE)

        # Nariz y pómulos en y=13
        for x in range(11, 21):
            put_px(f, x, 13 + bob, SKIN_BASE)
        put_px(f, 15, 13 + bob, SKIN_HL)
        put_px(f, 16, 13 + bob, SKIN_SHADOW)

        # Bigote recortado fino en y=14
        put_px(f, 13, 14 + bob, HAIR_DARK)
        put_px(f, 14, 14 + bob, HAIR_HL)
        put_px(f, 15, 14 + bob, HAIR_MID)
        put_px(f, 16, 14 + bob, HAIR_MID)
        put_px(f, 17, 14 + bob, HAIR_HL)
        put_px(f, 18, 14 + bob, HAIR_DARK)

        # Mandíbula firme en y=15
        for x in range(13, 19):
            put_px(f, x, 15 + bob, SKIN_BASE)
        put_px(f, 15, 15 + bob, SKIN_SHADOW)
        put_px(f, 16, 15 + bob, SKIN_SHADOW)

        # Cuello blanco y corbata roja formal
        put_px(f, 15, 17 + bob, SHIRT_WHITE); put_px(f, 16, 17 + bob, SHIRT_WHITE)
        put_px(f, 15, 18 + bob, TIE_RED); put_px(f, 16, 18 + bob, TIE_RED)
        put_px(f, 15, 19 + bob, TIE_RED); put_px(f, 16, 19 + bob, TIE_RED)
        put_px(f, 15, 20 + bob, TIE_RED); put_px(f, 16, 20 + bob, TIE_DARK)
        put_px(f, 15, 21 + bob, TIE_RED); put_px(f, 16, 21 + bob, TIE_DARK)
        put_px(f, 15, 22 + bob, TIE_DARK); put_px(f, 16, 22 + bob, TIE_DARK)

    elif is_side:
        # Frente despejada
        put_px(f, 18, 8 + bob, SKIN_BASE)
        put_px(f, 19, 8 + bob, SKIN_BASE)

        # Ceja gris en y=9
        put_px(f, 18, 9 + bob, HAIR_DARK)
        put_px(f, 19, 9 + bob, HAIR_HL)
        put_px(f, 20, 9 + bob, HAIR_MID)

        # Ojo lateral nítido en y=10..11
        put_px(f, 18, 10 + bob, SKIN_BASE)
        put_px(f, 19, 10 + bob, EYE_WHITE)
        put_px(f, 20, 10 + bob, PUPIL)
        put_px(f, 21, 10 + bob, SKIN_SHADOW)

        put_px(f, 18, 11 + bob, SKIN_BASE)
        put_px(f, 19, 11 + bob, EYE_WHITE_SOFT)
        put_px(f, 20, 11 + bob, PUPIL_SOFT)
        put_px(f, 21, 11 + bob, SKIN_BASE)

        # Nariz recta en y=12
        put_px(f, 18, 12 + bob, SKIN_BASE)
        put_px(f, 19, 12 + bob, SKIN_BASE)
        put_px(f, 20, 12 + bob, SKIN_BASE)
        put_px(f, 21, 12 + bob, SKIN_SHADOW)
        put_px(f, 22, 12 + bob, SKIN_BASE)

        # Bigote recortado en y=13
        put_px(f, 19, 13 + bob, HAIR_DARK)
        put_px(f, 20, 13 + bob, HAIR_MID)
        put_px(f, 21, 13 + bob, HAIR_HL)
        put_px(f, 22, 13 + bob, HAIR_MID)

        # Mentón en y=14
        put_px(f, 19, 14 + bob, SKIN_BASE)
        put_px(f, 20, 14 + bob, SKIN_BASE)
        put_px(f, 21, 14 + bob, SKIN_SHADOW)

        # Cuello blanco y corbata roja
        put_px(f, 17, 16 + bob, SHIRT_WHITE)
        put_px(f, 18, 16 + bob, SHIRT_WHITE)
        put_px(f, 17, 17 + bob, SHIRT_WHITE)
        put_px(f, 18, 17 + bob, TIE_RED)
        put_px(f, 18, 18 + bob, TIE_RED)
        put_px(f, 19, 18 + bob, TIE_DARK)
        put_px(f, 18, 19 + bob, TIE_RED)
        put_px(f, 19, 19 + bob, TIE_DARK)
        put_px(f, 18, 20 + bob, TIE_RED)
        put_px(f, 18, 21 + bob, TIE_DARK)
        put_px(f, 18, 22 + bob, TIE_DARK)


def build_valdivia(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        draw_row = 4 if r in (3, 7) else r
        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_ELDER,
            hair_ramp=RAMP_HAIR_GRAY,
            torso_ramp=RAMP_CHARCOAL,
            pants_ramp=RAMP_CHARCOAL,
            shoe_ramp=RAMP_SHOES_DARK
        )
        apply_valdivia_face(f, draw_row, bob)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


def main():
    print("=== Generando Valdivia ===")
    sam = load_samuel_sheet()
    sheet = build_valdivia(sam)
    save_character("valdivia", sheet, export_idle=True)
    print("=== Valdivia generado con éxito ===")


if __name__ == "__main__":
    main()
