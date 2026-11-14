"""Complete Masterpiece Yatiri generator for Contra-Ruta.
Strictly follows docs/GUIA_ESTILO_PERSONAJES.md and derives from Samuel Villca:
- 32x48 cell, 128x384 sheet (4x8 grid)
- Samuel chibi anime 3.2-head proportions, 2x2 anime eyes with white catchlight
- Organic curved skull and jawline (NO rectangular Lego blocks)
- Borsalino / fedora hat with wine red ribbon band
- Authentic Andean woven poncho with realistic cloth drape, V-neck, and pallay stripes
- Carved wooden staff (bastón de madera) held in hand:
    - Rows 0, 4 (Front walk & idle): held vertically in left hand
    - Rows 2, 6 (Side walk & idle): held forward in hand, moving with walking stride
    - Rows 1, 5 (Back walk & idle): visible on back/side
- Row 3: CHALLA ritual (reverent libation offering to Pachamama with clay vessel and droplets)
- Row 7: COCA reading (seated cross-legged on woven aguayo with green coca leaves and smoking sahumador)
"""
from __future__ import annotations
import os
import sys
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (
    W, H, SHEET_W, SHEET_H, OUTLINE, OUTLINE_SOFT, EYE_WHITE, EYE_PUPIL,
    SKIN_ELDER, Ramp,
    RAMP_HAIR_GRAY, RAMP_PONCHO_RED, RAMP_OCHRE_TRIM, RAMP_TEAL_SWEATER,
    RAMP_CHARCOAL, RAMP_DARK_PANTS, RAMP_SHOES_BROWN, RAMP_WOOD,
    RAMP_BEIGE_SHIRT, RAMP_BURGUNDY,
    load_samuel_sheet, get_frame_bob, recolor_from_samuel, enforce_outline,
    put_px, hline, vline, rect, draw_hat_fedora
)
from unify_all_npcs import iter_cells

SMOKE_COL_1 = (220, 220, 230, 200)
SMOKE_COL_2 = (180, 180, 200, 160)
SMOKE_COL_3 = (140, 140, 160, 110)
DROPLET_LIGHT = (140, 215, 255, 240)
DROPLET_MID = (70, 160, 240, 220)
COCA_GREEN_HL = (129, 199, 132, 255)
COCA_GREEN_BASE = (67, 160, 71, 255)
COCA_GREEN_DARK = (46, 125, 50, 255)
EMBER_GLOW = (255, 112, 67, 255)
CLAY_HL = (186, 96, 68, 255)
CLAY_BASE = (140, 60, 40, 255)
CLAY_SHADOW = (95, 38, 24, 255)
AGUAYO_BASE = (100, 30, 60, 255)
AGUAYO_STRIPE1 = (220, 150, 30, 255)  # Ochre
AGUAYO_STRIPE2 = (30, 140, 130, 255)  # Teal
AGUAYO_STRIPE3 = (175, 40, 50, 255)   # Red


