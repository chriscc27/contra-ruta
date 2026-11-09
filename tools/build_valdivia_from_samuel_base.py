import os
from PIL import Image

sam_sheet = Image.open('assets/sprites/characters/samuel_villca_32x48.png').convert('RGBA')
W, H = 32, 48

# Palettes
SKIN_LIGHT = (209, 150, 106, 255)
SKIN_MID = (201, 137, 91, 255)
SKIN_SHADOW = (151, 116, 95, 255)
SKIN_DARK = (116, 82, 64, 255)

EYE_WHITE = (245, 245, 250, 255)
EYE_PUPIL = (18, 14, 20, 255)

HAIR_HL = (208, 206, 214, 255)
HAIR_LIGHT = (168, 165, 174, 255)
HAIR_BASE = (122, 118, 128, 255)
HAIR_SHADOW = (78, 74, 84, 255)
HAIR_DARK = (44, 40, 48, 255)

SHIRT_WHITE = (245, 245, 250, 255)
SHIRT_SHADOW = (180, 180, 190, 255)

TIE_HL = (220, 65, 72, 255)
TIE_BASE = (185, 45, 52, 255)
TIE_SHADOW = (130, 28, 35, 255)

SUIT_HL = (95, 90, 100, 255)
SUIT_LIGHT = (76, 72, 80, 255)
SUIT_BASE = (54, 50, 58, 255)
SUIT_SHADOW = (38, 34, 42, 255)
SUIT_DARK = (22, 18, 24, 255)

PANTS_HL = (78, 74, 82, 255)
PANTS_BASE = (50, 46, 54, 255)
PANTS_SHADOW = (36, 32, 40, 255)
PANTS_DARK = (20, 16, 22, 255)

SHOE_SHINE = (85, 78, 75, 255)
SHOE_BASE = (40, 36, 34, 255)
SHOE_SHADOW = (26, 22, 20, 255)
SHOE_SOLE = (16, 12, 12, 255)

def is_skin(c):
    r, g, b, a = c
    return a > 50 and (r > 140 and g > 80 and b > 50 and r > b + 30)

def is_jeans(c):
    r, g, b, a = c
    return a > 50 and (b > r and b > 65)

def is_jacket(c):
    r, g, b, a = c
    return a > 50 and (b >= r and r < 60 and g < 60 and b < 80)

def is_shoe_white(c):
    r, g, b, a = c
    return a > 50 and (r > 150 and g > 150 and b > 150 and abs(r-g) < 10)

