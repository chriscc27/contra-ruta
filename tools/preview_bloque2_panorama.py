"""Genera renders panorámicos del Bloque 2 de El Prado para revisión visual."""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BRAIN = "C:/Users/HALAN/.gemini/antigravity/brain/ac9152fe-dd72-45bd-ad8e-ea506b0ecfdd"

FACADES_DIR = os.path.join(ROOT, "assets/sprites/props/city")
CHARS_DIR = os.path.join(ROOT, "assets/sprites/characters")

# Cargar fachadas
img_16j = Image.open(os.path.join(FACADES_DIR, "edif_16julio_discolandia.png")).convert("RGBA")
img_bro = Image.open(os.path.join(FACADES_DIR, "heladeria_brosso.png")).convert("RGBA")
img_cin = Image.open(os.path.join(FACADES_DIR, "cine_monje.png")).convert("RGBA")
img_pel = Image.open(os.path.join(FACADES_DIR, "pizzeria_pelis.png")).convert("RGBA")

# Cargar NPCs
sheet_pizzero = Image.open(os.path.join(CHARS_DIR, "pizzero_32x48.png")).convert("RGBA")
sheet_heladero = Image.open(os.path.join(CHARS_DIR, "heladero_32x48.png")).convert("RGBA")
sheet_portero = Image.open(os.path.join(CHARS_DIR, "portero_cine_32x48.png")).convert("RGBA")
sheet_disco = Image.open(os.path.join(CHARS_DIR, "oficinista_32x48.png")).convert("RGBA")

# Extraer frame idle frontal (col 0, fila 4)
def get_front_idle(sheet):
    return sheet.crop((0, 4 * 48, 32, 5 * 48))

npc_pizzero = get_front_idle(sheet_pizzero)
npc_heladero = get_front_idle(sheet_heladero)
npc_portero = get_front_idle(sheet_portero)
npc_disco = get_front_idle(sheet_disco)

# Lienzo para el Bloque 2 completo: 800 px ancho x 280 px alto (fachadas + vereda)
W_BLOCK = 800
H_CANVAS = 280
Y_VEREDA = 224
canvas = Image.new("RGBA", (W_BLOCK, H_CANVAS), (210, 206, 196, 255))

# Dibujar baldosas de la vereda paceña
for y in range(Y_VEREDA, H_CANVAS):
    for x in range(0, W_BLOCK):
        is_curb = y >= H_CANVAS - 8
        is_joint = (x % 32 == 0) or (y % 16 == 0)
        if is_curb:
            canvas.putpixel((x, y), (140, 136, 130, 255) if is_joint else (175, 170, 162, 255))
        else:
            canvas.putpixel((x, y), (170, 166, 158, 255) if is_joint else (218, 214, 206, 255))

# Pegar las fachadas alineadas a ras de la vereda (y_bottom = Y_VEREDA)
# 1. 16 de Julio (0..224)
canvas.alpha_composite(img_16j, (0, Y_VEREDA - img_16j.height))
# 2. Heladería Brosso (224..416)
canvas.alpha_composite(img_bro, (224, Y_VEREDA - img_bro.height))
# 3. Cine Monje Campero (416..608)
canvas.alpha_composite(img_cin, (416, Y_VEREDA - img_cin.height))
# 4. Pizzas Pelis (608..800)
canvas.alpha_composite(img_pel, (608, Y_VEREDA - img_pel.height))

# Pegar los NPCs sobre la vereda
# Disco en x = 790 - 704 = 86
canvas.alpha_composite(npc_disco, (86 - 16, Y_VEREDA + 2))
# Heladero en x = 1024 - 704 = 320
canvas.alpha_composite(npc_heladero, (320 - 16, Y_VEREDA + 2))
# Portero en x = 1216 - 704 = 512
canvas.alpha_composite(npc_portero, (512 - 16, Y_VEREDA + 2))
# Pizzero en x = 1408 - 704 = 704
canvas.alpha_composite(npc_pizzero, (704 - 16, Y_VEREDA + 2))

# Guardar panorama completo
os.makedirs(BRAIN, exist_ok=True)
out_panorama = os.path.join(BRAIN, "bloque2_prado_panorama.png")
canvas.save(out_panorama)

# Guardar versión x2 para nitidez en preview
canvas_x2 = canvas.resize((W_BLOCK * 2, H_CANVAS * 2), Image.NEAREST)
canvas_x2.save(os.path.join(BRAIN, "bloque2_prado_panorama_x2.png"))

# Zooms de cada local individual en resolución nativa x2
# 1. Brosso
zoom_brosso = canvas.crop((210, 0, 430, H_CANVAS)).resize((440, H_CANVAS * 2), Image.NEAREST)
zoom_brosso.save(os.path.join(BRAIN, "zoom_heladeria_brosso.png"))

# 2. Cine Monje
zoom_cine = canvas.crop((400, 0, 624, H_CANVAS)).resize((448, H_CANVAS * 2), Image.NEAREST)
zoom_cine.save(os.path.join(BRAIN, "zoom_cine_monje.png"))

# 3. Pizzas Pelis
zoom_pelis = canvas.crop((590, 0, 800, H_CANVAS)).resize((420, H_CANVAS * 2), Image.NEAREST)
zoom_pelis.save(os.path.join(BRAIN, "zoom_pizzeria_pelis.png"))

print("Renders de validación guardados exitosamente en brain:")
print(" -", out_panorama)