def apply_yatiri_face(f: Image.Image, row: int, bob: int) -> None:
    """Mature Andean face with crystal-clear 2x2 anime eyes and silver mustache/brows."""
    is_side = row in (2, 3, 6, 7)
    is_up = row in (1, 5)
    if is_up:
        return
        
    y = 12 + bob
    if not is_side:
        # 1. Clear facial area to clean warm Andean skin (erasing all Samuel hair fringe)
        for fy in range(8 + bob, 16 + bob):
            for fx in range(9, 23):
                p = f.getpixel((fx, fy))
                if p[3] > 0 and p != OUTLINE:
                    if fy == 8 + bob:
                        f.putpixel((fx, fy), (176, 124, 90, 255))
                    elif fy in (9 + bob, 10 + bob):
                        f.putpixel((fx, fy), (204, 154, 120, 255) if 13 <= fx <= 18 else (194, 142, 106, 255))
                    else:
                        f.putpixel((fx, fy), (194, 142, 106, 255))

        # 2. Outer side hair (framing head at x=8,9 and x=22,23)
        for fy in range(8 + bob, 13 + bob):
            for fx in (8, 9):
                if f.getpixel((fx, fy))[3] > 0 and f.getpixel((fx, fy)) != OUTLINE:
                    f.putpixel((fx, fy), (150, 148, 158, 255) if fx == 8 else (110, 106, 118, 255))
            for fx in (22, 23):
                if f.getpixel((fx, fy))[3] > 0 and f.getpixel((fx, fy)) != OUTLINE:
                    f.putpixel((fx, fy), (110, 106, 118, 255) if fx == 22 else (150, 148, 158, 255))

        # 3. Eyebrows (y = 9..10 + bob): Arched charcoal with silver highlight
        put_px(f, 12, 9 + bob, (70, 66, 78, 255))
        put_px(f, 13, 9 + bob, (70, 66, 78, 255))
        put_px(f, 14, 10 + bob, (90, 86, 98, 255))
        
        put_px(f, 17, 10 + bob, (90, 86, 98, 255))
        put_px(f, 18, 9 + bob, (70, 66, 78, 255))
        put_px(f, 19, 9 + bob, (70, 66, 78, 255))

        # 4. Crystal-Clear 2x2 Anime Eyes (Exact Samuel structure!)
        # Left eye (x=12..13):
        put_px(f, 12, 11 + bob, (116, 82, 64, 255))  # upper eyelid shadow
        put_px(f, 13, 11 + bob, (18, 14, 20, 255))    # dark pupil top
        put_px(f, 12, 12 + bob, (245, 245, 250, 255)) # bright white catchlight!
        put_px(f, 13, 12 + bob, (18, 14, 20, 255))    # dark pupil bottom

        # Right eye (x=18..19):
        put_px(f, 18, 11 + bob, (18, 14, 20, 255))    # dark pupil top
        put_px(f, 19, 11 + bob, (116, 82, 64, 255))  # upper eyelid shadow
        put_px(f, 18, 12 + bob, (18, 14, 20, 255))    # dark pupil bottom
        put_px(f, 19, 12 + bob, (245, 245, 250, 255)) # bright white catchlight!

        # 5. Nose (y=12..13, x=15..16)
        put_px(f, 15, 12 + bob, (204, 154, 120, 255))
        put_px(f, 16, 12 + bob, (204, 154, 120, 255))
        put_px(f, 15, 13 + bob, (194, 142, 106, 255))
        put_px(f, 16, 13 + bob, (176, 124, 90, 255))  # subtle nose tip shadow

        # 6. Silver Mustache (y=14 + bob, contoured under nose)
        put_px(f, 12, 14 + bob, (120, 116, 128, 255))
        put_px(f, 13, 14 + bob, (200, 198, 206, 255))
        put_px(f, 14, 14 + bob, (230, 228, 236, 255))
        put_px(f, 15, 14 + bob, (180, 178, 186, 255))
        put_px(f, 16, 14 + bob, (180, 178, 186, 255))
        put_px(f, 17, 14 + bob, (230, 228, 236, 255))
        put_px(f, 18, 14 + bob, (200, 198, 206, 255))
        put_px(f, 19, 14 + bob, (120, 116, 128, 255))
        put_px(f, 15, 15 + bob, (150, 95, 80, 255))
        put_px(f, 16, 15 + bob, (150, 95, 80, 255))
    else:
        # Clear temple/cheek in front of ear
        for fy in range(7 + bob, 11 + bob):
            for fx in range(14, 23):
                p = f.getpixel((fx, fy))
                if p[3] > 0 and p != OUTLINE:
                    f.putpixel((fx, fy), SKIN_ELDER[1] if fy > 8 + bob else SKIN_ELDER[2])
                    
        # Eye (white catchlight at x=19, pupil at x=20)
        put_px(f, 19, y - 1, EYE_WHITE)
        put_px(f, 20, y - 1, EYE_PUPIL)
        put_px(f, 20, y - 2, EYE_PUPIL)
        put_px(f, 18, y - 1, SKIN_ELDER[2])
        
        # Eyebrow
        hline(f, 18, 20, y - 3, RAMP_HAIR_GRAY.shadow)
        put_px(f, 19, y - 3, RAMP_HAIR_GRAY.base)
        
        # Nose
        put_px(f, 23, y, SKIN_ELDER[1])
        put_px(f, 23, y + 1, SKIN_ELDER[2])
        
        # Silver mustache
        hline(f, 20, 22, y + 1, RAMP_HAIR_GRAY.base)
        put_px(f, 22, y + 1, RAMP_HAIR_GRAY.hl)
        put_px(f, 20, y + 2, RAMP_HAIR_GRAY.shadow)
        put_px(f, 21, y + 2, RAMP_HAIR_GRAY.base)
        
        # Temple & hair behind ear
        vline(f, 12, 8 + bob, 13 + bob, RAMP_HAIR_GRAY.base)
        vline(f, 11, 9 + bob, 14 + bob, RAMP_HAIR_GRAY.shadow)


