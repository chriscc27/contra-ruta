import os
from PIL import Image

W, H = 32, 48

# Rich, defined color palette matching Contra-Ruta and the reference image
P = {
    'trans': (0, 0, 0, 0),
    'out_dark': (20, 16, 22, 255),
    'out_skirt': (64, 8, 12, 255),
    'out_blue': (8, 20, 56, 255),
    'black': (14, 12, 16, 255),
    
    # Bowler Hat (Bombín gris)
    'hat_hl': (220, 226, 234, 255),
    'hat_light': (184, 190, 200, 255),
    'hat_base': (148, 154, 164, 255),
    'hat_shadow': (104, 110, 120, 255),
    'hat_dark': (66, 70, 80, 255),
    'hat_band': (30, 32, 38, 255),
    'hat_band_hl': (56, 60, 70, 255),
    
    # Hair & Tullma
    'hair_hl': (68, 56, 62, 255),
    'hair_base': (34, 26, 30, 255),
    'hair_shadow': (18, 14, 16, 255),
    'tul_hl': (236, 202, 148, 255),
    'tul_base': (194, 154, 102, 255),
    'tul_shadow': (136, 100, 60, 255),
    'gold': (250, 216, 108, 255),       # Earring
    'gold_sh': (184, 148, 60, 255),
    
    # Skin & Face (Warm, detailed Andean skin tones)
    'skin_hl': (254, 222, 194, 255),    # Forehead, nose bridge, cheek highlights
    'skin_base': (236, 184, 148, 255),  # Base skin
    'skin_mid': (210, 156, 120, 255),   # Soft cheek / jaw contour
    'skin_shadow': (180, 126, 94, 255), # Jawline, under-nose, eye sockets
    'skin_dark': (142, 90, 64, 255),    # Nostril, lip contour, ear cavity
    'blush': (232, 136, 124, 255),      # Rosy cheek blush
    'lip_top': (200, 76, 74, 255),      # Defined upper lip
    'lip_bot': (234, 108, 106, 255),    # Full lower lip
    'lip_shine': (252, 164, 160, 255),  # Lip highlight
    'eye_pupil': (22, 16, 20, 255),     # Dark iris/pupil
    'eye_white': (250, 246, 242, 255),  # Eye sclera
    'eyebrow': (38, 24, 28, 255),       # Eyebrow
    
    # Hands
    'hand_hl': (254, 222, 196, 255),    # Knuckle & finger highlights
    'hand_base': (234, 184, 150, 255),
    'hand_shadow': (182, 128, 96, 255),
    'hand_crease': (144, 92, 66, 255),  # Finger separation lines
    
    # Blouse (Azul eléctrico / Azul rey con textura)
    'blu_hl': (102, 170, 255, 255),
    'blu_bright': (52, 126, 246, 255),
    'blu_base': (28, 82, 200, 255),
    'blu_mid': (20, 62, 160, 255),
    'blu_shadow': (14, 46, 124, 255),
    'blu_dark': (10, 28, 80, 255),
    
    # Pollera Roja (Tiered Bolivian skirt)
    'red_hl': (254, 92, 92, 255),
    'red_bright': (232, 44, 50, 255),
    'red_base': (194, 26, 36, 255),
    'red_mid': (156, 18, 28, 255),
    'red_shadow': (118, 14, 22, 255),
    'red_dark': (76, 8, 16, 255),
    'lace_hl': (255, 136, 136, 255),
    'lace_base': (216, 34, 44, 255),
    'lace_shadow': (98, 12, 20, 255),
    
    # Legs & Shoes (Zapatos de cholita: ballerinas azul rey con tiras finas)
    'leg_base': (234, 186, 154, 255),   # Ankle skin/stockings
    'leg_shadow': (188, 138, 110, 255),
    'shoe_hl': (68, 140, 255, 255),     # Shoe strap & shine
    'shoe_bright': (38, 100, 224, 255),
    'shoe_base': (24, 72, 178, 255),
    'shoe_shadow': (16, 42, 114, 255),
    'shoe_sole': (16, 18, 26, 255)      # Sole resting on ground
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
# VISTA FRONTAL (DOWN)
# ==============================================================================
def draw_down(walk_phase=0, is_idle=False, idle_phase=0):
    c = make_canvas()
    
    bob = 0
    sway = 0
    if is_idle:
        if idle_phase == 1:
            bob = -1 # Elevación sutil por respiración
    else:
        if walk_phase in (0, 2):
            bob = 1 # Descenso por zancada
        if walk_phase == 0:
            sway = -1
        elif walk_phase == 2:
            sway = 1
            
    yh = 2 + bob   # Sombrero (y=2..7)
    yf = 8 + bob   # Cabeza/Rostro (y=8..16)
    yb = 17 + bob  # Blusa/Torso/Manos (y=17..26)
    ys = 27 + bob  # Pollera (y=27..40)
    
    # --- 1. SOMBRERO BOMBÍN GRIS ---
    hl(c, 12, 19, yh, P['out_dark'])
    hl(c, 11, 20, yh + 1, P['hat_light'])
    p(c, 11, yh + 1, P['out_dark']); p(c, 20, yh + 1, P['out_dark'])
    p(c, 13, yh + 1, P['hat_hl']); p(c, 14, yh + 1, P['hat_hl'])
    
    hl(c, 10, 21, yh + 2, P['hat_base'])
    p(c, 10, yh + 2, P['out_dark']); p(c, 21, yh + 2, P['out_dark'])
    p(c, 12, yh + 2, P['hat_hl']); p(c, 13, yh + 2, P['hat_hl'])
    p(c, 18, yh + 2, P['hat_shadow']); p(c, 19, yh + 2, P['hat_dark'])
    
    hl(c, 10, 21, yh + 3, P['hat_base'])
    p(c, 10, yh + 3, P['out_dark']); p(c, 21, yh + 3, P['out_dark'])
    p(c, 12, yh + 3, P['hat_light'])
    p(c, 19, yh + 3, P['hat_shadow']); p(c, 20, yh + 3, P['hat_dark'])
    
    # Cinta oscura con broche dorado
    hl(c, 10, 21, yh + 4, P['hat_band'])
    p(c, 10, yh + 4, P['out_dark']); p(c, 21, yh + 4, P['out_dark'])
    p(c, 12, yh + 4, P['hat_band_hl'])
    p(c, 11, yh + 4, P['gold'])
    
    # Ala curvada hacia arriba
    p(c, 8, yh + 4, P['out_dark'])
    p(c, 8, yh + 5, P['hat_light'])
    hl(c, 9, 22, yh + 5, P['hat_base'])
    p(c, 23, yh + 4, P['out_dark'])
    p(c, 23, yh + 5, P['hat_shadow'])
    hl(c, 9, 22, yh + 6, P['hat_dark'])
    
    # --- 2. CABELLO Y ROSTRO MUY DEFINIDO (y=8..16) ---
    # Cabello superior bajo ala
    hl(c, 10, 21, yf, P['hair_base'])
    p(c, 15, yf, P['skin_mid']) # Raya del peinado
    p(c, 16, yf, P['hair_shadow'])
    
    # Mechones laterales y contornos (ambos lados hasta yf+8)
    vl(c, 9, yf + 1, yf + 7, P['out_dark'])
    vl(c, 10, yf + 1, yf + 6, P['hair_base'])
    p(c, 10, yf + 2, P['hair_hl']); p(c, 10, yf + 4, P['hair_hl'])
    
    vl(c, 22, yf + 1, yf + 7, P['out_dark'])
    vl(c, 21, yf + 1, yf + 6, P['hair_base'])
    p(c, 21, yf + 2, P['hair_shadow']); p(c, 21, yf + 4, P['hair_shadow'])
    
    # Orejas con aretes dorados
    p(c, 9, yf + 3, P['skin_mid'])
    p(c, 9, yf + 4, P['gold']); p(c, 9, yf + 5, P['gold_sh']) # Arete izq
    p(c, 22, yf + 3, P['skin_mid'])
    p(c, 22, yf + 4, P['gold']); p(c, 22, yf + 5, P['gold_sh']) # Arete der
    
    # Frente iluminada
    rect(c, 11, yf + 1, 20, yf + 2, P['skin_base'])
    hl(c, 13, 18, yf + 1, P['skin_hl'])
    hl(c, 14, 17, yf + 2, P['skin_hl'])
    
    # Cejas arqueadas definidas (yf+3 = 11)
    p(c, 12, yf + 3, P['eyebrow']); p(c, 13, yf + 3, P['eyebrow'])
    p(c, 14, yf + 3, P['skin_shadow'])
    p(c, 15, yf + 3, P['skin_hl']); p(c, 16, yf + 3, P['skin_hl'])
    p(c, 17, yf + 3, P['skin_shadow'])
    p(c, 18, yf + 3, P['eyebrow']); p(c, 19, yf + 3, P['eyebrow'])
    
    # Ojos expresivos (yf+4 = 12)
    p(c, 11, yf + 4, P['skin_base'])
    p(c, 12, yf + 4, P['eye_white']) # Esclera
    p(c, 13, yf + 4, P['eye_pupil']) # Pupila oscura
    p(c, 14, yf + 4, P['skin_hl'])    # Puente nariz
    p(c, 15, yf + 4, P['skin_hl'])
    p(c, 16, yf + 4, P['skin_mid'])
    p(c, 17, yf + 4, P['eye_pupil']) # Pupila oscura
    p(c, 18, yf + 4, P['eye_white']) # Esclera
    p(c, 19, yf + 4, P['skin_base'])
    p(c, 20, yf + 4, P['hair_shadow'])
    
    # Párpado inferior, mejillas y nariz (yf+5 = 13)
    p(c, 11, yf + 5, P['blush']); p(c, 12, yf + 5, P['blush']) # Rubor
    p(c, 13, yf + 5, P['skin_shadow']) # Párpado
    p(c, 14, yf + 5, P['skin_hl'])
    p(c, 15, yf + 5, P['skin_hl'])    # Nariz luz
    p(c, 16, yf + 5, P['skin_shadow'])
    p(c, 17, yf + 5, P['skin_shadow']) # Párpado
    p(c, 18, yf + 5, P['blush']); p(c, 19, yf + 5, P['blush']) # Rubor
    p(c, 20, yf + 5, P['skin_shadow'])
    
    # Fosas nasales, mejillas y filtro (yf+6 = 14)
    p(c, 11, yf + 6, P['skin_mid'])
    p(c, 12, yf + 6, P['blush'])
    p(c, 13, yf + 6, P['skin_base'])
    p(c, 14, yf + 6, P['skin_hl'])    # Brillo punta nariz
    p(c, 15, yf + 6, P['skin_shadow'])# Fosa nasal
    p(c, 16, yf + 6, P['skin_base'])
    p(c, 17, yf + 6, P['skin_base'])
    p(c, 18, yf + 6, P['blush'])
    p(c, 19, yf + 6, P['skin_mid'])
    p(c, 20, yf + 6, P['hair_shadow'])
    
    # Labios superior e inferior (yf+7 = 15)
    p(c, 11, yf + 7, P['out_dark'])
    p(c, 12, yf + 7, P['skin_mid'])
    p(c, 13, yf + 7, P['skin_shadow'])
    p(c, 14, yf + 7, P['lip_top'])    # Labio superior
    p(c, 15, yf + 7, P['lip_bot'])    # Labio inferior
    p(c, 16, yf + 7, P['lip_shine'])  # Brillo de labios
    p(c, 17, yf + 7, P['skin_shadow'])
    p(c, 18, yf + 7, P['skin_mid'])
    p(c, 19, yf + 7, P['skin_shadow'])
    p(c, 20, yf + 7, P['out_dark'])
    
    # Mentón y mandíbula definida (yf+8 = 16)
    p(c, 11, yf + 8, P['out_dark'])
    p(c, 12, yf + 8, P['skin_shadow'])
    hl(c, 13, 16, yf + 8, P['skin_hl']) # Mentón iluminado
    p(c, 17, yf + 8, P['skin_shadow'])
    p(c, 18, yf + 8, P['skin_shadow'])
    p(c, 19, yf + 8, P['out_dark'])
    p(c, 20, yf + 8, P['hair_base'])
    p(c, 21, yf + 8, P['out_dark'])
    
    # Trenza larga frontal izquierda con tullmas
    vl(c, 8, yf + 5, yb + 5, P['out_dark'])
    vl(c, 9, yf + 5, yb + 5, P['hair_base'])
    vl(c, 10, yf + 6, yb + 5, P['hair_shadow'])
    for yt in range(yf + 6, yb + 5, 2):
        p(c, 9, yt, P['hair_hl'])
    # Tullmas (pompones de lana dorados)
    rect(c, 8, yb + 6, 10, yb + 8, P['tul_base'])
    p(c, 8, yb + 6, P['tul_hl']); p(c, 9, yb + 6, P['tul_hl'])
    p(c, 10, yb + 8, P['tul_shadow'])
    vl(c, 8, yb + 9, yb + 10, P['tul_base'])
    vl(c, 9, yb + 9, yb + 10, P['tul_shadow'])
    p(c, 7, yb + 7, P['out_dark']); p(c, 11, yb + 7, P['out_dark'])
    
    # --- 3. BLUSA AZUL REY CON HOMBROS DESCUBIERTOS (yb = 17..26) ---
    # Cuello y garganta (y=17)
    hl(c, 13, 17, yb, P['skin_shadow'])
    p(c, 14, yb, P['skin_base']); p(c, 15, yb, P['skin_base'])
    p(c, 12, yb, P['out_dark']); p(c, 18, yb, P['out_dark'])
    
    # Hombros descubiertos (piel visible entre mangas y cuello)
    p(c, 7, yb, P['out_dark']); p(c, 8, yb, P['skin_hl']); p(c, 9, yb, P['skin_base'])
    p(c, 21, yb, P['skin_base']); p(c, 22, yb, P['skin_hl']); p(c, 23, yb, P['out_dark'])
    
    p(c, 7, yb + 1, P['out_dark']); p(c, 8, yb + 1, P['skin_base']); p(c, 9, yb + 1, P['skin_shadow'])
    p(c, 21, yb + 1, P['skin_shadow']); p(c, 22, yb + 1, P['skin_base']); p(c, 23, yb + 1, P['out_dark'])
    
    # Escote cruzado
    hl(c, 10, 20, yb + 1, P['blu_base'])
    p(c, 13, yb + 1, P['skin_mid']); p(c, 17, yb + 1, P['skin_mid'])
    
    # Cuerpo completo de la blusa sin huecos (y=yb+2 a yb+9 = 19..26)
    for yline in range(yb + 2, ys):
        # Fondo completo del torso
        hl(c, 10, 20, yline, P['blu_base'])
        p(c, 10, yline, P['blu_dark'])
        p(c, 11, yline, P['blu_bright'])
        p(c, 13, yline, P['blu_hl'])
        p(c, 14, yline, P['blu_bright'])
        p(c, 16, yline, P['blu_hl'])
        p(c, 17, yline, P['blu_bright'])
        p(c, 19, yline, P['blu_shadow'])
        p(c, 20, yline, P['blu_dark'])
        
        # Mangas largas
        p(c, 6, yline, P['out_dark']); hl(c, 7, 9, yline, P['blu_base'])
        p(c, 8, yline, P['blu_hl'] if yline % 2 == 0 else P['blu_bright'])
        hl(c, 21, 23, yline, P['blu_mid']); p(c, 24, yline, P['out_dark'])
        p(c, 22, yline, P['blu_shadow'])
        
    # --- 4. MANOS Y DEDOS MUY DEFINIDOS (y=yb+7..yb+9 = 24..26) ---
    if is_idle or walk_phase in (1, 3):
        # Manos entrelazadas al frente con dedos y nudillos
        # Muñecas saliendo de puños
        p(c, 10, yb + 7, P['skin_shadow']); p(c, 11, yb + 7, P['skin_base'])
        p(c, 19, yb + 7, P['skin_shadow']); p(c, 20, yb + 7, P['skin_base'])
        
        # Nudillos y pulgares
        p(c, 12, yb + 7, P['out_dark'])
        p(c, 13, yb + 7, P['hand_hl'])    # Nudillo izq
        p(c, 14, yb + 7, P['hand_base'])
        p(c, 15, yb + 7, P['hand_crease'])# Unión de manos
        p(c, 16, yb + 7, P['hand_hl'])    # Nudillo der
        p(c, 17, yb + 7, P['hand_base'])
        p(c, 18, yb + 7, P['out_dark'])
        
        # Falanges y líneas de separación de dedos
        p(c, 12, yb + 8, P['out_dark'])
        p(c, 13, yb + 8, P['hand_base'])
        p(c, 14, yb + 8, P['hand_crease'])# Separación índice
        p(c, 15, yb + 8, P['hand_hl'])    # Brillo dedo medio
        p(c, 16, yb + 8, P['hand_crease'])# Separación anular
        p(c, 17, yb + 8, P['hand_base'])
        p(c, 18, yb + 8, P['out_dark'])
        
        # Puntas de los dedos
        p(c, 13, yb + 9, P['hand_shadow'])
        p(c, 14, yb + 9, P['hand_base'])
        p(c, 15, yb + 9, P['hand_base'])
        p(c, 16, yb + 9, P['hand_shadow'])
        hl(c, 13, 16, yb + 10, P['out_dark'])
    elif walk_phase == 0:
        # Mano izquierda adelante, derecha atrás
        p(c, 8, yb + 7, P['skin_shadow']); p(c, 9, yb + 7, P['hand_hl'])
        p(c, 8, yb + 8, P['hand_base']); p(c, 9, yb + 8, P['hand_hl']); p(c, 10, yb + 8, P['hand_crease'])
        p(c, 8, yb + 9, P['hand_shadow']); p(c, 9, yb + 9, P['hand_base'])
        vl(c, 7, yb + 7, yb + 9, P['out_dark']); p(c, 10, yb + 9, P['out_dark'])
        
        p(c, 21, yb + 7, P['hand_shadow']); p(c, 22, yb + 7, P['hand_base'])
        p(c, 21, yb + 8, P['out_dark']); p(c, 22, yb + 8, P['hand_shadow'])
    elif walk_phase == 2:
        # Mano derecha adelante, izquierda atrás
        p(c, 21, yb + 7, P['hand_hl']); p(c, 22, yb + 7, P['skin_shadow'])
        p(c, 20, yb + 8, P['hand_crease']); p(c, 21, yb + 8, P['hand_hl']); p(c, 22, yb + 8, P['hand_base'])
        p(c, 21, yb + 9, P['hand_base']); p(c, 22, yb + 9, P['hand_shadow'])
        vl(c, 23, yb + 7, yb + 9, P['out_dark']); p(c, 20, yb + 9, P['out_dark'])
        
        p(c, 8, yb + 7, P['hand_base']); p(c, 9, yb + 7, P['hand_shadow'])
        p(c, 8, yb + 8, P['hand_shadow']); p(c, 9, yb + 8, P['out_dark'])
        
    # --- 5. POLLERA ROJA PACEÑA EN 3 NIVELES (ys = 27..40) ---
    # Pretina
    hl(c, 9, 21, ys, P['red_dark'])
    p(c, 14, ys, P['red_bright']); p(c, 16, ys, P['red_bright'])
    
    # Nivel 1 (ys+1..ys+4 = 28..31)
    for i in range(1, 5):
        yy = ys + i
        x1 = 9 - (i * 2 // 3) + sway
        x2 = 21 + (i * 2 // 3) + sway
        hl(c, x1, x2, yy, P['red_base'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        for px in range(x1 + 2, x2 - 1, 3):
            p(c, px, yy, P['red_bright'])
            p(c, px + 1, yy, P['red_shadow'])
    hl(c, 7 + sway, 24 + sway, ys + 4, P['red_shadow'])
    
    # Nivel 2 (ys+5..ys+8 = 32..35)
    for i in range(5, 9):
        yy = ys + i
        x1 = 7 - ((i - 4) // 2) + sway
        x2 = 24 + ((i - 4) // 2) + sway
        hl(c, x1, x2, yy, P['red_bright'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        for px in range(x1 + 2, x2 - 1, 4):
            p(c, px, yy, P['red_hl'])
            p(c, px + 1, yy, P['red_base'])
            p(c, px + 2, yy, P['red_shadow'])
    hl(c, 6 + sway, 25 + sway, ys + 8, P['red_dark'])
    
    # Nivel 3 (ys+9..ys+13 = 36..40)
    for i in range(9, 14):
        yy = ys + i
        x1 = 5 - ((i - 8) // 3) + sway
        x2 = 26 + ((i - 8) // 3) + sway
        hl(c, x1, x2, yy, P['lace_base'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        for px in range(x1 + 1, x2, 2):
            if (px + yy) % 2 == 0:
                p(c, px, yy, P['lace_hl'])
            else:
                p(c, px, yy, P['lace_shadow'])
    for px in range(4 + sway, 28 + sway):
        if px % 2 == 0:
            p(c, px, ys + 13, P['red_dark'])
        else:
            p(c, px, ys + 13, P['lace_hl'])
            
    # --- 6. TOBILLOS, PIES Y ZAPATOS AZULES DE CHOLITA (y=41..46) ---
    # Sin espacios vacíos
    if is_idle or walk_phase in (1, 3):
        # Ambos pies plantados elegantemente
        hl(c, 10, 13, 41, P['leg_base']); p(c, 10, 41, P['leg_shadow'])
        hl(c, 18, 21, 41, P['leg_base']); p(c, 21, 41, P['leg_shadow'])
        
        hl(c, 10, 13, 42, P['leg_base']); p(c, 10, 42, P['leg_shadow'])
        hl(c, 18, 21, 42, P['leg_base']); p(c, 21, 42, P['leg_shadow'])
        
        # Tira fina azul
        hl(c, 9, 14, 43, P['shoe_base']); p(c, 11, 43, P['shoe_hl'])
        hl(c, 17, 22, 43, P['shoe_base']); p(c, 19, 43, P['shoe_hl'])
        
        # Empeine y puntera
        p(c, 9, 44, P['shoe_shadow']); p(c, 10, 44, P['shoe_base']); p(c, 11, 44, P['skin_hl'])
        p(c, 12, 44, P['shoe_bright']); p(c, 13, 44, P['shoe_hl']); p(c, 14, 44, P['shoe_shadow'])
        
        p(c, 17, 44, P['shoe_shadow']); p(c, 18, 44, P['shoe_bright']); p(c, 19, 44, P['skin_hl'])
        p(c, 20, 44, P['shoe_base']); p(c, 21, 44, P['shoe_hl']); p(c, 22, 44, P['shoe_shadow'])
        
        # Cuerpo zapato
        hl(c, 9, 14, 45, P['shoe_base'])
        p(c, 9, 45, P['shoe_shadow']); p(c, 12, 45, P['shoe_hl'])
        hl(c, 17, 22, 45, P['shoe_base'])
        p(c, 19, 45, P['shoe_hl']); p(c, 22, 45, P['shoe_shadow'])
        
        # Suela firme
        hl(c, 9, 14, 46, P['shoe_sole'])
        hl(c, 17, 22, 46, P['shoe_sole'])
        
    elif walk_phase == 0:
        # Pie izquierdo adelante (firme, y=44..46), pie derecho atrás (alzado, y=42..44)
        hl(c, 10, 13, 41, P['leg_base']); hl(c, 10, 13, 42, P['leg_base'])
        hl(c, 9, 14, 43, P['shoe_base']); p(c, 11, 43, P['shoe_hl'])
        p(c, 9, 44, P['shoe_shadow']); p(c, 10, 44, P['shoe_base']); p(c, 11, 44, P['skin_hl'])
        p(c, 12, 44, P['shoe_bright']); p(c, 13, 44, P['shoe_hl']); p(c, 14, 44, P['shoe_shadow'])
        hl(c, 9, 14, 45, P['shoe_base']); p(c, 12, 45, P['shoe_hl'])
        hl(c, 9, 14, 46, P['shoe_sole'])
        
        # Pie derecho atrás
        hl(c, 18, 21, 41, P['leg_base'])
        hl(c, 18, 21, 42, P['shoe_base']); p(c, 19, 42, P['shoe_hl'])
        hl(c, 18, 21, 43, P['shoe_shadow'])
        hl(c, 19, 21, 44, P['shoe_sole'])
        
    elif walk_phase == 2:
        # Pie derecho adelante, izquierdo atrás
        hl(c, 10, 13, 41, P['leg_base'])
        hl(c, 10, 13, 42, P['shoe_base']); p(c, 11, 42, P['shoe_hl'])
        hl(c, 10, 13, 43, P['shoe_shadow'])
        hl(c, 10, 12, 44, P['shoe_sole'])
        
        hl(c, 18, 21, 41, P['leg_base']); hl(c, 18, 21, 42, P['leg_base'])
        hl(c, 17, 22, 43, P['shoe_base']); p(c, 19, 43, P['shoe_hl'])
        p(c, 17, 44, P['shoe_shadow']); p(c, 18, 44, P['shoe_bright']); p(c, 19, 44, P['skin_hl'])
        p(c, 20, 44, P['shoe_base']); p(c, 21, 44, P['shoe_hl']); p(c, 22, 44, P['shoe_shadow'])
        hl(c, 17, 22, 45, P['shoe_base']); p(c, 19, 45, P['shoe_hl'])
        hl(c, 17, 22, 46, P['shoe_sole'])
        
    return c

# ==============================================================================
# VISTA TRASERA (UP)
# ==============================================================================
def draw_up(walk_phase=0, is_idle=False, idle_phase=0):
    c = make_canvas()
    
    bob = 0
    sway = 0
    b_sway = 0
    if is_idle:
        if idle_phase == 1:
            bob = -1
    else:
        if walk_phase in (0, 2):
            bob = 1
        if walk_phase == 0:
            sway = -1
            b_sway = 1
        elif walk_phase == 2:
            sway = 1
            b_sway = -1
            
    yh = 2 + bob
    yf = 8 + bob
    yb = 17 + bob
    ys = 27 + bob
    
    # Sombrero por detrás
    hl(c, 12, 19, yh, P['out_dark'])
    hl(c, 11, 20, yh + 1, P['hat_light'])
    p(c, 11, yh + 1, P['out_dark']); p(c, 20, yh + 1, P['out_dark'])
    p(c, 13, yh + 1, P['hat_hl'])
    
    rect(c, 11, yh + 2, 20, yh + 3, P['hat_base'])
    p(c, 10, yh + 2, P['out_dark']); p(c, 21, yh + 2, P['out_dark'])
    p(c, 10, yh + 3, P['out_dark']); p(c, 21, yh + 3, P['out_dark'])
    
    hl(c, 10, 21, yh + 4, P['hat_band'])
    p(c, 10, yh + 4, P['out_dark']); p(c, 21, yh + 4, P['out_dark'])
    
    hl(c, 9, 22, yh + 5, P['hat_base'])
    hl(c, 9, 22, yh + 6, P['hat_shadow'])
    p(c, 8, yh + 5, P['out_dark']); p(c, 23, yh + 5, P['out_dark'])
    
    # Cabello posterior
    rect(c, 10, yf, 21, yf + 8, P['hair_base'])
    vl(c, 9, yf, yf + 8, P['out_dark'])
    vl(c, 22, yf, yf + 8, P['out_dark'])
    hl(c, 12, 14, yf + 2, P['hair_hl'])
    hl(c, 17, 19, yf + 2, P['hair_hl'])
    vl(c, 15, yf + 2, yf + 8, P['hair_shadow'])
    vl(c, 16, yf + 2, yf + 8, P['hair_shadow'])
    
    # Aretes visibles de lado
    p(c, 9, yf + 4, P['gold']); p(c, 22, yf + 4, P['gold'])
    
    # Trenzas largas posteriores
    bx1 = 12 + b_sway
    vl(c, bx1, yf + 7, yb + 5, P['hair_base'])
    vl(c, bx1 - 1, yf + 7, yb + 5, P['hair_shadow'])
    for yt in range(yf + 7, yb + 5, 2):
        p(c, bx1, yt, P['hair_hl'])
    rect(c, bx1 - 1, yb + 6, bx1, yb + 8, P['tul_base'])
    p(c, bx1 - 1, yb + 6, P['tul_hl'])
    p(c, bx1, yb + 8, P['tul_shadow'])
    
    bx2 = 19 + b_sway
    vl(c, bx2, yf + 7, yb + 5, P['hair_base'])
    vl(c, bx2 + 1, yf + 7, yb + 5, P['hair_shadow'])
    for yt in range(yf + 7, yb + 5, 2):
        p(c, bx2, yt, P['hair_hl'])
    rect(c, bx2, yb + 6, bx2 + 1, yb + 8, P['tul_base'])
    p(c, bx2, yb + 6, P['tul_hl'])
    p(c, bx2 + 1, yb + 8, P['tul_shadow'])
    
    # Hombros descubiertos
    p(c, 7, yb, P['out_dark']); p(c, 8, yb, P['skin_hl']); p(c, 9, yb, P['skin_base'])
    p(c, 21, yb, P['skin_base']); p(c, 22, yb, P['skin_hl']); p(c, 23, yb, P['out_dark'])
    p(c, 7, yb + 1, P['out_dark']); p(c, 8, yb + 1, P['skin_base']); p(c, 9, yb + 1, P['skin_shadow'])
    p(c, 21, yb + 1, P['skin_shadow']); p(c, 22, yb + 1, P['skin_base']); p(c, 23, yb + 1, P['out_dark'])
    
    # Espalda de la blusa sin huecos
    for yline in range(yb, ys):
        hl(c, 10, 20, yline, P['blu_mid'])
        p(c, 11, yline, P['blu_base'])
        p(c, 14, yline, P['blu_bright'])
        p(c, 17, yline, P['blu_bright'])
        p(c, 20, yline, P['blu_shadow'])
        
        p(c, 6, yline, P['out_dark']); hl(c, 7, 9, yline, P['blu_mid'])
        hl(c, 21, 23, yline, P['blu_shadow']); p(c, 24, yline, P['out_dark'])
        
    # Manos visibles desde atrás
    if is_idle or walk_phase in (1, 3):
        p(c, 9, yb + 7, P['hand_shadow']); p(c, 21, yb + 7, P['hand_shadow'])
    elif walk_phase == 0:
        p(c, 8, yb + 8, P['hand_base']); p(c, 22, yb + 7, P['hand_shadow'])
    elif walk_phase == 2:
        p(c, 8, yb + 7, P['hand_shadow']); p(c, 22, yb + 8, P['hand_base'])
        
    # Pollera trasera
    hl(c, 9, 21, ys, P['red_dark'])
    for i in range(1, 5):
        yy = ys + i
        x1 = 9 - (i * 2 // 3) + sway
        x2 = 21 + (i * 2 // 3) + sway
        hl(c, x1, x2, yy, P['red_mid'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        for px in range(x1 + 2, x2 - 1, 3):
            p(c, px, yy, P['red_bright'])
            p(c, px + 1, yy, P['red_shadow'])
    hl(c, 7 + sway, 24 + sway, ys + 4, P['red_shadow'])
    
    for i in range(5, 9):
        yy = ys + i
        x1 = 7 - ((i - 4) // 2) + sway
        x2 = 24 + ((i - 4) // 2) + sway
        hl(c, x1, x2, yy, P['red_base'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        for px in range(x1 + 2, x2 - 1, 4):
            p(c, px, yy, P['red_bright'])
            p(c, px + 1, yy, P['red_shadow'])
    hl(c, 6 + sway, 25 + sway, ys + 8, P['red_dark'])
    
    for i in range(9, 14):
        yy = ys + i
        x1 = 5 - ((i - 8) // 3) + sway
        x2 = 26 + ((i - 8) // 3) + sway
        hl(c, x1, x2, yy, P['lace_base'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        for px in range(x1 + 1, x2, 2):
            if (px + yy) % 2 == 0:
                p(c, px, yy, P['lace_hl'])
            else:
                p(c, px, yy, P['lace_shadow'])
    for px in range(4 + sway, 28 + sway):
        if px % 2 == 0:
            p(c, px, ys + 13, P['red_dark'])
        else:
            p(c, px, ys + 13, P['lace_hl'])
            
    # Zapatos por detrás
    if is_idle or walk_phase in (1, 3):
        hl(c, 10, 13, 41, P['leg_base']); hl(c, 18, 21, 41, P['leg_base'])
        hl(c, 10, 13, 42, P['leg_base']); hl(c, 18, 21, 42, P['leg_base'])
        hl(c, 10, 13, 43, P['shoe_base']); p(c, 11, 43, P['shoe_hl'])
        hl(c, 18, 21, 43, P['shoe_base']); p(c, 20, 43, P['shoe_hl'])
        hl(c, 10, 13, 44, P['shoe_base']); hl(c, 18, 21, 44, P['shoe_base'])
        hl(c, 10, 13, 45, P['shoe_shadow']); hl(c, 18, 21, 45, P['shoe_shadow'])
        hl(c, 10, 13, 46, P['shoe_sole']); hl(c, 18, 21, 46, P['shoe_sole'])
    elif walk_phase == 0:
        hl(c, 10, 13, 41, P['leg_base']); hl(c, 10, 13, 42, P['shoe_base'])
        hl(c, 10, 13, 43, P['shoe_shadow']); hl(c, 10, 13, 44, P['shoe_sole'])
        
        hl(c, 18, 21, 41, P['leg_base']); hl(c, 18, 21, 42, P['leg_base'])
        hl(c, 18, 21, 43, P['shoe_base']); hl(c, 18, 21, 44, P['shoe_base'])
        hl(c, 18, 21, 45, P['shoe_shadow']); hl(c, 18, 21, 46, P['shoe_sole'])
    elif walk_phase == 2:
        hl(c, 10, 13, 41, P['leg_base']); hl(c, 10, 13, 42, P['leg_base'])
        hl(c, 10, 13, 43, P['shoe_base']); hl(c, 10, 13, 44, P['shoe_base'])
        hl(c, 10, 13, 45, P['shoe_shadow']); hl(c, 10, 13, 46, P['shoe_sole'])
        
        hl(c, 18, 21, 41, P['leg_base']); hl(c, 18, 21, 42, P['shoe_base'])
        hl(c, 18, 21, 43, P['shoe_shadow']); hl(c, 18, 21, 44, P['shoe_sole'])

    return c

# ==============================================================================
# VISTA LATERAL (SIDE)
# ==============================================================================
def draw_side(walk_phase=0, is_idle=False, idle_phase=0):
    c = make_canvas()
    
    bob = 0
    if is_idle:
        if idle_phase == 1:
            bob = -1
    else:
        if walk_phase in (0, 2):
            bob = 1
            
    yh = 2 + bob
    yf = 8 + bob
    yb = 17 + bob
    ys = 27 + bob
    
    # 1. Sombrero de perfil
    hl(c, 13, 19, yh, P['out_dark'])
    hl(c, 12, 20, yh + 1, P['hat_light'])
    p(c, 12, yh + 1, P['out_dark']); p(c, 20, yh + 1, P['out_dark'])
    p(c, 14, yh + 1, P['hat_hl'])
    
    rect(c, 11, yh + 2, 21, yh + 3, P['hat_base'])
    p(c, 10, yh + 2, P['out_dark']); p(c, 21, yh + 2, P['out_dark'])
    p(c, 10, yh + 3, P['out_dark']); p(c, 21, yh + 3, P['out_dark'])
    p(c, 13, yh + 2, P['hat_hl'])
    
    hl(c, 10, 21, yh + 4, P['hat_band'])
    p(c, 10, yh + 4, P['out_dark']); p(c, 21, yh + 4, P['out_dark'])
    p(c, 13, yh + 4, P['gold'])
    
    p(c, 9, yh + 4, P['out_dark'])
    hl(c, 9, 22, yh + 5, P['hat_base'])
    p(c, 23, yh + 4, P['out_dark'])
    hl(c, 10, 22, yh + 6, P['hat_dark'])
    
    # 2. Rostro de perfil fino (mirando a la derecha)
    # Cabello posterior
    rect(c, 9, yf, 14, yf + 8, P['hair_base'])
    vl(c, 8, yf, yf + 8, P['out_dark'])
    p(c, 11, yf + 2, P['hair_hl']); p(c, 11, yf + 4, P['hair_hl'])
    
    # Trenza que cae hacia atrás
    vl(c, 10, yf + 7, yb + 5, P['hair_shadow'])
    vl(c, 11, yf + 7, yb + 5, P['hair_base'])
    p(c, 11, yf + 8, P['hair_hl']); p(c, 11, yf + 10, P['hair_hl'])
    rect(c, 10, yb + 6, 11, yb + 8, P['tul_base'])
    p(c, 10, yb + 6, P['tul_hl'])
    
    # Oreja y arete
    p(c, 14, yf + 3, P['skin_shadow'])
    p(c, 14, yf + 4, P['gold']); p(c, 14, yf + 5, P['gold_sh'])
    
    # Frente y ceja
    hl(c, 15, 18, yf + 1, P['skin_base'])
    p(c, 17, yf + 1, P['skin_hl'])
    hl(c, 15, 19, yf + 2, P['skin_base'])
    p(c, 19, yf + 2, P['eyebrow'])
    
    # Ojo y mejilla
    hl(c, 15, 17, yf + 3, P['blush'])
    p(c, 18, yf + 3, P['eye_white'])
    p(c, 19, yf + 3, P['eye_pupil'])
    p(c, 20, yf + 3, P['skin_base'])
    
    # Nariz esculpida y mejilla
    hl(c, 15, 18, yf + 4, P['skin_base'])
    p(c, 17, yf + 4, P['blush'])
    p(c, 19, yf + 4, P['skin_hl'])
    p(c, 20, yf + 4, P['skin_hl'])     # Puente nariz
    p(c, 21, yf + 4, P['skin_shadow']) # Punta nariz
    p(c, 22, yf + 4, P['out_dark'])
    
    # Labios superior e inferior
    hl(c, 15, 18, yf + 5, P['skin_base'])
    p(c, 19, yf + 5, P['skin_shadow'])
    p(c, 20, yf + 5, P['lip_top'])    # Labio superior
    p(c, 21, yf + 5, P['out_dark'])
    
    p(c, 19, yf + 6, P['skin_shadow'])
    p(c, 20, yf + 6, P['lip_bot'])    # Labio inferior
    p(c, 21, yf + 6, P['out_dark'])
    
    # Mentón y mandíbula
    p(c, 18, yf + 7, P['skin_hl'])     # Mentón
    p(c, 19, yf + 7, P['skin_shadow'])
    p(c, 20, yf + 7, P['out_dark'])
    hl(c, 14, 17, yf + 7, P['skin_shadow'])
    
    # Cuello
    hl(c, 14, 17, yf + 8, P['skin_shadow'])
    p(c, 13, yf + 8, P['out_dark']); p(c, 18, yf + 8, P['out_dark'])
    
    # 3. Blusa de perfil con hombro descubierto
    p(c, 14, yb, P['skin_hl']); p(c, 15, yb, P['skin_base']); p(c, 16, yb, P['skin_shadow'])
    p(c, 13, yb, P['out_dark']); p(c, 17, yb, P['out_dark'])
    p(c, 14, yb + 1, P['skin_base']); p(c, 15, yb + 1, P['skin_shadow'])
    p(c, 13, yb + 1, P['out_dark']); p(c, 16, yb + 1, P['out_dark'])
    
    # Cuerpo completo de la blusa sin huecos (y=yb+2 a ys-1)
    for yline in range(yb + 2, ys):
        hl(c, 12, 19, yline, P['blu_base'])
        p(c, 11, yline, P['out_dark']); p(c, 20, yline, P['out_dark'])
        p(c, 15, yline, P['blu_bright'])
        p(c, 16, yline, P['blu_hl'])
        
    # Manga y puño
    hl(c, 14, 17, yb + 6, P['blu_mid'])
    
    # 4. Mano de perfil definida (muñeca, nudillos, pulgar y dedos)
    p(c, 15, yb + 7, P['skin_shadow']); p(c, 16, yb + 7, P['skin_base'])
    p(c, 15, yb + 8, P['hand_base']); p(c, 16, yb + 8, P['hand_hl']); p(c, 17, yb + 8, P['hand_crease'])
    p(c, 18, yb + 8, P['hand_base']); p(c, 19, yb + 8, P['out_dark']) # Pulgar
    p(c, 16, yb + 9, P['hand_shadow']); p(c, 17, yb + 9, P['hand_base']); p(c, 18, yb + 9, P['hand_crease'])
    p(c, 17, yb + 10, P['out_dark']); p(c, 18, yb + 10, P['out_dark'])
    
    # Cinturón de la pollera
    hl(c, 10, 21, ys, P['red_dark'])
    
    # 5. Pollera de perfil acampanada
    for i in range(1, 5):
        yy = ys + i
        x1 = 11 - (i * 3 // 4)
        x2 = 20 + i
        hl(c, x1, x2, yy, P['red_base'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        p(c, x1 + 2, yy, P['red_shadow'])
        p(c, x2 - 2, yy, P['red_bright'])
    hl(c, 8, 23, ys + 4, P['red_shadow'])
    
    for i in range(5, 9):
        yy = ys + i
        x1 = 8 - ((i - 4) // 2)
        x2 = 23 + ((i - 4) // 2)
        hl(c, x1, x2, yy, P['red_bright'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        p(c, x1 + 2, yy, P['red_shadow'])
        p(c, x2 - 2, yy, P['red_hl'])
    hl(c, 6, 25, ys + 8, P['red_dark'])
    
    for i in range(9, 14):
        yy = ys + i
        x1 = 6 - ((i - 8) // 3)
        x2 = 25 + ((i - 8) // 3)
        hl(c, x1, x2, yy, P['lace_base'])
        p(c, x1, yy, P['out_skirt']); p(c, x2, yy, P['out_skirt'])
        for px in range(x1 + 1, x2, 2):
            if (px + yy) % 2 == 0:
                p(c, px, yy, P['lace_hl'])
            else:
                p(c, px, yy, P['lace_shadow'])
    for px in range(5, 27):
        if px % 2 == 0:
            p(c, px, ys + 13, P['red_dark'])
        else:
            p(c, px, ys + 13, P['lace_hl'])
            
    # 6. Zapatos de perfil con arco, empeine visible y tiras finas
    if is_idle or walk_phase in (1, 3):
        hl(c, 13, 16, 41, P['leg_base']); p(c, 13, 41, P['leg_shadow'])
        hl(c, 13, 16, 42, P['leg_base']); p(c, 13, 42, P['leg_shadow'])
        
        hl(c, 12, 17, 43, P['shoe_base']); p(c, 14, 43, P['shoe_hl'])
        
        p(c, 12, 44, P['shoe_shadow'])
        p(c, 13, 44, P['shoe_base'])
        p(c, 14, 44, P['skin_hl'])    # Empeine visible
        p(c, 15, 44, P['skin_base'])
        p(c, 16, 44, P['shoe_bright'])
        p(c, 17, 44, P['shoe_hl'])
        p(c, 18, 44, P['shoe_base'])
        p(c, 19, 44, P['shoe_shadow'])
        
        hl(c, 12, 19, 45, P['shoe_base'])
        p(c, 12, 45, P['shoe_shadow'])
        p(c, 17, 45, P['shoe_hl'])
        hl(c, 12, 19, 46, P['shoe_sole'])
        
    elif walk_phase == 0:
        # Pie derecho adelante, izquierdo atrás
        hl(c, 9, 12, 41, P['leg_base'])
        hl(c, 9, 13, 42, P['shoe_base']); p(c, 10, 42, P['shoe_hl'])
        hl(c, 8, 12, 43, P['shoe_shadow'])
        hl(c, 8, 12, 44, P['shoe_sole'])
        
        hl(c, 15, 18, 42, P['leg_base'])
        hl(c, 15, 19, 43, P['shoe_base']); p(c, 17, 43, P['shoe_hl'])
        p(c, 15, 44, P['shoe_shadow']); p(c, 16, 44, P['shoe_base']); p(c, 17, 44, P['skin_hl'])
        p(c, 18, 44, P['shoe_bright']); p(c, 19, 44, P['shoe_hl']); p(c, 20, 44, P['shoe_base']); p(c, 21, 44, P['shoe_shadow'])
        hl(c, 15, 21, 45, P['shoe_base']); p(c, 19, 45, P['shoe_hl'])
        hl(c, 15, 21, 46, P['shoe_sole'])
        
    elif walk_phase == 2:
        # Pie izquierdo adelante, derecho atrás
        hl(c, 8, 11, 41, P['leg_base'])
        hl(c, 8, 12, 42, P['shoe_base']); p(c, 9, 42, P['shoe_hl'])
        hl(c, 7, 11, 43, P['shoe_shadow'])
        hl(c, 7, 11, 44, P['shoe_sole'])
        
        hl(c, 14, 17, 42, P['leg_base'])
        hl(c, 14, 18, 43, P['shoe_base']); p(c, 16, 43, P['shoe_hl'])
        p(c, 14, 44, P['shoe_shadow']); p(c, 15, 44, P['shoe_base']); p(c, 16, 44, P['skin_hl'])
        p(c, 17, 44, P['shoe_bright']); p(c, 18, 44, P['shoe_hl']); p(c, 19, 44, P['shoe_base']); p(c, 20, 44, P['shoe_shadow'])
        hl(c, 14, 20, 45, P['shoe_base']); p(c, 18, 45, P['shoe_hl'])
        hl(c, 14, 20, 46, P['shoe_sole'])

    return c

def canvas_to_img(canvas):
    img = Image.new('RGBA', (W, H))
    for y in range(H):
        for x in range(W):
            img.putpixel((x, y), canvas[y][x])
    return img

def build_full_sheet():
    sheet = Image.new('RGBA', (128, 384), (0, 0, 0, 0))
    
    # Fila 0: Caminar abajo (4 frames)
    frames_walk_down = [draw_down(0, False), draw_down(1, False), draw_down(2, False), draw_down(3, False)]
    for col, f in enumerate(frames_walk_down):
        sheet.paste(canvas_to_img(f), (col * W, 0 * H))
        
    # Fila 1: Caminar arriba (4 frames)
    frames_walk_up = [draw_up(0, False), draw_up(1, False), draw_up(2, False), draw_up(3, False)]
    for col, f in enumerate(frames_walk_up):
        sheet.paste(canvas_to_img(f), (col * W, 1 * H))
        
    # Fila 2: Caminar al lado (4 frames)
    frames_walk_side = [draw_side(0, False), draw_side(1, False), draw_side(2, False), draw_side(3, False)]
    for col, f in enumerate(frames_walk_side):
        sheet.paste(canvas_to_img(f), (col * W, 2 * H))
        
    # Fila 3: Copia de Fila 2 (Caminar al lado)
    for col, f in enumerate(frames_walk_side):
        sheet.paste(canvas_to_img(f), (col * W, 3 * H))
        
    # Fila 4: Quieto abajo (4 frames: 0=A, 1=A, 2=B, 3=B respiración)
    frames_idle_down = [draw_down(1, True, 0), draw_down(1, True, 0), draw_down(1, True, 1), draw_down(1, True, 1)]
    for col, f in enumerate(frames_idle_down):
        sheet.paste(canvas_to_img(f), (col * W, 4 * H))
        
    # Fila 5: Quieto arriba (4 frames)
    frames_idle_up = [draw_up(1, True, 0), draw_up(1, True, 0), draw_up(1, True, 1), draw_up(1, True, 1)]
    for col, f in enumerate(frames_idle_up):
        sheet.paste(canvas_to_img(f), (col * W, 5 * H))
        
    # Fila 6: Quieto al lado (4 frames)
    frames_idle_side = [draw_side(1, True, 0), draw_side(1, True, 0), draw_side(1, True, 1), draw_side(1, True, 1)]
    for col, f in enumerate(frames_idle_side):
        sheet.paste(canvas_to_img(f), (col * W, 6 * H))
        
    # Fila 7: Copia de Fila 6 (Quieto al lado)
    for col, f in enumerate(frames_idle_side):
        sheet.paste(canvas_to_img(f), (col * W, 7 * H))

    # Guardar la hoja de sprites
    sheet_path = 'assets/sprites/characters/cholita_32x48.png'
    sheet.save(sheet_path)
    print(f'Guardada hoja: {sheet_path} {sheet.size}')
    
    # Guardar preview nítido 4x (512x1536)
    preview = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    preview_path = 'assets/sprites/characters/cholita_32x48_preview.png'
    preview.save(preview_path)
    print(f'Guardado preview: {preview_path} {preview.size}')

if __name__ == '__main__':
    build_full_sheet()
