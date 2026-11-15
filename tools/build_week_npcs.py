"""Genera los sprites nuevos de Martes y Miércoles (semana del golpe v2).

Hojas 32x48 (4 columnas x 8 filas) construidas sobre la plantilla de Samuel:
  filas 0-2 caminar (abajo, arriba, lado) · filas 4-6 quieto (abajo, arriba, lado)
  fila 3 = DETALLE (revisa lo que carga)  · fila 7 = CHARLA (habla / ríe)

Personajes:
  choco_real       Gorra amarilla y negra, morral gastado con herramientas, manos con grasa, diente de oro.
  sospechoso_bolsa Gorra igual, bolsa de mercado a rayas, manos limpias, sin diente.
  sospechoso_morral Gorra igual, morral limpio (sin herramientas), manos limpias, sin diente.
  sospechoso_caja  Gorra igual, caja blanca de cartón, manos limpias, sin diente.
  cobrador         Cobrador privado de Inversiones Valdivia S.A.: traje carbón, corbata, maletín.

Además: vehículo vagoneta_valdivia.png (2 frames) e iconos de ítems de 32x32.

Uso:  python tools/build_week_npcs.py
"""
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (  # noqa: E402
    W, H, SHEET_W, SHEET_H, OUTLINE, Ramp,
    SKIN_DEFAULT, SKIN_WARM, SKIN_ELDER,
    RAMP_HAIR_BLACK, RAMP_HAIR_GRAY, RAMP_HAIR_DARK_BROWN,
    RAMP_BROWN_JACKET, RAMP_CAP_GOLD, RAMP_CHARCOAL, RAMP_SLATE_PANTS, RAMP_DARK_PANTS,
    RAMP_NAVY, RAMP_BURGUNDY, RAMP_OLIVE_VEST, RAMP_SHOES_DARK, RAMP_SHOES_BROWN,
    RAMP_BEIGE_SHIRT, RAMP_CREAM_APRON, RAMP_ZEBRA_WHITE, RAMP_TEAL_SWEATER,
    RAMP_SLATE_POLLERA, RAMP_OCHRE_TRIM, RAMP_BOMBIN_GRAY,
    load_samuel_sheet, recolor_from_samuel, enforce_outline,
    put_px, hline, vline, rect, draw_baseball_cap,
    draw_pollera_and_legs, draw_manta, draw_braids, draw_hat_bombin, draw_peaked_police_cap,
)
from unify_all_npcs import iter_cells, save_character, apply_elder_face, apply_female_face_polish  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

RAMP_GREASE = Ramp((92, 74, 62, 255), (66, 52, 44, 255), (44, 34, 30, 255), (26, 20, 18, 255))
RAMP_MORRAL_WORN = Ramp((128, 116, 84, 255), (100, 88, 60, 255), (72, 62, 42, 255), (46, 38, 26, 255))
RAMP_MORRAL_CLEAN = Ramp((96, 120, 140, 255), (70, 92, 112, 255), (48, 64, 80, 255), (30, 40, 52, 255))
RAMP_METAL = Ramp((226, 230, 236, 255), (176, 182, 192, 255), (124, 130, 142, 255), (78, 82, 92, 255))
RAMP_BOX = Ramp((242, 240, 232, 255), (218, 214, 202, 255), (178, 172, 160, 255), (120, 114, 104, 255))
RAMP_LEATHER = Ramp((134, 86, 52, 255), (104, 64, 38, 255), (74, 44, 26, 255), (46, 26, 16, 255))
RAMP_SUIT = Ramp((70, 72, 82, 255), (50, 52, 60, 255), (34, 36, 42, 255), (20, 22, 26, 255))
RAMP_RUST_JACKET = Ramp((150, 96, 64, 255), (122, 72, 46, 255), (90, 50, 32, 255), (58, 32, 20, 255))
GOLD_TOOTH = (250, 206, 84, 255)
GOLD_GLINT = (255, 246, 196, 255)
MOUTH_DARK = (70, 30, 32, 255)
TOOTH_WHITE = (238, 234, 226, 255)
TIE_RED = (150, 40, 46, 255)
BAG_RED = (196, 64, 60, 255)
BAG_BLUE = (62, 96, 176, 255)
BAG_WHITE = (232, 230, 222, 255)
GREEN_LEAF = (92, 150, 70, 255)

SIDE_ROWS = (2, 3, 6, 7)
UP_ROWS = (1, 5)


def is_side(row: int) -> bool:
    return row in SIDE_ROWS


def is_up(row: int) -> bool:
    return row in UP_ROWS


def is_skin_px(c) -> bool:
    r, g, b, a = c
    return a > 20 and r > 120 and g > 70 and r > b + 20


def tint_hands(img: Image.Image, ramp: Ramp) -> None:
    """Oscurece las manos (piel por debajo de y=26) como grasa de cerradura."""
    px = img.load()
    for y in range(26, 40):
        for x in range(W):
            c = px[x, y]
            if not is_skin_px(c):
                continue
            lum = 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]
            px[x, y] = ramp.hl if lum > 175 else ramp.base if lum > 140 else ramp.shadow