def drape_poncho_front(f: Image.Image, bob: int) -> None:
    """Drape front woven poncho over torso with V-neck, pallay bands, and fringes."""
    # V-neck opening showing beige undershirt
    put_px(f, 15, 16 + bob, RAMP_BEIGE_SHIRT.hl)
    put_px(f, 16, 16 + bob, RAMP_BEIGE_SHIRT.base)
    put_px(f, 15, 17 + bob, RAMP_BEIGE_SHIRT.base)
    put_px(f, 16, 17 + bob, RAMP_BEIGE_SHIRT.shadow)
    
    # Fill zipper gap with poncho base / folds
    vline(f, 15, 18 + bob, 31 + bob, RAMP_PONCHO_RED.base)
    vline(f, 16, 18 + bob, 31 + bob, RAMP_PONCHO_RED.shadow)
    
    # Pallay band 1 (y=23..24) across chest
    px = f.load()
    for x in range(8, 24):
        if px[x, 23 + bob][3] > 0 and px[x, 23 + bob] != OUTLINE:
            c = RAMP_OCHRE_TRIM.hl if (x % 2 == 0) else RAMP_OCHRE_TRIM.base
            px[x, 23 + bob] = c
    for x in range(9, 23):
        if px[x, 24 + bob][3] > 0 and px[x, 24 + bob] != OUTLINE:
            px[x, 24 + bob] = RAMP_TEAL_SWEATER.base if (x % 3 == 0) else RAMP_PONCHO_RED.shadow

    # Pallay band 2 (y=28..29) across lower poncho
    for x in range(8, 24):
        if px[x, 28 + bob][3] > 0 and px[x, 28 + bob] != OUTLINE:
            c = RAMP_OCHRE_TRIM.base if (x % 2 == 0) else RAMP_OCHRE_TRIM.hl
            px[x, 28 + bob] = c

    # Scalloped poncho hem at y=32..33
    for x in range(8, 24):
        if px[x, 32 + bob][3] > 0 and px[x, 32 + bob] != OUTLINE:
            if x % 2 == 0:
                px[x, 32 + bob] = RAMP_OCHRE_TRIM.shadow


def drape_poncho_side(f: Image.Image, bob: int) -> None:
    """Drape side profile poncho over shoulder with natural fabric curve and pallay."""
    px = f.load()
    for y in range(18 + bob, 32 + bob):
        for x in range(10, 22):
            c = px[x, y]
            if c[3] > 0 and c != OUTLINE:
                if x < 15:
                    px[x, y] = RAMP_PONCHO_RED.shadow
                elif x < 19:
                    px[x, y] = RAMP_PONCHO_RED.base
                else:
                    px[x, y] = RAMP_PONCHO_RED.hl

    # Side Pallay stripes (y=23, 28)
    for x in range(10, 22):
        if px[x, 23 + bob][3] > 0 and px[x, 23 + bob] != OUTLINE:
            px[x, 23 + bob] = RAMP_OCHRE_TRIM.hl if x % 2 == 0 else RAMP_OCHRE_TRIM.base
        if px[x, 24 + bob][3] > 0 and px[x, 24 + bob] != OUTLINE:
            px[x, 24 + bob] = RAMP_TEAL_SWEATER.base if x % 3 == 0 else RAMP_PONCHO_RED.shadow
        if px[x, 28 + bob][3] > 0 and px[x, 28 + bob] != OUTLINE:
            px[x, 28 + bob] = RAMP_OCHRE_TRIM.base if x % 2 == 0 else RAMP_OCHRE_TRIM.hl

    for x in range(10, 21):
        if px[x, 32 + bob][3] > 0 and px[x, 32 + bob] != OUTLINE:
            px[x, 32 + bob] = RAMP_PONCHO_RED.dark


