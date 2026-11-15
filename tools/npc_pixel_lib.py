"""Shared 16-bit character pixel-art builder anchored to Samuel Villca's anatomy.

Every character produced by this module uses the exact 32x48 cell grid (128x384,
4 columns x 8 rows), 3.2-head orthographic proportions, 2x2 sclera+pupil eyes,
1px dark perimeter outline, and muted earthy La Paz urban palette matching
Samuel Villca and Fiscal Valdivia.
"""

from __future__ import annotations

import os
from PIL import Image

W, H = 32, 48
SHEET_W, SHEET_H = W * 4, H * 8

OUTLINE = (18, 14, 20, 255)
OUTLINE_SOFT = (34, 28, 36, 255)
EYE_WHITE = (240, 240, 244, 255)
EYE_PUPIL = (16, 14, 20, 255)

# Canonical Andean skin ramps (matching Samuel & Valdivia)
SKIN_DEFAULT = (
    (214, 156, 114, 255),  # hl
    (209, 150, 106, 255),  # light
    (201, 137, 91, 255),   # mid
    (151, 116, 95, 255),   # shadow
    (116, 82, 64, 255),    # dark
)

SKIN_WARM = (
    (218, 160, 116, 255),
    (206, 146, 102, 255),
    (190, 128, 84, 255),
    (148, 108, 84, 255),
    (112, 78, 58, 255),
)

SKIN_ELDER = (
    (204, 154, 120, 255),
    (194, 142, 106, 255),
    (176, 124, 90, 255),
    (142, 106, 86, 255),
    (108, 76, 60, 255),
)


class Ramp:
    """4-tone pixel shading ramp (hl, base, shadow, dark)."""

    def __init__(self, hl, base, shadow, dark=None):
        self.hl = hl
        self.base = base
        self.shadow = shadow
        self.dark = dark if dark is not None else OUTLINE


# Curated muted Paceño urban material ramps
RAMP_HAIR_BLACK = Ramp((44, 34, 38, 255), (24, 20, 24, 255), (14, 12, 16, 255), OUTLINE)
RAMP_HAIR_DARK_BROWN = Ramp((72, 52, 42, 255), (48, 34, 28, 255), (30, 22, 18, 255), OUTLINE)
RAMP_HAIR_GRAY = Ramp((196, 194, 202, 255), (154, 150, 160, 255), (104, 100, 110, 255), (66, 62, 72, 255))
RAMP_HAIR_WHITE = Ramp((224, 222, 228, 255), (188, 186, 194, 255), (138, 134, 144, 255), (86, 82, 92, 255))

RAMP_OLIVE_VEST = Ramp((124, 130, 88, 255), (96, 102, 66, 255), (68, 72, 46, 255), (44, 46, 30, 255))
RAMP_OLIVE_UNIFORM = Ramp((98, 122, 78, 255), (72, 94, 56, 255), (50, 66, 38, 255), (32, 44, 24, 255))
RAMP_BEIGE_SHIRT = Ramp((216, 204, 180, 255), (186, 174, 150, 255), (142, 130, 110, 255), (96, 86, 72, 255))
RAMP_CREAM_APRON = Ramp((224, 218, 206, 255), (198, 190, 176, 255), (158, 150, 138, 255), (112, 104, 96, 255))
RAMP_NAVY = Ramp((60, 74, 102, 255), (42, 52, 76, 255), (28, 36, 54, 255), (18, 22, 34, 255))
RAMP_SLATE_DENIM = Ramp((78, 96, 124, 255), (56, 70, 94, 255), (38, 48, 68, 255), (24, 30, 44, 255))
RAMP_HV_LIME = Ramp((182, 206, 88, 255), (148, 176, 62, 255), (108, 132, 44, 255), (70, 88, 28, 255))
RAMP_HV_ORANGE = Ramp((216, 124, 66, 255), (184, 94, 44, 255), (138, 66, 30, 255), (92, 42, 20, 255))
RAMP_REFLECTIVE = Ramp((236, 240, 242, 255), (198, 206, 212, 255), (144, 152, 160, 255), (94, 100, 108, 255))

RAMP_BROWN_JACKET = Ramp((124, 90, 68, 255), (96, 68, 50, 255), (68, 48, 34, 255), (44, 30, 22, 255))
RAMP_BROWN_HAT = Ramp((126, 92, 70, 255), (94, 68, 50, 255), (66, 46, 34, 255), (42, 28, 20, 255))
RAMP_CAP_GOLD = Ramp((218, 172, 66, 255), (186, 140, 46, 255), (140, 102, 32, 255), (90, 64, 20, 255))
RAMP_TEAL_SWEATER = Ramp((98, 138, 128, 255), (72, 108, 98, 255), (48, 76, 70, 255), (30, 48, 44, 255))
RAMP_BURGUNDY = Ramp((138, 66, 72, 255), (106, 48, 54, 255), (74, 32, 38, 255), (48, 20, 24, 255))
RAMP_CRIMSON_POLLERA = Ramp((184, 58, 64, 255), (146, 38, 46, 255), (104, 24, 32, 255), (68, 16, 20, 255))
RAMP_PLUM_POLLERA = Ramp((96, 62, 76, 255), (72, 44, 56, 255), (50, 30, 38, 255), (32, 18, 24, 255))
RAMP_SLATE_POLLERA = Ramp((78, 96, 120, 255), (56, 72, 92, 255), (38, 50, 66, 255), (24, 32, 44, 255))
RAMP_ROYAL_BLOUSE = Ramp((84, 118, 176, 255), (56, 86, 142, 255), (38, 60, 104, 255), (24, 38, 68, 255))
RAMP_BOMBIN_GRAY = Ramp((166, 170, 178, 255), (128, 132, 140, 255), (90, 94, 102, 255), (54, 56, 64, 255))