def draw_morral(img: Image.Image, row: int, bob: int, ramp: Ramp, tools: bool, frame: int = 0) -> None:
    """Morral cruzado de lona con correa diagonal. Con herramientas asoma metal por arriba."""
    if not is_side(row):
        strap = ramp.shadow if is_up(row) else ramp.base
        for step in range(11):
            put_px(img, 20 - step, 18 + bob + step, strap)
            put_px(img, 19 - step, 18 + bob + step, ramp.dark)
        bx, by = 2, 26 + bob
        rect(img, bx, by, bx + 6, by + 7, ramp.base)
        hline(img, bx, bx + 6, by, ramp.hl)
        hline(img, bx, bx + 6, by + 2, ramp.shadow)  # solapa
        put_px(img, bx + 3, by + 3, ramp.dark)        # hebilla
        hline(img, bx, bx + 6, by + 7, ramp.shadow)
        if tools and not is_up(row):
            # Mango de destornillador y llave inglesa asomando
            vline(img, bx + 1, by - 3, by - 1, RAMP_METAL.base)
            put_px(img, bx + 1, by - 4, RAMP_METAL.hl)
            vline(img, bx + 4, by - 2, by - 1, (200, 70, 50, 255))
            put_px(img, bx + 5, by - 3, RAMP_METAL.hl if frame % 2 == 0 else RAMP_METAL.base)
            put_px(img, bx + 5, by - 2, RAMP_METAL.shadow)
            # Parche gastado y mancha de aceite
            put_px(img, bx + 5, by + 5, ramp.dark)
            put_px(img, bx + 1, by + 6, RAMP_GREASE.shadow)
    else:
        for step in range(9):
            put_px(img, 18 - step, 19 + bob + step, ramp.base)
        by = 27 + bob
        rect(img, 8, by, 13, by + 6, ramp.base)
        hline(img, 8, 13, by, ramp.hl)
        hline(img, 8, 13, by + 2, ramp.shadow)
        put_px(img, 10, by + 3, ramp.dark)
        if tools:
            vline(img, 9, by - 3, by - 1, RAMP_METAL.base)
            put_px(img, 9, by - 4, RAMP_METAL.hl)
            put_px(img, 12, by - 2, RAMP_METAL.hl if frame % 2 == 0 else RAMP_METAL.shadow)
            put_px(img, 12, by - 1, RAMP_METAL.shadow)


def draw_market_bag(img: Image.Image, row: int, bob: int) -> None:
    """Bolsa de mercado a rayas colgando de la mano derecha (vista)."""
    if is_up(row):
        bx, by = 23, 30 + bob
    elif is_side(row):
        bx, by = 13, 31 + bob
    else:
        bx, by = 23, 30 + bob
    # Asas
    put_px(img, bx + 1, by - 1, OUTLINE)
    put_px(img, bx + 4, by - 1, OUTLINE)
    rect(img, bx, by, bx + 5, by + 7, BAG_WHITE)
    hline(img, bx, bx + 5, by + 2, BAG_RED)
    hline(img, bx, bx + 5, by + 4, BAG_BLUE)
    hline(img, bx, bx + 5, by + 6, BAG_RED)
    # Verduras asomando (cebollín)
    if not is_up(row):
        put_px(img, bx + 2, by - 2, GREEN_LEAF)
        put_px(img, bx + 3, by - 3, GREEN_LEAF)


def draw_white_box(img: Image.Image, row: int, bob: int, held_front: bool = False) -> None:
    """Caja blanca de cartón bajo el brazo (o al frente en la fila de detalle)."""
    if held_front:
        bx, by = 9, 24 + bob
        rect(img, bx, by, bx + 13, by + 8, RAMP_BOX.base)
        hline(img, bx, bx + 13, by, RAMP_BOX.hl)
        vline(img, bx + 13, by, by + 8, RAMP_BOX.shadow)
        hline(img, bx + 5, bx + 8, by + 1, RAMP_BOX.shadow)  # cinta
        hline(img, bx, bx + 13, by + 8, RAMP_BOX.dark)
        return
    if is_side(row):
        bx, by = 6, 24 + bob
        rect(img, bx, by, bx + 7, by + 7, RAMP_BOX.base)
        hline(img, bx, bx + 7, by, RAMP_BOX.hl)
        vline(img, bx + 7, by, by + 7, RAMP_BOX.shadow)
    else:
        bx, by = 0, 23 + bob
        rect(img, bx, by, bx + 6, by + 8, RAMP_BOX.base)
        hline(img, bx, bx + 6, by, RAMP_BOX.hl)
        vline(img, bx + 6, by, by + 8, RAMP_BOX.shadow)
        if not is_up(row):
            hline(img, bx + 2, bx + 4, by + 1, RAMP_BOX.shadow)


