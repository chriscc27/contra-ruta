import os
from PIL import Image

W, H = 32, 48

# Color Palette: Canonical Fiscal Valdivia
C = {
    'trans': (0, 0, 0, 0),
    'out_dark': (20, 16, 22, 255),
    'out_soft': (36, 30, 38, 255),
    
    # Silver-gray / Salt & Pepper Hair (Older distinguished gentleman)
    'hair_hl': (205, 202, 210, 255),
    'hair_light': (165, 160, 170, 255),
    'hair_base': (120, 115, 125, 255),
    'hair_shadow': (78, 72, 82, 255),
    'hair_dark': (45, 40, 50, 255),
    
    # Andean Tan Skin (Mature 55-year-old)
    'skin_hl': (235, 168, 122, 255),
    'skin_base': (219, 143, 94, 255),
    'skin_mid': (190, 120, 78, 255),
    'skin_shadow': (155, 95, 62, 255),
    'skin_dark': (116, 72, 48, 255),
    'eyebrow': (68, 62, 70, 255),
    'eye_white': (245, 245, 250, 255),
    'eye_pupil': (22, 18, 24, 255),
    'mustache_light': (175, 170, 180, 255),
    'mustache_base': (125, 120, 130, 255),
    
    # Shirt Collar & Cuffs
    'shirt_white': (245, 245, 250, 255),
    'shirt_shadow': (185, 185, 195, 255),
    
    # Burgundy / Crimson Red Tie
    'tie_hl': (215, 60, 68, 255),
    'tie_base': (175, 40, 48, 255),
    'tie_shadow': (120, 25, 32, 255),
    
    # Tailored Charcoal Suit (Formal wool jacket & trousers)
    'suit_hl': (92, 86, 96, 255),
    'suit_light': (74, 68, 78, 255),
    'suit_base': (52, 48, 56, 255),
    'suit_shadow': (36, 32, 40, 255),
    'suit_dark': (22, 18, 24, 255),
    'button': (175, 150, 105, 255),
    
    # Trousers
    'pants_hl': (76, 70, 80, 255),
    'pants_base': (48, 44, 52, 255),
    'pants_shadow': (34, 30, 38, 255),
    'pants_dark': (20, 16, 22, 255),
    
    # Polished Black Dress Shoes
    'shoe_shine': (85, 78, 75, 255),
    'shoe_base': (38, 32, 30, 255),
    'shoe_shadow': (24, 20, 18, 255),
    'shoe_sole': (16, 12, 12, 255),
}

def make_canvas():
    return [[C['trans'] for _ in range(W)] for _ in range(H)]

def p(c, x, y, col):
    if 0 <= x < W and 0 <= y < H:
        c[y][x] = col

def hl(c, x1, x2, y, col):
    for x in range(x1, x2 + 1):
        p(c, x, y, col)

def vl(c, x, y1, y2, col):
    for y in range(y1, y2 + 1):
        p(c, x, y, col)

def rect(c, x1, y1, x2, y2, col):
    for y in range(y1, y2 + 1):
        for x in range(x1, x2 + 1):
            p(c, x, y, col)