RAMP_MANTA_VICUNA = Ramp((156, 122, 90, 255), (124, 94, 68, 255), (90, 66, 46, 255), (58, 42, 30, 255))
RAMP_PONCHO_RED = Ramp((164, 68, 54, 255), (128, 46, 36, 255), (90, 30, 24, 255), (56, 18, 16, 255))
RAMP_OCHRE_TRIM = Ramp((210, 164, 82, 255), (174, 130, 58, 255), (128, 92, 38, 255), (82, 58, 24, 255))
RAMP_CHARCOAL = Ramp((84, 82, 90, 255), (58, 56, 64, 255), (40, 38, 44, 255), (24, 22, 28, 255))
RAMP_SLATE_PANTS = Ramp((92, 94, 104, 255), (68, 70, 78, 255), (48, 50, 56, 255), (30, 32, 36, 255))
RAMP_DARK_PANTS = Ramp((64, 60, 62, 255), (46, 42, 44, 255), (32, 28, 30, 255), (20, 18, 20, 255))
RAMP_JUTE = Ramp((196, 166, 118, 255), (164, 134, 90, 255), (124, 98, 64, 255), (82, 64, 42, 255))
RAMP_SHOES_DARK = Ramp((78, 70, 68, 255), (46, 40, 38, 255), (28, 24, 24, 255), (16, 14, 16, 255))
RAMP_SHOES_BROWN = Ramp((108, 78, 58, 255), (78, 54, 40, 255), (52, 36, 26, 255), (32, 22, 16, 255))
RAMP_ZEBRA_WHITE = Ramp((226, 222, 214, 255), (196, 192, 182, 255), (154, 150, 142, 255), (108, 104, 98, 255))
RAMP_WOOD = Ramp((156, 110, 72, 255), (122, 82, 52, 255), (86, 56, 34, 255), (54, 34, 20, 255))


def load_samuel_sheet(path: str = "assets/sprites/characters/samuel_villca_32x48.png") -> Image.Image:
    return Image.open(path).convert("RGBA")


def is_skin(c: tuple[int, int, int, int]) -> bool:
    r, g, b, a = c
    return a > 20 and r > 110 and g > 75 and b > 45 and r > b + 15 and (r - b) > 20


def is_jeans(c: tuple[int, int, int, int]) -> bool:
    r, g, b, a = c
    return a > 20 and b > r + 12 and b > 60


def is_jacket(c: tuple[int, int, int, int]) -> bool:
    r, g, b, a = c
    return a > 20 and b >= r and r < 60 and g < 60 and b <= 80 and max(r, g, b) > 22


def is_shoe_light(c: tuple[int, int, int, int]) -> bool:
    r, g, b, a = c
    return a > 20 and r > 105 and abs(r - g) < 25 and abs(g - b) < 25


def is_dark_outline_or_hair(c: tuple[int, int, int, int]) -> bool:
    r, g, b, a = c
    return a > 20 and max(r, g, b) <= 30


def get_frame_bob(src: Image.Image) -> int:
    """Detect the 0 or 1px vertical breathing/stride offset of a Samuel cell."""
    for y in range(48):
        for x in range(32):
            if src.getpixel((x, y))[3] > 20:
                return y - 2  # baseline Idle Down/Side top_y is 2
    return 0


def is_perimeter(src: Image.Image, x: int, y: int) -> bool:
    """True if pixel (x,y) touches any transparent neighbor (4-connected)."""
    for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        nx, ny = x + dx, y + dy
        if nx < 0 or nx >= W or ny < 0 or ny >= H or src.getpixel((nx, ny))[3] <= 20:
            return True
    return False


def map_skin(c: tuple[int, int, int, int], skin_ramp) -> tuple[int, int, int, int]:
    r, g, b, _ = c
    if r >= 205 and g >= 145:
        return skin_ramp[1]
    if r >= 190:
        return skin_ramp[2]
    if r >= 135:
        return skin_ramp[3]
    return skin_ramp[4]


def map_ramp(lum: float, ramp: Ramp, low: float, high: float) -> tuple[int, int, int, int]:
    if high <= low:
        return ramp.base
    t = (lum - low) / (high - low)
    if t >= 0.68:
        return ramp.hl
    if t >= 0.34:
        return ramp.base
    if t >= 0.12:
        return ramp.shadow
    return ramp.dark