def draw_mouth(img: Image.Image, row: int, bob: int, frame: int, gold: bool) -> None:
    """Boca para la fila de CHARLA. El auténtico muestra el diente de oro y un destello."""
    if row != 7:
        return
    open_mouth = frame in (1, 2)
    # La fila 7 se dibuja de frente (idle abajo) para que el detalle se lea.
    y = 14 + bob
    if open_mouth:
        hline(img, 14, 17, y, MOUTH_DARK)
        hline(img, 14, 17, y - 1 if False else y, MOUTH_DARK)
        put_px(img, 15, y, TOOTH_WHITE)
        put_px(img, 16, y, GOLD_TOOTH if gold else TOOTH_WHITE)
        if gold and frame == 2:
            put_px(img, 17, y - 2, GOLD_GLINT)
            put_px(img, 18, y - 3, GOLD_GLINT)
            put_px(img, 18, y - 1, GOLD_GLINT)
            put_px(img, 19, y - 2, GOLD_GLINT)
    else:
        hline(img, 15, 16, y, MOUTH_DARK)


def front_idle_cell(sam: Image.Image, col: int) -> tuple[Image.Image, int]:
    src = sam.crop((col * W, 4 * H, (col + 1) * W, 5 * H))
    from npc_pixel_lib import get_frame_bob
    return src, get_frame_bob(src)


def build_suspect(sam: Image.Image, *, torso: Ramp, pants: Ramp, shoes: Ramp, skin, carry: str,
                  greasy: bool, gold: bool) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        # Filas 3 y 7 se basan en el idle de frente para mostrar el detalle.
        if r in (3, 7):
            src, bob = front_idle_cell(sam, c)
            draw_row = 4
        else:
            draw_row = r
        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=skin,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=torso,
            pants_ramp=pants,
            shoe_ramp=shoes,
        )
        if carry == "morral_tools":
            draw_morral(f, draw_row, bob, RAMP_MORRAL_WORN, tools=True, frame=c)
        elif carry == "morral_clean":
            draw_morral(f, draw_row, bob, RAMP_MORRAL_CLEAN, tools=False, frame=c)
        elif carry == "bag":
            draw_market_bag(f, draw_row, bob)
        elif carry == "box":
            draw_white_box(f, draw_row, bob, held_front=(r == 3))
        # Fila 3: DETALLE — revisa lo que carga
        if r == 3:
            if carry == "morral_tools":
                # Saca una llave y la gira entre los dedos grasientos
                kx = 12 + (c % 2)
                rect(f, 11, 24 + bob, 20, 27 + bob, skin[2])
                hline(f, kx, kx + 5, 22 + bob, RAMP_METAL.hl)
                put_px(f, kx + 6, 21 + bob, RAMP_METAL.base)
                put_px(f, kx + 6, 23 + bob, RAMP_METAL.base)
                put_px(f, kx + 1, 23 + bob, RAMP_METAL.shadow)
                put_px(f, kx + 3, 23 + bob, RAMP_METAL.shadow)
            elif carry == "morral_clean":
                # Saca un cuaderno del morral
                rect(f, 12, 23 + bob, 19, 28 + bob, (210, 200, 160, 255))
                hline(f, 13, 18, 25 + bob, (150, 140, 110, 255))
                rect(f, 10, 26 + bob, 11, 28 + bob, skin[2])
                rect(f, 20, 26 + bob, 21, 28 + bob, skin[2])
            elif carry == "bag":
                # Mira dentro de la bolsa
                put_px(f, 13, 13 + bob, OUTLINE)
                put_px(f, 20, 13 + bob, OUTLINE)
        if greasy:
            tint_hands(f, RAMP_GREASE)
        draw_baseball_cap(
            f, draw_row, bob,
            crown_ramp=RAMP_CAP_GOLD,
            front_ramp=RAMP_CHARCOAL,
            visor_col=OUTLINE,
            emblem_col=RAMP_CAP_GOLD.hl,
        )
        draw_mouth(f, r, bob, c, gold)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


