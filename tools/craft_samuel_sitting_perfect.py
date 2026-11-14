"""Craft authentic, natural sitting sprites for Samuel Villca (32x48):
- Row 7 Frame 0: Front sitting (natural posture, parallel thighs, relaxed hands on lap, long natural shins, white sneakers on floor).
- Row 7 Frame 1: Front sitting breathe frame.
- Row 7 Frame 2: Side sitting (profile view, back against bench, 90-degree leg bend, white sneakers).
- Row 7 Frame 3: Side sitting breathe frame.
"""
from PIL import Image, ImageDraw
import os

W, H = 32, 48
SHEET_W, SHEET_H = 128, 384

sam_path = "assets/sprites/characters/samuel_villca_32x48.png"
sam = Image.open(sam_path).convert("RGBA")

# Extract source frames
front_idle = sam.crop((0, 4 * H, W, 5 * H))
side_idle = sam.crop((0, 5 * H, W, 6 * H))

# Color palette exact matches from Samuel's sprite
OUTLINE = (16, 16, 22, 255)
SKIN_LIGHT = (235, 175, 130, 255)
SKIN_MID = (201, 137, 91, 255)
SKIN_DARK = (151, 116, 95, 255)

JACKET_LIGHT = (48, 58, 82, 255)
JACKET_MID = (35, 42, 60, 255)
JACKET_DARK = (24, 28, 42, 255)
JACKET_BLACK = (16, 18, 26, 255)

JEANS_LIGHT = (56, 88, 134, 255)
JEANS_MID = (41, 63, 100, 255)
JEANS_DARK = (30, 44, 70, 255)
JEANS_SHADOW = (20, 28, 46, 255)

SHOE_WHITE = (240, 242, 246, 255)
SHOE_GRAY = (195, 200, 210, 255)
SHOE_SOLE = (140, 145, 155, 255)

