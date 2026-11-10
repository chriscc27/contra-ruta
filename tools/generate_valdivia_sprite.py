import os
from PIL import Image

W, H = 32, 48

P = {
    'trans': (0, 0, 0, 0),
    'out_dark': (22, 18, 20, 255),
    'out_soft': (36, 28, 32, 255),
    
    # Silver / Salt & Pepper Hair
    'hair_hl': (195, 192, 195, 255),
    'hair_light': (160, 154, 156, 255),
    'hair_base': (125, 115, 118, 255),
    'hair_shadow': (86, 76, 80, 255),
    'hair_dark': (54, 45, 48, 255),
    
    # Andean Tan Skin (Dignified mature prosecutor)
    'skin_hl': (238, 172, 126, 255),
    'skin_base': (219, 143, 94, 255),
    'skin_mid': (196, 122, 80, 255),
    'skin_shadow': (165, 98, 62, 255),
    'skin_dark': (122, 70, 44, 255),
    'facial_line': (140, 80, 52, 255),
    'eye_pupil': (28, 20, 22, 255),
    'eye_white': (242, 238, 235, 255),
    'eyebrow': (65, 52, 56, 255),
    
    # White Dress Shirt & Collar
    'shirt_white': (240, 240, 245, 255),
    'shirt_shade': (175, 175, 185, 255),
    
    # Crimson Red Tie
    'tie_hl': (178, 54, 62, 255),
    'tie_base': (135, 40, 46, 255),
    'tie_shadow': (88, 24, 28, 255),
    
    # Charcoal Gray Wool Suit (Structured, authoritative)
    'suit_hl': (96, 84, 88, 255),
    'suit_light': (78, 66, 70, 255),
    'suit_base': (56, 46, 49, 255),
    'suit_shadow': (40, 32, 34, 255),
    'suit_dark': (26, 20, 22, 255),
    'button': (180, 160, 110, 255),
    
    # Suit Trousers
    'pants_hl': (74, 64, 68, 255),
    'pants_base': (52, 43, 46, 255),
    'pants_shadow': (36, 28, 31, 255),
    'pants_dark': (24, 18, 20, 255),
    
    # Dress Shoes (Polished dark leather)
    'shoe_shine': (80, 58, 50, 255),
    'shoe_base': (46, 30, 24, 255),
    'shoe_shadow': (32, 20, 16, 255),
    'shoe_sole': (18, 14, 12, 255),
}

