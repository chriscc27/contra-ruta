"""Refined Yatiri (Sabio Andino) sprite generator for Contra-Ruta.
Fixes:
- Clear, distinct, wise Andean eyes with expressive obsidian pupils, sclera, and eyelids (no gray smudge / blindfold).
- Natural silver-gray arched brows and mustache placed correctly below the nose (not overwriting eyes in profile).
- Authentic draped Andean poncho with pallay patterns, V-neck, and woven chuspa (coca pouch).
- Dignified, natural elder walking animation (no broken backward peg-leg).
"""

import os
from PIL import Image

CHAR_DIR = "assets/sprites/characters"
OUTLINE = (24, 20, 22, 255)
OUTLINE_SOFT = (50, 42, 44, 255)

# Palettes
SKIN_BASE = (186, 126, 88, 255)
SKIN_SHADOW = (142, 88, 58, 255)
SKIN_HL = (216, 158, 120, 255)

EYE_WHITE = (244, 242, 238, 255)
EYE_PUPIL = (24, 18, 16, 255)
EYE_SHINE = (255, 255, 255, 255)
EYELID_DARK = (52, 34, 28, 255)

HAIR_GRAY_BASE = (185, 190, 195, 255)
HAIR_GRAY_HL = (225, 230, 235, 255)
HAIR_GRAY_SHADOW = (125, 130, 135, 255)

HAT_FELT_BASE = (54, 50, 48, 255)
HAT_FELT_HL = (78, 72, 70, 255)
HAT_FELT_SHADOW = (36, 32, 30, 255)
HAT_BAND_RED = (168, 42, 38, 255)

PONCHO_RED_BASE = (146, 36, 34, 255)
PONCHO_RED_HL = (178, 48, 44, 255)
PONCHO_RED_SHADOW = (108, 26, 26, 255)

PALLAY_GOLD_BASE = (218, 168, 52, 255)
PALLAY_GOLD_HL = (246, 198, 84, 255)
PALLAY_TEAL = (36, 104, 92, 255)

CHUSPA_BASE = (198, 142, 48, 255)
CHUSPA_STRIPE = (168, 42, 38, 255)

PANTS_BASE = (52, 54, 60, 255)
PANTS_HL = (72, 76, 84, 255)
PANTS_SHADOW = (34, 36, 42, 255)

SHOE_BASE = (96, 62, 44, 255)
SHOE_HL = (128, 86, 62, 255)
SHOE_SHADOW = (64, 40, 28, 255)

WOOD_BASE = (136, 92, 56, 255)
WOOD_HL = (174, 124, 82, 255)
WOOD_SHADOW = (92, 60, 36, 255)

W, H = 32, 48


def put(img: Image.Image, x: int, y: int, c):
    if 0 <= x < W and 0 <= y < H:
        img.putpixel((x, y), c)


def hline(img: Image.Image, x1: int, x2: int, y: int, c):
    for x in range(min(x1, x2), max(x1, x2) + 1):
        put(img, x, y, c)


def vline(img: Image.Image, x: int, y1: int, y2: int, c):
    for y in range(min(y1, y2), max(y1, y2) + 1):
        put(img, x, y, c)


def rect(img: Image.Image, x1: int, y1: int, x2: int, y2: int, c):
    for y in range(min(y1, y2), max(y1, y2) + 1):
        for x in range(min(x1, x2), max(x1, x2) + 1):
            put(img, x, y, c)