def build_cobrador(sam: Image.Image) -> Image.Image:
    """Cobrador privado de Valdivia: traje carbón, camisa blanca, corbata y maletín."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        draw_row = r
        if r == 7:
            src = sam.crop((c * W, 4 * H, (c + 1) * W, 5 * H))
            from npc_pixel_lib import get_frame_bob
            bob = get_frame_bob(src)
            draw_row = 4
        elif r == 3:
            draw_row = 2
        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_DEFAULT,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_SUIT,
            pants_ramp=RAMP_SUIT,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        if draw_row in (0, 4):
            # Solapas, camisa blanca y corbata
            vline(f, 15, 18 + bob, 20 + bob, RAMP_BEIGE_SHIRT.hl)
            vline(f, 17, 18 + bob, 20 + bob, RAMP_BEIGE_SHIRT.hl)
            vline(f, 16, 18 + bob, 25 + bob, TIE_RED)
            put_px(f, 14, 21 + bob, RAMP_SUIT.dark)
            put_px(f, 18, 21 + bob, RAMP_SUIT.dark)
            # Lentes oscuros
            hline(f, 11, 13, 12 + bob, OUTLINE)
            hline(f, 19, 21, 12 + bob, OUTLINE)
            hline(f, 14, 18, 11 + bob, OUTLINE)
        elif is_side(draw_row):
            put_px(f, 19, 18 + bob, RAMP_BEIGE_SHIRT.hl)
            put_px(f, 20, 19 + bob, TIE_RED)
            hline(f, 19, 21, 10 + bob, OUTLINE)
            put_px(f, 21, 9 + bob, OUTLINE)
        # Maletín de cuero en la mano
        if r == 7:
            # Habla por celular: mano a la oreja, maletín al otro lado
            rect(f, 22, 13 + bob, 24, 19 + bob, RAMP_SUIT.base)
            rect(f, 21, 11 + bob, 23, 13 + bob, SKIN_DEFAULT[2])
            put_px(f, 22, 10 + bob, OUTLINE)
            put_px(f, 23, 10 + bob, (60, 70, 90, 255))
            bx, by = 2, 30 + bob
            rect(f, bx, by, bx + 6, by + 5, RAMP_LEATHER.base)
            hline(f, bx, bx + 6, by, RAMP_LEATHER.hl)
            put_px(f, bx + 3, by + 1, (210, 180, 90, 255))
            put_px(f, bx + 2, by - 1, OUTLINE)
            put_px(f, bx + 4, by - 1, OUTLINE)
        elif is_up(draw_row):
            bx, by = 24, 31 + bob
            rect(f, bx, by, bx + 6, by + 5, RAMP_LEATHER.shadow)
            hline(f, bx, bx + 6, by, RAMP_LEATHER.base)
        elif is_side(draw_row):
            bx, by = 11, 32 + bob
            rect(f, bx, by, bx + 7, by + 5, RAMP_LEATHER.base)
            hline(f, bx, bx + 7, by, RAMP_LEATHER.hl)
            put_px(f, bx + 4, by + 1, (210, 180, 90, 255))
            put_px(f, bx + 3, by - 1, OUTLINE)
            put_px(f, bx + 5, by - 1, OUTLINE)
        else:
            bx, by = 1, 31 + bob
            rect(f, bx, by, bx + 6, by + 5, RAMP_LEATHER.base)
            hline(f, bx, bx + 6, by, RAMP_LEATHER.hl)
            put_px(f, bx + 3, by + 1, (210, 180, 90, 255))
            put_px(f, bx + 2, by - 1, OUTLINE)
            put_px(f, bx + 4, by - 1, OUTLINE)
        apply_elder_face(f, draw_row, bob, RAMP_HAIR_BLACK, SKIN_DEFAULT, mustache=False, brows=True)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


def build_vagoneta() -> None:
    """Vagoneta negra de Inversiones Valdivia: taxi recoloreado y alargado."""
    src = Image.open("assets/sprites/vehicles/taxi_1.png").convert("RGBA")
    fw, fh = src.width // 2, src.height
    out = Image.new("RGBA", (src.width + 16, fh + 4), (0, 0, 0, 0))
    for frame in range(2):
        cell = src.crop((frame * fw, 0, (frame + 1) * fw, fh))
        cell = cell.resize((fw + 8, fh + 4), Image.NEAREST)
        px = cell.load()
        for y in range(cell.height):
            for x in range(cell.width):
                r, g, b, a = px[x, y]
                if a < 20:
                    continue
                lum = 0.299 * r + 0.587 * g + 0.114 * b
                sat = max(r, g, b) - min(r, g, b)
                if b > r + 10 and b > 90:
                    # Vidrios polarizados
                    px[x, y] = (40, 52, 66, 255) if lum < 150 else (88, 104, 122, 255)
                elif sat > 40 and r > 150:
                    # Carrocería (amarillo/blanco del taxi) a negro brillante
                    px[x, y] = (54, 56, 64, 255) if lum > 170 else (32, 34, 40, 255) if lum > 120 else (20, 20, 26, 255)
                elif lum > 200:
                    px[x, y] = (96, 100, 112, 255)
                elif lum > 120:
                    px[x, y] = (40, 42, 50, 255)
        out.paste(cell, (frame * (fw + 8), 0))
    out.save("assets/sprites/vehicles/vagoneta_valdivia.png")
    out.resize((out.width * 4, out.height * 4), Image.NEAREST).save("assets/sprites/vehicles/vagoneta_valdivia_preview.png")
    print("Generated assets/sprites/vehicles/vagoneta_valdivia.png", out.size)


def build_items() -> None:
    os.makedirs("assets/sprites/items", exist_ok=True)
    # Plantilla milimetrada de bolsillo
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    rect(img, 5, 4, 26, 27, (236, 232, 214, 255))
    for x in range(6, 26):
        for y in range(5, 27):
            if x % 4 == 2 or y % 4 == 3:
                put_px(img, x, y, (186, 210, 196, 255))
    rect(img, 11, 10, 20, 21, (226, 90, 80, 255))
    rect(img, 12, 11, 19, 20, (236, 232, 214, 255))
    for x in range(12, 20):
        for y in range(11, 21):
            if x % 4 == 2 or y % 4 == 3:
                put_px(img, x, y, (186, 210, 196, 255))
    enforce_outline(img)
    img.save("assets/sprites/items/plantilla_milimetrada.png")
    # Monedas (Bs.) metálicas relucientes en 32x32 con relieve y canto
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    from PIL import ImageDraw
    d = ImageDraw.Draw(img)
    C_OUTLINE = (38, 26, 12, 255)
    C_DARK = (92, 60, 20, 255)
    C_SHADOW = (148, 102, 32, 255)
    C_MID = (212, 158, 42, 255)
    C_GOLD = (245, 196, 62, 255)
    C_BRIGHT = (255, 232, 120, 255)
    C_SPEC = (255, 255, 220, 255)
    def _draw_single_coin(cx, cy, rx, ry, depth):
        for dy in range(depth, -1, -1):
            d.ellipse([cx - rx - 1, cy - ry + dy - 1, cx + rx + 1, cy + ry + dy + 1], fill=C_OUTLINE)
        for dy in range(depth, 0, -1):
            rim_col = C_DARK if dy == depth else (C_SHADOW if dy > 1 else C_MID)
            d.ellipse([cx - rx, cy - ry + dy, cx + rx, cy + ry + dy], fill=rim_col)
            for mx in range(cx - rx + 3, cx + rx - 2, 3):
                d.line([(mx, cy + dy - 1), (mx, cy + dy)], fill=C_DARK)
        d.ellipse([cx - rx - 1, cy - ry - 1, cx + rx + 1, cy + ry + 1], fill=C_OUTLINE)
        d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=C_MID)
        d.ellipse([cx - rx + 1, cy - ry + 1, cx + rx - 1, cy + ry - 1], fill=C_GOLD)
        d.arc([cx - rx + 2, cy - ry + 1, cx + rx - 2, cy + ry - 1], start=160, end=320, fill=C_BRIGHT, width=2)
        d.line([(cx - rx + 4, cy - ry + 2), (cx - rx + 7, cy - ry + 2)], fill=C_SPEC)
        d.ellipse([cx - rx + 3, cy - ry + 2, cx + rx - 3, cy + ry - 2], outline=C_SHADOW)
        d.line([(cx, cy - 2), (cx, cy + 2)], fill=C_BRIGHT)
        d.line([(cx - 2, cy), (cx + 2, cy)], fill=C_BRIGHT)
        d.point([(cx, cy)], fill=C_SPEC)
    _draw_single_coin(11, 20, 8, 4, 3)
    _draw_single_coin(20, 18, 8, 4, 3)
    _draw_single_coin(15, 11, 9, 5, 4)
    img.save("assets/sprites/items/monedas_bs.png")
    # Libreta
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    rect(img, 3, 2, 12, 13, (176, 72, 58, 255))
    rect(img, 5, 3, 12, 12, (232, 224, 200, 255))
    for y in (5, 7, 9, 11):
        hline(img, 6, 11, y, (150, 140, 120, 255))
    vline(img, 3, 2, 13, (120, 46, 38, 255))
    enforce_outline(img)
    img.save("assets/sprites/items/libreta.png")
    # Llavero dorado del Contador (llave maestra + argolla + placa Valdivia)
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    # Argolla dorada superior
    rect(img, 10, 4, 21, 13, GOLD_TOOTH)
    rect(img, 13, 6, 18, 11, (0, 0, 0, 0))
    hline(img, 12, 19, 4, GOLD_GLINT)
    # Plaquita grabada borgoña y oro
    rect(img, 5, 13, 13, 23, RAMP_BURGUNDY.base)
    rect(img, 6, 14, 12, 22, RAMP_BURGUNDY.hl)
    hline(img, 7, 11, 18, GOLD_TOOTH)
    # Llave maestra dentada dorada
    rect(img, 15, 12, 21, 17, GOLD_TOOTH)
    rect(img, 17, 13, 19, 16, (186, 132, 36, 255))
    rect(img, 17, 17, 19, 28, GOLD_TOOTH)
    vline(img, 17, 17, 28, GOLD_GLINT)
    rect(img, 20, 23, 23, 25, GOLD_TOOTH)
    rect(img, 20, 26, 22, 28, GOLD_TOOTH)
    enforce_outline(img)
    img.save("assets/sprites/items/llavero_dorado.png")
    print("Generated item icons in assets/sprites/items/")


def build_julia(sam: Image.Image) -> Image.Image:
    """Doña Julia (El Prado): chompa teal, manta borgoña con franja ocre, pollera pizarra y bombín gris."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        if r in (3, 7):
            src, bob = front_idle_cell(sam, c)
            draw_row = 4
        else:
            draw_row = r
        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_DARK_BROWN,
            torso_ramp=RAMP_TEAL_SWEATER,
            pants_ramp=RAMP_SLATE_POLLERA,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        draw_pollera_and_legs(
            f, draw_row, c, bob,
            pollera_ramp=RAMP_SLATE_POLLERA,
            skin_ramp=SKIN_WARM,
            shoe_ramp=RAMP_SHOES_DARK,
            apron_ramp=RAMP_CREAM_APRON,
            sleeve_ramp=RAMP_TEAL_SWEATER,
            lace_trim=True,
        )
        draw_manta(f, draw_row, bob, RAMP_BURGUNDY, stripe_col=RAMP_OCHRE_TRIM.hl)
        draw_braids(f, draw_row, bob, RAMP_HAIR_DARK_BROWN, tullma_col=RAMP_OCHRE_TRIM.hl)
        apply_female_face_polish(f, draw_row, bob, SKIN_WARM, earring_col=GOLD_TOOTH)
        draw_hat_bombin(f, draw_row, bob, RAMP_BOMBIN_GRAY, band_col=RAMP_BURGUNDY.base)
        if r == 3:
            # Sostiene una taza humeante de café en el mostrador
            rect(f, 20, 26 + bob, 24, 30 + bob, RAMP_CREAM_APRON.hl)
            hline(f, 21, 23, 25 + bob, (238, 244, 248, 255))
            if c % 2 == 0:
                put_px(f, 22, 23 + bob, (230, 236, 242, 255))
        elif r == 7 and c in (1, 2):
            hline(f, 15, 16, 14 + bob, MOUTH_DARK)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