# ==============================================================================
# PERFIL LATERAL EXCLUSIVO DE FISCAL VALDIVIA (MIRANDO A LA DERECHA)
# ==============================================================================
def draw_valdivia_side(walk_phase=0, is_idle=False, idle_phase=0):
    c = make_canvas()
    
    bob = 0
    if is_idle:
        if idle_phase in (1, 2):
            bob = -1 # Inhalación sutil
    else:
        if walk_phase in (0, 2):
            bob = 1 # Flexión por zancada
            
    yh = 4 + bob
    yf = 8 + bob
    yb = 17 + bob
    ys = 33 + bob
    
    # -------------------------------------------------------------------------
    # 1. Cabello canoso corto peinado hacia atrás (distinguido, 55 años)
    # -------------------------------------------------------------------------
    # Coronilla superior
    hl(c, 11, 18, yh, C['out_dark'])
    hl(c, 10, 19, yh + 1, C['hair_base'])
    p(c, 9, yh + 1, C['out_dark']); p(c, 20, yh + 1, C['out_dark'])
    hl(c, 13, 17, yh + 1, C['hair_hl'])
    
    # Mechones superiores peinados hacia atrás
    hl(c, 9, 20, yh + 2, C['hair_base'])
    p(c, 8, yh + 2, C['out_dark']); p(c, 21, yh + 2, C['out_dark'])
    hl(c, 12, 17, yh + 2, C['hair_hl'])
    
    hl(c, 9, 20, yh + 3, C['hair_base'])
    p(c, 8, yh + 3, C['out_dark']); p(c, 21, yh + 3, C['out_dark'])
    hl(c, 11, 16, yh + 3, C['hair_light'])
    p(c, 19, yh + 3, C['hair_hl']) # Brillo en la frente
    
    # Nuca y parte trasera bien recortada (pelo corto de caballero)
    for y in range(yh + 4, yf + 6):
        p(c, 8, y, C['out_dark'])
        p(c, 9, y, C['hair_shadow'])
        p(c, 10, y, C['hair_base'])
    p(c, 9, yf + 6, C['out_dark']); p(c, 10, yf + 6, C['hair_shadow'])
    p(c, 10, yf + 7, C['out_dark']); p(c, 11, yf + 7, C['hair_shadow'])
    
    # Sienes canosas y patilla fina
    p(c, 11, yf + 1, C['hair_hl'])
    p(c, 12, yf + 2, C['hair_light'])
    p(c, 13, yf + 3, C['hair_base'])
    p(c, 13, yf + 4, C['hair_shadow']) # Patilla formal
    
    # Oreja
    p(c, 12, yf + 3, C['skin_shadow'])
    p(c, 12, yf + 4, C['skin_mid'])
    p(c, 12, yf + 5, C['skin_shadow'])
    
    # -------------------------------------------------------------------------
    # 2. Rostro Maduro y Autoritario (Fiscal de 55 años, cráneo sólido sin huecos)
    # -------------------------------------------------------------------------
    # Frente despejada con entrada madura (y = yf = 8)
    hl(c, 9, 13, yf, C['hair_shadow'])
    hl(c, 14, 18, yf, C['skin_base'])
    p(c, 8, yf, C['out_dark'])
    p(c, 17, yf, C['skin_hl'])
    p(c, 19, yf, C['skin_base'])
    p(c, 20, yf, C['out_dark'])
    
    # Ceja madura canosa/oscura y puente de la frente (y = yf + 1 = 9)
    hl(c, 9, 12, yf + 1, C['hair_shadow'])
    hl(c, 13, 17, yf + 1, C['skin_base'])
    p(c, 8, yf + 1, C['out_dark'])
    p(c, 18, yf + 1, C['eyebrow'])
    p(c, 19, yf + 1, C['eyebrow'])
    p(c, 20, yf + 1, C['skin_shadow'])
    p(c, 21, yf + 1, C['out_dark'])
    
    # Ojo distinguido (y = yf + 2 = 10)
    hl(c, 9, 11, yf + 2, C['hair_shadow'])
    hl(c, 12, 13, yf + 2, C['skin_shadow']) # Oreja superior
    hl(c, 14, 16, yf + 2, C['skin_base'])
    p(c, 8, yf + 2, C['out_dark'])
    p(c, 17, yf + 2, C['eye_white'])
    p(c, 18, yf + 2, C['eye_pupil'])
    p(c, 19, yf + 2, C['skin_mid'])
    p(c, 20, yf + 2, C['skin_hl']) # Puente de la nariz
    p(c, 21, yf + 2, C['out_dark'])
    
    # Nariz aguileña recta y proporcionada (y = yf + 3 = 11)
    hl(c, 9, 11, yf + 3, C['hair_shadow'])
    hl(c, 12, 13, yf + 3, C['skin_shadow']) # Oreja
    hl(c, 14, 18, yf + 3, C['skin_base'])
    p(c, 8, yf + 3, C['out_dark'])
    p(c, 19, yf + 3, C['skin_hl'])
    p(c, 20, yf + 3, C['skin_hl'])
    p(c, 21, yf + 3, C['skin_shadow']) # Punta
    p(c, 22, yf + 3, C['out_dark'])
    
    # Bigote canoso distinguido sobre el labio (y = yf + 4 = 12)
    hl(c, 9, 11, yf + 4, C['hair_shadow'])
    p(c, 12, yf + 4, C['skin_shadow']) # Lóbulo oreja
    hl(c, 13, 17, yf + 4, C['skin_base'])
    p(c, 8, yf + 4, C['out_dark'])
    p(c, 18, yf + 4, C['mustache_base'])
    p(c, 19, yf + 4, C['mustache_light'])
    p(c, 20, yf + 4, C['mustache_base'])
    p(c, 21, yf + 4, C['out_dark'])
    
    # Labios y mentón firme (y = yf + 5 = 13)
    hl(c, 9, 11, yf + 5, C['hair_shadow'])
    hl(c, 12, 17, yf + 5, C['skin_base'])
    p(c, 8, yf + 5, C['out_dark'])
    p(c, 18, yf + 5, C['skin_dark'])
    p(c, 19, yf + 5, C['skin_hl']) # Mentón
    p(c, 20, yf + 5, C['out_dark'])
    
    # Mandíbula y cuello (y = yf + 6 = 14)
    p(c, 9, yf + 6, C['out_dark'])
    hl(c, 10, 12, yf + 6, C['hair_shadow'])
    hl(c, 13, 17, yf + 6, C['skin_base'])
    p(c, 18, yf + 6, C['skin_shadow'])
    p(c, 19, yf + 6, C['out_dark'])
    
    # Bajo cuello (y = yf + 7 = 15)
    p(c, 10, yf + 7, C['out_dark'])
    hl(c, 11, 16, yf + 7, C['skin_shadow'])
    p(c, 17, yf + 7, C['out_dark'])
    
    # -------------------------------------------------------------------------
    # 3. Traje Formal de Sastre (Lana gris carbón, solapa, camisa y corbata)
    # -------------------------------------------------------------------------
    # Cuello de camisa blanca y nudo de corbata
    p(c, 11, yb - 1, C['out_dark'])
    hl(c, 12, 14, yb - 1, C['skin_shadow'])
    p(c, 15, yb - 1, C['shirt_white'])
    p(c, 16, yb - 1, C['shirt_white'])
    p(c, 17, yb - 1, C['tie_hl'])
    p(c, 18, yb - 1, C['out_dark'])
    
    # Torso estructurado de fiscal (espalda erguida, hombros con hombrera)
    for yline in range(yb, ys):
        hl(c, 10, 18, yline, C['suit_base'])
        p(c, 9, yline, C['out_dark'])
        p(c, 19, yline, C['out_dark'])
        
    # Hombreras y solapa
    hl(c, 10, 14, yb, C['suit_hl'])
    hl(c, 11, 15, yb + 1, C['suit_light'])
    
    # Corbata roja cayendo por el pecho
    p(c, 16, yb, C['shirt_white']); p(c, 17, yb, C['tie_hl'])
    p(c, 16, yb + 1, C['tie_base']); p(c, 17, yb + 1, C['tie_shadow'])
    p(c, 16, yb + 2, C['tie_base']); p(c, 17, yb + 2, C['suit_hl']) # Solapa
    p(c, 16, yb + 3, C['tie_base']); p(c, 17, yb + 3, C['suit_hl'])
    p(c, 17, yb + 4, C['suit_hl'])
    
    # Botón formal de sastre a la cintura
    p(c, 17, yb + 7, C['button'])
    p(c, 17, yb + 8, C['suit_shadow'])
    
    # Dobladillo inferior recto del saco
    hl(c, 10, 18, ys, C['suit_shadow'])
    p(c, 9, ys, C['out_dark']); p(c, 19, ys, C['out_dark'])
    
    # -------------------------------------------------------------------------
    # 4. Brazo y Manga con Puño Blanco de Camisa
    # -------------------------------------------------------------------------
    arm_shift = 0
    if not is_idle:
        if walk_phase == 0:
            arm_shift = -1 # Balanceo atrás
        elif walk_phase == 2:
            arm_shift = 1  # Balanceo adelante
            
    xa = 13 + arm_shift
    for yline in range(yb + 2, yb + 10):
        p(c, xa - 1, yline, C['suit_shadow'])
        p(c, xa, yline, C['suit_light'])
        p(c, xa + 1, yline, C['suit_base'])
        p(c, xa + 2, yline, C['suit_shadow'])
        
    # Puño blanco de camisa formal
    p(c, xa, yb + 10, C['shirt_white'])
    p(c, xa + 1, yb + 10, C['shirt_white'])
    
    # Mano madura
    p(c, xa, yb + 11, C['skin_shadow'])
    p(c, xa + 1, yb + 11, C['skin_base'])
    p(c, xa + 2, yb + 11, C['skin_mid'])
    p(c, xa + 1, yb + 12, C['skin_shadow'])
    
    # -------------------------------------------------------------------------
    # 5. Pantalón de Vestir y Zapatos de Cuero Lustrado
    # -------------------------------------------------------------------------
    if is_idle or walk_phase in (1, 3):
        # Pose firme y erguida
        for yline in range(ys + 1, 43):
            hl(c, 12, 17, yline, C['pants_base'])
            p(c, 11, yline, C['out_dark'])
            p(c, 18, yline, C['out_dark'])
            p(c, 15, yline, C['pants_hl']) # Raya de planchado frontal
            
        hl(c, 12, 17, 43, C['pants_shadow'])
        
        # Zapatos negros de vestir con brillo lustrado
        hl(c, 12, 18, 44, C['shoe_base'])
        p(c, 11, 44, C['out_dark']); p(c, 19, 44, C['out_dark'])
        p(c, 16, 44, C['shoe_shine']) # Brillo en puntera
        
        hl(c, 12, 19, 45, C['shoe_base'])
        p(c, 11, 45, C['shoe_shadow'])
        p(c, 18, 45, C['shoe_shine'])
        p(c, 20, 45, C['out_dark'])
        
        # Suela y tacón de vestir
        hl(c, 12, 20, 46, C['shoe_sole'])
        p(c, 12, 46, C['out_dark']); p(c, 13, 46, C['shoe_shadow'])
        
    elif walk_phase == 0:
        # Zancada elegante y contenida
        for yline in range(ys + 1, 43):
            shift = (yline - ys) * 2 // 3
            xf = 14 + shift
            p(c, xf - 1, yline, C['pants_shadow'])
            p(c, xf, yline, C['pants_base'])
            p(c, xf + 1, yline, C['pants_hl'])
            p(c, xf + 2, yline, C['out_dark'])
            
            xb = 12 - shift // 2
            p(c, xb - 1, yline, C['out_dark'])
            p(c, xb, yline, C['pants_shadow'])
            p(c, xb + 1, yline, C['pants_base'])
            
        # Zapato delantero
        hl(c, 17, 22, 43, C['shoe_base'])
        p(c, 20, 43, C['shoe_shine'])
        p(c, 23, 43, C['out_dark'])
        hl(c, 17, 23, 44, C['shoe_base'])
        p(c, 21, 44, C['shoe_shine'])
        p(c, 24, 44, C['out_dark'])
        hl(c, 17, 24, 45, C['shoe_sole'])
        
        # Zapato trasero
        hl(c, 8, 12, 43, C['shoe_shadow'])
        hl(c, 8, 12, 44, C['shoe_base'])
        hl(c, 8, 11, 45, C['shoe_sole'])
        
    elif walk_phase == 2:
        # Zancada inversa
        for yline in range(ys + 1, 43):
            shift = (yline - ys) * 2 // 3
            xf = 14 + shift
            p(c, xf - 1, yline, C['pants_shadow'])
            p(c, xf, yline, C['pants_base'])
            p(c, xf + 1, yline, C['pants_hl'])
            p(c, xf + 2, yline, C['out_dark'])
            
            xb = 12 - shift // 2
            p(c, xb - 1, yline, C['out_dark'])
            p(c, xb, yline, C['pants_shadow'])
            p(c, xb + 1, yline, C['pants_base'])
            
        hl(c, 16, 21, 43, C['shoe_base'])
        p(c, 19, 43, C['shoe_shine'])
        p(c, 22, 43, C['out_dark'])
        hl(c, 16, 22, 44, C['shoe_base'])
        p(c, 20, 44, C['shoe_shine'])
        p(c, 23, 44, C['out_dark'])
        hl(c, 16, 23, 45, C['shoe_sole'])
        
        hl(c, 9, 13, 43, C['shoe_shadow'])
        hl(c, 9, 13, 44, C['shoe_base'])
        hl(c, 9, 12, 45, C['shoe_sole'])
        
    return c