def make_canvas():
    return [[P['trans'] for _ in range(W)] for _ in range(H)]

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
# VISTA LATERAL (SIDE) - Mirando a la derecha
# ==============================================================================
def draw_side(walk_phase=0, is_idle=False, idle_phase=0):
    c = make_canvas()
    
    bob = 0
    if is_idle:
        if idle_phase in (1, 2):
            bob = -1 # Elevación leve por respiración
    else:
        if walk_phase in (0, 2):
            bob = 1 # Flexión en zancada
            
    yh = 2 + bob
    yf = 7 + bob
    yb = 17 + bob
    ys = 34 + bob
    
    # -------------------------------------------------------------------------
    # 1. Cabello canoso peinado hacia atrás (sólido, sin huecos)
    # -------------------------------------------------------------------------
    hl(c, 11, 18, yh, P['out_dark'])
    hl(c, 10, 19, yh + 1, P['hair_base'])
    p(c, 9, yh + 1, P['out_dark']); p(c, 20, yh + 1, P['out_dark'])
    hl(c, 13, 16, yh + 1, P['hair_hl'])
    
    for y in range(yh + 2, yh + 5):
        hl(c, 9, 19, y, P['hair_base'])
        p(c, 8, y, P['out_dark']); p(c, 20, y, P['out_dark'])
    hl(c, 12, 16, yh + 2, P['hair_hl'])
    hl(c, 11, 15, yh + 3, P['hair_light'])
    p(c, 18, yh + 4, P['hair_hl']); p(c, 19, yh + 4, P['hair_light'])
    
    # -------------------------------------------------------------------------
    # 2. Cabeza y rostro (relleno continuo de x=9 a x=frente)
    # -------------------------------------------------------------------------
    # y = yf (Frente y sienes)
    hl(c, 9, 12, yf, P['hair_shadow'])
    hl(c, 13, 18, yf, P['skin_base'])
    p(c, 8, yf, P['out_dark']); p(c, 17, yf, P['skin_hl'])
    p(c, 19, yf, P['skin_shadow']); p(c, 20, yf, P['out_dark'])
    
    # y = yf + 1 (Ceja y sien)
    hl(c, 9, 11, yf + 1, P['hair_shadow'])
    hl(c, 12, 13, yf + 1, P['hair_light'])
    hl(c, 14, 17, yf + 1, P['skin_base'])
    p(c, 18, yf + 1, P['eyebrow']); p(c, 19, yf + 1, P['skin_base'])
    p(c, 8, yf + 1, P['out_dark']); p(c, 20, yf + 1, P['out_dark'])
    
    # y = yf + 2 (Ojo y puente de nariz)
    hl(c, 9, 11, yf + 2, P['hair_shadow'])
    hl(c, 12, 13, yf + 2, P['hair_base'])
    hl(c, 14, 16, yf + 2, P['skin_base'])
    p(c, 17, yf + 2, P['eye_white'])
    p(c, 18, yf + 2, P['eye_pupil'])
    p(c, 19, yf + 2, P['skin_mid'])
    p(c, 20, yf + 2, P['skin_hl']) # Puente
    p(c, 8, yf + 2, P['out_dark']); p(c, 21, yf + 2, P['out_dark'])
    
    # y = yf + 3 (Nariz pronunciada de fiscal)
    hl(c, 9, 11, yf + 3, P['hair_shadow'])
    hl(c, 12, 13, yf + 3, P['skin_shadow']) # Oreja superior
    hl(c, 14, 18, yf + 3, P['skin_base'])
    p(c, 19, yf + 3, P['skin_hl']); p(c, 20, yf + 3, P['skin_hl'])
    p(c, 21, yf + 3, P['skin_shadow']) # Punta
    p(c, 8, yf + 3, P['out_dark']); p(c, 22, yf + 3, P['out_dark'])
    
    # y = yf + 4 (Bigote / línea de expresión madura y base de nariz)
    hl(c, 9, 11, yf + 4, P['hair_shadow'])
    hl(c, 12, 13, yf + 4, P['skin_shadow']) # Oreja
    hl(c, 14, 18, yf + 4, P['skin_base'])
    p(c, 19, yf + 4, P['skin_shadow']); p(c, 20, yf + 4, P['facial_line'])
    p(c, 8, yf + 4, P['out_dark']); p(c, 21, yf + 4, P['out_dark'])
    
    # y = yf + 5 (Labios)
    hl(c, 9, 11, yf + 5, P['hair_shadow'])
    p(c, 12, yf + 5, P['skin_shadow']) # Lóbulo oreja
    hl(c, 13, 18, yf + 5, P['skin_base'])
    p(c, 19, yf + 5, P['skin_shadow']); p(c, 20, yf + 5, P['skin_dark'])
    p(c, 8, yf + 5, P['out_dark']); p(c, 21, yf + 5, P['out_dark'])
    
    # y = yf + 6 (Mentón firme y mandíbula)
    hl(c, 9, 11, yf + 6, P['hair_shadow'])
    hl(c, 12, 17, yf + 6, P['skin_base'])
    p(c, 18, yf + 6, P['skin_hl'])     # Mentón
    p(c, 19, yf + 6, P['skin_base'])
    p(c, 8, yf + 6, P['out_dark']); p(c, 20, yf + 6, P['out_dark'])
    
    # y = yf + 7 (Cuello y nuca)
    p(c, 9, yf + 7, P['out_dark'])
    hl(c, 10, 12, yf + 7, P['hair_shadow'])
    hl(c, 13, 17, yf + 7, P['skin_shadow'])
    p(c, 18, yf + 7, P['out_dark'])
    
    # y = yf + 8 (Bajo cuello)
    p(c, 10, yf + 8, P['out_dark'])
    hl(c, 11, 16, yf + 8, P['skin_shadow'])
    p(c, 17, yf + 8, P['out_dark'])
    
    # -------------------------------------------------------------------------
    # 3. Traje Formal (Charcoal gris oscuro, solapa, camisa y corbata roja)
    # -------------------------------------------------------------------------
    # Cuello de camisa blanca y nudo de corbata roja
    p(c, 10, yb - 1, P['out_dark'])
    hl(c, 11, 15, yb - 1, P['skin_shadow'])
    p(c, 16, yb - 1, P['shirt_white'])
    p(c, 17, yb - 1, P['shirt_white'])
    p(c, 18, yb - 1, P['out_dark'])
    
    p(c, 17, yb, P['shirt_white'])
    p(c, 18, yb, P['tie_hl'])
    p(c, 19, yb, P['out_dark'])
    
    # Torso continuo (x=10 a x=18)
    for yline in range(yb, ys):
        hl(c, 10, 18, yline, P['suit_base'])
        p(c, 9, yline, P['out_dark'])
        p(c, 19, yline, P['out_dark'])
        
    # Detalles del traje
    # Brillo de hombro
    hl(c, 11, 13, yb, P['suit_hl'])
    hl(c, 11, 14, yb + 1, P['suit_light'])
    
    # Corbata roja cayendo al frente
    p(c, 17, yb + 1, P['tie_base']); p(c, 18, yb + 1, P['tie_shadow'])
    p(c, 17, yb + 2, P['tie_base']); p(c, 18, yb + 2, P['tie_shadow'])
    p(c, 17, yb + 3, P['tie_base']); p(c, 18, yb + 3, P['suit_hl'])
    p(c, 17, yb + 4, P['suit_base']); p(c, 18, yb + 4, P['suit_hl']) # Solapa
    p(c, 18, yb + 5, P['suit_hl'])
    
    # Botón de traje a la cintura
    p(c, 18, yb + 7, P['button'])
    p(c, 18, yb + 8, P['suit_shadow'])
    
    # Dobladillo inferior del saco
    hl(c, 10, 18, ys, P['suit_shadow'])
    p(c, 9, ys, P['out_dark']); p(c, 19, ys, P['out_dark'])
    
    # -------------------------------------------------------------------------
    # 4. Brazo y Mano (Acompaña la caminata formal)
    # -------------------------------------------------------------------------
    arm_offset = 0
    if not is_idle:
        if walk_phase == 0:
            arm_offset = -1 # Oscilación atrás
        elif walk_phase == 2:
            arm_offset = 1  # Oscilación adelante
            
    xa = 13 + arm_offset
    for yline in range(yb + 2, yb + 10):
        p(c, xa - 1, yline, P['suit_shadow'])
        p(c, xa, yline, P['suit_light'])
        p(c, xa + 1, yline, P['suit_base'])
        p(c, xa + 2, yline, P['suit_shadow'])
        
    # Puño blanco de camisa
    p(c, xa, yb + 10, P['shirt_white'])
    p(c, xa + 1, yb + 10, P['shirt_white'])
    
    # Mano (color piel formal)
    p(c, xa, yb + 11, P['skin_shadow'])
    p(c, xa + 1, yb + 11, P['skin_base'])
    p(c, xa + 2, yb + 11, P['skin_mid'])
    p(c, xa + 1, yb + 12, P['skin_shadow'])
    
    # -------------------------------------------------------------------------
    # 5. Piernas y Zapatos (Caminata fluida de 4 fases)
    # -------------------------------------------------------------------------
    if is_idle or walk_phase in (1, 3):
        # Pose firme y digna: piernas alineadas con raya de planchado
        for yline in range(ys + 1, 44):
            hl(c, 12, 17, yline, P['pants_base'])
            p(c, 11, yline, P['out_dark'])
            p(c, 18, yline, P['out_dark'])
            p(c, 15, yline, P['pants_hl']) # Raya de planchado
            
        hl(c, 12, 17, 43, P['pants_shadow'])
        
        # Zapatos de vestir negros pulidos
        hl(c, 12, 18, 44, P['shoe_base'])
        p(c, 11, 44, P['out_dark'])
        p(c, 19, 44, P['out_dark'])
        p(c, 16, 44, P['shoe_shine'])
        
        hl(c, 12, 19, 45, P['shoe_base'])
        p(c, 11, 45, P['shoe_shadow'])
        p(c, 18, 45, P['shoe_shine'])
        p(c, 20, 45, P['out_dark'])
        
        # Suela y tacón de vestir
        hl(c, 12, 20, 46, P['shoe_sole'])
        p(c, 12, 46, P['out_dark'])
        p(c, 13, 46, P['shoe_shadow'])
        
    elif walk_phase == 0:
        # Pierna delantera da paso adelante, pierna trasera impulsa atrás
        for yline in range(ys + 1, 43):
            shift = (yline - ys) * 2 // 3
            xf = 14 + shift
            p(c, xf - 1, yline, P['pants_shadow'])
            p(c, xf, yline, P['pants_base'])
            p(c, xf + 1, yline, P['pants_hl'])
            p(c, xf + 2, yline, P['out_dark'])
            
            xb = 12 - shift // 2
            p(c, xb - 1, yline, P['out_dark'])
            p(c, xb, yline, P['pants_shadow'])
            p(c, xb + 1, yline, P['pants_base'])
            
        # Zapato delantero
        hl(c, 17, 22, 43, P['shoe_base'])
        p(c, 20, 43, P['shoe_shine'])
        p(c, 23, 43, P['out_dark'])
        hl(c, 17, 23, 44, P['shoe_base'])
        p(c, 21, 44, P['shoe_shine'])
        p(c, 24, 44, P['out_dark'])
        hl(c, 17, 24, 45, P['shoe_sole'])
        
        # Zapato trasero
        hl(c, 8, 12, 43, P['shoe_shadow'])
        hl(c, 8, 12, 44, P['shoe_base'])
        hl(c, 8, 11, 45, P['shoe_sole'])
        
    elif walk_phase == 2:
        # Pierna contraria adelante
        for yline in range(ys + 1, 43):
            shift = (yline - ys) * 2 // 3
            xf = 14 + shift
            p(c, xf - 1, yline, P['pants_shadow'])
            p(c, xf, yline, P['pants_base'])
            p(c, xf + 1, yline, P['pants_hl'])
            p(c, xf + 2, yline, P['out_dark'])
            
            xb = 12 - shift // 2
            p(c, xb - 1, yline, P['out_dark'])
            p(c, xb, yline, P['pants_shadow'])
            p(c, xb + 1, yline, P['pants_base'])
            
        hl(c, 16, 21, 43, P['shoe_base'])
        p(c, 19, 43, P['shoe_shine'])
        p(c, 22, 43, P['out_dark'])
        hl(c, 16, 22, 44, P['shoe_base'])
        p(c, 20, 44, P['shoe_shine'])
        p(c, 23, 44, P['out_dark'])
        hl(c, 16, 23, 45, P['shoe_sole'])
        
        hl(c, 9, 13, 43, P['shoe_shadow'])
        hl(c, 9, 13, 44, P['shoe_base'])
        hl(c, 9, 12, 45, P['shoe_sole'])
        
    return c