def apply_contador_face(f: Image.Image, dr: int, bob: int) -> None:
    """Render crisp, dignified accountant face with clear eyes behind fine golden glasses."""
    is_down = dr in (0, 4)
    is_side_view = is_side(dr)

    SKIN_BASE = SKIN_ELDER[1]        # (215, 150, 120, 255)
    SKIN_SHADOW = SKIN_ELDER[2]      # (180, 115, 90, 255)
    SKIN_HL = SKIN_ELDER[0]          # (238, 185, 150, 255)
    HAIR_HL = RAMP_HAIR_GRAY.hl      # (168, 168, 176, 255)
    HAIR_MID = RAMP_HAIR_GRAY.base   # (136, 136, 146, 255)
    HAIR_DARK = RAMP_HAIR_GRAY.shadow# (104, 104, 114, 255)
    FRAME_COL = (210, 175, 95, 255)  # Dorada fina
    FRAME_DARK = (150, 120, 60, 255)
    PUPIL = (20, 16, 22, 255)
    PUPIL_SOFT = (45, 38, 48, 255)
    EYE_WHITE = (248, 248, 252, 255)
    EYE_WHITE_SOFT = (215, 215, 225, 255)

    if is_down:
        # Frente limpia
        for y in range(8 + bob, 10 + bob):
            for x in range(12, 20):
                put_px(f, x, y, SKIN_BASE)

        # Cejas canosas en y=10
        put_px(f, 11, 10 + bob, HAIR_DARK)
        put_px(f, 12, 10 + bob, HAIR_HL)
        put_px(f, 13, 10 + bob, HAIR_HL)
        put_px(f, 14, 10 + bob, HAIR_MID)

        put_px(f, 17, 10 + bob, HAIR_MID)
        put_px(f, 18, 10 + bob, HAIR_HL)
        put_px(f, 19, 10 + bob, HAIR_HL)
        put_px(f, 20, 10 + bob, HAIR_DARK)

        # Lentes finos dorados en y=11
        put_px(f, 11, 11 + bob, FRAME_DARK)
        put_px(f, 12, 11 + bob, FRAME_COL)
        put_px(f, 13, 11 + bob, FRAME_COL)
        put_px(f, 14, 11 + bob, FRAME_DARK)

        put_px(f, 15, 11 + bob, FRAME_COL)
        put_px(f, 16, 11 + bob, FRAME_COL)

        put_px(f, 17, 11 + bob, FRAME_DARK)
        put_px(f, 18, 11 + bob, FRAME_COL)
        put_px(f, 19, 11 + bob, FRAME_COL)
        put_px(f, 20, 11 + bob, FRAME_DARK)

        # Ojos nítidos a través del cristal en y=12
        put_px(f, 11, 12 + bob, FRAME_DARK)
        put_px(f, 12, 12 + bob, EYE_WHITE)
        put_px(f, 13, 12 + bob, PUPIL)
        put_px(f, 14, 12 + bob, FRAME_DARK)

        put_px(f, 15, 12 + bob, SKIN_BASE)
        put_px(f, 16, 12 + bob, SKIN_SHADOW)

        put_px(f, 17, 12 + bob, FRAME_DARK)
        put_px(f, 18, 12 + bob, SKIN_SHADOW)
        put_px(f, 19, 12 + bob, PUPIL)
        put_px(f, 20, 12 + bob, EYE_WHITE)
        put_px(f, 21, 12 + bob, FRAME_DARK)

        # Nariz y mejillas en y=13
        for x in range(11, 21):
            put_px(f, x, 13 + bob, SKIN_BASE)
        put_px(f, 15, 13 + bob, SKIN_HL)
        put_px(f, 16, 13 + bob, SKIN_SHADOW)

        # Bigote recortado de contador en y=14
        put_px(f, 13, 14 + bob, HAIR_DARK)
        put_px(f, 14, 14 + bob, HAIR_HL)
        put_px(f, 15, 14 + bob, HAIR_MID)
        put_px(f, 16, 14 + bob, HAIR_MID)
        put_px(f, 17, 14 + bob, HAIR_HL)
        put_px(f, 18, 14 + bob, HAIR_DARK)

        # Mentón en y=15
        for x in range(13, 19):
            put_px(f, x, 15 + bob, SKIN_BASE)
        put_px(f, 15, 15 + bob, SKIN_SHADOW)
        put_px(f, 16, 15 + bob, SKIN_SHADOW)

    elif is_side_view:
        # Frente
        put_px(f, 18, 8 + bob, SKIN_BASE)
        put_px(f, 19, 8 + bob, SKIN_BASE)

        # Ceja canosa en y=9
        put_px(f, 18, 9 + bob, HAIR_DARK)
        put_px(f, 19, 9 + bob, HAIR_HL)
        put_px(f, 20, 9 + bob, HAIR_HL)

        # Ojo y armazón de lentes en y=10
        put_px(f, 18, 10 + bob, FRAME_DARK)
        put_px(f, 19, 10 + bob, EYE_WHITE)
        put_px(f, 20, 10 + bob, PUPIL)
        put_px(f, 21, 10 + bob, FRAME_COL)

        # Ojo inferior y patilla de lente en y=11
        put_px(f, 17, 11 + bob, FRAME_DARK)
        put_px(f, 18, 11 + bob, FRAME_COL)
        put_px(f, 19, 11 + bob, EYE_WHITE_SOFT)
        put_px(f, 20, 11 + bob, PUPIL_SOFT)
        put_px(f, 21, 11 + bob, FRAME_COL)

        # Nariz en y=12
        put_px(f, 18, 12 + bob, SKIN_BASE)
        put_px(f, 19, 12 + bob, SKIN_BASE)
        put_px(f, 20, 12 + bob, SKIN_BASE)
        put_px(f, 21, 12 + bob, SKIN_SHADOW)
        put_px(f, 22, 12 + bob, SKIN_BASE)

        # Bigote en y=13
        put_px(f, 19, 13 + bob, HAIR_DARK)
        put_px(f, 20, 13 + bob, HAIR_MID)
        put_px(f, 21, 13 + bob, HAIR_HL)
        put_px(f, 22, 13 + bob, HAIR_MID)

        # Mentón en y=14
        put_px(f, 19, 14 + bob, SKIN_BASE)
        put_px(f, 20, 14 + bob, SKIN_BASE)
        put_px(f, 21, 14 + bob, SKIN_SHADOW)