def transform_frame(src_f, row_idx, col_idx):
    f = src_f.copy()
    p = f.load()
    is_side = row_idx in (2, 3, 6, 7)
    is_down = row_idx in (0, 4)
    is_up = row_idx in (1, 5)
    
    for y in range(H):
        for x in range(W):
            c = p[x, y]
            if c[3] < 20:
                continue
            r, g, b, a = c
            
            # --- 1. CABEZA Y ROSTRO (y < 16) ---
            if y < 16:
                if is_skin(c):
                    # Mantener tonos de piel exactos de Samuel
                    continue
                elif r > 180 and g > 180 and b > 180:
                    # Blanco de ojos o brillo
                    p[x, y] = EYE_WHITE
                elif c == (0, 0, 0, 255) or (r < 20 and g < 20 and b < 20):
                    # Contorno oscuro / pupila
                    if is_side and x in (19, 20) and y in (9, 10):
                        p[x, y] = EYE_PUPIL
                    else:
                        p[x, y] = HAIR_DARK
                else:
                    # Cabello: convertir negro anime a cabello canoso peinado formal
                    # Mapear según luminosidad del pixel original
                    lum = (r + g + b) // 3
                    if lum > 45:
                        p[x, y] = HAIR_HL
                    elif lum > 30:
                        p[x, y] = HAIR_LIGHT
                    elif lum > 18:
                        p[x, y] = HAIR_BASE
                    else:
                        p[x, y] = HAIR_SHADOW
                        
            # --- 2. TORSO Y TRAJE (y >= 16 y y < 33) ---
            elif y >= 16 and y < 33:
                if is_skin(c):
                    # Manos
                    continue
                elif is_jacket(c) or (r < 50 and g < 50 and b < 50):
                    lum = (r + g + b) // 3
                    if c == (0, 0, 0, 255) or lum < 15:
                        p[x, y] = SUIT_DARK
                    elif lum > 50:
                        p[x, y] = SUIT_HL
                    elif lum > 35:
                        p[x, y] = SUIT_LIGHT
                    elif lum > 25:
                        p[x, y] = SUIT_BASE
                    else:
                        p[x, y] = SUIT_SHADOW
                        
            # --- 3. PANTALÓN (y >= 33 y y < 42) ---
            elif y >= 33 and y < 42:
                if is_jeans(c) or is_jacket(c) or (r < 50 and g < 50 and b < 50):
                    lum = (r + g + b) // 3
                    if c == (0, 0, 0, 255) or lum < 15:
                        p[x, y] = PANTS_DARK
                    elif lum > 60:
                        p[x, y] = PANTS_HL
                    elif lum > 40:
                        p[x, y] = PANTS_BASE
                    else:
                        p[x, y] = PANTS_SHADOW
                        
            # --- 4. ZAPATOS (y >= 42) ---
            else:
                if is_shoe_white(c):
                    # Suela blanca de zapatilla -> suela formal negra
                    p[x, y] = SHOE_SOLE
                elif c == (0, 0, 0, 255):
                    p[x, y] = SHOE_SOLE
                else:
                    lum = (r + g + b) // 3
                    if lum > 80:
                        p[x, y] = SHOE_SHINE
                    elif lum > 40:
                        p[x, y] = SHOE_BASE
                    else:
                        p[x, y] = SHOE_SHADOW

    # --- CARACTERIZACIÓN ESPECÍFICA DE VALDIVIA ---
    if is_side:
        # 1. Frente despejada y madura: abrir la frente donde Samuel tenía flequillo
        # En y=7..8, x=16..19, cambiar pelo por piel
        for y in (7, 8):
            for x in (16, 17, 18):
                if p[x, y][3] > 0:
                    p[x, y] = SKIN_LIGHT
        # Ceja gris distinguida en y=8, x=18..19
        p[18, 8] = HAIR_SHADOW
        p[19, 8] = HAIR_BASE
        
        # 2. Bigote elegante canoso sobre el labio superior (y=12, x=20..22)
        if p[20, 12][3] > 0: p[20, 12] = HAIR_LIGHT
        if p[21, 12][3] > 0: p[21, 12] = HAIR_BASE
        if p[22, 12][3] > 0: p[22, 12] = HAIR_SHADOW
        
        # 3. Cuello de camisa blanca en y=16..17, x=17..18
        p[17, 16] = SHIRT_WHITE
        p[18, 16] = SHIRT_WHITE
        p[17, 17] = SHIRT_WHITE
        
        # 4. Corbata roja formal cayendo por el pecho (y=17..23, x=18..19)
        p[18, 17] = TIE_HL
        p[18, 18] = TIE_BASE
        p[19, 18] = TIE_SHADOW
        p[18, 19] = TIE_BASE
        p[19, 19] = TIE_SHADOW
        p[18, 20] = TIE_BASE
        p[18, 21] = TIE_SHADOW
        p[18, 22] = TIE_SHADOW
        
        # 5. Puño blanco de camisa en la manga (y=29, x=14..15)
        if p[14, 29][3] > 0: p[14, 29] = SHIRT_WHITE
        if p[15, 29][3] > 0: p[15, 29] = SHIRT_WHITE

    elif is_down:
        # Cuello blanco y corbata frontal
        p[15, 17] = SHIRT_WHITE; p[16, 17] = SHIRT_WHITE
        p[15, 18] = TIE_HL; p[16, 18] = TIE_HL
        p[15, 19] = TIE_BASE; p[16, 19] = TIE_BASE
        p[15, 20] = TIE_BASE; p[16, 20] = TIE_BASE
        p[15, 21] = TIE_BASE; p[16, 21] = TIE_SHADOW
        p[15, 22] = TIE_SHADOW; p[16, 22] = TIE_SHADOW
        # Bigote frontal en y=13, x=14..17
        for x in (14, 15, 16, 17):
            if p[x, 13][3] > 0: p[x, 13] = HAIR_LIGHT

    return f

# Generar la hoja completa
val_sheet = Image.new('RGBA', (128, 384), (0, 0, 0, 0))
for r in range(8):
    for c in range(4):
        src_crop = sam_sheet.crop((c * W, r * H, (c + 1) * W, (r + 1) * H))
        res_crop = transform_frame(src_crop, r, c)
        val_sheet.paste(res_crop, (c * W, r * H))

val_sheet.save('assets/sprites/characters/valdivia_32x48.png')
print('Successfully generated unified valdivia_32x48.png!')

# Generar comparativa visual Samuel vs Valdivia (lado a lado 4x)
comp = Image.new('RGBA', (W * 4 * 2, H * 2 * 4), (30, 25, 35, 255))
# Fila 1: Samuel Walk Side vs Valdivia Walk Side
for c in range(4):
    f_sam = sam_sheet.crop((c * W, 2 * H, (c + 1) * W, 3 * H))
    f_val = val_sheet.crop((c * W, 2 * H, (c + 1) * W, 3 * H))
    comp.paste(f_sam.resize((W * 4, H * 4), Image.NEAREST), (c * W * 4, 0))
    comp.paste(f_val.resize((W * 4, H * 4), Image.NEAREST), (c * W * 4, H * 4))

comp.save('samuel_vs_valdivia_comparison.png')
print('Saved comparison to samuel_vs_valdivia_comparison.png!')