def drape_poncho_up(f: Image.Image, bob: int) -> None:
    """Drape back of poncho."""
    px = f.load()
    for y in range(18 + bob, 32 + bob):
        for x in range(8, 24):
            c = px[x, y]
            if c[3] > 0 and c != OUTLINE:
                if y in (23 + bob, 28 + bob):
                    px[x, y] = RAMP_OCHRE_TRIM.hl if x % 2 == 0 else RAMP_OCHRE_TRIM.base
                elif y in (24 + bob,):
                    px[x, y] = RAMP_TEAL_SWEATER.base if x % 3 == 0 else RAMP_PONCHO_RED.shadow
                elif x < 14:
                    px[x, y] = RAMP_PONCHO_RED.base
                elif x > 18:
                    px[x, y] = RAMP_PONCHO_RED.shadow
                else:
                    px[x, y] = RAMP_PONCHO_RED.hl


def add_staff_front(f: Image.Image, bob: int) -> None:
    """Carved wooden staff held vertically in left hand (x=26..27)."""
    put_px(f, 26, 18 + bob, RAMP_WOOD.hl)
    put_px(f, 27, 18 + bob, RAMP_OCHRE_TRIM.hl)
    put_px(f, 26, 19 + bob, RAMP_WOOD.base)
    put_px(f, 27, 19 + bob, RAMP_WOOD.shadow)
    
    vline(f, 26, 20 + bob, 44, RAMP_WOOD.base)
    vline(f, 27, 20 + bob, 44, RAMP_WOOD.shadow)
    
    # Hand gripping staff at y=29..31
    rect(f, 24, 29 + bob, 26, 31 + bob, SKIN_ELDER[1])
    put_px(f, 25, 29 + bob, SKIN_ELDER[0])
    put_px(f, 24, 31 + bob, SKIN_ELDER[2])


def add_staff_side(f: Image.Image, bob: int, col: int) -> None:
    """Carved wooden staff held in forward hand, moving with walking stride."""
    sx = 24 if col in (0, 1) else 23
    
    put_px(f, sx, 18 + bob, RAMP_WOOD.hl)
    put_px(f, sx + 1, 18 + bob, RAMP_OCHRE_TRIM.hl)
    put_px(f, sx, 19 + bob, RAMP_WOOD.base)
    put_px(f, sx + 1, 19 + bob, RAMP_WOOD.shadow)
    
    vline(f, sx, 20 + bob, 45, RAMP_WOOD.base)
    vline(f, sx + 1, 20 + bob, 45, RAMP_WOOD.shadow)
    
    # Hand gripping staff
    rect(f, sx - 2, 28 + bob, sx, 30 + bob, SKIN_ELDER[1])
    put_px(f, sx - 1, 28 + bob, SKIN_ELDER[0])
    put_px(f, sx - 2, 30 + bob, SKIN_ELDER[2])
    
    # Forearm sleeve connecting to poncho
    rect(f, sx - 4, 27 + bob, sx - 2, 29 + bob, RAMP_PONCHO_RED.base)
    put_px(f, sx - 3, 27 + bob, RAMP_PONCHO_RED.hl)
    put_px(f, sx - 4, 29 + bob, RAMP_PONCHO_RED.shadow)


def build_row_challa(idle_down_cells: list[Image.Image]) -> list[Image.Image]:
    """Row 3: Ch'alla ritual offering to Pachamama with clay vessel and sacred droplets."""
    frames = []
    for c in range(4):
        f = idle_down_cells[c].copy()
        
        vy = 26 if c in (0, 3) else 27
        vx = 7
        
        # Draw clay pot / sahumador
        rect(f, vx - 1, vy, vx + 2, vy + 3, CLAY_BASE)
        hline(f, vx - 1, vx + 2, vy, CLAY_HL)
        hline(f, vx - 1, vx + 2, vy + 3, CLAY_SHADOW)
        put_px(f, vx, vy + 1, EMBER_GLOW)
        
        # Hand holding the pot at vy + 2
        rect(f, vx + 2, vy + 1, vx + 4, vy + 3, SKIN_ELDER[1])
        put_px(f, vx + 3, vy + 1, SKIN_ELDER[0])
        
        # Droplets animation
        if c == 1:
            put_px(f, vx - 2, vy + 4, DROPLET_LIGHT)
            put_px(f, vx - 3, vy + 6, DROPLET_MID)
        elif c == 2:
            put_px(f, vx - 2, vy + 6, DROPLET_LIGHT)
            put_px(f, vx - 3, vy + 9, DROPLET_MID)
            put_px(f, vx - 4, vy + 12, DROPLET_LIGHT)
            put_px(f, vx - 2, vy + 14, DROPLET_MID)
            put_px(f, vx - 4, 44, DROPLET_LIGHT)
            put_px(f, vx - 3, 44, DROPLET_LIGHT)
            put_px(f, vx - 2, 44, DROPLET_MID)
        elif c == 3:
            put_px(f, vx, vy - 2, SMOKE_COL_1)
            put_px(f, vx + 1, vy - 4, SMOKE_COL_2)
            
        enforce_outline(f)
        frames.append(f)
    return frames