def build_contador(sam: Image.Image) -> Image.Image:
    """Lic. Méndez (El Contador): terno azul marino, lentes, canas, portafolio y llavero dorado."""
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
            torso_ramp=RAMP_NAVY,
            pants_ramp=RAMP_NAVY,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        # Camisa blanca + corbata borgoña
        if draw_row in (0, 4):
            vline(f, 15, 18 + bob, 20 + bob, RAMP_BEIGE_SHIRT.hl)
            vline(f, 17, 18 + bob, 20 + bob, RAMP_BEIGE_SHIRT.hl)
            vline(f, 16, 18 + bob, 25 + bob, RAMP_BURGUNDY.hl)
        elif is_side(draw_row):
            put_px(f, 19, 18 + bob, RAMP_BEIGE_SHIRT.hl)
            put_px(f, 20, 19 + bob, RAMP_BURGUNDY.hl)
        # Portafolio de cuero en mano izquierda (vista)
        if is_up(draw_row):
            bx, by = 23, 30 + bob
            rect(f, bx, by, bx + 6, by + 5, RAMP_LEATHER.shadow)
            hline(f, bx, bx + 6, by, RAMP_LEATHER.base)
        elif is_side(draw_row):
            bx, by = 11, 32 + bob
            rect(f, bx, by, bx + 7, by + 5, RAMP_LEATHER.base)
            hline(f, bx, bx + 7, by, RAMP_LEATHER.hl)
            put_px(f, bx + 4, by + 1, GOLD_TOOTH)
        else:
            bx, by = 2, 30 + bob
            rect(f, bx, by, bx + 6, by + 6, RAMP_LEATHER.base)
            hline(f, bx, bx + 6, by, RAMP_LEATHER.hl)
            put_px(f, bx + 3, by + 1, GOLD_TOOTH)
            put_px(f, bx + 2, by - 1, OUTLINE)
            put_px(f, bx + 4, by - 1, OUTLINE)
        # Bolsillo derecho del saco: asoma la cadena del llavero dorado
        if draw_row in (0, 4):
            put_px(f, 19, 25 + bob, GOLD_TOOTH)
            put_px(f, 20, 26 + bob, GOLD_TOOTH)
            if r == 3:
                # Apoya/acomoda el saco y destella el llavero dorado
                put_px(f, 19, 25 + bob, GOLD_GLINT)
                put_px(f, 20, 26 + bob, GOLD_TOOTH)
                put_px(f, 20, 27 + bob, GOLD_TOOTH)
                if c % 2 == 1:
                    put_px(f, 21, 24 + bob, GOLD_GLINT)
                    put_px(f, 22, 25 + bob, GOLD_GLINT)
                    put_px(f, 21, 26 + bob, GOLD_GLINT)
            elif r == 7 and c in (1, 2):
                hline(f, 15, 16, 14 + bob, MOUTH_DARK)
        apply_contador_face(f, draw_row, bob)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