def draw_hat(img: Image.Image, bob: int, is_side: bool):
    y0 = max(0, 1 + bob)
    if not is_side:
        # Crown
        hline(img, 12, 19, y0, OUTLINE)
        hline(img, 11, 20, y0 + 1, HAT_FELT_HL)
        put(img, 15, y0 + 1, HAT_FELT_SHADOW)
        put(img, 16, y0 + 1, HAT_FELT_SHADOW)
        put(img, 10, y0 + 1, OUTLINE); put(img, 21, y0 + 1, OUTLINE)
        hline(img, 11, 20, y0 + 2, HAT_FELT_BASE)
        hline(img, 12, 15, y0 + 2, HAT_FELT_HL)
        put(img, 10, y0 + 2, OUTLINE); put(img, 21, y0 + 2, OUTLINE)
        hline(img, 11, 20, y0 + 3, HAT_FELT_BASE)
        put(img, 10, y0 + 3, OUTLINE); put(img, 21, y0 + 3, OUTLINE)
        # Band
        hline(img, 10, 21, y0 + 4, HAT_BAND_RED)
        put(img, 14, y0 + 4, PALLAY_GOLD_BASE); put(img, 17, y0 + 4, PALLAY_GOLD_BASE)
        put(img, 9, y0 + 4, OUTLINE); put(img, 22, y0 + 4, OUTLINE)
        # Brim
        hline(img, 7, 24, y0 + 5, HAT_FELT_BASE)
        hline(img, 10, 21, y0 + 5, HAT_FELT_HL)
        put(img, 6, y0 + 5, OUTLINE); put(img, 25, y0 + 5, OUTLINE)
        hline(img, 7, 24, y0 + 6, OUTLINE)
        # Lluch'u earflaps hanging under hat brim
        for ex in (8, 22):
            rect(img, ex, y0 + 7, ex + 1, y0 + 12, PONCHO_RED_BASE)
            put(img, ex, y0 + 9, PALLAY_GOLD_BASE)
            put(img, ex + 1, y0 + 11, PALLAY_TEAL)
            put(img, ex, y0 + 13, PALLAY_GOLD_BASE) # tassel
            put(img, ex - 1, y0 + 7, OUTLINE); put(img, ex + 2, y0 + 7, OUTLINE)
            put(img, ex - 1, y0 + 12, OUTLINE); put(img, ex + 2, y0 + 12, OUTLINE)
    else:
        # Profile hat
        hline(img, 12, 19, y0, OUTLINE)
        hline(img, 11, 20, y0 + 1, HAT_FELT_HL)
        put(img, 10, y0 + 1, OUTLINE); put(img, 21, y0 + 1, OUTLINE)
        hline(img, 11, 20, y0 + 2, HAT_FELT_BASE)
        hline(img, 13, 17, y0 + 2, HAT_FELT_HL)
        put(img, 10, y0 + 2, OUTLINE); put(img, 21, y0 + 2, OUTLINE)
        hline(img, 11, 20, y0 + 3, HAT_FELT_BASE)
        put(img, 10, y0 + 3, OUTLINE); put(img, 21, y0 + 3, OUTLINE)
        # Band
        hline(img, 10, 21, y0 + 4, HAT_BAND_RED)
        put(img, 15, y0 + 4, PALLAY_GOLD_BASE)
        put(img, 9, y0 + 4, OUTLINE); put(img, 22, y0 + 4, OUTLINE)
        # Brim
        hline(img, 8, 23, y0 + 5, HAT_FELT_BASE)
        hline(img, 11, 21, y0 + 5, HAT_FELT_HL)
        put(img, 7, y0 + 5, OUTLINE); put(img, 24, y0 + 5, OUTLINE)
        hline(img, 8, 23, y0 + 6, OUTLINE)
        # Lluch'u earflap
        rect(img, 12, y0 + 7, 14, y0 + 12, PONCHO_RED_BASE)
        put(img, 13, y0 + 9, PALLAY_GOLD_BASE)
        put(img, 13, y0 + 13, PALLAY_GOLD_BASE)