def recolor_from_samuel(
    src: Image.Image,
    row: int,
    col: int,
    *,
    skin_ramp=SKIN_DEFAULT,
    hair_ramp: Ramp = RAMP_HAIR_BLACK,
    torso_ramp: Ramp = RAMP_NAVY,
    pants_ramp: Ramp = RAMP_DARK_PANTS,
    shoe_ramp: Ramp = RAMP_SHOES_DARK,
    keep_white_shoes: bool = False,
) -> Image.Image:
    """Recolor a single 32x48 Samuel cell into clean quantized 16-bit ramps."""
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px_src = src.load()
    px_out = out.load()

    for y in range(H):
        for x in range(W):
            c = px_src[x, y]
            if c[3] <= 20:
                continue
            r, g, b, _ = c
            lum = 0.299 * r + 0.587 * g + 0.114 * b

            # Preserve crisp perimeter outline everywhere
            if is_perimeter(src, x, y) and max(r, g, b) <= 65:
                px_out[x, y] = OUTLINE
                continue

            # Eye whites
            if y < 17 and r > 185 and g > 185 and b > 185:
                px_out[x, y] = EYE_WHITE
                continue

            # Skin (head + hands + ankles in walk)
            if is_skin(c):
                px_out[x, y] = map_skin(c, skin_ramp)
                continue

            # Shirt collar pixel in neck region (61,45,46)
            if y in (16, 17, 18) and r == 61 and g == 45 and b == 46:
                px_out[x, y] = torso_ramp.shadow
                continue

            # Head region (y < 16)
            if y < 16:
                # Keep 2x2 eye pupils dark (including shaded iris pixels from Samuel base)
                is_eye_down = row in (0, 4) and y in (11, 12, 13) and x in (11, 12, 13, 18, 19, 20, 21)
                is_eye_side = row in (2, 3, 6, 7) and y in (9, 10, 11, 12) and x in (18, 19, 20, 21)
                if (is_eye_down or is_eye_side) and (max(r, g, b) <= 30 or (r < 110 and g < 110 and b < 130 and not is_skin(c))):
                    px_out[x, y] = EYE_PUPIL
                elif max(r, g, b) <= 30:
                    # Interior hair shading: light top-left, shadow lower-right
                    if y <= 5 and 11 <= x <= 18:
                        px_out[x, y] = hair_ramp.hl
                    elif y <= 9 or (row in (1, 5) and y <= 11):
                        px_out[x, y] = hair_ramp.base
                    else:
                        px_out[x, y] = hair_ramp.shadow
                else:
                    px_out[x, y] = map_ramp(lum, hair_ramp, 10, 60)
                continue

            # Shoes region (y >= 42)
            if y >= 42:
                if keep_white_shoes and is_shoe_light(c):
                    px_out[x, y] = c
                elif max(r, g, b) <= 18:
                    px_out[x, y] = OUTLINE
                elif is_shoe_light(c):
                    px_out[x, y] = shoe_ramp.hl if lum > 175 else shoe_ramp.base
                else:
                    px_out[x, y] = shoe_ramp.shadow
                continue

            # Pants / lower legs (strictly y >= 33, or y == 32 jeans pixels only)
            if (is_jeans(c) and y >= 32) or y >= 33:
                if max(r, g, b) <= 18:
                    px_out[x, y] = OUTLINE
                else:
                    px_out[x, y] = map_ramp(lum, pants_ramp, 28, 78)
                continue

            # Torso / Jacket
            if max(r, g, b) <= 18:
                px_out[x, y] = OUTLINE
            else:
                px_out[x, y] = map_ramp(lum, torso_ramp, 24, 46)

    return out


def enforce_outline(img: Image.Image, outline_color=OUTLINE) -> Image.Image:
    """Ensure every opaque pixel cluster has a clean 1px dark perimeter without erasing interior detail."""
    w, h = img.size
    src = img.copy()
    px_s = src.load()
    px_o = img.load()
    for y in range(h):
        for x in range(w):
            if px_s[x, y][3] <= 20:
                continue
            # Check if on outer edge
            edge = False
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = x + dx, y + dy
                if nx < 0 or nx >= w or ny < 0 or ny >= h or px_s[nx, ny][3] <= 20:
                    edge = True
                    break
            if edge:
                r, g, b, _ = px_s[x, y]
                # Keep light highlights only if they are already bordered externally; otherwise outline
                if max(r, g, b) > 45:
                    # Try expanding outline outward into transparent pixel if space permits,
                    # otherwise darken edge pixel when at cell border.
                    placed = False
                    for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < w and 0 <= ny < h and px_s[nx, ny][3] <= 20:
                            px_o[nx, ny] = outline_color
                            placed = True
                    if not placed:
                        px_o[x, y] = outline_color
    return img


def put_px(img: Image.Image, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), col)


def hline(img: Image.Image, x1: int, x2: int, y: int, col: tuple[int, int, int, int]) -> None:
    for x in range(x1, x2 + 1):
        put_px(img, x, y, col)