def build_escolta(sam: Image.Image) -> Image.Image:
    """Escolta Privado de Valdivia: traje carbón, lentes oscuros, audífono y pin dorado."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        if r in (3, 7):
            src, bob = front_idle_cell(sam, c)
            draw_row = 4
        else:
            draw_row = r
        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_DEFAULT,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_SUIT,
            pants_ramp=RAMP_SUIT,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        if draw_row in (0, 4):
            vline(f, 15, 18 + bob, 20 + bob, RAMP_ZEBRA_WHITE.hl)
            vline(f, 17, 18 + bob, 20 + bob, RAMP_ZEBRA_WHITE.hl)
            vline(f, 16, 18 + bob, 25 + bob, RAMP_NAVY.dark)
            put_px(f, 13, 21 + bob, GOLD_TOOTH)  # Pin corporativo
            # Gafas oscuras anchas
            rect(f, 10, 11 + bob, 14, 13 + bob, OUTLINE)
            rect(f, 18, 11 + bob, 22, 13 + bob, OUTLINE)
            hline(f, 15, 17, 11 + bob, OUTLINE)
            # Audífono con cable espiralado en oreja izquierda
            put_px(f, 23, 13 + bob, RAMP_ZEBRA_WHITE.hl)
            vline(f, 23, 14 + bob, 17 + bob, RAMP_ZEBRA_WHITE.base)
        elif is_side(draw_row):
            put_px(f, 19, 18 + bob, RAMP_ZEBRA_WHITE.hl)
            put_px(f, 20, 19 + bob, RAMP_NAVY.dark)
            rect(f, 19, 10 + bob, 22, 12 + bob, OUTLINE)
            put_px(f, 15, 13 + bob, RAMP_ZEBRA_WHITE.hl)
            vline(f, 14, 14 + bob, 16 + bob, RAMP_ZEBRA_WHITE.base)
        if r == 3:
            # Lleva la mano al audífono en actitud de alerta
            rect(f, 23, 14 + bob, 24, 21 + bob, RAMP_SUIT.base)
            rect(f, 22, 12 + bob, 24, 14 + bob, SKIN_DEFAULT[2])
        elif r == 7 and c in (1, 2):
            hline(f, 15, 16, 14 + bob, MOUTH_DARK)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


def build_portero_cine(sam: Image.Image) -> Image.Image:
    """Portero/Acomodador del Cine Monje Campero: uniforme borgoña y dorado con gorra."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        if r in (3, 7):
            src, bob = front_idle_cell(sam, c)
            draw_row = 4
        else:
            draw_row = r
        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_DARK_BROWN,
            torso_ramp=RAMP_BURGUNDY,
            pants_ramp=RAMP_DARK_PANTS,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        if draw_row in (0, 4):
            # Botonadura doble dorada de acomodador
            for by in (19, 22, 25):
                put_px(f, 14, by + bob, GOLD_TOOTH)
                put_px(f, 18, by + bob, GOLD_TOOTH)
            hline(f, 11, 21, 18 + bob, RAMP_CAP_GOLD.base)
        elif is_side(draw_row):
            for by in (19, 22, 25):
                put_px(f, 20, by + bob, GOLD_TOOTH)
        draw_peaked_police_cap(
            f, draw_row, bob,
            cap_ramp=RAMP_BURGUNDY,
            band_col=RAMP_CAP_GOLD.base,
            badge_col=GOLD_GLINT,
        )
        if r == 3:
            # Sostiene talonario / boletos de cine rojos y crema
            rect(f, 19, 25 + bob, 23, 28 + bob, RAMP_BEIGE_SHIRT.hl)
            hline(f, 20, 22, 26 + bob, RAMP_BURGUNDY.hl)
        elif r == 7 and c in (1, 2):
            hline(f, 15, 16, 14 + bob, MOUTH_DARK)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