def draw_face_front(img: Image.Image, bob: int):
    y0 = bob
    # Base skin area: x=10..21, y=7..16
    rect(img, 10, 7 + y0, 21, 16 + y0, SKIN_BASE)
    # Forehead shadow under hat brim
    hline(img, 10, 21, 7 + y0, SKIN_SHADOW)
    # Wisdom creases
    hline(img, 13, 18, 8 + y0, SKIN_SHADOW)

    # Silver arched brows
    hline(img, 11, 13, 9 + y0, HAIR_GRAY_BASE)
    put(img, 12, 9 + y0, HAIR_GRAY_HL)
    hline(img, 18, 20, 9 + y0, HAIR_GRAY_BASE)
    put(img, 19, 9 + y0, HAIR_GRAY_HL)

    # Upper eyelid / crease
    hline(img, 11, 13, 10 + y0, EYELID_DARK)
    hline(img, 18, 20, 10 + y0, EYELID_DARK)

    # CLEAR EXPRESSIVE LIVING EYES:
    # Left eye (x=11..13, y=11..12)
    put(img, 11, 11 + y0, EYE_WHITE)
    put(img, 12, 11 + y0, EYE_PUPIL)
    put(img, 13, 11 + y0, EYE_WHITE)
    put(img, 11, 12 + y0, EYE_WHITE)
    put(img, 12, 12 + y0, EYE_PUPIL)
    put(img, 13, 12 + y0, SKIN_SHADOW)
    put(img, 12, 11 + y0, EYE_SHINE) # sparkle in gaze

    # Right eye (x=18..20, y=11..12)
    put(img, 18, 11 + y0, EYE_WHITE)
    put(img, 19, 11 + y0, EYE_PUPIL)
    put(img, 20, 11 + y0, EYE_WHITE)
    put(img, 18, 12 + y0, EYE_WHITE)
    put(img, 19, 12 + y0, EYE_PUPIL)
    put(img, 20, 12 + y0, SKIN_SHADOW)
    put(img, 19, 11 + y0, EYE_SHINE) # sparkle

    # Nose
    put(img, 15, 11 + y0, SKIN_HL)
    put(img, 16, 11 + y0, SKIN_BASE)
    put(img, 15, 12 + y0, SKIN_HL)
    put(img, 16, 12 + y0, SKIN_BASE)
    put(img, 14, 13 + y0, SKIN_SHADOW)
    put(img, 15, 13 + y0, SKIN_BASE)
    put(img, 16, 13 + y0, SKIN_BASE)
    put(img, 17, 13 + y0, SKIN_SHADOW)

    # Cheeks
    put(img, 10, 12 + y0, SKIN_SHADOW); put(img, 21, 12 + y0, SKIN_SHADOW)
    put(img, 10, 13 + y0, SKIN_SHADOW); put(img, 21, 13 + y0, SKIN_SHADOW)

    # Silver Mustache (neat, dignified, below nose at y=14..15)
    hline(img, 13, 18, 14 + y0, HAIR_GRAY_BASE)
    put(img, 14, 14 + y0, HAIR_GRAY_HL)
    put(img, 17, 14 + y0, HAIR_GRAY_HL)
    hline(img, 12, 13, 15 + y0, HAIR_GRAY_BASE)
    hline(img, 18, 19, 15 + y0, HAIR_GRAY_BASE)
    put(img, 11, 15 + y0, HAIR_GRAY_SHADOW)
    put(img, 20, 15 + y0, HAIR_GRAY_SHADOW)

    # Chin & jaw
    hline(img, 14, 17, 16 + y0, SKIN_SHADOW)

    # Head outlines
    vline(img, 9, 8 + y0, 15 + y0, OUTLINE)
    vline(img, 22, 8 + y0, 15 + y0, OUTLINE)
    hline(img, 11, 20, 17 + y0, OUTLINE)


def draw_face_side(img: Image.Image, bob: int):
    y0 = bob
    # Base skin x=14..22, y=7..16
    rect(img, 14, 7 + y0, 21, 16 + y0, SKIN_BASE)
    hline(img, 14, 21, 7 + y0, SKIN_SHADOW)

    # Brow
    hline(img, 18, 20, 9 + y0, HAIR_GRAY_BASE)
    put(img, 19, 9 + y0, HAIR_GRAY_HL)

    # Upper lid
    hline(img, 18, 21, 10 + y0, EYELID_DARK)

    # Profile Eye (clear, sharp gaze at x=19..20, y=11..12)
    put(img, 18, 11 + y0, SKIN_BASE)
    put(img, 19, 11 + y0, EYE_WHITE)
    put(img, 20, 11 + y0, EYE_PUPIL)
    put(img, 19, 12 + y0, EYE_WHITE)
    put(img, 20, 12 + y0, EYE_PUPIL)
    put(img, 20, 11 + y0, EYE_SHINE)

    # Nose profile sticking forward at x=22
    put(img, 22, 12 + y0, SKIN_BASE)
    put(img, 22, 13 + y0, SKIN_BASE)
    put(img, 23, 13 + y0, OUTLINE)
    put(img, 21, 13 + y0, SKIN_SHADOW)

    # Mustache profile below nose
    hline(img, 19, 22, 14 + y0, HAIR_GRAY_BASE)
    put(img, 21, 14 + y0, HAIR_GRAY_HL)
    put(img, 23, 14 + y0, OUTLINE)
    hline(img, 20, 22, 15 + y0, HAIR_GRAY_BASE)
    put(img, 23, 15 + y0, OUTLINE)

    # Jaw & chin
    put(img, 20, 16 + y0, SKIN_SHADOW)
    put(img, 21, 16 + y0, OUTLINE)
    hline(img, 14, 20, 17 + y0, OUTLINE)


