import numpy as np
from PIL import Image

W, H = 32, 48

# Color Palette matching Contra-Ruta art style and the reference image
C = {
    'trans': (0, 0, 0, 0),
    'out': (20, 18, 24, 255),
    'out_red': (78, 8, 14, 255),
    'out_blue': (10, 24, 70, 255),
    
    # Bowler Hat (Bombín Gris)
    'hat_hl': (206, 212, 220, 255),
    'hat_base': (168, 174, 184, 255),
    'hat_mid': (126, 132, 142, 255),
    'hat_shadow': (90, 96, 106, 255),
    'hat_dark': (54, 58, 66, 255),
    'hat_band': (34, 36, 42, 255),
    'hat_band_hl': (52, 56, 66, 255),
    
    # Hair & Tullma (Braids and wool tassels)
    'hair_hl': (56, 48, 52, 255),
    'hair_base': (28, 22, 24, 255),
    'hair_shadow': (14, 10, 12, 255),
    'tul_hl': (216, 180, 128, 255),
    'tul_base': (178, 140, 90, 255),
    'tul_shadow': (122, 92, 54, 255),
    
    # Skin & Face
    'skin_hl': (248, 208, 174, 255),
    'skin_base': (228, 174, 136, 255),
    'skin_mid': (202, 148, 112, 255),
    'skin_shadow': (174, 120, 88, 255),
    'skin_dark': (136, 86, 60, 255),
    'blush': (216, 130, 116, 255),
    'eye': (22, 16, 18, 255),
    'eye_white': (240, 236, 232, 255),
    
    # Blouse (Azul Eléctrico / Azul Rey con hombros descubiertos)
    'blu_hl': (92, 158, 255, 255),
    'blu_bright': (48, 120, 238, 255),
    'blu_base': (28, 82, 192, 255),
    'blu_mid': (22, 64, 156, 255),
    'blu_shadow': (16, 46, 120, 255),
    'blu_dark': (10, 28, 78, 255),
    
    # Pollera Roja (Vibrant tiered Bolivian pollera)
    'red_hl': (250, 86, 86, 255),
    'red_bright': (228, 40, 46, 255),
    'red_base': (190, 24, 34, 255),
    'red_mid': (154, 16, 26, 255),
    'red_shadow': (116, 12, 20, 255),
    'red_dark': (74, 8, 14, 255),
    'lace_hl': (255, 128, 128, 255),
    'lace_base': (210, 32, 40, 255),
    'lace_shadow': (96, 10, 18, 255),
    
    # Legs & Shoes (Zapatos azules de cholita)
    'leg_base': (226, 176, 142, 255),
    'leg_shadow': (180, 130, 102, 255),
    'shoe_hl': (56, 128, 244, 255),
    'shoe_base': (26, 76, 180, 255),
    'shoe_shadow': (16, 42, 112, 255),
    'shoe_sole': (16, 18, 24, 255)
}

def create_canvas():
    return [[C['trans'] for _ in range(W)] for _ in range(H)]

def set_p(canvas, x, y, col):
    if 0 <= x < W and 0 <= y < H:
        canvas[y][x] = col

def hline(canvas, x1, x2, y, col):
    for x in range(x1, x2 + 1):
        set_p(canvas, x, y, col)

def vline(canvas, x, y1, y2, col):
    for y in range(y1, y2 + 1):
        set_p(canvas, x, y, col)

def fill_rect(canvas, x1, y1, x2, y2, col):
    for y in range(y1, y2 + 1):
        for x in range(x1, x2 + 1):
            set_p(canvas, x, y, col)