def build_row_coca(idle_down_cell: Image.Image) -> list[Image.Image]:
    """Row 7: Seated cross-legged on traditional woven aguayo, reading coca leaves."""
    frames = []
    # Crop head + fedora + upper poncho from polished idle down cell (y=0..31)
    upper_crop = idle_down_cell.crop((0, 0, W, 31))
    
    for c in range(4):
        f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        
        # 1. Traditional woven aguayo rug on the ground (x=2..29, y=36..45)
        rect(f, 3, 37, 28, 45, AGUAYO_BASE)
        hline(f, 3, 28, 38, AGUAYO_STRIPE1)  # Ochre stripe
        hline(f, 3, 28, 40, AGUAYO_STRIPE2)  # Teal stripe
        hline(f, 3, 28, 42, AGUAYO_STRIPE3)  # Red stripe
        hline(f, 3, 28, 44, AGUAYO_STRIPE1)  # Ochre stripe
        for fy in range(37, 46, 2):
            put_px(f, 2, fy, AGUAYO_STRIPE1)
            put_px(f, 29, fy, AGUAYO_STRIPE1)
            
        # 2. Seated upper body (paste head + fedora + poncho, lowered 4px to seated level)
        f.paste(upper_crop, (0, 4), upper_crop)
        
        # 3. Crossed legs in charcoal wool trousers (y=34..38)
        rect(f, 6, 34, 25, 38, RAMP_DARK_PANTS.base)
        hline(f, 7, 24, 35, RAMP_DARK_PANTS.hl)
        hline(f, 6, 25, 38, RAMP_DARK_PANTS.shadow)
        put_px(f, 5, 35, RAMP_DARK_PANTS.base)
        put_px(f, 5, 36, RAMP_DARK_PANTS.shadow)
        put_px(f, 26, 35, RAMP_DARK_PANTS.base)
        put_px(f, 26, 36, RAMP_DARK_PANTS.shadow)
        
        # Folded brown shoes peeking under knees
        rect(f, 4, 37, 7, 39, RAMP_SHOES_BROWN.base)
        put_px(f, 5, 37, RAMP_SHOES_BROWN.hl)
        rect(f, 24, 37, 27, 39, RAMP_SHOES_BROWN.base)
        put_px(f, 25, 37, RAMP_SHOES_BROWN.hl)
        
        # 4. Hands on lap / gesturing over coca leaves
        if c in (0, 3):
            rect(f, 10, 33, 13, 35, SKIN_ELDER[1])
            put_px(f, 11, 33, SKIN_ELDER[0])
            rect(f, 18, 33, 21, 35, SKIN_ELDER[1])
            put_px(f, 19, 33, SKIN_ELDER[0])
        elif c == 1:
            rect(f, 10, 33, 13, 35, SKIN_ELDER[1])
            rect(f, 16, 35, 19, 37, SKIN_ELDER[1])
            put_px(f, 17, 35, SKIN_ELDER[0])
        elif c == 2:
            rect(f, 12, 34, 15, 36, SKIN_ELDER[1])
            put_px(f, 13, 34, SKIN_ELDER[0])
            rect(f, 18, 33, 21, 35, SKIN_ELDER[1])
            
        # 5. Scattered sacred coca leaves on the aguayo in front of him
        put_px(f, 14, 39, COCA_GREEN_HL)
        put_px(f, 15, 39, COCA_GREEN_BASE)
        put_px(f, 13, 40, COCA_GREEN_BASE)
        put_px(f, 14, 40, COCA_GREEN_DARK)
        put_px(f, 16, 40, COCA_GREEN_HL)
        put_px(f, 17, 40, COCA_GREEN_BASE)
        put_px(f, 15, 41, COCA_GREEN_BASE)
        put_px(f, 18, 41, COCA_GREEN_HL)
        put_px(f, 13, 42, COCA_GREEN_BASE)
        put_px(f, 14, 42, COCA_GREEN_DARK)
        
        # 6. Smoking clay sahumador pot on the side (x=22..25, y=39..42)
        rect(f, 22, 40, 25, 43, CLAY_BASE)
        hline(f, 22, 25, 40, CLAY_HL)
        hline(f, 22, 25, 43, CLAY_SHADOW)
        put_px(f, 23, 40, EMBER_GLOW)
        put_px(f, 24, 40, EMBER_GLOW)
        
        # Wisps of incense smoke rising from sahumador
        if c == 0:
            put_px(f, 23, 38, SMOKE_COL_1)
            put_px(f, 24, 36, SMOKE_COL_2)
            put_px(f, 23, 34, SMOKE_COL_3)
        elif c == 1:
            put_px(f, 24, 38, SMOKE_COL_1)
            put_px(f, 25, 36, SMOKE_COL_2)
            put_px(f, 26, 34, SMOKE_COL_3)
        elif c == 2:
            put_px(f, 23, 38, SMOKE_COL_1)
            put_px(f, 22, 36, SMOKE_COL_2)
            put_px(f, 21, 34, SMOKE_COL_3)
        elif c == 3:
            put_px(f, 24, 38, SMOKE_COL_1)
            put_px(f, 23, 35, SMOKE_COL_2)
            put_px(f, 24, 32, SMOKE_COL_3)
            
        # 7. Wooden staff resting alongside the aguayo at x=28
        vline(f, 28, 26, 44, RAMP_WOOD.base)
        put_px(f, 28, 25, RAMP_WOOD.hl)
        put_px(f, 28, 26, RAMP_OCHRE_TRIM.hl)
            
        enforce_outline(f)
        frames.append(f)
    return frames