def vline(img: Image.Image, x: int, y1: int, y2: int, col: tuple[int, int, int, int]) -> None:
    for y in range(y1, y2 + 1):
        put_px(img, x, y, col)


def rect(img: Image.Image, x1: int, y1: int, x2: int, y2: int, col: tuple[int, int, int, int]) -> None:
    for y in range(y1, y2 + 1):
        for x in range(x1, x2 + 1):
            put_px(img, x, y, col)


def draw_hat_bombin(img: Image.Image, row: int, bob: int, ramp: Ramp, band_col=(36, 30, 34, 255), tilt: int = 0) -> None:
    """Draw a Paceña bowler hat (bombín) resting naturally on the 19px head."""
    y0 = max(0, 1 + bob)
    is_side = row in (2, 3, 6, 7)
    if not is_side:
        cx = 16 + tilt
        # Crown
        hline(img, cx - 3, cx + 3, y0, OUTLINE)
        hline(img, cx - 4, cx + 4, y0 + 1, ramp.hl)
        put_px(img, cx - 5, y0 + 1, OUTLINE)
        put_px(img, cx + 5, y0 + 1, OUTLINE)
        hline(img, cx - 4, cx + 1, y0 + 2, ramp.hl)
        hline(img, cx + 2, cx + 4, y0 + 2, ramp.base)
        put_px(img, cx - 5, y0 + 2, OUTLINE)
        put_px(img, cx + 5, y0 + 2, OUTLINE)
        hline(img, cx - 4, cx + 4, y0 + 3, ramp.base)
        hline(img, cx + 2, cx + 4, y0 + 3, ramp.shadow)
        put_px(img, cx - 5, y0 + 3, OUTLINE)
        put_px(img, cx + 5, y0 + 3, OUTLINE)
        # Ribbon band
        hline(img, cx - 5, cx + 5, y0 + 4, band_col)
        put_px(img, cx - 6, y0 + 4, OUTLINE)
        put_px(img, cx + 6, y0 + 4, OUTLINE)
        # Curled brim
        hline(img, cx - 7, cx + 7, y0 + 5, ramp.shadow)
        hline(img, cx - 5, cx + 3, y0 + 5, ramp.base)
        put_px(img, cx - 8, y0 + 5, OUTLINE)
        put_px(img, cx + 8, y0 + 5, OUTLINE)
        put_px(img, cx - 7, y0 + 4, OUTLINE)
        put_px(img, cx + 7, y0 + 4, OUTLINE)
        hline(img, cx - 7, cx + 7, y0 + 6, OUTLINE)
    else:
        # Side profile facing RIGHT (head center ~x=15..16)
        hline(img, 12, 18, y0, OUTLINE)
        hline(img, 11, 19, y0 + 1, ramp.hl)
        put_px(img, 10, y0 + 1, OUTLINE)
        put_px(img, 20, y0 + 1, OUTLINE)
        hline(img, 11, 16, y0 + 2, ramp.hl)
        hline(img, 17, 19, y0 + 2, ramp.base)
        put_px(img, 10, y0 + 2, OUTLINE)
        put_px(img, 20, y0 + 2, OUTLINE)
        hline(img, 11, 19, y0 + 3, ramp.base)
        put_px(img, 10, y0 + 3, OUTLINE)
        put_px(img, 20, y0 + 3, OUTLINE)
        hline(img, 10, 20, y0 + 4, band_col)
        put_px(img, 9, y0 + 4, OUTLINE)
        put_px(img, 21, y0 + 4, OUTLINE)
        hline(img, 9, 22, y0 + 5, ramp.shadow)
        hline(img, 11, 20, y0 + 5, ramp.base)
        put_px(img, 8, y0 + 5, OUTLINE)
        put_px(img, 23, y0 + 5, OUTLINE)
        hline(img, 9, 22, y0 + 6, OUTLINE)


