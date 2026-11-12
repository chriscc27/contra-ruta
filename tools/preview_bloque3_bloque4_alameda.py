"""Genera renders panorámicos del Bloque 3, Bloque 4 y La Alameda para revisión visual."""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BRAIN = "C:/Users/HALAN/.gemini/antigravity/brain/ac9152fe-dd72-45bd-ad8e-ea506b0ecfdd"

FACADES_DIR = os.path.join(ROOT, "assets/sprites/props/city")
CHARS_DIR = os.path.join(ROOT, "assets/sprites/characters")

# 1. Cargar fachadas Bloque 3
img_gal = Image.open(os.path.join(FACADES_DIR, "galeria_prado_192.png")).convert("RGBA")
img_val = Image.open(os.path.join(FACADES_DIR, "edif_valdivia.png")).convert("RGBA")
img_bis = Image.open(os.path.join(FACADES_DIR, "banco_bisa_144.png")).convert("RGBA")
img_bit = Image.open(os.path.join(FACADES_DIR, "heladeria_bits_and_ice.png")).convert("RGBA")
img_bur = Image.open(os.path.join(FACADES_DIR, "fastfood_burger_queen.png")).convert("RGBA")

# 2. Cargar Bloque 4 (Hotel Plaza + Puesto Pizza Cono + María Auxiliadora)
img_pla = Image.open(os.path.join(FACADES_DIR, "hotel_plaza.png")).convert("RGBA")
img_con = Image.open(os.path.join(FACADES_DIR, "puesto_pizzacono.png")).convert("RGBA")
img_aux = Image.open(os.path.join(FACADES_DIR, "basilica_maria_aux.png")).convert("RGBA")

# 3. Cargar elementos de La Alameda
img_jardin = Image.open(os.path.join(FACADES_DIR, "jardinera_alameda_rejas.png")).convert("RGBA")
img_arbol = Image.open(os.path.join(FACADES_DIR, "arbol_prado_frondoso.png")).convert("RGBA")
img_farol = Image.open(os.path.join(FACADES_DIR, "farol_prado_5globos.png")).convert("RGBA")
img_banca = Image.open(os.path.join(FACADES_DIR, "banca_alameda.png")).convert("RGBA")
sheet_paloma = Image.open(os.path.join(CHARS_DIR, "paloma_prado.png")).convert("RGBA")
# Paloma frame 0: peck / idle
frame_paloma = sheet_paloma.crop((0, 0, 12, 16))

# Cargar NPCs
sheet_oficinista = Image.open(os.path.join(CHARS_DIR, "oficinista_32x48.png")).convert("RGBA")
sheet_cambista = Image.open(os.path.join(CHARS_DIR, "cambista_32x48.png")).convert("RGBA") if os.path.exists(os.path.join(CHARS_DIR, "cambista_32x48.png")) else sheet_oficinista
sheet_samuel = Image.open(os.path.join(CHARS_DIR, "samuel_villca_32x48.png")).convert("RGBA")

def get_front_idle(sheet):
    return sheet.crop((0, 4 * 48, 32, 5 * 48))

npc_ofi = get_front_idle(sheet_oficinista)
npc_cam = get_front_idle(sheet_cambista)
npc_sam = get_front_idle(sheet_samuel)

# ==========================================
# RENDER 1: BLOQUE 3 NORTE (800 x 280 px)
# ==========================================
W_BLOCK = 800
H_CANVAS = 280
Y_VEREDA = 224

canvas_b3 = Image.new("RGBA", (W_BLOCK, H_CANVAS), (210, 206, 196, 255))
for y in range(Y_VEREDA, H_CANVAS):
    for x in range(0, W_BLOCK):
        is_curb = y >= H_CANVAS - 8
        is_joint = (x % 32 == 0) or (y % 16 == 0)
        if is_curb:
            canvas_b3.putpixel((x, y), (140, 136, 130, 255) if is_joint else (175, 170, 162, 255))
        else:
            canvas_b3.putpixel((x, y), (170, 166, 158, 255) if is_joint else (218, 214, 206, 255))

# Fachadas B3:
# Galería del Prado: 0..192
canvas_b3.alpha_composite(img_gal, (0, Y_VEREDA - img_gal.height))
# Valdivia: 192..432 (240px)
canvas_b3.alpha_composite(img_val, (192, Y_VEREDA - img_val.height))
# BISA: 432..576 (144px)
canvas_b3.alpha_composite(img_bis, (432, Y_VEREDA - img_bis.height))
# Bits and Ice: 576..688 (112px)
canvas_b3.alpha_composite(img_bit, (576, Y_VEREDA - img_bit.height))
# Burger Queen: 688..800 (112px)
canvas_b3.alpha_composite(img_bur, (688, Y_VEREDA - img_bur.height))

# NPCs sobre vereda B3:
# Cambista frente a BISA: x ~ 504
canvas_b3.alpha_composite(npc_cam, (504 - 16, Y_VEREDA + 2))
# Oficinista frente a Valdivia: x ~ 312
canvas_b3.alpha_composite(npc_ofi, (312 - 16, Y_VEREDA + 2))
# Samuel cerca de Bits & Ice: x ~ 632
canvas_b3.alpha_composite(npc_sam, (632 - 16, Y_VEREDA + 4))

out_b3 = os.path.join(BRAIN, "bloque3_prado_panorama.png")
canvas_b3.save(out_b3)
canvas_b3.resize((W_BLOCK * 2, H_CANVAS * 2), Image.NEAREST).save(os.path.join(BRAIN, "bloque3_prado_panorama_x2.png"))