def build_yatiri_sheet(sam: Image.Image) -> Image.Image:
    """Build the full 128x384 (4x8) standardized Yatiri sprite sheet."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    idle_down_polished = []
    
    for r, c, src, bob in iter_cells(sam):
        f = recolor_from_samuel(
            src, r, c,
            skin_ramp=SKIN_ELDER,
            hair_ramp=RAMP_HAIR_GRAY,
            torso_ramp=RAMP_PONCHO_RED,
            pants_ramp=RAMP_DARK_PANTS,
            shoe_ramp=RAMP_SHOES_BROWN,
        )
        
        # Poncho & staff per direction
        if r in (0, 4):
            drape_poncho_front(f, bob)
            add_staff_front(f, bob)
        elif r in (2, 6):
            drape_poncho_side(f, bob)
            add_staff_side(f, bob, c)
        elif r in (1, 5):
            drape_poncho_up(f, bob)
            vline(f, 6, 20 + bob, 44, RAMP_WOOD.shadow)
            put_px(f, 6, 18 + bob, RAMP_WOOD.base)
            
        apply_yatiri_face(f, r, bob)
        draw_hat_fedora(f, r, bob, RAMP_CHARCOAL, band_col=RAMP_PONCHO_RED.base)
        enforce_outline(f)
        
        if r == 4:
            idle_down_polished.append(f.copy())
            
        sheet.paste(f, (c * W, r * H))
        
    # --- ROW 3: CHALLA RITUAL ---
    challa_frames = build_row_challa(idle_down_polished)
    for c, frame in enumerate(challa_frames):
        sheet.paste(frame, (c * W, 3 * H))
        
    # --- ROW 7: COCA READING ---
    coca_frames = build_row_coca(idle_down_polished[0])
    for c, frame in enumerate(coca_frames):
        sheet.paste(frame, (c * W, 7 * H))
        
    return sheet


if __name__ == "__main__":
    sam = load_samuel_sheet()
    sheet = build_yatiri_sheet(sam)
    
    out_path = "assets/sprites/characters/yatiri_32x48.png"
    prev_path = "assets/sprites/characters/yatiri_32x48_preview.png"
    sheet.save(out_path)
    sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST).save(prev_path)
    print(f"Generated {out_path} and {prev_path}")