def draw_hat_fedora(img: Image.Image, row: int, bob: int, ramp: Ramp, band_col=(34, 24, 22, 255)) -> None:
    """Draw a wider-brimmed Borsalino / felt hat (Abuelito / Yatiri)."""
    y0 = max(0, 1 + bob)
    is_side = row in (2, 3, 6, 7)
    if not is_side:
        hline(img, 12, 20, y0, OUTLINE)
        hline(img, 11, 21, y0 + 1, ramp.hl)
        put_px(img, 15, y0 + 1, ramp.shadow)  # crown dent
        put_px(img, 16, y0 + 1, ramp.shadow)
        put_px(img, 10, y0 + 1, OUTLINE)
        put_px(img, 22, y0 + 1, OUTLINE)
        hline(img, 11, 21, y0 + 2, ramp.base)
        hline(img, 12, 16, y0 + 2, ramp.hl)
        put_px(img, 10, y0 + 2, OUTLINE)
        put_px(img, 22, y0 + 2, OUTLINE)
        hline(img, 11, 21, y0 + 3, ramp.base)
        put_px(img, 10, y0 + 3, OUTLINE)
        put_px(img, 22, y0 + 3, OUTLINE)
        hline(img, 10, 22, y0 + 4, band_col)
        put_px(img, 9, y0 + 4, OUTLINE)
        put_px(img, 23, y0 + 4, OUTLINE)
        hline(img, 7, 25, y0 + 5, ramp.shadow)
        hline(img, 9, 22, y0 + 5, ramp.base)
        put_px(img, 6, y0 + 5, OUTLINE)
        put_px(img, 26, y0 + 5, OUTLINE)
        hline(img, 7, 25, y0 + 6, OUTLINE)
    else:
        hline(img, 11, 19, y0, OUTLINE)
        hline(img, 10, 20, y0 + 1, ramp.hl)
        put_px(img, 9, y0 + 1, OUTLINE)
        put_px(img, 21, y0 + 1, OUTLINE)
        hline(img, 10, 20, y0 + 2, ramp.base)
        hline(img, 12, 17, y0 + 2, ramp.hl)
        put_px(img, 9, y0 + 2, OUTLINE)
        put_px(img, 21, y0 + 2, OUTLINE)
        hline(img, 10, 20, y0 + 3, ramp.base)
        put_px(img, 9, y0 + 3, OUTLINE)
        put_px(img, 21, y0 + 3, OUTLINE)
        hline(img, 9, 21, y0 + 4, band_col)
        put_px(img, 8, y0 + 4, OUTLINE)
        put_px(img, 22, y0 + 4, OUTLINE)
        hline(img, 7, 24, y0 + 5, ramp.shadow)
        hline(img, 9, 22, y0 + 5, ramp.base)
        put_px(img, 6, y0 + 5, OUTLINE)
        put_px(img, 25, y0 + 5, OUTLINE)
        hline(img, 7, 24, y0 + 6, OUTLINE)


def draw_baseball_cap(
    img: Image.Image,
    row: int,
    bob: int,
    crown_ramp: Ramp,
    front_ramp: Ramp,
    visor_col=(28, 26, 32, 255),
    emblem_col=None,
) -> None:
    """Draw a baseball / peaked cap cleanly integrated into the 3.2-head crown."""
    y0 = max(1, 2 + bob)
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    if not is_side:
        hline(img, 12, 20, y0, OUTLINE)
        hline(img, 10, 22, y0 + 1, crown_ramp.hl)
        put_px(img, 9, y0 + 1, OUTLINE)
        put_px(img, 23, y0 + 1, OUTLINE)
        hline(img, 9, 23, y0 + 2, crown_ramp.base)
        hline(img, 12, 20, y0 + 2, front_ramp.hl if not is_up else crown_ramp.hl)
        put_px(img, 8, y0 + 2, OUTLINE)
        put_px(img, 24, y0 + 2, OUTLINE)
        hline(img, 9, 23, y0 + 3, crown_ramp.base)
        hline(img, 12, 20, y0 + 3, front_ramp.base if not is_up else crown_ramp.base)
        put_px(img, 8, y0 + 3, OUTLINE)
        put_px(img, 24, y0 + 3, OUTLINE)
        hline(img, 8, 24, y0 + 4, crown_ramp.shadow)
        hline(img, 11, 21, y0 + 4, front_ramp.shadow if not is_up else crown_ramp.shadow)
        if emblem_col and not is_up:
            put_px(img, 15, y0 + 3, emblem_col)
            put_px(img, 16, y0 + 3, emblem_col)
        if not is_up:
            # Peaked visor across brow
            hline(img, 9, 23, y0 + 5, visor_col)
            hline(img, 11, 21, y0 + 6, OUTLINE)
            put_px(img, 10, y0 + 5, OUTLINE)
            put_px(img, 22, y0 + 5, OUTLINE)
        else:
            # Back strap cutout
            hline(img, 14, 18, y0 + 4, OUTLINE)
            hline(img, 14, 18, y0 + 5, (180, 175, 168, 255))
    else:
        hline(img, 12, 19, y0, OUTLINE)
        hline(img, 10, 21, y0 + 1, crown_ramp.hl)
        put_px(img, 9, y0 + 1, OUTLINE)
        put_px(img, 22, y0 + 1, OUTLINE)
        hline(img, 9, 17, y0 + 2, crown_ramp.base)
        hline(img, 18, 22, y0 + 2, front_ramp.hl)
        put_px(img, 8, y0 + 2, OUTLINE)
        put_px(img, 23, y0 + 2, OUTLINE)
        hline(img, 9, 17, y0 + 3, crown_ramp.base)
        hline(img, 18, 22, y0 + 3, front_ramp.base)
        put_px(img, 8, y0 + 3, OUTLINE)
        put_px(img, 23, y0 + 3, OUTLINE)
        hline(img, 9, 22, y0 + 4, crown_ramp.shadow)
        hline(img, 17, 22, y0 + 4, front_ramp.shadow)
        if emblem_col:
            put_px(img, 21, y0 + 3, emblem_col)
        # Visor extending forward (right) to x=25
        hline(img, 18, 25, y0 + 5, visor_col)
        put_px(img, 26, y0 + 5, OUTLINE)
        hline(img, 19, 25, y0 + 6, OUTLINE)