# Zooms B3
zoom_bits = canvas_b3.crop((560, 0, 700, H_CANVAS)).resize((280, H_CANVAS * 2), Image.NEAREST)
zoom_bits.save(os.path.join(BRAIN, "zoom_heladeria_bits_and_ice.png"))

zoom_burger = canvas_b3.crop((670, 0, 800, H_CANVAS)).resize((260, H_CANVAS * 2), Image.NEAREST)
zoom_burger.save(os.path.join(BRAIN, "zoom_burger_queen.png"))


# ==========================================
# RENDER 2: BLOQUE 4 NORTE - HOTEL PLAZA & PIZZA CONO (544 x 280 px)
# ==========================================
W_B4 = 544
canvas_b4 = Image.new("RGBA", (W_B4, H_CANVAS), (210, 206, 196, 255))
for y in range(Y_VEREDA, H_CANVAS):
    for x in range(0, W_B4):
        is_curb = y >= H_CANVAS - 8
        is_joint = (x % 32 == 0) or (y % 16 == 0)
        if is_curb:
            canvas_b4.putpixel((x, y), (140, 136, 130, 255) if is_joint else (175, 170, 162, 255))
        else:
            canvas_b4.putpixel((x, y), (170, 166, 158, 255) if is_joint else (218, 214, 206, 255))

# Hotel Plaza: 0..256
canvas_b4.alpha_composite(img_pla, (0, Y_VEREDA - img_pla.height))
# Basílica María Auxiliadora: 256..544
canvas_b4.alpha_composite(img_aux, (256, Y_VEREDA - img_aux.height))
# Puesto Pizza Cono Puerquito en el atrio del Hotel Plaza (x=184)
canvas_b4.alpha_composite(img_con, (184 - 27, Y_VEREDA - img_con.height + 4))

# Samuel comprando en Pizza Cono
canvas_b4.alpha_composite(npc_sam, (184, Y_VEREDA + 4))

out_b4 = os.path.join(BRAIN, "bloque4_hotel_plaza_pizzacono.png")
canvas_b4.save(out_b4)
canvas_b4.resize((W_B4 * 2, H_CANVAS * 2), Image.NEAREST).save(os.path.join(BRAIN, "bloque4_hotel_plaza_pizzacono_x2.png"))

zoom_pizzacono = canvas_b4.crop((120, 40, 250, H_CANVAS)).resize((260, (H_CANVAS - 40) * 2), Image.NEAREST)
zoom_pizzacono.save(os.path.join(BRAIN, "zoom_puesto_pizzacono.png"))


# ==========================================
# RENDER 3: EL PASEO CENTRAL "LA ALAMEDA" (800 x 200 px)
# ==========================================
W_ALAMEDA = 800
H_ALAMEDA = 200
canvas_alameda = Image.new("RGBA", (W_ALAMEDA, H_ALAMEDA), (218, 212, 200, 255))

# Suelo con losas rítmicas de granito y cerámica rosa paceña
for y in range(0, H_ALAMEDA):
    for x in range(0, W_ALAMEDA):
        is_curb = (y < 8) or (y >= H_ALAMEDA - 8)
        is_joint = (x % 32 == 0) or (y % 16 == 0)
        # Losas centrales alternadas
        tile_x = x // 32
        tile_y = y // 16
        is_pink = (tile_x + tile_y) % 2 == 0
        if is_curb:
            canvas_alameda.putpixel((x, y), (140, 136, 130, 255) if is_joint else (175, 170, 162, 255))
        elif is_pink:
            canvas_alameda.putpixel((x, y), (195, 155, 145, 255) if is_joint else (222, 182, 172, 255))
        else:
            canvas_alameda.putpixel((x, y), (175, 172, 168, 255) if is_joint else (212, 210, 205, 255))

# Colocar Faroles (y=20 y y=170)
for fx in [60, 220, 380, 540, 700]:
    canvas_alameda.alpha_composite(img_farol, (fx - 16, 20 - 40))
    canvas_alameda.alpha_composite(img_farol, (fx - 16, 150 - 40))

# Colocar Bancas clásicas (y=45 y y=145)
for bx in [140, 300, 460, 620]:
    canvas_alameda.alpha_composite(img_banca, (bx - 22, 45))
    canvas_alameda.alpha_composite(img_banca, (bx - 22, 135))

# Colocar Jardineras Republicanas con rejas de hierro verde y flores
for jx in [100, 340, 580]:
    canvas_alameda.alpha_composite(img_jardin, (jx - 64, 85))

# Colocar Árboles Frondosos detrás o junto a jardineras
for ax in [220, 480, 720]:
    canvas_alameda.alpha_composite(img_arbol, (ax - 32, 25))

# Colocar Palomas en grupos picoteando en el suelo
pigeon_spots = [
    (180, 110), (195, 118), (210, 108), (225, 115),
    (420, 105), (435, 112), (450, 102), (465, 114),
    (650, 110), (665, 118), (680, 106)
]
for px, py in pigeon_spots:
    canvas_alameda.alpha_composite(frame_paloma, (px, py))

# Samuel caminando en el paseo
canvas_alameda.alpha_composite(npc_sam, (300, 95))

out_alameda = os.path.join(BRAIN, "paseo_alameda_renovado.png")
canvas_alameda.save(out_alameda)
canvas_alameda.resize((W_ALAMEDA * 2, H_ALAMEDA * 2), Image.NEAREST).save(os.path.join(BRAIN, "paseo_alameda_renovado_x2.png"))

print("Renders de validación guardados exitosamente en brain:")
print(" -", out_b3)
print(" -", out_b4)
print(" -", out_alameda)
