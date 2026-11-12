"""Genera renders panorámicos del Bloque 3 renovado y del Interior de la Tienda de Doña Julia para revisión visual."""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BRAIN = "C:/Users/HALAN/.gemini/antigravity/brain/ac9152fe-dd72-45bd-ad8e-ea506b0ecfdd"

PROPS_DIR = os.path.join(ROOT, "assets/sprites/props/city")
CHARS_DIR = os.path.join(ROOT, "assets/sprites/characters")
ENV_DIR = os.path.join(ROOT, "assets/sprites/environments")
UI_DIR = os.path.join(ROOT, "assets/sprites/ui")

# =============================================================================
# RENDER 1: BLOQUE 3 NORTE CON FACHADA SNACK DOÑA JULIA (800 x 280 px)
# =============================================================================
img_gal = Image.open(os.path.join(PROPS_DIR, "galeria_prado_128.png")).convert("RGBA")
img_jul = Image.open(os.path.join(PROPS_DIR, "tienda_julia_facade.png")).convert("RGBA")
img_val = Image.open(os.path.join(PROPS_DIR, "edif_valdivia_208.png")).convert("RGBA")
img_bis = Image.open(os.path.join(PROPS_DIR, "banco_bisa_128.png")).convert("RGBA")
img_bit = Image.open(os.path.join(PROPS_DIR, "heladeria_bits_and_ice_96.png")).convert("RGBA")
img_bur = Image.open(os.path.join(PROPS_DIR, "fastfood_burger_queen_96.png")).convert("RGBA")

sheet_oficinista = Image.open(os.path.join(CHARS_DIR, "oficinista_32x48.png")).convert("RGBA")
sheet_cambista = Image.open(os.path.join(CHARS_DIR, "cambista_32x48.png")).convert("RGBA")
sheet_samuel = Image.open(os.path.join(CHARS_DIR, "samuel_villca_32x48.png")).convert("RGBA")

def get_front_idle(sheet):
    return sheet.crop((0, 4 * 48, 32, 5 * 48))

npc_ofi = get_front_idle(sheet_oficinista)
npc_cam = get_front_idle(sheet_cambista)
npc_sam = get_front_idle(sheet_samuel)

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

# Galería (0..128)
canvas_b3.alpha_composite(img_gal, (0, Y_VEREDA - img_gal.height))
# Snack Doña Julia (128..272, 144px)
canvas_b3.alpha_composite(img_jul, (128, Y_VEREDA - img_jul.height))
# Valdivia (272..480, 208px)
canvas_b3.alpha_composite(img_val, (272, Y_VEREDA - img_val.height))
# Banco BISA (480..608, 128px)
canvas_b3.alpha_composite(img_bis, (480, Y_VEREDA - img_bis.height))
# Bits and Ice (608..704, 96px)
canvas_b3.alpha_composite(img_bit, (608, Y_VEREDA - img_bit.height))
# Burger Queen (704..800, 96px)
canvas_b3.alpha_composite(img_bur, (704, Y_VEREDA - img_bur.height))

# Samuel a punto de entrar a la tienda de Doña Julia en x=234
canvas_b3.alpha_composite(npc_sam, (234 - 16, Y_VEREDA + 2))
# Cambista frente a Banco BISA
canvas_b3.alpha_composite(npc_cam, (540 - 16, Y_VEREDA + 2))

out_b3 = os.path.join(BRAIN, "bloque3_nueva_fachada_tienda_julia.png")
canvas_b3.save(out_b3)
canvas_b3.resize((W_BLOCK * 2, H_CANVAS * 2), Image.NEAREST).save(os.path.join(BRAIN, "bloque3_nueva_fachada_tienda_julia_x2.png"))

# Zoom de la fachada de Doña Julia
zoom_fachada = canvas_b3.crop((120, 0, 280, H_CANVAS)).resize((320, H_CANVAS * 2), Image.NEAREST)
zoom_fachada.save(os.path.join(BRAIN, "zoom_fachada_tienda_julia.png"))


# =============================================================================
# RENDER 2: INTERIOR DEL LOCAL CON CLIENTES Y BOCADILLOS (480 x 288 px)
# =============================================================================
img_interior = Image.open(os.path.join(ENV_DIR, "tienda_julia_interior.png")).convert("RGBA")
sheet_julia = Image.open(os.path.join(CHARS_DIR, "julia_32x48.png")).convert("RGBA")
sheet_contador = Image.open(os.path.join(CHARS_DIR, "contador_32x48.png")).convert("RGBA")
bubble_base = Image.open(os.path.join(UI_DIR, "order_bubble_base.png")).convert("RGBA")
icon_cafe = Image.open(os.path.join(UI_DIR, "icon_cafe_negro.png")).convert("RGBA")
icon_diario = Image.open(os.path.join(UI_DIR, "icon_diario.png")).convert("RGBA")
img_tray = Image.open(os.path.join(UI_DIR, "hud_tray.png")).convert("RGBA")
icon_saltena = Image.open(os.path.join(UI_DIR, "icon_saltena_carne.png")).convert("RGBA")

npc_jul = get_front_idle(sheet_julia)
npc_cnt = get_front_idle(sheet_contador)

# Armar bocadillo con café negro + diario
bubble = bubble_base.copy()
bubble.alpha_composite(icon_cafe, (9, 4))
bubble.alpha_composite(icon_diario, (31, 4))

# Lienzo interior
canvas_in = img_interior.copy()

# 1. Doña Julia supervisando cerca de la cocina (x=410, y=90)
canvas_in.alpha_composite(npc_jul, (410 - 16, 90))

# 2. Samuel detrás del mostrador (x=310, y=100)
canvas_in.alpha_composite(npc_sam, (310 - 16, 100))

# 3. Lic. Méndez en el mostrador pidiendo café (x=310, y=175)
# El contador mira hacia arriba (fila 0 de spritesheet)
def get_back_idle(sheet):
    return sheet.crop((0, 0, 32, 48))

npc_cnt_back = get_back_idle(sheet_contador)
canvas_in.alpha_composite(npc_cnt_back, (310 - 16, 175))

# 4. Bocadillo de comanda sobre la cabeza de Méndez
canvas_in.alpha_composite(bubble, (310 - 28, 175 - 34))

# 5. Cliente oficinista sentado en mesa 1 tomando café (x=80, y=140)
canvas_in.alpha_composite(npc_ofi, (80 - 16, 140 - 10))

# 6. Bandeja de HUD en esquina inferior derecha
tray_display = img_tray.copy()
tray_display.alpha_composite(icon_cafe, (8, 6))
tray_display.alpha_composite(icon_diario, (34, 6))
canvas_in.alpha_composite(tray_display, (480 - 90, 288 - 34))

out_in = os.path.join(BRAIN, "interior_tienda_julia_servicio.png")
canvas_in.save(out_in)
canvas_in.resize((480 * 2, 288 * 2), Image.NEAREST).save(os.path.join(BRAIN, "interior_tienda_julia_servicio_x2.png"))

print("Renders de tienda guardados en:")
print(" -", out_b3)
print(" -", out_in)