def draw_peaked_police_cap(img: Image.Image, row: int, bob: int, cap_ramp: Ramp, band_col, badge_col=None) -> None:
    """Draw a structured service/peaked cap (Guardia Municipal / Policía de Tránsito)."""
    y0 = max(1, 1 + bob)
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    if not is_side:
        hline(img, 11, 21, y0, OUTLINE)
        hline(img, 10, 22, y0 + 1, cap_ramp.hl)
        put_px(img, 9, y0 + 1, OUTLINE)
        put_px(img, 23, y0 + 1, OUTLINE)
        hline(img, 9, 23, y0 + 2, cap_ramp.base)
        hline(img, 11, 18, y0 + 2, cap_ramp.hl)
        put_px(img, 8, y0 + 2, OUTLINE)
        put_px(img, 24, y0 + 2, OUTLINE)
        hline(img, 9, 23, y0 + 3, cap_ramp.base)
        put_px(img, 8, y0 + 3, OUTLINE)
        put_px(img, 24, y0 + 3, OUTLINE)
        hline(img, 9, 23, y0 + 4, cap_ramp.shadow)
        hline(img, 9, 23, y0 + 5, band_col)
        put_px(img, 8, y0 + 4, OUTLINE)
        put_px(img, 24, y0 + 4, OUTLINE)
        put_px(img, 8, y0 + 5, OUTLINE)
        put_px(img, 24, y0 + 5, OUTLINE)
        if badge_col and not is_up:
            put_px(img, 15, y0 + 3, badge_col)
            put_px(img, 16, y0 + 3, badge_col)
        if not is_up:
            hline(img, 9, 23, y0 + 6, (22, 24, 28, 255))
            hline(img, 11, 21, y0 + 7, OUTLINE)
    else:
        hline(img, 11, 20, y0, OUTLINE)
        hline(img, 10, 22, y0 + 1, cap_ramp.hl)
        put_px(img, 9, y0 + 1, OUTLINE)
        put_px(img, 23, y0 + 1, OUTLINE)
        hline(img, 9, 22, y0 + 2, cap_ramp.base)
        hline(img, 12, 19, y0 + 2, cap_ramp.hl)
        put_px(img, 8, y0 + 2, OUTLINE)
        put_px(img, 23, y0 + 2, OUTLINE)
        hline(img, 9, 21, y0 + 3, cap_ramp.base)
        hline(img, 9, 21, y0 + 4, cap_ramp.shadow)
        hline(img, 9, 21, y0 + 5, band_col)
        if badge_col:
            put_px(img, 20, y0 + 3, badge_col)
        hline(img, 17, 25, y0 + 6, (22, 24, 28, 255))
        put_px(img, 26, y0 + 6, OUTLINE)
        hline(img, 18, 25, y0 + 7, OUTLINE)


def draw_braids(img: Image.Image, row: int, bob: int, hair_ramp: Ramp, tullma_col=(208, 166, 84, 255)) -> None:
    """Draw two traditional Paceña braids (trenzas) with tullmas."""
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    y0 = 11 + bob
    if is_up:
        # Both braids hanging cleanly down the back
        for bx in (11, 20):
            for dy in range(14):
                col = hair_ramp.base if dy % 2 == 0 else hair_ramp.shadow
                put_px(img, bx - 1, y0 + dy, OUTLINE)
                put_px(img, bx, y0 + dy, col)
                put_px(img, bx + 1, y0 + dy, hair_ramp.hl if dy % 2 == 0 else col)
                put_px(img, bx + 2, y0 + dy, OUTLINE)
            put_px(img, bx, y0 + 14, tullma_col)
            put_px(img, bx + 1, y0 + 14, tullma_col)
            put_px(img, bx, y0 + 15, OUTLINE)
            put_px(img, bx + 1, y0 + 15, OUTLINE)
    elif not is_side:
        # Braids draping cleanly over collarbones on front view (x=10 and x=21)
        for bx in (10, 21):
            for dy in range(10):
                col = hair_ramp.base if dy % 2 == 0 else hair_ramp.shadow
                put_px(img, bx, y0 + 3 + dy, col)
                put_px(img, bx + (1 if bx == 21 else -1), y0 + 3 + dy, OUTLINE)
            put_px(img, bx, y0 + 13, tullma_col)
            put_px(img, bx, y0 + 14, OUTLINE)
    else:
        # Single braid hanging down back of head/shoulder
        for dy in range(13):
            col = hair_ramp.base if dy % 2 == 0 else hair_ramp.shadow
            put_px(img, 9, y0 + dy, OUTLINE)
            put_px(img, 10, y0 + dy, col)
            put_px(img, 11, y0 + dy, hair_ramp.hl if dy % 2 == 0 else col)
            put_px(img, 12, y0 + dy, OUTLINE)
        put_px(img, 10, y0 + 13, tullma_col)
        put_px(img, 11, y0 + 13, tullma_col)
        put_px(img, 10, y0 + 14, OUTLINE)
        put_px(img, 11, y0 + 14, OUTLINE)