def main() -> None:
    sam = load_samuel_sheet()
    save_character("choco_real", build_suspect(
        sam, torso=RAMP_BROWN_JACKET, pants=RAMP_SLATE_PANTS, shoes=RAMP_SHOES_DARK,
        skin=SKIN_WARM, carry="morral_tools", greasy=True, gold=True))
    save_character("sospechoso_bolsa", build_suspect(
        sam, torso=RAMP_NAVY, pants=RAMP_DARK_PANTS, shoes=RAMP_SHOES_BROWN,
        skin=SKIN_DEFAULT, carry="bag", greasy=False, gold=False))
    save_character("sospechoso_morral", build_suspect(
        sam, torso=RAMP_RUST_JACKET, pants=RAMP_SLATE_PANTS, shoes=RAMP_SHOES_DARK,
        skin=SKIN_WARM, carry="morral_clean", greasy=False, gold=False))
    save_character("sospechoso_caja", build_suspect(
        sam, torso=RAMP_OLIVE_VEST, pants=RAMP_DARK_PANTS, shoes=RAMP_SHOES_BROWN,
        skin=SKIN_DEFAULT, carry="box", greasy=False, gold=False))
    save_character("cobrador", build_cobrador(sam))
    save_character("julia", build_julia(sam))
    save_character("contador", build_contador(sam))
    save_character("escolta", build_escolta(sam))
    save_character("portero_cine", build_portero_cine(sam))
    build_vagoneta()
    build_items()


if __name__ == "__main__":
    main()
