"""Unify all Contra-Ruta NPCs onto the mature Samuel Villca / Fiscal Valdivia 16-bit style.

Generates standardized 128x384 (4x8 grid of 32x48) animated sheets, 4x nearest
previews, and 32x48 *_idle.png crops for Acto 1 and TestMovimiento entities.
"""

from __future__ import annotations

import os
import sys
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (
    W, H, SHEET_W, SHEET_H, OUTLINE, OUTLINE_SOFT, EYE_WHITE, EYE_PUPIL,
    SKIN_DEFAULT, SKIN_WARM, SKIN_ELDER, Ramp,
    RAMP_HAIR_BLACK, RAMP_HAIR_DARK_BROWN, RAMP_HAIR_GRAY, RAMP_HAIR_WHITE,
    RAMP_OLIVE_VEST, RAMP_OLIVE_UNIFORM, RAMP_BEIGE_SHIRT, RAMP_CREAM_APRON,
    RAMP_NAVY, RAMP_SLATE_DENIM, RAMP_HV_LIME, RAMP_HV_ORANGE, RAMP_REFLECTIVE,
    RAMP_BROWN_JACKET, RAMP_BROWN_HAT, RAMP_CAP_GOLD, RAMP_TEAL_SWEATER,
    RAMP_BURGUNDY, RAMP_CRIMSON_POLLERA, RAMP_PLUM_POLLERA, RAMP_SLATE_POLLERA,
    RAMP_ROYAL_BLOUSE, RAMP_BOMBIN_GRAY, RAMP_MANTA_VICUNA, RAMP_PONCHO_RED,
    RAMP_OCHRE_TRIM, RAMP_CHARCOAL, RAMP_SLATE_PANTS, RAMP_DARK_PANTS, RAMP_JUTE,
    RAMP_SHOES_DARK, RAMP_SHOES_BROWN, RAMP_ZEBRA_WHITE, RAMP_WOOD,
    load_samuel_sheet, get_frame_bob, recolor_from_samuel, enforce_outline,
    put_px, hline, vline, rect,
    draw_hat_bombin, draw_hat_fedora, draw_baseball_cap, draw_peaked_police_cap,
    draw_braids, draw_manta, draw_pollera_and_legs,
)

CHAR_DIR = "assets/sprites/characters"


def save_character(name: str, sheet: Image.Image, export_idle: bool = False) -> None:
    out_sheet = os.path.join(CHAR_DIR, f"{name}_32x48.png")
    sheet.save(out_sheet)
    prev = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    prev.save(os.path.join(CHAR_DIR, f"{name}_32x48_preview.png"))
    if export_idle:
        idle = sheet.crop((0, 4 * H, W, 5 * H))
        idle.save(os.path.join(CHAR_DIR, f"{name}_idle.png"))
    print(f"Generated {out_sheet} ({sheet.size})")


def iter_cells(sam: Image.Image):
    for r in range(8):
        for c in range(4):
            src = sam.crop((c * W, r * H, (c + 1) * W, (r + 1) * H))
            yield r, c, src, get_frame_bob(src)


def apply_elder_face(img: Image.Image, row: int, bob: int, hair_ramp: Ramp, skin_ramp, mustache: bool = True, brows: bool = True) -> None:
    """Give mature forehead / brows / silver mustache matching Valdivia's maturity."""
    is_side = row in (2, 3, 6, 7)
    is_down = row in (0, 4)
    if is_down:
        if brows:
            hline(img, 11, 13, 10 + bob, hair_ramp.shadow)
            hline(img, 19, 21, 10 + bob, hair_ramp.shadow)
        if mustache:
            hline(img, 13, 18, 13 + bob, hair_ramp.base)
            put_px(img, 14, 13 + bob, hair_ramp.hl)
            put_px(img, 17, 13 + bob, hair_ramp.hl)
    elif is_side:
        if brows:
            hline(img, 18, 20, 8 + bob, hair_ramp.shadow)
        if mustache:
            hline(img, 20, 22, 12 + bob, hair_ramp.base)
            put_px(img, 21, 12 + bob, hair_ramp.hl)


def apply_female_face_polish(img: Image.Image, row: int, bob: int, skin_ramp, blush_col=(218, 124, 104, 255), lip_col=(186, 86, 82, 255), earring_col=None) -> None:
    """Subtle mature Andean facial warmth without shrinking eyes or breaking 1px outline."""
    is_side = row in (2, 3, 6, 7)
    is_down = row in (0, 4)
    if is_down:
        # Warm cheek tint & soft lips at y=14
        put_px(img, 11, 13 + bob, blush_col)
        put_px(img, 20, 13 + bob, blush_col)
        put_px(img, 15, 14 + bob, lip_col)
        put_px(img, 16, 14 + bob, lip_col)
        if earring_col:
            put_px(img, 8, 12 + bob, earring_col)
            put_px(img, 23, 12 + bob, earring_col)
    elif is_side:
        put_px(img, 18, 12 + bob, blush_col)
        put_px(img, 21, 13 + bob, lip_col)
        if earring_col:
            put_px(img, 13, 12 + bob, earring_col)


def draw_shirt_sleeves(img: Image.Image, sam: Image.Image, sleeve_ramp: Ramp, vest_ramp: Ramp) -> None:
    """Keep torso center as vest_ramp and sleeves/collar as shirt_ramp (for Don Torrico)."""
    px = img.load()
    for y in range(16, 33):
        for x in range(32):
            c = px[x, y]
            if c[3] <= 20 or c == OUTLINE or is_skin_like(c):
                continue
            # Outer sleeves on left/right (x<=8 or x>=23) or collar V (x=14..17, y=16..20)
            if (x <= 8 or x >= 23) or (14 <= x <= 17 and y <= 20):
                # Map brightness from vest_ramp back to sleeve_ramp
                if c == vest_ramp.hl:
                    px[x, y] = sleeve_ramp.hl
                elif c == vest_ramp.base:
                    px[x, y] = sleeve_ramp.base
                elif c == vest_ramp.shadow:
                    px[x, y] = sleeve_ramp.shadow
                else:
                    px[x, y] = sleeve_ramp.dark


def is_skin_like(c: tuple[int, int, int, int]) -> bool:
    r, g, b, a = c
    return a > 20 and r > 130 and g > 70 and r > b + 20


def draw_reflective_vest_overlay(img: Image.Image, row: int, bob: int, vest_ramp: Ramp, stripe_ramp: Ramp, under_ramp: Ramp) -> None:
    """Apply high-vis vest over torso center while keeping arms in under_ramp (uniform jacket)."""
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    px = img.load()
    for y in range(17 + bob, 32 + bob):
        for x in range(32):
            c = px[x, y]
            if c[3] <= 20 or c == OUTLINE or is_skin_like(c):
                continue
            in_vest = (10 <= x <= 21) if not is_side else (10 <= x <= 20)
            # In side view keep sleeve in center arm strip (x=12..16, y=21..29) as uniform
            if is_side and 12 <= x <= 16 and 21 + bob <= y <= 29 + bob:
                in_vest = False
            if in_vest:
                # Reflective horizontal bands at y=24+bob and y=28+bob
                if y in (24 + bob, 28 + bob):
                    px[x, y] = stripe_ramp.hl if x < 16 else stripe_ramp.base
                elif not is_side and not is_up and x in (15, 16) and y >= 19 + bob:
                    px[x, y] = vest_ramp.dark  # center zipper
                elif y <= 20 + bob or x < 14:
                    px[x, y] = vest_ramp.hl
                elif y >= 30 + bob or x > 18:
                    px[x, y] = vest_ramp.shadow
                else:
                    px[x, y] = vest_ramp.base