def draw_manta(img: Image.Image, row: int, bob: int, ramp: Ramp, stripe_col=None) -> None:
    """Draw a warm Paceña wool manta (shawl) over the shoulders and upper torso."""
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    y_top = 17 + bob
    if not is_side:
        # Draped across shoulders (y=17..25), tapered V in front or rounded drape in back
        for y in range(y_top, y_top + 9):
            dy = y - y_top
            if is_up:
                x1 = max(6, 9 - dy // 2)
                x2 = min(25, 22 + dy // 2)
                if dy >= 7:
                    x1 += (dy - 6) * 2
                    x2 -= (dy - 6) * 2
            else:
                x1 = max(6, 9 - dy // 2)
                x2 = min(25, 22 + dy // 2)
                if dy >= 6:
                    x1 += 1
                    x2 -= 1
            for x in range(x1, x2 + 1):
                if not is_up and dy >= 3 and 14 + (dy - 3) // 2 <= x <= 17 - (dy - 3) // 2:
                    continue  # V-opening at front chest
                if x == x1 or x == x2 or y == y_top + 8:
                    put_px(img, x, y, OUTLINE)
                elif stripe_col and dy == 6:
                    put_px(img, x, y, stripe_col)
                elif dy <= 2 or x < 13:
                    put_px(img, x, y, ramp.hl)
                elif x > 19 or dy >= 7:
                    put_px(img, x, y, ramp.shadow)
                else:
                    put_px(img, x, y, ramp.base)
    else:
        for y in range(y_top, y_top + 9):
            dy = y - y_top
            x1 = 10 - (1 if dy >= 3 else 0)
            x2 = 20 - (1 if dy >= 6 else 0)
            for x in range(x1, x2 + 1):
                if x == x1 or x == x2 or y == y_top + 8:
                    put_px(img, x, y, OUTLINE)
                elif stripe_col and dy == 6:
                    put_px(img, x, y, stripe_col)
                elif dy <= 2:
                    put_px(img, x, y, ramp.hl)
                elif x <= 12 or dy >= 7:
                    put_px(img, x, y, ramp.shadow)
                else:
                    put_px(img, x, y, ramp.base)


def draw_pollera_and_legs(
    img: Image.Image,
    row: int,
    col: int,
    bob: int,
    pollera_ramp: Ramp,
    skin_ramp=SKIN_DEFAULT,
    shoe_ramp: Ramp = RAMP_SHOES_DARK,
    apron_ramp: Ramp | None = None,
    sleeve_ramp: Ramp | None = None,
    lace_trim: bool = True,
) -> None:
    """Replace lower body with a pleated Paceña pollera (y=28..39), clean hands at waist, ankles & shoes."""
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    is_walk = row in (0, 1, 2, 3)

    # Clear everything below y=27+bob cleanly so no Samuel cuffs/hands collide with pollera
    px = img.load()
    for y in range(27 + bob, 46):
        for x in range(32):
            px[x, y] = (0, 0, 0, 0)

    # Stride offsets for walk frames
    stride = 0
    if is_walk:
        stride = [-2, 0, 2, 0][col]

    # Ankles & Shoes (y=40..45)
    if not is_side:
        lx = 11 + (stride // 2 if is_walk and col in (0, 2) else 0)
        rx = 18 - (stride // 2 if is_walk and col in (0, 2) else 0)
        for sx in (lx, rx):
            l_off = 1 if (is_walk and ((sx == lx and col == 0) or (sx == rx and col == 2))) else 0
            for y in range(39, 43 - l_off):
                put_px(img, sx, y, OUTLINE)
                put_px(img, sx + 1, y, skin_ramp[2])
                put_px(img, sx + 2, y, skin_ramp[1])
                put_px(img, sx + 3, y, OUTLINE)
            sy = 43 - l_off
            hline(img, sx, sx + 3, sy, shoe_ramp.hl)
            put_px(img, sx - 1, sy, OUTLINE)
            put_px(img, sx + 4, sy, OUTLINE)
            hline(img, sx, sx + 3, sy + 1, shoe_ramp.base)
            put_px(img, sx - 1, sy + 1, OUTLINE)
            put_px(img, sx + 4, sy + 1, OUTLINE)
            hline(img, sx, sx + 3, sy + 2, OUTLINE)
    else:
        fx = 14 + max(0, stride)
        bx = 13 + min(0, stride)
        if not is_walk or col in (1, 3):
            for y in range(39, 43):
                put_px(img, 13, y, OUTLINE)
                put_px(img, 14, y, skin_ramp[2])
                put_px(img, 15, y, skin_ramp[1])
                put_px(img, 16, y, skin_ramp[1])
                put_px(img, 17, y, OUTLINE)
            hline(img, 13, 18, 43, shoe_ramp.hl)
            put_px(img, 12, 43, OUTLINE); put_px(img, 19, 43, OUTLINE)
            hline(img, 13, 19, 44, shoe_ramp.base)
            put_px(img, 12, 44, OUTLINE); put_px(img, 20, 44, OUTLINE)
            hline(img, 13, 19, 45, OUTLINE)
        else:
            for sx, is_front in ((bx - 2, False), (fx + 2, True)):
                for y in range(39, 43):
                    put_px(img, sx, y, OUTLINE)
                    put_px(img, sx + 1, y, skin_ramp[3 if not is_front else 2])
                    put_px(img, sx + 2, y, skin_ramp[2 if not is_front else 1])
                    put_px(img, sx + 3, y, OUTLINE)
                hline(img, sx, sx + 4, 43, shoe_ramp.base if is_front else shoe_ramp.shadow)
                put_px(img, sx - 1, 43, OUTLINE); put_px(img, sx + 5, 43, OUTLINE)
                hline(img, sx, sx + 4, 44, shoe_ramp.shadow)
                hline(img, sx, sx + 4, 45, OUTLINE)

    # Pleated Pollera (y=27+bob .. 39+bob)
    y_start = 27 + bob
    y_end = 39 + bob
    sway = 1 if (is_walk and col == 0) else (-1 if (is_walk and col == 2) else 0)
    for y in range(y_start, y_end + 1):
        dy = y - y_start
        if not is_side:
            half_w = min(10, 6 + dy // 2)
            x1 = 16 - half_w + sway // 2
            x2 = 16 + half_w + sway // 2
            for x in range(x1, x2 + 1):
                if x == x1 or x == x2 or y == y_end:
                    put_px(img, x, y, OUTLINE)
                elif y == y_start:
                    put_px(img, x, y, pollera_ramp.dark)
                elif apron_ramp and not is_up and abs(x - (16 + sway // 2)) <= 3 + dy // 5 and dy >= 1 and y < y_end - 1:
                    col_ap = apron_ramp.hl if x < 16 else (apron_ramp.base if (x % 2 == 0) else apron_ramp.shadow)
                    if x == 16 - (3 + dy // 5) or x == 16 + (3 + dy // 5) or y == y_end - 2:
                        col_ap = apron_ramp.dark
                    put_px(img, x, y, col_ap)
                elif lace_trim and y == y_end - 1:
                    put_px(img, x, y, pollera_ramp.hl if (x % 2 == 0) else pollera_ramp.shadow)
                else:
                    fold = (x - 16) % 3
                    if dy in (4, 8):
                        put_px(img, x, y, pollera_ramp.shadow)
                    elif fold == 0:
                        put_px(img, x, y, pollera_ramp.shadow)
                    elif x < 15:
                        put_px(img, x, y, pollera_ramp.hl)
                    else:
                        put_px(img, x, y, pollera_ramp.base)
        else:
            half_w = min(8, 5 + dy // 2)
            x1 = 15 - half_w
            x2 = 16 + half_w + (abs(stride) // 2)
            for x in range(x1, x2 + 1):
                if x == x1 or x == x2 or y == y_end:
                    put_px(img, x, y, OUTLINE)
                elif y == y_start:
                    put_px(img, x, y, pollera_ramp.dark)
                elif apron_ramp and x >= 18 and dy >= 1 and y < y_end - 1:
                    put_px(img, x, y, apron_ramp.hl if x >= x2 - 2 else apron_ramp.base)
                elif lace_trim and y == y_end - 1:
                    put_px(img, x, y, pollera_ramp.hl if (x % 2 == 0) else pollera_ramp.shadow)
                else:
                    fold = (x - x1) % 3
                    if dy in (4, 8) or fold == 0:
                        put_px(img, x, y, pollera_ramp.shadow)
                    elif x >= 16:
                        put_px(img, x, y, pollera_ramp.hl)
                    else:
                        put_px(img, x, y, pollera_ramp.base)

    # Clean sleeves & hands resting naturally beside waist/pollera (y=24..30)
    arm_dy = (1 if (is_walk and col == 0) else (-1 if (is_walk and col == 2) else 0))
    if not is_side:
        for hx, d_side in ((5, -arm_dy), (24, arm_dy)):
            hy = 27 + bob + d_side
            if sleeve_ramp:
                rect(img, hx, 24 + bob, hx + 2, hy, sleeve_ramp.base)
                vline(img, hx if hx == 5 else hx + 2, 24 + bob, hy, sleeve_ramp.hl)
                put_px(img, hx + 1, hy, sleeve_ramp.shadow)
            rect(img, hx, hy + 1, hx + 2, hy + 2, skin_ramp[1])
            put_px(img, hx + 2, hy + 2, skin_ramp[3])
    else:
        hy = 27 + bob
        hx = 14 + arm_dy
        if sleeve_ramp:
            rect(img, hx, 24 + bob, hx + 2, hy, sleeve_ramp.base)
        rect(img, hx, hy + 1, hx + 2, hy + 2, skin_ramp[1])
        put_px(img, hx + 2, hy + 2, skin_ramp[3])