def draw_face_up(img: Image.Image, bob: int):
    y0 = bob
    # Gray hair visible under hat from behind
    rect(img, 10, 7 + y0, 21, 15 + y0, HAIR_GRAY_BASE)
    hline(img, 11, 20, 8 + y0, HAIR_GRAY_HL)
    hline(img, 10, 21, 15 + y0, HAIR_GRAY_SHADOW)
    vline(img, 9, 8 + y0, 15 + y0, OUTLINE)
    vline(img, 22, 8 + y0, 15 + y0, OUTLINE)
    hline(img, 10, 21, 16 + y0, OUTLINE)


def draw_poncho_front(img: Image.Image, bob: int):
    y0 = bob
    # Draped shoulders to hem (y=17..33)
    # Natural trapezoid draping
    for y in range(17 + y0, 34 + y0):
        dy = y - (17 + y0)
        # Width curves naturally out then slightly tapers
        hw = min(11, 7 + dy) if dy < 5 else min(11, 11 - (dy - 12) // 4 if dy > 12 else 11)
        x1 = 16 - hw
        x2 = 16 + hw
        for x in range(x1, x2 + 1):
            if x == x1 or x == x2 or y == 33 + y0:
                put(img, x, y, OUTLINE)
            elif dy == 0 and 14 <= x <= 17:
                put(img, x, y, (230, 225, 215, 255)) # Cream shirt collar V
            elif dy in (4, 9, 13):
                # Pallay gold band
                put(img, x, y, PALLAY_GOLD_HL if x % 3 == 0 else PALLAY_GOLD_BASE)
            elif dy in (5, 10):
                # Pallay teal/emerald band
                put(img, x, y, PALLAY_TEAL if (x + dy) % 2 == 0 else OUTLINE_SOFT)
            elif x < 12:
                put(img, x, y, PONCHO_RED_HL)
            elif x > 20:
                put(img, x, y, PONCHO_RED_SHADOW)
            else:
                put(img, x, y, PONCHO_RED_BASE)

    # Chuspa (coca pouch): diagonal strap from (20, 17+y0) down to (10, 27+y0)
    for i in range(11):
        sx = 20 - i
        sy = 17 + y0 + i
        put(img, sx, sy, CHUSPA_STRIPE)
        put(img, sx - 1, sy, PALLAY_GOLD_BASE)

    # Pouch at left hip
    rect(img, 7, 27 + y0, 11, 32 + y0, CHUSPA_BASE)
    hline(img, 7, 11, 29 + y0, CHUSPA_STRIPE)
    put(img, 9, 33 + y0, PALLAY_GOLD_BASE) # tassel
    # Outline around pouch
    vline(img, 6, 27 + y0, 32 + y0, OUTLINE)
    vline(img, 12, 27 + y0, 32 + y0, OUTLINE)
    hline(img, 7, 11, 33 + y0, OUTLINE)


def draw_poncho_side(img: Image.Image, bob: int):
    y0 = bob
    # Side drape follows torso naturally: x=9..23, y=17..33
    for y in range(17 + y0, 34 + y0):
        dy = y - (17 + y0)
        x1 = max(8, 13 - dy // 2) if dy < 6 else 10
        x2 = min(23, 18 + dy // 3)
        for x in range(x1, x2 + 1):
            if x == x1 or x == x2 or y == 33 + y0:
                put(img, x, y, OUTLINE)
            elif dy in (4, 9, 13):
                put(img, x, y, PALLAY_GOLD_HL if x % 2 == 0 else PALLAY_GOLD_BASE)
            elif dy in (5, 10):
                put(img, x, y, PALLAY_TEAL)
            elif x >= 17:
                put(img, x, y, PONCHO_RED_HL)
            else:
                put(img, x, y, PONCHO_RED_SHADOW)


def draw_poncho_up(img: Image.Image, bob: int):
    y0 = bob
    for y in range(17 + y0, 34 + y0):
        dy = y - (17 + y0)
        hw = min(11, 7 + dy) if dy < 5 else 11
        x1 = 16 - hw
        x2 = 16 + hw
        for x in range(x1, x2 + 1):
            if x == x1 or x == x2 or y == 33 + y0:
                put(img, x, y, OUTLINE)
            elif dy in (4, 9, 13):
                put(img, x, y, PALLAY_GOLD_HL if x % 3 == 0 else PALLAY_GOLD_BASE)
            elif dy in (5, 10):
                put(img, x, y, PALLAY_TEAL)
            elif x < 12:
                put(img, x, y, PONCHO_RED_HL)
            elif x > 20:
                put(img, x, y, PONCHO_RED_SHADOW)
            else:
                put(img, x, y, PONCHO_RED_BASE)


def draw_staff_front(img: Image.Image, bob: int):
    y0 = bob
    # Staff in left hand at x=26..27
    vline(img, 26, 18 + y0, 44, WOOD_BASE)
    vline(img, 27, 18 + y0, 44, WOOD_SHADOW)
    # Brass/bone handle at top
    put(img, 25, 18 + y0, PALLAY_GOLD_HL)
    put(img, 26, 17 + y0, PALLAY_GOLD_HL)
    put(img, 27, 17 + y0, PALLAY_GOLD_BASE)
    # Hand holding staff
    rect(img, 24, 25 + y0, 26, 27 + y0, SKIN_BASE)
    put(img, 25, 25 + y0, SKIN_HL)
    put(img, 24, 27 + y0, OUTLINE)


def draw_staff_side(img: Image.Image, bob: int, frame: int):
    y0 = bob
    # Staff held slightly forward, plant synchronized with stride
    sx = 23 if frame in (0, 2) else 22
    vline(img, sx, 18 + y0, 44, WOOD_BASE)
    put(img, sx + 1, 18 + y0, WOOD_SHADOW)
    # Handle
    put(img, sx - 1, 18 + y0, PALLAY_GOLD_HL)
    put(img, sx, 17 + y0, PALLAY_GOLD_HL)
    # Hand
    rect(img, sx - 2, 25 + y0, sx, 27 + y0, SKIN_BASE)


def draw_legs_front(img: Image.Image, frame: int):
    # Front walk frames (0, 1, 2, 3)
    # Frame 0: Left leg forward
    # Frame 1: Center passing
    # Frame 2: Right leg forward
    # Frame 3: Center passing
    # Dark trousers x=11..14 (left) and x=17..20 (right)
    if frame == 0:
        # Left leg slightly lower/stepped, right leg back
        rect(img, 11, 34, 14, 42, PANTS_BASE)
        rect(img, 17, 34, 20, 41, PANTS_SHADOW)
        # Shoes
        rect(img, 10, 43, 14, 45, SHOE_BASE)
        hline(img, 9, 14, 45, SHOE_SHADOW)
        rect(img, 17, 42, 21, 44, SHOE_SHADOW)
        hline(img, 17, 21, 44, OUTLINE)
    elif frame == 2:
        # Right leg stepped
        rect(img, 11, 34, 14, 41, PANTS_SHADOW)
        rect(img, 17, 34, 20, 42, PANTS_BASE)
        # Shoes
        rect(img, 11, 42, 15, 44, SHOE_SHADOW)
        hline(img, 11, 15, 44, OUTLINE)
        rect(img, 17, 43, 21, 45, SHOE_BASE)
        hline(img, 17, 22, 45, SHOE_SHADOW)
    else:
        # Neutral / passing
        rect(img, 11, 34, 14, 42, PANTS_BASE)
        rect(img, 17, 34, 20, 42, PANTS_BASE)
        rect(img, 10, 43, 14, 45, SHOE_BASE)
        hline(img, 9, 14, 45, SHOE_SHADOW)
        rect(img, 17, 43, 21, 45, SHOE_BASE)
        hline(img, 17, 22, 45, SHOE_SHADOW)

    # Leg outlines
    vline(img, 10, 34, 44, OUTLINE)
    vline(img, 15, 34, 42, OUTLINE)
    vline(img, 16, 34, 42, OUTLINE)
    vline(img, 21, 34, 44, OUTLINE)


def draw_legs_side(img: Image.Image, frame: int):
    # DIGNIFIED ELDER STRIDE:
    # Frame 0: Front foot forward, rear foot steady (both on ground)
    # Frame 1: Passing pose, rear foot softly passing at y=44
    # Frame 2: Opposite stride, front foot planted
    # Frame 3: Passing pose
    if frame == 0:
        # Front leg forward (right)
        rect(img, 16, 34, 20, 42, PANTS_BASE)
        rect(img, 16, 43, 22, 45, SHOE_BASE)
        hline(img, 15, 23, 45, SHOE_SHADOW)
        # Rear leg (left) back
        rect(img, 10, 34, 14, 42, PANTS_SHADOW)
        rect(img, 9, 42, 13, 44, SHOE_SHADOW)
        hline(img, 8, 13, 44, OUTLINE)
        # Outlines
        vline(img, 9, 34, 43, OUTLINE); vline(img, 15, 34, 42, OUTLINE)
        vline(img, 21, 34, 44, OUTLINE)
    elif frame == 1:
        # Passing: straight leg at x=14..18
        rect(img, 13, 34, 18, 42, PANTS_BASE)
        rect(img, 12, 43, 19, 45, SHOE_BASE)
        hline(img, 12, 20, 45, SHOE_SHADOW)
        vline(img, 12, 34, 44, OUTLINE); vline(img, 19, 34, 44, OUTLINE)
    elif frame == 2:
        # Opposite stride
        rect(img, 11, 34, 15, 42, PANTS_BASE)
        rect(img, 10, 43, 16, 45, SHOE_BASE)
        hline(img, 9, 17, 45, SHOE_SHADOW)
        # Front leg forward
        rect(img, 17, 34, 21, 42, PANTS_SHADOW)
        rect(img, 17, 42, 22, 44, SHOE_SHADOW)
        hline(img, 16, 22, 44, OUTLINE)
        vline(img, 10, 34, 44, OUTLINE); vline(img, 16, 34, 42, OUTLINE)
        vline(img, 22, 34, 44, OUTLINE)
    else:
        # Passing
        rect(img, 14, 34, 19, 42, PANTS_BASE)
        rect(img, 13, 43, 20, 45, SHOE_BASE)
        hline(img, 13, 21, 45, SHOE_SHADOW)
        vline(img, 13, 34, 44, OUTLINE); vline(img, 20, 34, 44, OUTLINE)


def render_yatiri_sheet() -> Image.Image:
    sheet = Image.new("RGBA", (128, 384), (0, 0, 0, 0))

    # Row 0: Walk Front (Down)
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bob = 1 if c in (0, 2) else 0
        draw_legs_front(f, c)
        draw_poncho_front(f, bob)
        draw_face_front(f, bob)
        draw_hat(f, bob, is_side=False)
        draw_staff_front(f, bob)
        sheet.paste(f, (c * W, 0 * H))

    # Row 1: Walk Up (Back)
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bob = 1 if c in (0, 2) else 0
        draw_legs_front(f, c)
        draw_poncho_up(f, bob)
        draw_face_up(f, bob)
        draw_hat(f, bob, is_side=False)
        sheet.paste(f, (c * W, 1 * H))

    # Row 2: Walk Side (Profile)
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bob = 1 if c in (0, 2) else 0
        draw_legs_side(f, c)
        draw_poncho_side(f, bob)
        draw_face_side(f, bob)
        draw_hat(f, bob, is_side=True)
        draw_staff_side(f, bob, c)
        sheet.paste(f, (c * W, 2 * H))

    # Row 3: Ch'alla (Ritual blessing / sprinkling alcohol)
    # Base from front idle, right hand raises a ceramic k'ero / vessel
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        draw_legs_front(f, 1)
        draw_poncho_front(f, 0)
        draw_face_front(f, 0)
        draw_hat(f, 0, is_side=False)
        # Left hand holds staff
        draw_staff_front(f, 0)
        # Right hand raises k'ero vessel at x=4..7, y=19..24
        rect(f, 3, 20, 6, 24, WOOD_BASE)
        put(f, 4, 19, PALLAY_GOLD_BASE)
        put(f, 5, 19, PALLAY_GOLD_HL)
        rect(f, 7, 22, 9, 24, SKIN_BASE) # Hand
        # Sprinkled sacred droplets
        drop_x = 2 - (c % 2)
        drop_y = 23 + c * 2
        put(f, drop_x, drop_y, (220, 240, 255, 255))
        put(f, drop_x + 1, drop_y + 1, (160, 210, 255, 200))
        sheet.paste(f, (c * W, 3 * H))

    # Row 4: Idle Down (Front)
    # Subtle breathing at c=2
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bob = 1 if c == 2 else 0
        draw_legs_front(f, 1)
        draw_poncho_front(f, bob)
        draw_face_front(f, bob)
        draw_hat(f, bob, is_side=False)
        draw_staff_front(f, bob)
        sheet.paste(f, (c * W, 4 * H))

    # Row 5: Idle Up (Back)
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bob = 1 if c == 2 else 0
        draw_legs_front(f, 1)
        draw_poncho_up(f, bob)
        draw_face_up(f, bob)
        draw_hat(f, bob, is_side=False)
        sheet.paste(f, (c * W, 5 * H))

    # Row 6: Idle Side (Profile)
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bob = 1 if c == 2 else 0
        draw_legs_side(f, 1)
        draw_poncho_side(f, bob)
        draw_face_side(f, bob)
        draw_hat(f, bob, is_side=True)
        draw_staff_side(f, bob, 1)
        sheet.paste(f, (c * W, 6 * H))

    # Row 7: Coca Reading (Seated cross-legged on woven aguayo)
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        # Woven aguayo mat on ground (y=40..46, x=2..29)
        rect(f, 2, 40, 29, 46, PONCHO_RED_BASE)
        hline(f, 2, 29, 41, PALLAY_GOLD_BASE)
        hline(f, 2, 29, 43, PALLAY_TEAL)
        hline(f, 2, 29, 45, PALLAY_GOLD_HL)
        # Crossed legs (x=5..26, y=34..39)
        rect(f, 5, 34, 12, 39, PANTS_BASE)
        rect(f, 19, 34, 26, 39, PANTS_BASE)
        rect(f, 12, 36, 19, 39, PANTS_SHADOW)
        # Shoes tucked
        rect(f, 4, 38, 7, 40, SHOE_BASE)
        rect(f, 24, 38, 27, 40, SHOE_BASE)
        # Seated poncho (y=21..34)
        for y in range(21, 35):
            dy = y - 21
            hw = min(11, 8 + dy // 2)
            for x in range(16 - hw, 16 + hw + 1):
                if x == 16 - hw or x == 16 + hw or y == 34:
                    put(f, x, y, OUTLINE)
                elif dy in (3, 7, 11):
                    put(f, x, y, PALLAY_GOLD_BASE)
                elif dy in (4, 8):
                    put(f, x, y, PALLAY_TEAL)
                elif x < 12:
                    put(f, x, y, PONCHO_RED_HL)
                elif x > 20:
                    put(f, x, y, PONCHO_RED_SHADOW)
                else:
                    put(f, x, y, PONCHO_RED_BASE)
        # Head tilted slightly down towards coca
        draw_face_front(f, 4)
        draw_hat(f, 4, is_side=False)
        # Hands resting on coca cloth
        rect(f, 11, 34, 13, 36, SKIN_BASE)
        rect(f, 18, 34, 20, 36, SKIN_BASE)
        # Coca leaves on center aguayo (green specks)
        put(f, 14, 42, (64, 148, 64, 255))
        put(f, 16, 41, (48, 128, 48, 255))
        put(f, 17, 43, (80, 164, 80, 255))
        put(f, 15, 44, (56, 138, 56, 255))
        # Small clay incense burner (sahumerio) on right side (x=24..27, y=38..41)
        rect(f, 24, 39, 27, 42, (140, 84, 52, 255))
        put(f, 25, 38, (255, 120, 40, 255)) # coal ember glow
        # Sacred smoke wisp
        smoke_x = 25 + (c % 2)
        smoke_y = 35 - c * 2
        put(f, smoke_x, smoke_y, (220, 220, 230, 200))
        put(f, smoke_x + 1, smoke_y - 1, (240, 240, 250, 160))

        sheet.paste(f, (c * W, 7 * H))

    return sheet


if __name__ == "__main__":
    sheet = render_yatiri_sheet()
    sheet.save(os.path.join(CHAR_DIR, "yatiri_32x48.png"))
    prev = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    prev.save(os.path.join(CHAR_DIR, "yatiri_32x48_preview.png"))
    print("Yatiri refined successfully!")