def build_front_sitting(breathe=False):
    f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bob = 1 if breathe else 0

    # 1. Cabeza de Samuel (y=2..17)
    head = front_idle.crop((0, 2, W, 17))
    f.paste(head, (0, 3 - bob), head)

    # Si parpadea en breathe:
    if breathe:
        eye_y = 10 + 1 - bob
        for ex in (13, 14, 18, 19):
            f.putpixel((ex, eye_y), SKIN_DARK)
            f.putpixel((ex, eye_y + 1), SKIN_MID)

    # 2. Torso de Samuel (y=17..31)
    torso = front_idle.crop((8, 17, 24, 31))
    f.paste(torso, (8, 18 - bob), torso)

    # 3. Brazos relajados a los lados, antebrazos hacia el regazo
    # Hombros y brazos superiores (y=18..27)
    for dy in range(10):
        y = 18 - bob + dy
        # Brazo izquierdo
        f.putpixel((6, y), OUTLINE)
        f.putpixel((7, y), JACKET_MID)
        f.putpixel((8, y), JACKET_LIGHT if dy < 5 else JACKET_MID)
        # Brazo derecho
        f.putpixel((23, y), JACKET_LIGHT if dy < 5 else JACKET_MID)
        f.putpixel((24, y), JACKET_MID)
        f.putpixel((25, y), OUTLINE)

    # Antebrazos curvándose hacia las rodillas (y=27..33)
    for dy in range(6):
        y = 28 - bob + dy
        # Izquierdo
        f.putpixel((7 + dy // 3, y), OUTLINE)
        f.putpixel((8 + dy // 3, y), JACKET_MID)
        f.putpixel((9 + dy // 3, y), JACKET_DARK)
        # Derecho
        f.putpixel((24 - dy // 3, y), OUTLINE)
        f.putpixel((23 - dy // 3, y), JACKET_MID)
        f.putpixel((22 - dy // 3, y), JACKET_DARK)

    # Manos descansando naturalmente sobre los muslos (y=32..35, x=10..13 y x=18..21)
    for hy in (33 - bob, 34 - bob):
        for hx in (10, 11, 12):
            f.putpixel((hx, hy), SKIN_MID if hy == 33 - bob else SKIN_DARK)
        for hx in (19, 20, 21):
            f.putpixel((hx, hy), SKIN_MID if hy == 33 - bob else SKIN_DARK)
        f.putpixel((9, hy), OUTLINE)
        f.putpixel((13, hy), OUTLINE)
        f.putpixel((18, hy), OUTLINE)
        f.putpixel((22, hy), OUTLINE)
    f.putpixel((11, 35 - bob), OUTLINE)
    f.putpixel((20, 35 - bob), OUTLINE)

    # 4. Muslos sentados (y=31..35, x=9..22) - Paralelos, confortables
    for y in range(31, 36):
        for x in range(9, 23):
            # No sobreescribir manos
            if f.getpixel((x, y))[3] > 0:
                continue
            if x == 9 or x == 22:
                f.putpixel((x, y), OUTLINE)
            elif x in (15, 16):
                # Costura / sombra central entre piernas
                f.putpixel((x, y), JEANS_SHADOW if y >= 33 else JEANS_DARK)
            elif y == 31:
                f.putpixel((x, y), JEANS_MID)
            elif y in (32, 33):
                # Iluminación superior de los muslos horizontales
                f.putpixel((x, y), JEANS_LIGHT if x in (11, 12, 19, 20) else JEANS_MID)
            else:
                f.putpixel((x, y), JEANS_MID if x in (11, 12, 19, 20) else JEANS_DARK)

    # 5. Rodillas redondeadas (y=35..37)
    for x in range(9, 15):
        f.putpixel((x, 35), JEANS_LIGHT if 10 <= x <= 13 else JEANS_MID)
        f.putpixel((x, 36), JEANS_MID if 10 <= x <= 13 else JEANS_DARK)
    for x in range(17, 23):
        f.putpixel((x, 35), JEANS_LIGHT if 18 <= x <= 21 else JEANS_MID)
        f.putpixel((x, 36), JEANS_MID if 18 <= x <= 21 else JEANS_DARK)
    f.putpixel((8, 35), OUTLINE); f.putpixel((8, 36), OUTLINE)
    f.putpixel((15, 36), OUTLINE); f.putpixel((16, 36), OUTLINE)
    f.putpixel((23, 35), OUTLINE); f.putpixel((23, 36), OUTLINE)

    # 6. Pantorrillas verticales cayendo naturales (y=37..43, x=9..14 y x=17..22)
    for y in range(37, 43):
        # Pierna izquierda
        f.putpixel((9, y), OUTLINE)
        for x in range(10, 14):
            f.putpixel((x, y), JEANS_LIGHT if x == 11 and y < 40 else (JEANS_MID if x in (11, 12) else JEANS_DARK))
        f.putpixel((14, y), OUTLINE)

        # Pierna derecha
        f.putpixel((17, y), OUTLINE)
        for x in range(18, 22):
            f.putpixel((x, y), JEANS_LIGHT if x == 19 and y < 40 else (JEANS_MID if x in (19, 20) else JEANS_DARK))
        f.putpixel((22, y), OUTLINE)

    # Dobladillo / bastilla de los jeans (y=42)
    for x in range(10, 14): f.putpixel((x, 42), JEANS_SHADOW)
    for x in range(18, 22): f.putpixel((x, 42), JEANS_SHADOW)

    # 7. Zapatillas blancas apoyadas naturalmente en el suelo (y=43..46)
    for py, (px1, px2) in [(43, (10, 14)), (44, (9, 14)), (45, (9, 15)), (46, (9, 15))]:
        for x in range(px1, px2 + 1):
            if py == 46:
                c = OUTLINE if x in (px1, px2) else SHOE_SOLE
            elif py == 43:
                c = SHOE_WHITE if px1 < x < px2 else OUTLINE
            else:
                c = SHOE_WHITE if x in (10, 11, 12, 13) else (SHOE_GRAY if x == 14 else OUTLINE)
            f.putpixel((x, py), c)

    for py, (px1, px2) in [(43, (17, 21)), (44, (17, 22)), (45, (16, 22)), (46, (16, 22))]:
        for x in range(px1, px2 + 1):
            if py == 46:
                c = OUTLINE if x in (px1, px2) else SHOE_SOLE
            elif py == 43:
                c = SHOE_WHITE if px1 < x < px2 else OUTLINE
            else:
                c = SHOE_WHITE if x in (18, 19, 20, 21) else (SHOE_GRAY if x == 17 else OUTLINE)
            f.putpixel((x, py), c)

    return f


def build_side_sitting(breathe=False):
    f = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bob = 1 if breathe else 0

    # 1. Cabeza de perfil (y=2..17)
    head = side_idle.crop((0, 2, W, 17))
    f.paste(head, (0, 3 - bob), head)

    # 2. Torso de perfil apoyado en el respaldo del banco (y=17..31)
    torso = side_idle.crop((8, 17, 24, 31))
    f.paste(torso, (8, 18 - bob), torso)

    # 3. Brazo de perfil descansando sobre el muslo
    for dy in range(9):
        y = 19 - bob + dy
        f.putpixel((13, y), OUTLINE)
        f.putpixel((14, y), JACKET_LIGHT if dy < 4 else JACKET_MID)
        f.putpixel((15, y), JACKET_MID)
        f.putpixel((16, y), OUTLINE)
    # Codo y antebrazo hacia adelante (y=27..33)
    for dy in range(5):
        y = 28 - bob + dy
        f.putpixel((14 + dy, y), OUTLINE)
        f.putpixel((15 + dy, y), JACKET_MID)
        f.putpixel((16 + dy, y), JACKET_DARK)
    # Mano de perfil en el muslo (y=32..34, x=18..21)
    f.putpixel((18, 33 - bob), SKIN_DARK)
    f.putpixel((19, 33 - bob), SKIN_MID)
    f.putpixel((20, 33 - bob), SKIN_LIGHT)
    f.putpixel((21, 33 - bob), OUTLINE)
    f.putpixel((19, 34 - bob), OUTLINE)
    f.putpixel((20, 34 - bob), OUTLINE)

    # 4. Muslo en perspectiva horizontal (y=31..36, x=10..22)
    for y in range(31, 36):
        for x in range(10, 23):
            if f.getpixel((x, y))[3] > 0:
                continue
            if x == 10 or y == 31 or x == 22:
                f.putpixel((x, y), OUTLINE if (x == 10 or y == 31 or x == 22) else JEANS_MID)
            else:
                f.putpixel((x, y), JEANS_LIGHT if y == 32 else (JEANS_MID if y == 33 else JEANS_DARK))

    # 5. Rodilla doblada a 90 grados (y=34..37, x=20..25)
    for y in range(34, 37):
        f.putpixel((24, y), OUTLINE)
        for x in range(21, 24):
            f.putpixel((x, y), JEANS_LIGHT if y == 34 and x == 22 else JEANS_MID)

    # 6. Pantorrilla cayendo vertical hacia el suelo (y=37..43, x=19..24)
    for y in range(37, 43):
        f.putpixel((19, y), OUTLINE)
        for x in range(20, 24):
            f.putpixel((x, y), JEANS_LIGHT if x == 21 and y < 40 else (JEANS_MID if x == 22 else JEANS_DARK))
        f.putpixel((24, y), OUTLINE)

    # 7. Zapatilla blanca apoyada en el suelo mirando hacia adelante (y=43..46, x=18..26)
    for py, (px1, px2) in [(43, (20, 24)), (44, (19, 25)), (45, (18, 26)), (46, (18, 26))]:
        for x in range(px1, px2 + 1):
            if py == 46:
                c = OUTLINE if x in (px1, px2) else SHOE_SOLE
            elif py == 43:
                c = SHOE_WHITE if px1 < x < px2 else OUTLINE
            else:
                c = SHOE_WHITE if px1 < x < px2 - 1 else (SHOE_GRAY if x == px2 - 1 else OUTLINE)
            f.putpixel((x, py), c)

    return f

# Build all 4 frames
f0 = build_front_sitting(breathe=False)
f1 = build_front_sitting(breathe=True)
f2 = build_side_sitting(breathe=False)
f3 = build_side_sitting(breathe=True)

# Paste into Row 7 of samuel_villca_sentado_32x48.png AND samuel_villca_32x48.png
for target_path in ["assets/sprites/characters/samuel_villca_sentado_32x48.png", "assets/sprites/characters/samuel_villca_32x48.png"]:
    target = Image.open(target_path).convert("RGBA")
    target.paste(f0, (0 * W, 7 * H))
    target.paste(f1, (1 * W, 7 * H))
    target.paste(f2, (2 * W, 7 * H))
    target.paste(f3, (3 * W, 7 * H))
    target.save(target_path)
    print(f"Updated Row 7 in {target_path}")

# Preview on a bench
bench_path = "assets/sprites/props/city/banca_parque.png"
if os.path.exists(bench_path):
    bench = Image.open(bench_path).convert("RGBA")
    # Composite preview
    comp = Image.new("RGBA", (160, 80), (180, 185, 190, 255))
    draw = ImageDraw.Draw(comp)
    # Ground
    draw.rectangle([0, 50, 160, 80], fill=(130, 135, 140, 255))
    
    # Bench 1 (Front sitting)
    comp.paste(bench, (10, 20), bench)
    comp.paste(f0, (10 + (bench.width - 32) // 2, 20 - 4), f0)

    # Bench 2 (Side sitting)
    comp.paste(bench, (90, 20), bench)
    comp.paste(f2, (90 + (bench.width - 32) // 2, 20 - 4), f2)

    comp_3x = comp.resize((comp.width * 3, comp.height * 3), Image.NEAREST)
    art_path = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524\samuel_sitting_natural_preview.png"
    comp_3x.save(art_path)
    print("Saved preview to:", art_path)