def canvas_to_img(canvas):
    img = Image.new('RGBA', (W, H))
    for y in range(H):
        for x in range(W):
            img.putpixel((x, y), canvas[y][x])
    return img

def check_holes(im, frame_name=""):
    pixels = im.load()
    w, h = im.size
    holes = []
    for y in range(h):
        xs = [x for x in range(w) if pixels[x, y][3] > 0]
        if xs:
            for x in range(min(xs), max(xs) + 1):
                if pixels[x, y][3] == 0:
                    holes.append((x, y))
    if holes:
        print(f"WARNING: {frame_name} has {len(holes)} interior transparent holes at: {holes[:5]}")
    return len(holes)

# ==============================================================================
# CONSTRUCCIÓN DE LA HOJA COMPLETA DE VALDIVIA (128x384)
# ==============================================================================
def build_valdivia_sheet():
    sheet = Image.new('RGBA', (128, 384), (0, 0, 0, 0))
    
    # 1. Cargar el Valdivia Frontal canónico original (valdivia_idle.png)
    v_idle_orig = Image.open('assets/sprites/characters/valdivia_idle.png').convert('RGBA')
    
    # Generar 4 frames de Walk Side (Fila 2)
    frames_walk_side = [draw_side(c, False) for c in range(4)]
    for c, f in enumerate(frames_walk_side):
        img_f = canvas_to_img(f)
        check_holes(img_f, f"Walk Side Frame {c}")
        sheet.paste(img_f, (c * W, 2 * H))
        
    # Generar 4 frames de Idle Side (Fila 6)
    frames_idle_side = [draw_side(c, True, c) for c in range(4)]
    for c, f in enumerate(frames_idle_side):
        img_f = canvas_to_img(f)
        check_holes(img_f, f"Idle Side Frame {c}")
        sheet.paste(img_f, (c * W, 6 * H))
        
    # Fila 4: Idle Down (Frontal) - El Valdivia original canónico con respiración sutil
    for c in range(4):
        # Frame 0: original exacto
        # Frame 1: respiración sutil (elevación 1px de hombros/pecho)
        # Frame 2: respiración sostenida
        # Frame 3: retorno suave
        f_down = v_idle_orig.copy()
        if c in (1, 2):
            # Mover pecho y hombros 1px hacia arriba de forma natural
            crop_torso = v_idle_orig.crop((0, 0, W, 34))
            f_down.paste(Image.new('RGBA', (W, 35), (0,0,0,0)), (0, 0))
            f_down.paste(crop_torso, (0, -1))
        sheet.paste(f_down, (c * W, 4 * H))
        
    # Fila 0: Walk Down (Frontal)
    for c in range(4):
        f_walk = v_idle_orig.copy()
        leg_shift = [-2, 0, 2, 0][c]
        bob = [1, 0, 1, 0][c]
        # Aplicar sutil zancada en los pies
        if leg_shift != 0:
            # Cortar zona de piernas y desplazar
            crop_legs = v_idle_orig.crop((10, 36, 22, 48))
            f_walk.paste(Image.new('RGBA', (12, 12), (0,0,0,0)), (10, 36))
            f_walk.paste(crop_legs, (10 + leg_shift, 36 + bob))
        sheet.paste(f_walk, (c * W, 0 * H))
        
    # Fila 1 y 5: Walk Up e Idle Up (Espalda)
    # Por si se usa vista trasera, reflejamos el torso con pelo hacia atrás
    for c in range(4):
        f_up = sheet.crop((c * W, 0 * H, (c + 1) * W, 1 * H)).copy()
        # Cubrir la cara con cabello canoso
        p_up = f_up.load()
        for y in range(7, 16):
            for x in range(12, 20):
                if p_up[x, y][3] > 0:
                    p_up[x, y] = P['hair_base']
        sheet.paste(f_up, (c * W, 1 * H))
        sheet.paste(f_up, (c * W, 5 * H))
        
    # Fila 3 y 7: Copias de seguridad para side walk / idle alt
    for c in range(4):
        sheet.paste(canvas_to_img(frames_walk_side[c]), (c * W, 3 * H))
        sheet.paste(canvas_to_img(frames_idle_side[c]), (c * W, 7 * H))
        
    out_path = 'assets/sprites/characters/valdivia_32x48.png'
    sheet.save(out_path)
    print(f"Saved complete Valdivia sheet: {out_path} ({sheet.size})")
    
    # Generar vista previa 4x
    prev = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    prev.save('assets/sprites/characters/valdivia_32x48_preview.png')
    print("Saved preview at 4x!")

if __name__ == '__main__':
    build_valdivia_sheet()