def canvas_to_img(canvas):
    img = Image.new('RGBA', (W, H))
    for y in range(H):
        for x in range(W):
            img.putpixel((x, y), canvas[y][x])
    return img

def build_valdivia_prosecutor_sheet():
    sheet = Image.new('RGBA', (128, 384), (0, 0, 0, 0))
    v_front = Image.open('assets/sprites/characters/valdivia_idle.png').convert('RGBA')
    
    # 1. Fila 2: Walk Side (4 cuadros)
    for c in range(4):
        f = canvas_to_img(draw_valdivia_side(c, False))
        sheet.paste(f, (c * W, 2 * H))
        sheet.paste(f, (c * W, 3 * H)) # respaldo
        
    # 2. Fila 6: Idle Side (4 cuadros)
    for c in range(4):
        f = canvas_to_img(draw_valdivia_side(c, True, c))
        sheet.paste(f, (c * W, 6 * H))
        sheet.paste(f, (c * W, 7 * H)) # respaldo
        
    # 3. Fila 4: Idle Down (Frontal) - El Valdivia original canónico con respiración sutil
    for c in range(4):
        f_down = v_front.copy()
        if c in (1, 2):
            crop_torso = v_front.crop((0, 0, W, 34))
            f_down.paste(Image.new('RGBA', (W, 35), (0,0,0,0)), (0, 0))
            f_down.paste(crop_torso, (0, -1))
        sheet.paste(f_down, (c * W, 4 * H))
        
    # 4. Fila 0: Walk Down (Frontal con paso)
    for c in range(4):
        f_walk = v_front.copy()
        leg_shift = [-2, 0, 2, 0][c]
        bob = [1, 0, 1, 0][c]
        if leg_shift != 0:
            crop_legs = v_front.crop((10, 36, 22, 48))
            f_walk.paste(Image.new('RGBA', (12, 12), (0,0,0,0)), (10, 36))
            f_walk.paste(crop_legs, (10 + leg_shift, 36 + bob))
        sheet.paste(f_walk, (c * W, 0 * H))
        
    # 5. Fila 1 y 5: Walk Up e Idle Up (Espalda)
    for c in range(4):
        f_up = sheet.crop((c * W, 0 * H, (c + 1) * W, 1 * H)).copy()
        p_up = f_up.load()
        for y in range(7, 16):
            for x in range(12, 20):
                if p_up[x, y][3] > 0:
                    p_up[x, y] = C['hair_base']
        sheet.paste(f_up, (c * W, 1 * H))
        sheet.paste(f_up, (c * W, 5 * H))
        
    out_path = 'assets/sprites/characters/valdivia_32x48.png'
    sheet.save(out_path)
    print(f'Successfully built authentic Fiscal Valdivia sheet: {out_path}')
    
    # Guardar vista previa 4x
    prev = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    prev.save('assets/sprites/characters/valdivia_32x48_preview.png')

if __name__ == '__main__':
    build_valdivia_prosecutor_sheet()