# ==============================================================================
# 1. DON TORRICO (Chofer de la línea 131)
# ==============================================================================
def build_torrico(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_ELDER,
            hair_ramp=RAMP_HAIR_GRAY,
            torso_ramp=RAMP_OLIVE_VEST,
            pants_ramp=RAMP_DARK_PANTS,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        # Keep shirt sleeves & collar beige while vest remains olive
        if r not in (2, 3, 6, 7):
            draw_shirt_sleeves(f, src, RAMP_BEIGE_SHIRT, RAMP_OLIVE_VEST)
            if r in (0, 4):
                vline(f, 15, 20 + bob, 31 + bob, RAMP_OLIVE_VEST.dark)  # vest zipper
                hline(f, 10, 14, 24 + bob, RAMP_OLIVE_VEST.shadow)
                hline(f, 17, 21, 24 + bob, RAMP_OLIVE_VEST.shadow)
                hline(f, 10, 14, 28 + bob, RAMP_OLIVE_VEST.shadow)
                hline(f, 17, 21, 28 + bob, RAMP_OLIVE_VEST.shadow)
        else:
            # Side shirt sleeve & collar
            put_px(f, 17, 17 + bob, RAMP_BEIGE_SHIRT.hl)
            put_px(f, 18, 17 + bob, RAMP_BEIGE_SHIRT.base)
            rect(f, 12, 22 + bob, 15, 29 + bob, RAMP_BEIGE_SHIRT.base)
            vline(f, 12, 22 + bob, 29 + bob, RAMP_BEIGE_SHIRT.shadow)
            hline(f, 12, 15, 29 + bob, RAMP_BEIGE_SHIRT.shadow)
        apply_elder_face(f, r, bob, RAMP_HAIR_GRAY, SKIN_ELDER, mustache=True, brows=True)
        draw_baseball_cap(f, r, bob, RAMP_BROWN_HAT, RAMP_BROWN_HAT, visor_col=RAMP_BROWN_HAT.dark)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


# ==============================================================================
# 2. VENDEDORA DE API (Señora de pollera, bombín, manta, mandil)
# ==============================================================================
def build_vendedora(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_BURGUNDY,
            pants_ramp=RAMP_PLUM_POLLERA,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        draw_pollera_and_legs(
            f, r, c, bob,
            pollera_ramp=RAMP_PLUM_POLLERA,
            skin_ramp=SKIN_WARM,
            shoe_ramp=RAMP_SHOES_DARK,
            apron_ramp=RAMP_CREAM_APRON,
            sleeve_ramp=RAMP_BURGUNDY,
            lace_trim=True,
        )
        draw_manta(f, r, bob, RAMP_MANTA_VICUNA, stripe_col=RAMP_OCHRE_TRIM.base)
        draw_braids(f, r, bob, RAMP_HAIR_BLACK, tullma_col=RAMP_OCHRE_TRIM.hl)
        apply_female_face_polish(f, r, bob, SKIN_WARM)
        draw_hat_bombin(f, r, bob, RAMP_BROWN_HAT, band_col=(36, 24, 20, 255))
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


# ==============================================================================
# 3. CHOLITA (Chola Paceña madura: bombín gris, blusa azul, pollera carmesí)
# ==============================================================================
def build_cholita(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_DEFAULT,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_ROYAL_BLOUSE,
            pants_ramp=RAMP_CRIMSON_POLLERA,
            shoe_ramp=RAMP_ROYAL_BLOUSE,
        )
        draw_pollera_and_legs(
            f, r, c, bob,
            pollera_ramp=RAMP_CRIMSON_POLLERA,
            skin_ramp=SKIN_DEFAULT,
            shoe_ramp=RAMP_ROYAL_BLOUSE,
            apron_ramp=None,
            sleeve_ramp=RAMP_ROYAL_BLOUSE,
            lace_trim=True,
        )
        # Subtle blouse V-lace collar
        if r in (0, 4):
            put_px(f, 15, 18 + bob, RAMP_ROYAL_BLOUSE.hl)
            put_px(f, 16, 18 + bob, RAMP_ROYAL_BLOUSE.hl)
        draw_braids(f, r, bob, RAMP_HAIR_BLACK, tullma_col=RAMP_OCHRE_TRIM.hl)
        apply_female_face_polish(f, r, bob, SKIN_DEFAULT, earring_col=RAMP_OCHRE_TRIM.hl)
        draw_hat_bombin(f, r, bob, RAMP_BOMBIN_GRAY, band_col=(36, 36, 44, 255))
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


# ==============================================================================
# 4. GUARDIA & GUARDIA MUNICIPAL (GAMLP La Paz)
# ==============================================================================
def _guardia_base_frame(sam: Image.Image, r: int, c: int, src: Image.Image, bob: int) -> Image.Image:
    f = recolor_from_samuel(
        src, r, c,
        skin_ramp=SKIN_DEFAULT,
        hair_ramp=RAMP_HAIR_BLACK,
        torso_ramp=RAMP_NAVY,
        pants_ramp=RAMP_NAVY,
        shoe_ramp=RAMP_SHOES_DARK,
    )
    draw_reflective_vest_overlay(f, r, bob, RAMP_HV_LIME, RAMP_REFLECTIVE, RAMP_NAVY)
    # Radio on belt & silver whistle at collar
    if r in (0, 4):
        put_px(f, 15, 19 + bob, RAMP_REFLECTIVE.hl)
        put_px(f, 10, 30 + bob, OUTLINE)
        put_px(f, 10, 31 + bob, RAMP_CHARCOAL.base)
        put_px(f, 10, 29 + bob, OUTLINE)  # antenna
    elif r in (2, 3, 6, 7):
        put_px(f, 18, 19 + bob, RAMP_REFLECTIVE.hl)
        put_px(f, 11, 30 + bob, RAMP_CHARCOAL.base)
        put_px(f, 11, 29 + bob, OUTLINE)
    apply_elder_face(f, r, bob, RAMP_HAIR_BLACK, SKIN_DEFAULT, mustache=False, brows=True)
    draw_peaked_police_cap(f, r, bob, RAMP_NAVY, band_col=RAMP_HV_LIME.base, badge_col=RAMP_REFLECTIVE.hl)
    enforce_outline(f)
    return f


def build_guardia_act1(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = _guardia_base_frame(sam, r, c, src, bob)
        sheet.paste(f, (c * W, r * H))
    return sheet


def build_guardia_municipal(sam: Image.Image) -> Image.Image:
    """4x8 sheet: 0=WalkDown, 1=WalkUp, 2=WalkSide, 3=WRITING, 4=IdleDown, 5=IdleUp, 6=IdleSide, 7=WHISTLE."""
    sheet = build_guardia_act1(sam)
    # Row 3: WRITING (standing Idle Down with clipboard & moving pen)
    base_down = sheet.crop((0, 4 * H, W, 5 * H))
    for c in range(4):
        f = base_down.copy()
        pen_y = 25 + (c % 2)
        # Clipboard in hands at chest
        rect(f, 12, 22, 19, 29, RAMP_WOOD.shadow)
        rect(f, 13, 23, 18, 28, RAMP_CREAM_APRON.hl)
        hline(f, 14, 17, 25, RAMP_SLATE_PANTS.shadow)
        hline(f, 14, 17, 27, RAMP_SLATE_PANTS.shadow)
        # Pen + hands
        put_px(f, 19, pen_y, OUTLINE)
        put_px(f, 18, pen_y, RAMP_NAVY.hl)
        rect(f, 10, 25, 12, 27, SKIN_DEFAULT[1])
        rect(f, 19, 25, 21, 27, SKIN_DEFAULT[1])
        enforce_outline(f)
        sheet.paste(f, (c * W, 3 * H))

    # Row 7: WHISTLE (right hand blowing whistle, left hand raised in STOP)
    for c in range(4):
        f = base_down.copy()
        bob_arm = c % 2
        # Left hand (viewer left) raised to mouth with silver whistle
        rect(f, 10, 18, 12, 22, RAMP_NAVY.base)
        rect(f, 12, 15, 14, 17, SKIN_DEFAULT[1])
        put_px(f, 15, 15, RAMP_REFLECTIVE.hl)
        put_px(f, 16, 15, RAMP_REFLECTIVE.base)
        # Right hand (viewer right) raised in ALTO gesture
        rect(f, 22, 15 - bob_arm, 24, 21 - bob_arm, RAMP_NAVY.base)
        rect(f, 22, 12 - bob_arm, 24, 14 - bob_arm, SKIN_DEFAULT[1])
        enforce_outline(f)
        sheet.paste(f, (c * W, 7 * H))
    return sheet


# ==============================================================================
# 5. EL CHOCO (Mensajero: gorra amarilla y negra, chaqueta café, bolsa de yute)
# ==============================================================================
def draw_jute_bag(img: Image.Image, row: int, bob: int) -> None:
    """Draw diagonal crossbody strap and woven tan jute bag at hip."""
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    if not is_side:
        for step in range(11):
            sx = 20 - step
            sy = 18 + bob + step
            put_px(img, sx, sy, RAMP_JUTE.base if not is_up else RAMP_JUTE.shadow)
            put_px(img, sx - 1, sy, RAMP_JUTE.dark)
        bx, by = 3, 27 + bob
        rect(img, bx, by, bx + 4, by + 6, RAMP_JUTE.base)
        hline(img, bx, bx + 4, by + 1, RAMP_JUTE.hl)
        hline(img, bx, bx + 4, by + 2, RAMP_JUTE.shadow)
        put_px(img, bx + 1, by + 4, RAMP_JUTE.hl)
        put_px(img, bx + 3, by + 5, RAMP_JUTE.shadow)
        put_px(img, bx + 2, by + 2, RAMP_JUTE.dark)
        hline(img, bx, bx + 4, by + 6, RAMP_JUTE.shadow)
    else:
        for step in range(9):
            put_px(img, 18 - step, 19 + bob + step, RAMP_JUTE.base)
        by = 27 + bob
        rect(img, 9, by, 13, by + 6, RAMP_JUTE.base)
        hline(img, 9, 13, by + 1, RAMP_JUTE.hl)
        hline(img, 9, 13, by + 2, RAMP_JUTE.shadow)
        put_px(img, 11, by + 4, RAMP_JUTE.hl)


def build_choco(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_BROWN_JACKET,
            pants_ramp=RAMP_SLATE_PANTS,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        draw_jute_bag(f, r, bob)
        # Yellow & black baseball cap (gold crown, charcoal front panel & visor)
        draw_baseball_cap(
            f, r, bob,
            crown_ramp=RAMP_CAP_GOLD,
            front_ramp=RAMP_CHARCOAL,
            visor_col=OUTLINE,
            emblem_col=RAMP_CAP_GOLD.hl,
        )
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


# ==============================================================================
# 6. PASAJERO (Estudiante universitario paceño con suéter y mochila)
# ==============================================================================
def build_pasajero(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_DEFAULT,
            hair_ramp=RAMP_HAIR_DARK_BROWN,
            torso_ramp=RAMP_TEAL_SWEATER,
            pants_ramp=RAMP_CHARCOAL,
            shoe_ramp=RAMP_SHOES_BROWN,
        )
        is_side = r in (2, 3, 6, 7)
        is_up = r in (1, 5)
        if not is_side and not is_up:
            # Backpack straps over shoulders
            vline(f, 10, 18 + bob, 27 + bob, RAMP_CHARCOAL.dark)
            vline(f, 21, 18 + bob, 27 + bob, RAMP_CHARCOAL.dark)
        elif is_up:
            # Clean backpack on back
            rect(f, 10, 19 + bob, 21, 30 + bob, RAMP_CHARCOAL.base)
            hline(f, 11, 20, 20 + bob, RAMP_CHARCOAL.hl)
            hline(f, 11, 20, 25 + bob, RAMP_CHARCOAL.shadow)
            hline(f, 10, 21, 30 + bob, RAMP_CHARCOAL.shadow)
        elif is_side:
            # Backpack on back (viewer left x=7..10)
            rect(f, 7, 19 + bob, 10, 29 + bob, RAMP_CHARCOAL.base)
            vline(f, 8, 20 + bob, 28 + bob, RAMP_CHARCOAL.shadow)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


# ==============================================================================
# 7. CEBRA & CEBRA VIAL (Educadora vial en botarga de cebra paceña)
# ==============================================================================
def _paint_zebra_costume(f: Image.Image, src: Image.Image, row: int, bob: int, vest: bool = False) -> None:
    """Transform recolored base frame into expressive 3D-shaded La Paz zebra costume."""
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    px = f.load()
    px_s = src.load()

    # Zebra stripes with 3D cylindrical light/shadow & preserved internal arm/leg seams
    for y in range(2, 46):
        for x in range(32):
            c = px[x, y]
            cs = px_s[x, y]
            if c[3] <= 20 or c == OUTLINE:
                continue
            # Keep internal seam dark pixels from Samuel (arm/torso & leg separation)
            if y >= 16 and max(cs[:3]) <= 18:
                px[x, y] = OUTLINE
                continue
            # Dark hooves (hands y>=29, feet y>=42)
            if y >= 42 or (y >= 29 + bob and (x <= 8 or x >= 23 or (is_side and 11 <= x <= 16))):
                px[x, y] = RAMP_CHARCOAL.shadow if (x + y) % 2 == 0 else RAMP_CHARCOAL.base
                continue
            # Neck collar seam separating plush hood from suit
            if y == 16 + bob:
                px[x, y] = OUTLINE
                continue
            # Head vs body stripe pattern (slightly wider/softer off-white face so eyes read clearly!)
            if y < 16 + bob:
                if not is_up and y in (8 + bob, 9 + bob, 10 + bob, 11 + bob, 12 + bob):
                    base_col = RAMP_ZEBRA_WHITE.hl if x < 16 else RAMP_ZEBRA_WHITE.base
                else:
                    stripe = ((y - bob) // 2) % 2 == 0
                    base_col = (RAMP_ZEBRA_WHITE.hl if x < 16 else RAMP_ZEBRA_WHITE.base) if stripe else (RAMP_CHARCOAL.base if x < 16 else RAMP_CHARCOAL.shadow)
                px[x, y] = base_col
            else:
                stripe = ((y - bob) // 2) % 2 == 0
                if stripe:
                    px[x, y] = RAMP_ZEBRA_WHITE.hl if x < 15 else (RAMP_ZEBRA_WHITE.base if x < 21 else RAMP_ZEBRA_WHITE.shadow)
                else:
                    px[x, y] = RAMP_CHARCOAL.hl if x < 12 else (RAMP_CHARCOAL.base if x < 20 else RAMP_CHARCOAL.shadow)

    # Expressive face: clean white face patch, crisp 2x2 eyes & sculpted zebra snout
    if not is_up and not is_side:
        # Clean off-white face region (y=8..14) so eyes never collide with dark stripes
        rect(f, 10, 8 + bob, 21, 14 + bob, RAMP_ZEBRA_WHITE.hl)
        hline(f, 14, 17, 6 + bob, RAMP_CHARCOAL.base)
        hline(f, 15, 16, 7 + bob, RAMP_CHARCOAL.shadow)
        # Expressive 2x2 eyes matching Samuel/Valdivia
        for ex in (11, 19):
            hline(f, ex, ex + 1, 9 + bob, RAMP_CHARCOAL.shadow)
            put_px(f, ex, 10 + bob, EYE_WHITE)
            put_px(f, ex + 1, 10 + bob, EYE_PUPIL)
            put_px(f, ex, 11 + bob, EYE_WHITE)
            put_px(f, ex + 1, 11 + bob, EYE_PUPIL)
        # Sculpted charcoal muzzle nose-pad + friendly nostrils (y=12..14)
        hline(f, 13, 18, 12 + bob, RAMP_ZEBRA_WHITE.base)
        hline(f, 13, 18, 13 + bob, RAMP_CHARCOAL.base)
        put_px(f, 14, 13 + bob, OUTLINE); put_px(f, 17, 13 + bob, OUTLINE)
        hline(f, 14, 17, 14 + bob, RAMP_ZEBRA_WHITE.shadow)
    elif is_side:
        # Clean side face patch + crisp 2x2 eye
        rect(f, 16, 8 + bob, 22, 13 + bob, RAMP_ZEBRA_WHITE.hl)
        hline(f, 18, 20, 8 + bob, RAMP_CHARCOAL.shadow)
        put_px(f, 18, 9 + bob, EYE_WHITE); put_px(f, 19, 9 + bob, EYE_PUPIL)
        put_px(f, 18, 10 + bob, EYE_WHITE); put_px(f, 19, 10 + bob, EYE_PUPIL)
        # Extended white zebra snout with dark nose tip on right (x=19..24)
        rect(f, 19, 11 + bob, 23, 13 + bob, RAMP_ZEBRA_WHITE.hl)
        hline(f, 19, 23, 14 + bob, RAMP_ZEBRA_WHITE.base)
        put_px(f, 24, 12 + bob, RAMP_CHARCOAL.base)
        put_px(f, 24, 13 + bob, OUTLINE)
        put_px(f, 22, 13 + bob, OUTLINE)

    # Upright striped zebra ears at top of head (y=0..3)
    ey = max(0, bob)
    if not is_side:
        for ex in (10, 20):
            rect(f, ex, ey, ex + 2, ey + 2, RAMP_ZEBRA_WHITE.base)
            put_px(f, ex + 1, ey + 1, RAMP_CHARCOAL.base)
            put_px(f, ex + 1, ey, RAMP_CHARCOAL.shadow)
        if not is_up:
            put_px(f, 15, ey + 1, RAMP_CHARCOAL.base)
            put_px(f, 16, ey + 1, RAMP_CHARCOAL.base)
        else:
            for my in range(ey + 1, 15 + bob, 2):
                put_px(f, 15, my, RAMP_CHARCOAL.shadow)
                put_px(f, 16, my, RAMP_CHARCOAL.base)
    else:
        rect(f, 13, ey, 16, ey + 2, RAMP_ZEBRA_WHITE.base)
        put_px(f, 14, ey + 1, RAMP_CHARCOAL.base)
        for my in range(ey + 2, 16 + bob):
            put_px(f, 8, my, RAMP_CHARCOAL.base if my % 2 == 0 else RAMP_ZEBRA_WHITE.base)

    if vest:
        draw_reflective_vest_overlay(f, row, bob, RAMP_HV_ORANGE, RAMP_REFLECTIVE, RAMP_ZEBRA_WHITE)


def build_cebra(sam: Image.Image, vest: bool = False) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_DEFAULT,
            hair_ramp=RAMP_CHARCOAL,
            torso_ramp=RAMP_ZEBRA_WHITE,
            pants_ramp=RAMP_ZEBRA_WHITE,
            shoe_ramp=RAMP_CHARCOAL,
        )
        _paint_zebra_costume(f, src, r, bob, vest=vest)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))
    return sheet


def build_cebra_vial(sam: Image.Image) -> Image.Image:
    """4x8 sheet: 0=WalkDown, 1=WalkUp, 2=WalkSide, 3=DANCE, 4=IdleDown, 5=IdleUp, 6=IdleSide, 7=SIGN."""
    sheet = build_cebra(sam, vest=True)
    base_down = sheet.crop((0, 4 * H, W, 5 * H))

    # Row 3: DANCE (cheerful waving striped arms & rhythmic step)
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        hop = -1 if c in (1, 3) else 0
        f.paste(base_down, (0, hop))
        left_up = c in (0, 1)
        if left_up:
            # Clear resting left forearm & raise striped arm cheerfully
            rect(f, 3, 24 + hop, 7, 32 + hop, (0, 0, 0, 0))
            for dy, col in enumerate((RAMP_ZEBRA_WHITE.hl, RAMP_CHARCOAL.base, RAMP_ZEBRA_WHITE.hl, RAMP_CHARCOAL.base, RAMP_ZEBRA_WHITE.base)):
                hline(f, 4, 7, 17 + hop + dy, col)
            rect(f, 4, 15 + hop, 6, 17 + hop, RAMP_CHARCOAL.shadow)
        else:
            rect(f, 24, 24 + hop, 28, 32 + hop, (0, 0, 0, 0))
            for dy, col in enumerate((RAMP_ZEBRA_WHITE.hl, RAMP_CHARCOAL.base, RAMP_ZEBRA_WHITE.hl, RAMP_CHARCOAL.base, RAMP_ZEBRA_WHITE.base)):
                hline(f, 24, 27, 17 + hop + dy, col)
            rect(f, 25, 15 + hop, 27, 17 + hop, RAMP_CHARCOAL.shadow)
        enforce_outline(f)
        sheet.paste(f, (c * W, 3 * H))

    # Row 7: SIGN (hand gripping wooden pole of red octagonal PARE stop sign)
    for c in range(4):
        f = base_down.copy()
        pulse = 1 if c in (1, 2) else 0
        rect(f, 24, 24, 26, 29, RAMP_ZEBRA_WHITE.base)
        hline(f, 24, 26, 26, RAMP_CHARCOAL.base)
        vline(f, 25, 19 - pulse, 44, RAMP_WOOD.base)
        rect(f, 24, 25 - pulse, 26, 27 - pulse, RAMP_CHARCOAL.shadow)
        sx, sy = 25, 13 - pulse
        rect(f, sx - 3, sy - 3, sx + 3, sy + 3, RAMP_CRIMSON_POLLERA.base)
        hline(f, sx - 2, sx + 2, sy - 4, RAMP_CRIMSON_POLLERA.hl)
        hline(f, sx - 2, sx + 2, sy + 4, RAMP_CRIMSON_POLLERA.shadow)
        hline(f, sx - 2, sx + 2, sy, EYE_WHITE)
        enforce_outline(f)
        sheet.paste(f, (c * W, 7 * H))
    return sheet


# ==============================================================================
# 8. ABUELITO PALOMAS (El Don de San Pedro: borsalino, abrigo, chalina, banca)
# ==============================================================================
def build_abuelito(sam: Image.Image) -> Image.Image:
    """4x8 sheet: 0=WalkDown, 1=WalkUp, 2=WalkSide, 3=FEEDING, 4=IdleDown, 5=IdleUp, 6=IdleSide, 7=WATCHING."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_ELDER,
            hair_ramp=RAMP_HAIR_WHITE,
            torso_ramp=RAMP_CHARCOAL,
            pants_ramp=RAMP_DARK_PANTS,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        if r not in (2, 3, 6, 7):
            hline(f, 13, 18, 17 + bob, RAMP_BURGUNDY.base)
            hline(f, 14, 17, 18 + bob, RAMP_OCHRE_TRIM.base)
            vline(f, 15, 19 + bob, 24 + bob, RAMP_BURGUNDY.hl)
        else:
            hline(f, 15, 18, 17 + bob, RAMP_BURGUNDY.base)
            put_px(f, 17, 18 + bob, RAMP_OCHRE_TRIM.base)
            vline(f, 18, 19 + bob, 23 + bob, RAMP_BURGUNDY.hl)
        if r in (0, 4):
            rect(f, 4, 28 + bob, 7, 32 + bob, RAMP_JUTE.base)
        apply_elder_face(f, r, bob, RAMP_HAIR_WHITE, SKIN_ELDER, mustache=True, brows=True)
        draw_hat_fedora(f, r, bob, RAMP_BROWN_HAT)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    # Row 3: FEEDING & Row 7: WATCHING — Abuelito seated on warm oak bench + clear pigeon
    idle_down = sheet.crop((0, 4 * H, W, 5 * H))
    upper_body = idle_down.crop((4, 0, 28, 33))
    for row_idx, is_feeding in ((3, True), (7, False)):
        for c in range(4):
            f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            rect(f, 2, 26, 29, 31, RAMP_WOOD.base)
            hline(f, 2, 29, 27, RAMP_WOOD.hl)
            hline(f, 2, 29, 30, RAMP_WOOD.shadow)
            rect(f, 1, 33, 30, 36, RAMP_WOOD.hl)
            hline(f, 1, 30, 35, RAMP_WOOD.base)
            vline(f, 2, 31, 44, RAMP_CHARCOAL.shadow)
            vline(f, 29, 31, 44, RAMP_CHARCOAL.shadow)
            f.paste(upper_body, (1, 4), upper_body)
            rect(f, 9, 34, 18, 38, RAMP_DARK_PANTS.base)
            rect(f, 9, 38, 12, 43, RAMP_DARK_PANTS.base)
            rect(f, 15, 38, 18, 43, RAMP_DARK_PANTS.base)
            hline(f, 9, 12, 44, RAMP_SHOES_DARK.base)
            hline(f, 15, 18, 44, RAMP_SHOES_DARK.base)
            if is_feeding:
                rect(f, 3, 30, 6, 33, RAMP_JUTE.base)
                px_p = 24 - (c % 2)
                rect(f, px_p, 41, px_p + 3, 43, RAMP_BOMBIN_GRAY.base)
                put_px(f, px_p + 1, 41, RAMP_BOMBIN_GRAY.hl)
                put_px(f, px_p, 40 + (c % 2), RAMP_BOMBIN_GRAY.hl)
                put_px(f, px_p - 1, 41 + (c % 2), RAMP_OCHRE_TRIM.hl)
                put_px(f, px_p + 1, 44, RAMP_PONCHO_RED.hl)
                put_px(f, px_p + 2, 44, RAMP_PONCHO_RED.hl)
            else:
                if c in (1, 2):
                    put_px(f, 20, 14, SKIN_ELDER[1])
            enforce_outline(f)
            # Draw airborne bread crumbs AFTER outline so they stay delicate
            if is_feeding:
                put_px(f, 19 + (c % 2), 34 + (c % 2), RAMP_BEIGE_SHIRT.hl)
                put_px(f, 21, 38 + (c % 2), RAMP_BEIGE_SHIRT.hl)
                put_px(f, 22, 44, RAMP_BEIGE_SHIRT.hl)
            sheet.paste(f, (c * W, row_idx * H))
    return sheet


# ==============================================================================
# 9. ANTICUCHERA (Doña con mandil, pollera y brasero humeante)
# ==============================================================================
def build_anticuchera(sam: Image.Image) -> Image.Image:
    """4x8 sheet: 0=WalkDown, 1=WalkUp, 2=WalkSide, 3=FANNING, 4=IdleDown, 5=IdleUp, 6=IdleSide, 7=BRUSHING."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_OLIVE_VEST,
            pants_ramp=RAMP_SLATE_POLLERA,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        draw_pollera_and_legs(
            f, r, c, bob,
            pollera_ramp=RAMP_SLATE_POLLERA,
            skin_ramp=SKIN_WARM,
            shoe_ramp=RAMP_SHOES_DARK,
            apron_ramp=RAMP_CREAM_APRON,
            sleeve_ramp=RAMP_OLIVE_VEST,
            lace_trim=True,
        )
        if r in (0, 4):
            rect(f, 12, 22 + bob, 19, 28 + bob, RAMP_CREAM_APRON.base)
            hline(f, 13, 18, 23 + bob, RAMP_CREAM_APRON.hl)
        draw_braids(f, r, bob, RAMP_HAIR_BLACK, tullma_col=RAMP_OCHRE_TRIM.hl)
        apply_female_face_polish(f, r, bob, SKIN_WARM)
        draw_hat_bombin(f, r, bob, RAMP_BROWN_HAT)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    idle_down = sheet.crop((0, 4 * H, W, 5 * H))
    body_crop = idle_down.crop((4, 0, 28, 48))
    for row_idx, mode in ((3, "fan"), (7, "brush")):
        for c in range(4):
            f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            f.paste(body_crop, (1, 0), body_crop)
            rect(f, 22, 34, 29, 39, RAMP_CHARCOAL.base)
            hline(f, 23, 28, 34, RAMP_PONCHO_RED.hl if c % 2 == 0 else RAMP_HV_ORANGE.hl)
            vline(f, 23, 40, 45, RAMP_CHARCOAL.shadow)
            vline(f, 28, 40, 45, RAMP_CHARCOAL.shadow)
            hline(f, 23, 28, 33, RAMP_BROWN_JACKET.base)
            if mode == "fan":
                fy = 27 + (c % 2) * 2
                hline(f, 20, 22, 27, RAMP_OLIVE_VEST.base)
                rect(f, 18, fy, 22, fy + 4, RAMP_JUTE.base)
                hline(f, 18, 22, fy + 1, RAMP_JUTE.hl)
            else:
                bx = 21 + (c % 3)
                hline(f, 19, bx, 30, RAMP_WOOD.base)
                put_px(f, bx + 1, 31, RAMP_OCHRE_TRIM.hl)
            enforce_outline(f)
            # Soft smoke wisps drawn AFTER outline
            put_px(f, 24 + (c % 2), 29 - (c % 2), RAMP_REFLECTIVE.base)
            put_px(f, 26 - (c % 2), 26 - ((c + 1) % 2), RAMP_REFLECTIVE.hl)
            sheet.paste(f, (c * W, row_idx * H))
    return sheet


# ==============================================================================
# 10. LUSTRABOTAS (Pasamontañas, gorra, casaca, cajón de madera)
# ==============================================================================
def _paint_balaclava(f: Image.Image, row: int, bob: int, skin_ramp) -> None:
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    px = f.load()
    for y in range(2, 17 + bob):
        for x in range(32):
            c = px[x, y]
            if c[3] <= 20 or c == OUTLINE:
                continue
            if not is_up:
                if not is_side and y in (10 + bob, 11 + bob, 12 + bob) and 10 <= x <= 21:
                    continue
                if is_side and y in (9 + bob, 10 + bob, 11 + bob) and 16 <= x <= 23:
                    continue
            px[x, y] = RAMP_CHARCOAL.shadow if (y + x) % 2 == 0 else RAMP_CHARCOAL.base


def build_lustrabotas(sam: Image.Image) -> Image.Image:
    """4x8 sheet: 0=WalkDown, 1=WalkUp, 2=WalkSide, 3=SHINE, 4=IdleDown, 5=IdleUp, 6=IdleSide, 7=IDLE_ALT."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_DEFAULT,
            hair_ramp=RAMP_CHARCOAL,
            torso_ramp=RAMP_SLATE_DENIM,
            pants_ramp=RAMP_BROWN_JACKET,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        _paint_balaclava(f, r, bob, SKIN_DEFAULT)
        draw_baseball_cap(f, r, bob, RAMP_NAVY, RAMP_SLATE_DENIM, visor_col=OUTLINE)
        if r in (0, 4):
            rect(f, 2, 29 + bob, 7, 36 + bob, RAMP_WOOD.base)
            hline(f, 2, 7, 30 + bob, RAMP_WOOD.hl)
            hline(f, 2, 7, 35 + bob, RAMP_WOOD.shadow)
        elif r in (2, 3, 6, 7):
            rect(f, 7, 29 + bob, 13, 36 + bob, RAMP_WOOD.base)
            hline(f, 7, 13, 30 + bob, RAMP_WOOD.hl)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    # Row 3: SHINE (kneeling beside wooden cajón buffing with cloth, crisp bent knee & shoe)
    idle_side = sheet.crop((0, 6 * H, W, 7 * H))
    head_side = idle_side.crop((6, 0, 26, 17))
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        rect(f, 19, 36, 27, 45, RAMP_WOOD.base)
        hline(f, 19, 27, 36, RAMP_WOOD.hl)
        hline(f, 20, 26, 40, RAMP_WOOD.shadow)
        rect(f, 21, 33, 25, 35, RAMP_SHOES_DARK.base)
        put_px(f, 23, 33, RAMP_SHOES_DARK.hl)  # shine gleam on shoe
        bob_c = c % 2
        f.paste(head_side, (4, 11 + bob_c), head_side)
        rect(f, 8, 26 + bob_c, 16, 36, RAMP_SLATE_DENIM.base)
        hline(f, 9, 15, 27 + bob_c, RAMP_SLATE_DENIM.hl)
        vline(f, 8, 27 + bob_c, 36, RAMP_SLATE_DENIM.shadow)
        # Rear thigh & forward bent knee with 1px dark seam separation
        rect(f, 8, 36, 13, 42, RAMP_BROWN_JACKET.shadow)
        rect(f, 13, 36, 17, 41, RAMP_BROWN_JACKET.hl)
        vline(f, 12, 37, 42, OUTLINE)
        hline(f, 8, 17, 43, RAMP_SHOES_DARK.base)
        hline(f, 8, 17, 44, RAMP_SHOES_DARK.shadow)
        # Arm & shining cloth oscillating over shoe on cajón
        rag_x = 18 + (c % 2) * 3
        hline(f, 14, rag_x, 31 + bob_c, RAMP_SLATE_DENIM.hl)
        hline(f, 14, rag_x, 32 + bob_c, RAMP_SLATE_DENIM.base)
        rect(f, rag_x, 31, rag_x + 3, 33, RAMP_CREAM_APRON.hl)
        enforce_outline(f)
        sheet.paste(f, (c * W, 3 * H))

    idle_down = sheet.crop((0, 4 * H, W, 5 * H))
    for c in range(4):
        f = idle_down.copy()
        wave_y = 22 + (c % 2) * 2
        rect(f, 24, wave_y, 27, wave_y + 3, RAMP_CREAM_APRON.hl)
        enforce_outline(f)
        sheet.paste(f, (c * W, 7 * H))
    return sheet


# ==============================================================================
# 11. POLICÍA DE TRÁNSITO (Verde olivo, correaje blanco, guantes blancos)
# ==============================================================================
def _add_policia_gear(f: Image.Image, row: int, bob: int) -> None:
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    hline(f, 10, 21, 30 + bob, RAMP_CREAM_APRON.hl) if not is_side else hline(f, 11, 20, 30 + bob, RAMP_CREAM_APRON.hl)
    if not is_side and not is_up:
        for d in range(10):
            put_px(f, 11 + d, 19 + bob + d, RAMP_CREAM_APRON.hl)
            put_px(f, 12 + d, 19 + bob + d, RAMP_CREAM_APRON.base)
    elif is_up:
        for d in range(10):
            put_px(f, 20 - d, 19 + bob + d, RAMP_CREAM_APRON.base)
    elif is_side:
        for d in range(9):
            put_px(f, 12 + d // 2, 19 + bob + d, RAMP_CREAM_APRON.hl)
    px = f.load()
    for y in range(28 + bob, 34 + bob):
        for x in range(32):
            if is_skin_like(px[x, y]):
                px[x, y] = RAMP_CREAM_APRON.hl if y < 31 + bob else RAMP_CREAM_APRON.base


def build_policia_transito(sam: Image.Image) -> Image.Image:
    """4x8 sheet: 0=WalkDown, 1=WalkUp, 2=WalkSide, 3=GO, 4=IDLE_STAND, 5=IdleUp, 6=STOP, 7=WHISTLE."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_DEFAULT,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_OLIVE_UNIFORM,
            pants_ramp=RAMP_OLIVE_UNIFORM,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        _add_policia_gear(f, r, bob)
        apply_elder_face(f, r, bob, RAMP_HAIR_BLACK, SKIN_DEFAULT, mustache=False, brows=True)
        draw_peaked_police_cap(f, r, bob, RAMP_OLIVE_UNIFORM, band_col=RAMP_OLIVE_UNIFORM.dark, badge_col=RAMP_OCHRE_TRIM.hl)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    idle_down = sheet.crop((0, 4 * H, W, 5 * H))
    for c in range(4):
        f = idle_down.copy()
        rect(f, 24, 24, 28, 33, (0, 0, 0, 0))
        wy = 19 + (c % 2)
        rect(f, 22, wy + 1, 25, wy + 4, RAMP_OLIVE_UNIFORM.base)
        rect(f, 25, wy, 28, wy + 3, RAMP_CREAM_APRON.hl)
        enforce_outline(f)
        sheet.paste(f, (c * W, 3 * H))

    for c in range(4):
        f = idle_down.copy()
        rect(f, 24, 24, 28, 33, (0, 0, 0, 0))
        lift = c % 2
        rect(f, 22, 17 - lift, 25, 24 - lift, RAMP_OLIVE_UNIFORM.base)
        rect(f, 21, 13 - lift, 25, 16 - lift, RAMP_CREAM_APRON.hl)
        enforce_outline(f)
        sheet.paste(f, (c * W, 6 * H))

    # Row 7: WHISTLE (distinct white-gloved hand separated by 1px outline from face, holding silver whistle)
    for c in range(4):
        f = idle_down.copy()
        rect(f, 4, 24, 8, 33, (0, 0, 0, 0))
        rect(f, 7, 19, 10, 24, RAMP_OLIVE_UNIFORM.base)
        rect(f, 9, 16, 12, 19, RAMP_CREAM_APRON.hl)
        vline(f, 13, 16, 18, OUTLINE)  # crisp separation from cheek
        put_px(f, 14, 15, RAMP_REFLECTIVE.hl)
        put_px(f, 15, 15, RAMP_REFLECTIVE.base)
        enforce_outline(f)
        sheet.paste(f, (c * W, 7 * H))
    return sheet


# ==============================================================================
# 12. SALTEÑERA (Casera con manta, mandil, pollera y canasta con mantel)
# ==============================================================================
def draw_saltena_basket(f: Image.Image, row: int, bob: int) -> None:
    is_side = row in (2, 3, 6, 7)
    bx = 22 if not is_side else 18
    by = 25 + bob
    rect(f, bx, by + 2, bx + 6, by + 8, RAMP_WOOD.base)
    hline(f, bx, bx + 6, by + 5, RAMP_WOOD.shadow)
    for px_c in range(bx + 1, bx + 6):
        put_px(f, px_c, by + 1, RAMP_CRIMSON_POLLERA.hl if px_c % 2 == 0 else RAMP_CREAM_APRON.hl)
    put_px(f, bx + 2, by, RAMP_OCHRE_TRIM.hl)
    put_px(f, bx + 4, by, RAMP_OCHRE_TRIM.base)


def build_saltenera(sam: Image.Image) -> Image.Image:
    """4x8 sheet: 0=WalkDown, 1=WalkUp, 2=WalkSide, 3=SERVING, 4=IdleDown, 5=IdleUp, 6=IdleSide, 7=CALLING."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_BLACK,
            torso_ramp=RAMP_BROWN_JACKET,
            pants_ramp=RAMP_SLATE_POLLERA,
            shoe_ramp=RAMP_SHOES_DARK,
        )
        draw_pollera_and_legs(
            f, r, c, bob,
            pollera_ramp=RAMP_SLATE_POLLERA,
            skin_ramp=SKIN_WARM,
            shoe_ramp=RAMP_SHOES_DARK,
            apron_ramp=RAMP_CREAM_APRON,
            sleeve_ramp=RAMP_BROWN_JACKET,
            lace_trim=True,
        )
        draw_manta(f, r, bob, RAMP_MANTA_VICUNA, stripe_col=RAMP_OCHRE_TRIM.base)
        draw_braids(f, r, bob, RAMP_HAIR_BLACK, tullma_col=RAMP_CRIMSON_POLLERA.hl)
        apply_female_face_polish(f, r, bob, SKIN_WARM)
        draw_hat_bombin(f, r, bob, RAMP_BEIGE_SHIRT, band_col=RAMP_CRIMSON_POLLERA.base)
        if r not in (1, 5):
            draw_saltena_basket(f, r, bob)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    idle_down = sheet.crop((0, 4 * H, W, 5 * H))
    for c in range(4):
        f = idle_down.copy()
        ty = 21 + (c % 2)
        vline(f, 24, ty, ty + 3, RAMP_REFLECTIVE.hl)
        put_px(f, 24, ty + 4, RAMP_OCHRE_TRIM.hl)
        enforce_outline(f)
        sheet.paste(f, (c * W, 3 * H))

    for c in range(4):
        f = idle_down.copy()
        rect(f, 4, 24, 8, 30, (0, 0, 0, 0))
        hy = 15 + (c % 2)
        rect(f, 4, hy + 2, 7, hy + 6, RAMP_MANTA_VICUNA.base)
        rect(f, 4, hy, 6, hy + 2, SKIN_WARM[1])
        enforce_outline(f)
        sheet.paste(f, (c * W, 7 * H))
    return sheet


# ==============================================================================
# 13. YATIRI (Sabio Andino: sombrero sobre lluch'u, poncho, ch'alla y coca)
# ==============================================================================
def draw_yatiri_headgear(f: Image.Image, row: int, bob: int) -> None:
    is_side = row in (2, 3, 6, 7)
    if not is_side:
        for ex in (8, 22):
            rect(f, ex, 8 + bob, ex + 1, 14 + bob, RAMP_PONCHO_RED.base)
            put_px(f, ex, 11 + bob, RAMP_OCHRE_TRIM.hl)
            put_px(f, ex, 15 + bob, RAMP_OCHRE_TRIM.base)
    else:
        rect(f, 11, 8 + bob, 13, 14 + bob, RAMP_PONCHO_RED.base)
        put_px(f, 12, 11 + bob, RAMP_OCHRE_TRIM.hl)
        put_px(f, 12, 15 + bob, RAMP_OCHRE_TRIM.base)
    draw_hat_fedora(f, row, bob, RAMP_CHARCOAL, band_col=RAMP_PONCHO_RED.base)


def draw_poncho(f: Image.Image, row: int, bob: int) -> None:
    """Drape rich woven Andean poncho with natural shoulder curve & V-neck."""
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    y0 = 17 + bob
    y1 = 33 + bob
    for y in range(y0, y1 + 1):
        dy = y - y0
        if not is_side:
            half_w = min(11, 6 + (dy + 1) // 2) if dy < 6 else min(11, 9 + (dy - 5) // 4)
            x1 = 16 - half_w
            x2 = 16 + half_w
            for x in range(x1, x2 + 1):
                if x == x1 or x == x2 or y == y1:
                    put_px(f, x, y, OUTLINE)
                elif not is_up and dy <= 2 and 14 <= x <= 17:
                    put_px(f, x, y, RAMP_BEIGE_SHIRT.shadow)
                elif dy in (5, 10, 14):
                    put_px(f, x, y, RAMP_OCHRE_TRIM.hl if x < 16 else RAMP_OCHRE_TRIM.base)
                elif dy in (6, 11):
                    put_px(f, x, y, RAMP_CHARCOAL.base)
                elif x < 14:
                    put_px(f, x, y, RAMP_PONCHO_RED.hl)
                elif x > 19 or dy >= 13:
                    put_px(f, x, y, RAMP_PONCHO_RED.shadow)
                else:
                    put_px(f, x, y, RAMP_PONCHO_RED.base)
        else:
            half_w = min(8, 5 + dy // 3)
            x1 = 15 - half_w
            x2 = 16 + half_w
            for x in range(x1, x2 + 1):
                if x == x1 or x == x2 or y == y1:
                    put_px(f, x, y, OUTLINE)
                elif dy in (5, 10, 14):
                    put_px(f, x, y, RAMP_OCHRE_TRIM.hl if x >= 15 else RAMP_OCHRE_TRIM.base)
                elif dy in (6, 11):
                    put_px(f, x, y, RAMP_CHARCOAL.base)
                elif x >= 16:
                    put_px(f, x, y, RAMP_PONCHO_RED.hl)
                else:
                    put_px(f, x, y, RAMP_PONCHO_RED.shadow)


def build_yatiri(sam: Image.Image) -> Image.Image:
    """4x8 sheet: 0=WalkDown, 1=WalkUp, 2=WalkSide, 3=CHALLA, 4=IdleDown, 5=IdleUp, 6=IdleSide, 7=COCA."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_ELDER,
            hair_ramp=RAMP_HAIR_GRAY,
            torso_ramp=RAMP_PONCHO_RED,
            pants_ramp=RAMP_DARK_PANTS,
            shoe_ramp=RAMP_SHOES_BROWN,
        )
        draw_poncho(f, r, bob)
        if r in (0, 4):
            vline(f, 27, 19 + bob, 45, RAMP_WOOD.base)
        apply_elder_face(f, r, bob, RAMP_HAIR_GRAY, SKIN_ELDER, mustache=True, brows=True)
        draw_yatiri_headgear(f, r, bob)
        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    idle_down = sheet.crop((0, 4 * H, W, 5 * H))
    # Row 3: CHALLA (raising small vessel outward sprinkling soft droplets)
    for c in range(4):
        f = idle_down.copy()
        rect(f, 2, 18, 5, 22, RAMP_WOOD.base)
        put_px(f, 3, 21, SKIN_ELDER[1])
        enforce_outline(f)
        # Soft water droplets drawn AFTER outline
        put_px(f, 2, 24 + c, RAMP_REFLECTIVE.hl)
        put_px(f, 3, 27 + c, RAMP_REFLECTIVE.base)
        sheet.paste(f, (c * W, 3 * H))

    # Row 7: COCA (cross-legged seated pose on woven aguayo reading coca leaves + sahumerio)
    head_down = idle_down.crop((0, 0, W, 17))
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        rect(f, 3, 39, 28, 45, RAMP_PONCHO_RED.base)
        hline(f, 3, 28, 41, RAMP_OCHRE_TRIM.hl)
        hline(f, 3, 28, 43, RAMP_TEAL_SWEATER.base)
        f.paste(head_down, (-2, 8), head_down)
        rect(f, 6, 25, 21, 37, RAMP_PONCHO_RED.base)
        hline(f, 6, 21, 29, RAMP_OCHRE_TRIM.hl)
        hline(f, 6, 21, 30, RAMP_CHARCOAL.base)
        hline(f, 5, 22, 36, RAMP_OCHRE_TRIM.base)
        rect(f, 5, 36, 11, 39, RAMP_DARK_PANTS.base)
        rect(f, 16, 36, 22, 39, RAMP_DARK_PANTS.base)
        vline(f, 13, 36, 39, OUTLINE)
        put_px(f, 12, 35, SKIN_ELDER[1]); put_px(f, 15, 35, SKIN_ELDER[1])
        put_px(f, 13, 41, RAMP_OLIVE_UNIFORM.hl)
        put_px(f, 15, 42, RAMP_OLIVE_UNIFORM.base)
        put_px(f, 17, 41, RAMP_OLIVE_UNIFORM.hl)
        rect(f, 23, 38, 26, 40, RAMP_WOOD.shadow)
        enforce_outline(f)
        # Soft incense smoke wisps drawn AFTER outline
        put_px(f, 24 + (c % 2), 34 - c, RAMP_REFLECTIVE.hl)
        put_px(f, 25 - (c % 2), 31 - c, RAMP_REFLECTIVE.base)
        sheet.paste(f, (c * W, 7 * H))
    return sheet


# ==============================================================================
# 14. PERRO CRIOLLO CLEANUP (Clean 16-bit palette without jagged outline spikes)
# ==============================================================================
def clean_dog_sheet() -> None:
    path = os.path.join(CHAR_DIR, "perro_32x32.png")
    img = Image.open(path).convert("RGBA")
    rgb = img.convert("RGB").quantize(colors=16, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGBA")
    px_orig = img.load()
    px_new = rgb.load()
    for y in range(img.height):
        for x in range(img.width):
            if px_orig[x, y][3] < 140:
                px_new[x, y] = (0, 0, 0, 0)
            elif px_orig[x, y][0] < 50 and px_orig[x, y][1] < 50 and px_orig[x, y][2] < 50:
                px_new[x, y] = OUTLINE
    rgb.save(path)
    rgb.resize((rgb.width * 4, rgb.height * 4), Image.NEAREST).save(os.path.join(CHAR_DIR, "perro_32x32_preview.png"))
    print(f"Cleaned {path} ({rgb.size})")


def main() -> None:
    sam = load_samuel_sheet()

    save_character("torrico", build_torrico(sam), export_idle=True)
    save_character("vendedora", build_vendedora(sam), export_idle=True)
    save_character("guardia", build_guardia_act1(sam), export_idle=True)
    save_character("choco", build_choco(sam), export_idle=True)
    save_character("pasajero", build_pasajero(sam), export_idle=True)
    save_character("cebra", build_cebra(sam, vest=False), export_idle=True)

    save_character("cholita", build_cholita(sam), export_idle=False)
    save_character("guardia_municipal", build_guardia_municipal(sam), export_idle=False)
    save_character("cebra_vial", build_cebra_vial(sam), export_idle=False)
    # El abuelito de las palomas se rediseñó en tools/build_city_people.py (no sobrescribir aquí).
    save_character("anticuchera", build_anticuchera(sam), export_idle=False)
    save_character("lustrabotas", build_lustrabotas(sam), export_idle=False)
    save_character("policia_transito", build_policia_transito(sam), export_idle=False)
    save_character("saltenera", build_saltenera(sam), export_idle=False)
    save_character("yatiri", build_yatiri(sam), export_idle=False)

    clean_dog_sheet()


if __name__ == "__main__":
    main()
