from PIL import Image
import os

W, H = 3072, 576
img = Image.new("RGBA", (W, H), (0, 0, 0, 255))

CITY_PROPS = "assets/sprites/props/city/"
CHAR_DIR = "assets/sprites/characters/"
TILES_BASE = "assets/sprites/environments/tiles_base.png"

# 1. Cielo
sky_path = os.path.join(CITY_PROPS, "fondo_san_francisco_sky.png")
if os.path.exists(sky_path):
    sky = Image.open(sky_path).convert("RGBA")
    for sx in range(0, W, sky.width):
        img.paste(sky, (sx, 0), sky)

# 2. Suelo base
if os.path.exists(TILES_BASE):
    tiles = Image.open(TILES_BASE).convert("RGBA")
    stone_tile = tiles.crop((96, 0, 128, 32))
    stone_alt = tiles.crop((128, 0, 160, 32))
    curb_north = tiles.crop((0, 32, 32, 64))
    asphalt = tiles.crop((0, 64, 32, 96))
    asphalt_dash = tiles.crop((64, 64, 96, 96))
    cross_stripe = tiles.crop((96, 64, 128, 96))

    cols = W // 32
    rows = H // 32
    crossings = [11, 33, 55, 78]

    for cy in range(rows):
        for cx in range(cols):
            x = cx * 32
            y = cy * 32
            if cy <= 6:
                t = stone_alt if (cx * 7 + cy * 13) % 5 == 0 else stone_tile
                img.paste(t, (x, y))
            elif cy == 7:
                img.paste(curb_north, (x, y))
            elif 8 <= cy <= 10:
                is_cross = False
                for c in crossings:
                    if cx == c or cx == c + 1:
                        is_cross = True
                if is_cross:
                    img.paste(cross_stripe, (x, y))
                elif cy == 9:
                    t = asphalt_dash if cx % 2 == 0 else asphalt
                    img.paste(t, (x, y))
                else:
                    img.paste(asphalt, (x, y))
            elif cy == 11:
                img.paste(curb_north, (x, y))
            else:
                t = stone_alt if (cx * 11 + cy * 3) % 4 == 0 else stone_tile
                img.paste(t, (x, y))

# 3. Bocacalle Sagárnaga como suelo (z_index = -2, ANTES de los personajes)
sag_path = os.path.join(CITY_PROPS, "calle_sagarnaga_bocacalle_real.png")
if os.path.exists(sag_path):
    sag = Image.open(sag_path).convert("RGBA")
    img.paste(sag, (992, -32), sag)

# 4. Edificios y fachadas
props = [
    ("reten_policial.png", 112, 192),
    ("edificio_pepsi.png", 336, 192),
    ("casa_roja_colonial.png", 560, 192),
    ("galeria_la_republica.png", 832, 192),
    ("catedral_san_francisco_grande.png", 1442, 96),
    ("convento_san_francisco_largo.png", 1952, 96),
    ("mercado_lanza.png", 2820, 192),
]
for name, cx, by in props:
    p = os.path.join(CITY_PROPS, name)
    if os.path.exists(p):
        prop_img = Image.open(p).convert("RGBA")
        x = cx - prop_img.width // 2
        y = by - prop_img.height
        img.paste(prop_img, (x, y), prop_img)

# 5. Puestos de artesanias en la Sagarnaga
craft_props = [
    ("puesto_ambulante_sagarnaga.png", 1012, 140),
    ("manta_artesanias.png", 1136, 140),
]
for name, cx, by in craft_props:
    p = os.path.join(CITY_PROPS, name)
    if os.path.exists(p):
        prop_img = Image.open(p).convert("RGBA")
        x = cx - prop_img.width // 2
        y = by - prop_img.height
        img.paste(prop_img, (x, y), prop_img)

# 6. Yatiri sentado leyendo coca (Fila 7 de yatiri_32x48.png)
yat_path = os.path.join(CHAR_DIR, "yatiri_32x48.png")
if os.path.exists(yat_path):
    yat_sheet = Image.open(yat_path).convert("RGBA")
    yat_cell = yat_sheet.crop((0, 336, 32, 384))
    img.paste(yat_cell, (1460 - 16, 130 - 22), yat_cell)

# 7. Samuel caminando por la Sagarnaga (X=1072, Y=160)
sam_path = os.path.join(CHAR_DIR, "samuel_villca_32x48.png")
if os.path.exists(sam_path):
    sam_sheet = Image.open(sam_path).convert("RGBA")
    sam_cell = sam_sheet.crop((0, 48, 32, 96))
    img.paste(sam_cell, (1072 - 16, 160 - 48), sam_cell)

# 8. Guardar vistas para revisión
art_dir = r"C:\Users\CHRIS\.gemini\antigravity\brain\a2f884ce-1143-48e2-8a6d-dcc25385d80d"
full_path = os.path.join(art_dir, "san_francisco_full_preview.png")
img.save(full_path)
print("Saved full preview to:", full_path)

# Detalle Sagárnaga vertical (x=960..1200, y=0..260)
detail_sag = img.crop((970, 0, 1180, 260))
sag_crop_path = os.path.join(art_dir, "sagarnaga_vertical_detail.png")
detail_sag.save(sag_crop_path)
print("Saved sagarnaga detail to:", sag_crop_path)

# Detalle Catedral y Convento Largo y Mercado Lanza (x=1140..3072, y=0..360)
detail_plaza = img.crop((1140, 0, 3072, 360))
plaza_crop_path = os.path.join(art_dir, "catedral_convento_lanza_detail.png")
detail_plaza.save(plaza_crop_path)
print("Saved plaza detail to:", plaza_crop_path)