# --- DOWN (FRONT) VIEW BUILDER ---
def draw_cholita_down(walk_phase=0, is_idle=False, idle_phase=0):
    # walk_phase: 0=step left, 1=neutral, 2=step right, 3=neutral
    # idle_phase: 0=normal, 1=breathe up
    c = create_canvas()
    
    # Vertical bounce/bob
    bob = 0
    if not is_idle:
        if walk_phase in (0, 2):
            bob = 1 # drops 1px during step
    else:
        if idle_phase == 1:
            bob = -1 # raises 1px during breath
            
    # Sway of skirt
    sway = 0
    if not is_idle:
        if walk_phase == 0: sway = -1
        elif walk_phase == 2: sway = 1
        
    y_hat = 3 + bob
    y_face = 9 + bob
    y_body = 18 + bob
    y_skirt = 28 + bob
    
    # --- 1. Bombín (Bowler Hat) ---
    # Hat Crown (rounded)
    hline(c, 12, 19, y_hat, C['out'])
    hline(c, 11, 20, y_hat + 1, C['hat_mid'])
    set_p(c, 11, y_hat + 1, C['out']); set_p(c, 20, y_hat + 1, C['out'])
    set_p(c, 13, y_hat + 1, C['hat_hl']); set_p(c, 14, y_hat + 1, C['hat_hl'])
    
    hline(c, 11, 20, y_hat + 2, C['hat_base'])
    set_p(c, 10, y_hat + 2, C['out']); set_p(c, 21, y_hat + 2, C['out'])
    set_p(c, 12, y_hat + 2, C['hat_hl']); set_p(c, 13, y_hat + 2, C['hat_hl'])
    set_p(c, 18, y_hat + 2, C['hat_mid']); set_p(c, 19, y_hat + 2, C['hat_shadow'])
    
    hline(c, 10, 21, y_hat + 3, C['hat_base'])
    set_p(c, 10, y_hat + 3, C['out']); set_p(c, 21, y_hat + 3, C['out'])
    set_p(c, 19, y_hat + 3, C['hat_mid']); set_p(c, 20, y_hat + 3, C['hat_shadow'])
    
    # Dark Ribbon Band
    hline(c, 10, 21, y_hat + 4, C['hat_band'])
    set_p(c, 10, y_hat + 4, C['out']); set_p(c, 21, y_hat + 4, C['out'])
    set_p(c, 12, y_hat + 4, C['hat_band_hl']); set_p(c, 13, y_hat + 4, C['hat_band_hl'])
    
    # Brim (curved up at edges)
    hline(c, 9, 22, y_hat + 5, C['hat_mid'])
    set_p(c, 8, y_hat + 4, C['out'])
    set_p(c, 8, y_hat + 5, C['hat_base'])
    set_p(c, 23, y_hat + 4, C['out'])
    set_p(c, 23, y_hat + 5, C['hat_shadow'])
    hline(c, 9, 22, y_hat + 6, C['hat_dark'])
    
    # --- 2. Hair & Face ---
    # Hair top under brim
    hline(c, 10, 21, y_face - 2, C['hair_shadow'])
    hline(c, 10, 21, y_face - 1, C['hair_base'])
    set_p(c, 15, y_face - 1, C['skin_mid']) # part
    
    # Forehead & sides of hair
    fill_rect(c, 12, y_face, 19, y_face + 4, C['skin_base'])
    set_p(c, 13, y_face, C['skin_hl']); set_p(c, 14, y_face, C['skin_hl'])
    
    # Hair framing cheeks
    vline(c, 10, y_face, y_face + 5, C['hair_base'])
    vline(c, 11, y_face, y_face + 4, C['hair_base'])
    vline(c, 20, y_face, y_face + 4, C['hair_base'])
    vline(c, 21, y_face, y_face + 5, C['hair_shadow'])
    vline(c, 9, y_face, y_face + 4, C['out'])
    vline(c, 22, y_face, y_face + 4, C['out'])
    
    # Eyes & Brows
    set_p(c, 13, y_face + 1, C['skin_shadow']) # brow L
    set_p(c, 18, y_face + 1, C['skin_shadow']) # brow R
    set_p(c, 13, y_face + 2, C['eye']) # eye L
    set_p(c, 14, y_face + 2, C['eye_white'])
    set_p(c, 17, y_face + 2, C['eye_white'])
    set_p(c, 18, y_face + 2, C['eye']) # eye R
    
    # Cheeks / blush & nose & lips
    set_p(c, 12, y_face + 3, C['blush'])
    set_p(c, 19, y_face + 3, C['blush'])
    set_p(c, 15, y_face + 3, C['skin_mid']) # nose
    set_p(c, 16, y_face + 3, C['skin_hl'])
    set_p(c, 15, y_face + 4, C['blush']) # mouth
    set_p(c, 16, y_face + 4, C['skin_dark'])
    
    # Chin & Neck
    hline(c, 13, 18, y_face + 5, C['skin_mid'])
    hline(c, 14, 17, y_face + 6, C['skin_shadow'])
    set_p(c, 12, y_face + 5, C['out']); set_p(c, 19, y_face + 5, C['out'])
    
    # Long Braid hanging on viewer's Left (as in photo)
    # y_face + 4 down to y_skirt
    vline(c, 9, y_face + 5, y_face + 11, C['hair_shadow'])
    vline(c, 10, y_face + 5, y_face + 11, C['hair_base'])
    set_p(c, 10, y_face + 6, C['hair_hl'])
    set_p(c, 10, y_face + 8, C['hair_hl'])
    set_p(c, 10, y_face + 10, C['hair_hl'])
    # Tullma (tan/golden wool tassels on braid tip)
    fill_rect(c, 9, y_face + 12, 10, y_face + 14, C['tul_base'])
    set_p(c, 9, y_face + 12, C['tul_hl'])
    set_p(c, 10, y_face + 14, C['tul_shadow'])
    vline(c, 9, y_face + 15, y_face + 16, C['tul_base'])
    vline(c, 10, y_face + 15, y_face + 16, C['tul_shadow'])
    set_p(c, 8, y_face + 13, C['out']); set_p(c, 11, y_face + 13, C['out'])
    
    # --- 3. Blouse (Azul Eléctrico con hombros descubiertos) ---
    # Collar / straps & bare cold-shoulders
    # Shoulders showing skin on outer tops (x=8..9 and x=22..23)
    fill_rect(c, 8, y_body - 1, 9, y_body, C['skin_base'])
    fill_rect(c, 22, y_body - 1, 23, y_body, C['skin_base'])
    set_p(c, 8, y_body - 1, C['skin_hl']); set_p(c, 23, y_body, C['skin_shadow'])
    set_p(c, 7, y_body - 1, C['out']); set_p(c, 7, y_body, C['out'])
    set_p(c, 24, y_body - 1, C['out']); set_p(c, 24, y_body, C['out'])
    
    # Blouse straps and chest
    hline(c, 10, 21, y_body - 1, C['blu_base'])
    set_p(c, 13, y_body - 1, C['skin_mid']) # criss-cross neck cutout
    set_p(c, 18, y_body - 1, C['skin_mid'])
    
    # Torso (Crinkled / ribbed royal blue texture)
    fill_rect(c, 10, y_body, 21, y_body + 8, C['blu_base'])
    # Vertical ribbing highlights and shadows
    for yb in range(y_body, y_body + 8):
        set_p(c, 11, yb, C['blu_bright'])
        set_p(c, 12, yb, C['blu_shadow'])
        set_p(c, 14, yb, C['blu_hl'])
        set_p(c, 15, yb, C['blu_bright'])
        set_p(c, 17, yb, C['blu_bright'])
        set_p(c, 18, yb, C['blu_shadow'])
        set_p(c, 20, yb, C['blu_shadow'])
    
    # Sleeves (long blue ruffled sleeves)
    fill_rect(c, 7, y_body + 1, 9, y_body + 6, C['blu_base'])
    set_p(c, 8, y_body + 2, C['blu_hl']); set_p(c, 8, y_body + 4, C['blu_hl'])
    vline(c, 6, y_body + 1, y_body + 7, C['out'])
    
    fill_rect(c, 22, y_body + 1, 24, y_body + 6, C['blu_mid'])
    set_p(c, 23, y_body + 2, C['blu_shadow']); set_p(c, 23, y_body + 4, C['blu_shadow'])
    vline(c, 25, y_body + 1, y_body + 7, C['out'])
    
    # Hands clasped in front at waist
    fill_rect(c, 14, y_body + 6, 17, y_body + 7, C['skin_base'])
    set_p(c, 14, y_body + 6, C['skin_hl'])
    set_p(c, 17, y_body + 7, C['skin_shadow'])
    
    # Lower edge of blouse (peplum ruffled over waist)
    hline(c, 9, 22, y_body + 8, C['blu_shadow'])
    set_p(c, 12, y_body + 8, C['blu_hl'])
    set_p(c, 16, y_body + 8, C['blu_bright'])
    set_p(c, 9, y_body + 8, C['out_blue'])
    set_p(c, 22, y_body + 8, C['out_blue'])
    
    # --- 4. Pollera Roja (Tiered Paceña) ---
    # Tier 1 (Waist to upper hip): y_skirt to y_skirt + 3
    # Width expands from 10..21 to 8..23
    t1_y = y_skirt
    for i in range(4):
        yy = t1_y + i
        x1 = 10 - i + sway
        x2 = 21 + i + sway
        hline(c, x1, x2, yy, C['red_base'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        # Pleat shading
        for px in range(x1 + 2, x2 - 1, 3):
            set_p(c, px, yy, C['red_bright'])
            set_p(c, px + 1, yy, C['red_shadow'])
    # Tier 1 horizontal fold
    hline(c, 7 + sway, 24 + sway, t1_y + 3, C['red_shadow'])
    
    # Tier 2 (Middle flounce): y_skirt + 4 to y_skirt + 8
    # Width expands from 7..24 to 5..26
    t2_y = y_skirt + 4
    for i in range(5):
        yy = t2_y + i
        x1 = 7 - (i // 2) + sway
        x2 = 24 + (i // 2) + sway
        hline(c, x1, x2, yy, C['red_bright'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        for px in range(x1 + 2, x2 - 1, 4):
            set_p(c, px, yy, C['red_hl'])
            set_p(c, px + 1, yy, C['red_base'])
            set_p(c, px + 2, yy, C['red_shadow'])
    # Tier 2 horizontal fold
    hline(c, 5 + sway, 26 + sway, t2_y + 4, C['red_dark'])
    
    # Tier 3 (Lower ruffles / embroidered hem): y_skirt + 9 to y_skirt + 13
    # Width expands from 5..26 to 4..27
    t3_y = y_skirt + 9
    for i in range(5):
        yy = t3_y + i
        x1 = 5 - (i // 2) + sway
        x2 = 26 + (i // 2) + sway
        hline(c, x1, x2, yy, C['lace_base'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        # Intricate embroidery / ruffles texture
        for px in range(x1 + 1, x2, 2):
            if (px + yy) % 2 == 0:
                set_p(c, px, yy, C['lace_hl'])
            else:
                set_p(c, px, yy, C['lace_shadow'])
    # Bottom scalloped hem
    for px in range(4 + sway, 28 + sway):
        if px % 2 == 0:
            set_p(c, px, t3_y + 4, C['red_dark'])
        else:
            set_p(c, px, t3_y + 4, C['lace_hl'])
            
    # --- 5. Legs & Shoes (Zapatos azules de cholita) ---
    # Left foot: x=10..13, Right foot: x=18..21
    # Feet contact at y=44..45
    if not is_idle:
        if walk_phase == 0: # Left foot forward, right foot back
            # Left foot (forward)
            hline(c, 10, 13, 43, C['leg_base'])
            hline(c, 10, 14, 44, C['shoe_base'])
            set_p(c, 11, 44, C['shoe_hl'])
            hline(c, 9, 14, 45, C['shoe_shadow'])
            set_p(c, 12, 45, C['shoe_base'])
            hline(c, 9, 14, 46, C['shoe_sole'])
            # Right foot (back / slightly higher)
            hline(c, 18, 20, 42, C['leg_base'])
            hline(c, 18, 21, 43, C['shoe_base'])
            hline(c, 18, 21, 44, C['shoe_sole'])
        elif walk_phase == 2: # Right foot forward, left foot back
            # Left foot (back)
            hline(c, 11, 13, 42, C['leg_base'])
            hline(c, 10, 13, 43, C['shoe_base'])
            hline(c, 10, 13, 44, C['shoe_sole'])
            # Right foot (forward)
            hline(c, 18, 21, 43, C['leg_base'])
            hline(c, 17, 21, 44, C['shoe_base'])
            set_p(c, 19, 44, C['shoe_hl'])
            hline(c, 17, 22, 45, C['shoe_shadow'])
            set_p(c, 19, 45, C['shoe_base'])
            hline(c, 17, 22, 46, C['shoe_sole'])
        else: # Neutral passing
            # Both feet planted
            hline(c, 10, 13, 43, C['leg_base'])
            hline(c, 18, 21, 43, C['leg_base'])
            hline(c, 9, 13, 44, C['shoe_base'])
            set_p(c, 11, 44, C['shoe_hl'])
            hline(c, 18, 22, 44, C['shoe_base'])
            set_p(c, 20, 44, C['shoe_hl'])
            hline(c, 9, 13, 45, C['shoe_shadow'])
            hline(c, 18, 22, 45, C['shoe_shadow'])
            hline(c, 10, 13, 46, C['shoe_sole'])
            hline(c, 18, 21, 46, C['shoe_sole'])
    else: # Idle pose
        hline(c, 11, 13, 43, C['leg_base'])
        hline(c, 18, 20, 43, C['leg_base'])
        hline(c, 10, 14, 44, C['shoe_base'])
        set_p(c, 12, 44, C['shoe_hl'])
        hline(c, 17, 21, 44, C['shoe_base'])
        set_p(c, 19, 44, C['shoe_hl'])
        hline(c, 10, 14, 45, C['shoe_shadow'])
        hline(c, 17, 21, 45, C['shoe_shadow'])
        hline(c, 11, 13, 46, C['shoe_sole'])
        hline(c, 18, 20, 46, C['shoe_sole'])

    return c

# --- UP (BACK) VIEW BUILDER ---
def draw_cholita_up(walk_phase=0, is_idle=False, idle_phase=0):
    c = create_canvas()
    bob = 0
    if not is_idle:
        if walk_phase in (0, 2): bob = 1
    else:
        if idle_phase == 1: bob = -1
        
    sway = 0
    braid_sway = 0
    if not is_idle:
        if walk_phase == 0:
            sway = -1
            braid_sway = 1
        elif walk_phase == 2:
            sway = 1
            braid_sway = -1
            
    y_hat = 3 + bob
    y_head = 9 + bob
    y_body = 18 + bob
    y_skirt = 28 + bob
    
    # 1. Hat from back
    hline(c, 12, 19, y_hat, C['out'])
    hline(c, 11, 20, y_hat + 1, C['hat_mid'])
    set_p(c, 11, y_hat + 1, C['out']); set_p(c, 20, y_hat + 1, C['out'])
    set_p(c, 13, y_hat + 1, C['hat_hl'])
    
    fill_rect(c, 11, y_hat + 2, 20, y_hat + 3, C['hat_base'])
    set_p(c, 10, y_hat + 2, C['out']); set_p(c, 21, y_hat + 2, C['out'])
    set_p(c, 10, y_hat + 3, C['out']); set_p(c, 21, y_hat + 3, C['out'])
    
    # Band
    hline(c, 10, 21, y_hat + 4, C['hat_band'])
    set_p(c, 10, y_hat + 4, C['out']); set_p(c, 21, y_hat + 4, C['out'])
    # Brim back
    hline(c, 9, 22, y_hat + 5, C['hat_base'])
    hline(c, 9, 22, y_hat + 6, C['hat_mid'])
    set_p(c, 8, y_hat + 5, C['out']); set_p(c, 23, y_hat + 5, C['out'])
    
    # 2. Hair back (Dark lustrous hair dividing into two long braids)
    fill_rect(c, 10, y_head, 21, y_head + 6, C['hair_base'])
    vline(c, 9, y_head, y_head + 5, C['out'])
    vline(c, 22, y_head, y_head + 5, C['out'])
    # Hair sheen
    hline(c, 12, 15, y_head + 2, C['hair_hl'])
    hline(c, 17, 19, y_head + 2, C['hair_hl'])
    # Parting down the center
    vline(c, 15, y_head + 3, y_head + 6, C['hair_shadow'])
    vline(c, 16, y_head + 3, y_head + 6, C['hair_shadow'])
    
    # Two long braids down the back
    # Left braid
    bx1 = 12 + braid_sway
    vline(c, bx1, y_head + 7, y_head + 13, C['hair_base'])
    vline(c, bx1 - 1, y_head + 7, y_head + 13, C['hair_shadow'])
    set_p(c, bx1, y_head + 8, C['hair_hl'])
    set_p(c, bx1, y_head + 10, C['hair_hl'])
    set_p(c, bx1, y_head + 12, C['hair_hl'])
    # Left tullma
    fill_rect(c, bx1 - 1, y_head + 14, bx1, y_head + 16, C['tul_base'])
    set_p(c, bx1 - 1, y_head + 14, C['tul_hl'])
    set_p(c, bx1, y_head + 16, C['tul_shadow'])
    
    # Right braid
    bx2 = 19 + braid_sway
    vline(c, bx2, y_head + 7, y_head + 13, C['hair_base'])
    vline(c, bx2 + 1, y_head + 7, y_head + 13, C['hair_shadow'])
    set_p(c, bx2, y_head + 8, C['hair_hl'])
    set_p(c, bx2, y_head + 10, C['hair_hl'])
    set_p(c, bx2, y_head + 12, C['hair_hl'])
    # Right tullma
    fill_rect(c, bx2, y_head + 14, bx2 + 1, y_head + 16, C['tul_base'])
    set_p(c, bx2, y_head + 14, C['tul_hl'])
    set_p(c, bx2 + 1, y_head + 16, C['tul_shadow'])
    
    # 3. Blouse back
    # Shoulders
    fill_rect(c, 8, y_body - 1, 9, y_body, C['skin_base'])
    fill_rect(c, 22, y_body - 1, 23, y_body, C['skin_base'])
    set_p(c, 7, y_body - 1, C['out']); set_p(c, 24, y_body - 1, C['out'])
    
    fill_rect(c, 10, y_body - 1, 21, y_body + 8, C['blu_mid'])
    # Ribbed texture back
    for yb in range(y_body, y_body + 8):
        set_p(c, 11, yb, C['blu_base'])
        set_p(c, 14, yb, C['blu_bright'])
        set_p(c, 17, yb, C['blu_bright'])
        set_p(c, 20, yb, C['blu_shadow'])
        
    # Sleeves back
    fill_rect(c, 7, y_body + 1, 9, y_body + 6, C['blu_mid'])
    vline(c, 6, y_body + 1, y_body + 7, C['out'])
    fill_rect(c, 22, y_body + 1, 24, y_body + 6, C['blu_shadow'])
    vline(c, 25, y_body + 1, y_body + 7, C['out'])
    
    # Lower blouse hem
    hline(c, 9, 22, y_body + 8, C['blu_dark'])
    
    # 4. Pollera back
    # Tier 1
    t1_y = y_skirt
    for i in range(4):
        yy = t1_y + i
        x1 = 10 - i + sway
        x2 = 21 + i + sway
        hline(c, x1, x2, yy, C['red_mid'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        for px in range(x1 + 2, x2 - 1, 3):
            set_p(c, px, yy, C['red_bright'])
            set_p(c, px + 1, yy, C['red_shadow'])
    hline(c, 7 + sway, 24 + sway, t1_y + 3, C['red_shadow'])
    
    # Tier 2
    t2_y = y_skirt + 4
    for i in range(5):
        yy = t2_y + i
        x1 = 7 - (i // 2) + sway
        x2 = 24 + (i // 2) + sway
        hline(c, x1, x2, yy, C['red_base'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        for px in range(x1 + 2, x2 - 1, 4):
            set_p(c, px, yy, C['red_bright'])
            set_p(c, px + 1, yy, C['red_shadow'])
    hline(c, 5 + sway, 26 + sway, t2_y + 4, C['red_dark'])
    
    # Tier 3
    t3_y = y_skirt + 9
    for i in range(5):
        yy = t3_y + i
        x1 = 5 - (i // 2) + sway
        x2 = 26 + (i // 2) + sway
        hline(c, x1, x2, yy, C['lace_base'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        for px in range(x1 + 1, x2, 2):
            if (px + yy) % 2 == 0:
                set_p(c, px, yy, C['lace_hl'])
            else:
                set_p(c, px, yy, C['lace_shadow'])
    for px in range(4 + sway, 28 + sway):
        if px % 2 == 0:
            set_p(c, px, t3_y + 4, C['red_dark'])
        else:
            set_p(c, px, t3_y + 4, C['lace_hl'])
            
    # 5. Shoes from back
    if not is_idle:
        if walk_phase == 0: # Left foot forward (higher), right foot down
            hline(c, 10, 13, 42, C['shoe_base'])
            hline(c, 10, 13, 43, C['shoe_sole'])
            hline(c, 18, 21, 44, C['shoe_base'])
            hline(c, 18, 21, 45, C['shoe_sole'])
        elif walk_phase == 2: # Right foot forward (higher), left foot down
            hline(c, 10, 13, 44, C['shoe_base'])
            hline(c, 10, 13, 45, C['shoe_sole'])
            hline(c, 18, 21, 42, C['shoe_base'])
            hline(c, 18, 21, 43, C['shoe_sole'])
        else:
            hline(c, 10, 13, 44, C['shoe_base'])
            hline(c, 10, 13, 45, C['shoe_sole'])
            hline(c, 18, 21, 44, C['shoe_base'])
            hline(c, 18, 21, 45, C['shoe_sole'])
    else:
        hline(c, 10, 13, 44, C['shoe_base'])
        hline(c, 10, 13, 45, C['shoe_sole'])
        hline(c, 18, 21, 44, C['shoe_base'])
        hline(c, 18, 21, 45, C['shoe_sole'])

    return c

# --- SIDE (RIGHT PROFILE) VIEW BUILDER ---
def draw_cholita_side(walk_phase=0, is_idle=False, idle_phase=0):
    c = create_canvas()
    bob = 0
    if not is_idle:
        if walk_phase in (0, 2): bob = 1
    else:
        if idle_phase == 1: bob = -1
        
    y_hat = 3 + bob
    y_head = 9 + bob
    y_body = 18 + bob
    y_skirt = 28 + bob
    
    # 1. Hat profile (tilted slightly back/jaunty)
    hline(c, 13, 19, y_hat, C['out'])
    hline(c, 12, 20, y_hat + 1, C['hat_mid'])
    set_p(c, 14, y_hat + 1, C['hat_hl'])
    set_p(c, 12, y_hat + 1, C['out']); set_p(c, 20, y_hat + 1, C['out'])
    
    fill_rect(c, 11, y_hat + 2, 21, y_hat + 3, C['hat_base'])
    set_p(c, 13, y_hat + 2, C['hat_hl'])
    set_p(c, 10, y_hat + 2, C['out']); set_p(c, 21, y_hat + 2, C['out'])
    set_p(c, 10, y_hat + 3, C['out']); set_p(c, 21, y_hat + 3, C['out'])
    
    # Band
    hline(c, 10, 21, y_hat + 4, C['hat_band'])
    set_p(c, 10, y_hat + 4, C['out']); set_p(c, 21, y_hat + 4, C['out'])
    # Brim (turned up at front and back)
    hline(c, 9, 22, y_hat + 5, C['hat_mid'])
    set_p(c, 9, y_hat + 4, C['out'])
    set_p(c, 23, y_hat + 4, C['out'])
    hline(c, 10, 22, y_hat + 6, C['hat_dark'])
    
    # 2. Face & Hair profile
    # Hair back
    fill_rect(c, 9, y_head, 14, y_head + 6, C['hair_base'])
    vline(c, 8, y_head, y_head + 5, C['out'])
    # Face front profile (looking right: x=15..20)
    fill_rect(c, 15, y_head, 18, y_head + 5, C['skin_base'])
    set_p(c, 17, y_head + 1, C['skin_hl'])
    # Profile nose & lips
    set_p(c, 19, y_head + 2, C['skin_mid']) # eye
    set_p(c, 19, y_head + 1, C['eye'])
    set_p(c, 20, y_head + 3, C['skin_hl']) # nose tip
    set_p(c, 21, y_head + 3, C['out'])
    set_p(c, 19, y_head + 4, C['blush']) # lips
    set_p(c, 18, y_head + 5, C['skin_shadow']) # chin
    set_p(c, 15, y_head + 6, C['skin_shadow']) # neck
    
    # Braid trailing down behind
    vline(c, 11, y_head + 7, y_head + 12, C['hair_base'])
    vline(c, 10, y_head + 7, y_head + 12, C['hair_shadow'])
    # Tullma
    fill_rect(c, 10, y_head + 13, 11, y_head + 15, C['tul_base'])
    set_p(c, 10, y_head + 13, C['tul_hl'])
    set_p(c, 11, y_head + 15, C['tul_shadow'])
    
    # 3. Blouse profile
    # Bare cold-shoulder
    fill_rect(c, 14, y_body - 1, 17, y_body, C['skin_base'])
    set_p(c, 15, y_body - 1, C['skin_hl'])
    set_p(c, 13, y_body - 1, C['out']); set_p(c, 18, y_body - 1, C['out'])
    
    # Torso & sleeve
    fill_rect(c, 12, y_body + 1, 19, y_body + 7, C['blu_base'])
    vline(c, 11, y_body + 1, y_body + 7, C['out'])
    vline(c, 20, y_body + 1, y_body + 7, C['out'])
    # Sleeve highlight
    vline(c, 15, y_body + 1, y_body + 6, C['blu_hl'])
    vline(c, 16, y_body + 1, y_body + 6, C['blu_bright'])
    # Hand
    set_p(c, 16, y_body + 7, C['skin_base'])
    set_p(c, 17, y_body + 7, C['skin_hl'])
    
    # 4. Pollera profile (Bell shape puffing out front and back)
    # Tier 1: y_skirt to y_skirt + 3 (x: 10..22)
    t1_y = y_skirt
    for i in range(4):
        yy = t1_y + i
        x1 = 11 - i
        x2 = 20 + i
        hline(c, x1, x2, yy, C['red_base'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        set_p(c, x1 + 2, yy, C['red_shadow'])
        set_p(c, x2 - 2, yy, C['red_bright'])
    hline(c, 8, 23, t1_y + 3, C['red_shadow'])
    
    # Tier 2: y_skirt + 4 to y_skirt + 8 (x: 8..24)
    t2_y = y_skirt + 4
    for i in range(5):
        yy = t2_y + i
        x1 = 8 - (i // 2)
        x2 = 23 + (i // 2)
        hline(c, x1, x2, yy, C['red_bright'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        set_p(c, x1 + 3, yy, C['red_shadow'])
        set_p(c, x2 - 3, yy, C['red_hl'])
    hline(c, 6, 25, t2_y + 4, C['red_dark'])
    
    # Tier 3: y_skirt + 9 to y_skirt + 13 (x: 6..26)
    t3_y = y_skirt + 9
    for i in range(5):
        yy = t3_y + i
        x1 = 6 - (i // 2)
        x2 = 25 + (i // 2)
        hline(c, x1, x2, yy, C['lace_base'])
        set_p(c, x1, yy, C['out_red'])
        set_p(c, x2, yy, C['out_red'])
        for px in range(x1 + 1, x2, 2):
            if (px + yy) % 2 == 0: set_p(c, px, yy, C['lace_hl'])
            else: set_p(c, px, yy, C['lace_shadow'])
    for px in range(5, 27):
        if px % 2 == 0: set_p(c, px, t3_y + 4, C['red_dark'])
        else: set_p(c, px, t3_y + 4, C['lace_hl'])
        
    # 5. Feet / Shoes in profile
    if not is_idle:
        if walk_phase == 0: # Right foot forward, left trailing back
            # Back foot
            hline(c, 9, 12, 43, C['shoe_shadow'])
            hline(c, 8, 12, 44, C['shoe_sole'])
            # Forward foot
            hline(c, 18, 22, 44, C['shoe_base'])
            set_p(c, 20, 44, C['shoe_hl'])
            hline(c, 17, 23, 45, C['shoe_shadow'])
            hline(c, 17, 23, 46, C['shoe_sole'])
        elif walk_phase == 2: # Left foot forward, right trailing back
            # Back foot
            hline(c, 8, 11, 43, C['shoe_shadow'])
            hline(c, 8, 11, 44, C['shoe_sole'])
            # Forward foot
            hline(c, 17, 21, 44, C['shoe_base'])
            set_p(c, 19, 44, C['shoe_hl'])
            hline(c, 16, 22, 45, C['shoe_shadow'])
            hline(c, 16, 22, 46, C['shoe_sole'])
        else: # Passing
            hline(c, 13, 17, 44, C['shoe_base'])
            set_p(c, 15, 44, C['shoe_hl'])
            hline(c, 13, 18, 45, C['shoe_shadow'])
            hline(c, 13, 18, 46, C['shoe_sole'])
    else: # Idle
        hline(c, 12, 16, 44, C['shoe_base'])
        set_p(c, 14, 44, C['shoe_hl'])
        hline(c, 12, 17, 45, C['shoe_shadow'])
        hline(c, 12, 17, 46, C['shoe_sole'])

    return c

def canvas_to_image(canvas):
    img = Image.new('RGBA', (W, H))
    for y in range(H):
        for x in range(W):
            img.putpixel((x, y), canvas[y][x])
    return img

def generate_sheet():
    sheet = Image.new('RGBA', (128, 384), (0, 0, 0, 0))
    
    # Row 0: Walk Down (4 frames: stepL, neutral, stepR, neutral)
    walk_down_frames = [
        draw_cholita_down(0, False),
        draw_cholita_down(1, False),
        draw_cholita_down(2, False),
        draw_cholita_down(3, False)
    ]
    for col, f in enumerate(walk_down_frames):
        sheet.paste(canvas_to_image(f), (col * W, 0 * H))
        
    # Row 1: Walk Up (4 frames)
    walk_up_frames = [
        draw_cholita_up(0, False),
        draw_cholita_up(1, False),
        draw_cholita_up(2, False),
        draw_cholita_up(3, False)
    ]
    for col, f in enumerate(walk_up_frames):
        sheet.paste(canvas_to_image(f), (col * W, 1 * H))
        
    # Row 2: Walk Side (4 frames)
    walk_side_frames = [
        draw_cholita_side(0, False),
        draw_cholita_side(1, False),
        draw_cholita_side(2, False),
        draw_cholita_side(3, False)
    ]
    for col, f in enumerate(walk_side_frames):
        sheet.paste(canvas_to_image(f), (col * W, 2 * H))
        
    # Row 3: Duplicate of Row 2 (Walk Side)
    for col, f in enumerate(walk_side_frames):
        sheet.paste(canvas_to_image(f), (col * W, 3 * H))
        
    # Row 4: Idle Down (4 frames: 0=A, 1=A, 2=B, 3=B)
    idle_down_frames = [
        draw_cholita_down(1, True, 0),
        draw_cholita_down(1, True, 0),
        draw_cholita_down(1, True, 1),
        draw_cholita_down(1, True, 1)
    ]
    for col, f in enumerate(idle_down_frames):
        sheet.paste(canvas_to_image(f), (col * W, 4 * H))
        
    # Row 5: Idle Up (4 frames)
    idle_up_frames = [
        draw_cholita_up(1, True, 0),
        draw_cholita_up(1, True, 0),
        draw_cholita_up(1, True, 1),
        draw_cholita_up(1, True, 1)
    ]
    for col, f in enumerate(idle_up_frames):
        sheet.paste(canvas_to_image(f), (col * W, 5 * H))
        
    # Row 6: Idle Side (4 frames)
    idle_side_frames = [
        draw_cholita_side(1, True, 0),
        draw_cholita_side(1, True, 0),
        draw_cholita_side(1, True, 1),
        draw_cholita_side(1, True, 1)
    ]
    for col, f in enumerate(idle_side_frames):
        sheet.paste(canvas_to_image(f), (col * W, 6 * H))
        
    # Row 7: Duplicate of Row 6 (Idle Side)
    for col, f in enumerate(idle_side_frames):
        sheet.paste(canvas_to_image(f), (col * W, 7 * H))

    # Save sprite sheet
    out_sheet_path = 'assets/sprites/characters/cholita_32x48.png'
    sheet.save(out_sheet_path)
    print(f'Saved sheet: {out_sheet_path} ({sheet.size})')
    
    # Save 4x preview (512x1536) nearest neighbor, just like samuel_villca_32x48_preview.png
    preview = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    out_preview_path = 'assets/sprites/characters/cholita_32x48_preview.png'
    preview.save(out_preview_path)
    print(f'Saved preview: {out_preview_path} ({preview.size})')

if __name__ == '__main__':
    generate_sheet()
