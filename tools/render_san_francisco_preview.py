from PIL import Image
import os

W, H = 3072, 640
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

# 2. Suelo base: 20 filas x 32 px = 640 px
if os.path.exists(TILES_BASE):
    tiles = Image.open(TILES_BASE).convert("RGBA")
    grass_0 = tiles.crop((0, 0, 32, 32))
    grass_1 = tiles.crop((32, 0, 64, 32))
    stone_tile = tiles.crop((96, 0, 128, 32))
    stone_alt = tiles.crop((128, 0, 160, 32))
    curb_north = tiles.crop((0, 32, 32, 64))
    asphalt = tiles.crop((0, 64, 32, 96))
    asphalt_dash = tiles.crop((64, 64, 96, 96))
    cross_stripe = tiles.crop((96, 64, 128, 96))
    sidewalk_tile_1 = tiles.crop((32, 32, 64, 64))
    sidewalk_tile_2 = tiles.crop((64, 32, 96, 64))

    cols = W // 32
    rows = H // 32
    crossings = [11, 33, 55, 78]

    for cy in range(rows):
        for cx in range(cols):
            x = cx * 32
            y = cy * 32
            is_cross = (cx in crossings or (cx - 1) in crossings)

            if cy <= 6:
                # Atrio y explanada de piedra
                t = stone_alt if (cx * 7 + cy * 13) % 5 == 0 else stone_tile
                img.paste(t, (x, y))
            elif cy == 7:
                # Bordillo norte
                img.paste(curb_north, (x, y))
            elif 8 <= cy <= 10:
                # Calzada Norte: 3 carriles de bajada hacia Pérez Velasco (derecha)
                if is_cross:
                    img.paste(cross_stripe, (x, y))
                elif cy == 9:
                    t = asphalt_dash if cx % 2 == 0 else asphalt
                    img.paste(t, (x, y))
                else:
                    img.paste(asphalt, (x, y))
            elif cy == 11:
                # Camellón / Jardinera Central divisoria
                if is_cross:
                    img.paste(cross_stripe, (x, y))
                else:
                    t = grass_1 if (cx * 13) % 7 == 0 else grass_0
                    img.paste(t, (x, y))
            elif 12 <= cy <= 14:
                # Calzada Sur: 3 carriles de subida hacia el Obelisco (izquierda)
                if is_cross:
                    img.paste(cross_stripe, (x, y))
                elif cy == 13:
                    t = asphalt_dash if cx % 2 == 0 else asphalt
                    img.paste(t, (x, y))
                else:
                    img.paste(asphalt, (x, y))
            elif cy == 15:
                # Bordillo sur
                if is_cross:
                    img.paste(cross_stripe, (x, y))
                else:
                    img.paste(curb_north, (x, y))
            else:
                # Acera Sur (filas 16..19)
                t = stone_alt if (cx * 11 + cy * 3) % 4 == 0 else stone_tile
                img.paste(t, (x, y))

# 3. Bocacalle Sagárnaga como suelo
sag_path = os.path.join(CITY_PROPS, "calle_sagarnaga_bocacalle_real.png")
if os.path.exists(sag_path):
    sag = Image.open(sag_path).convert("RGBA")
    img.paste(sag, (992, 0), sag)

# 4. Edificios y fachadas
props = [
    ("reten_policial.png", 112, 192),
    ("edificio_pepsi.png", 336, 192),
    ("casa_roja_colonial.png", 560, 192),
    ("galeria_la_republica.png", 832, 192),
    ("catedral_san_francisco_grande.png", 1442, 96),
    ("convento_san_francisco_largo.png", 1952, 96),
    ("edificio_vidrio_san_francisco.png", 2276, 96),
    ("edificios_comerciales_perez.png", 2490, 96),
    ("mercado_lanza.png", 2820, 192),
]
for name, cx, by in props:
    p = os.path.join(CITY_PROPS, name)
    if os.path.exists(p):
        prop_img = Image.open(p).convert("RGBA")
        x = cx - prop_img.width // 2
        y = by - prop_img.height
        img.paste(prop_img, (x, y), prop_img)

# 5. Puestos de artesanias en la Sagárnaga
craft_props = [
    ("puesto_ambulante_sagarnaga.png", 1008, 110),
    ("manta_artesanias.png", 1140, 110),
]
for name, cx, by in craft_props:
    p = os.path.join(CITY_PROPS, name)
    if os.path.exists(p):
        prop_img = Image.open(p).convert("RGBA")
        x = cx - prop_img.width // 2
        y = by - prop_img.height
        img.paste(prop_img, (x, y), prop_img)

# 6. Camellón central (fila 11, Y=368): arbustos topiarios, flores y faroles
for x in range(48, W - 48, 88):
    near_cross = any(abs(x - (c + 1) * 32) < 64 for c in crossings)
    if not near_cross:
        p_bush = os.path.join(CITY_PROPS, "arbusto_paseo_obelisco.png")
        if os.path.exists(p_bush):
            b_img = Image.open(p_bush).convert("RGBA")
            img.paste(b_img, (x - b_img.width // 2, 368 - b_img.height), b_img)
        if (x // 88) % 4 == 0:
            p_farol = os.path.join(CITY_PROPS, "farol.png")
            if os.path.exists(p_farol):
                f_img = Image.open(p_farol).convert("RGBA")
                img.paste(f_img, (x + 36 - f_img.width // 2, 368 - f_img.height), f_img)
        elif (x // 88) % 4 == 2:
            p_flow = os.path.join(CITY_PROPS, "jardinera_flores.png")
            if os.path.exists(p_flow):
                fl_img = Image.open(p_flow).convert("RGBA")
                img.paste(fl_img, (x + 40 - fl_img.width // 2, 368 - fl_img.height), fl_img)

# 7. Vehículos en la Calzada Norte (hacia la izquierda, dir=-1) y Calzada Sur (hacia la derecha, dir=1)
VEH_DIR = "assets/sprites/vehicles/v2/"
sample_vehicles = [
    # Calzada Norte (arriba, subida hacia la izquierda)
    ("micro_rojo_izq.png", 500, 280),
    ("pumakatari_izq.png", 960, 280),
    ("minibus_celeste_izq.png", 1450, 312),
    ("taxi_radio_izq.png", 1900, 312),
    ("minibus_verde_izq.png", 2350, 344),
    ("auto_beige_izq.png", 2750, 344),
    # Calzada Sur (abajo, bajada hacia la derecha)
    ("pumakatari.png", 400, 408),
    ("taxi_blanco.png", 780, 408),
    ("micro_azul.png", 1280, 440),
    ("minibus_verde.png", 1680, 440),
    ("auto_rojo.png", 2180, 472),
    ("minibus_celeste.png", 2600, 472),
]
for name, vx, vy in sample_vehicles:
    vp = os.path.join(VEH_DIR, name)
    if os.path.exists(vp):
        vi = Image.open(vp).convert("RGBA")
        if vi.width > 120 and "pumakatari" not in name and "micro" not in name:
            vi = vi.crop((0, 0, vi.width // 2, vi.height))
        elif "pumakatari" in name:
            vi = vi.crop((0, 0, vi.width // 2, vi.height))
        elif "micro" in name:
            vi = vi.crop((0, 0, vi.width // 2, vi.height))
        img.paste(vi, (vx - vi.width // 2, vy - vi.height + 4), vi)

# 8. Acera Sur: Quioscos de comida caliente y carritos ambulantes paceños (filas 16..19, Y=512..640)
food_props = [
    ("quiosco_comida_azul.png", 200, 536),
    ("quiosco_comida_abierto.png", 720, 536),
    ("puesto_periodicos.png", 900, 536),
    ("telefono.png", 940, 536),
    ("quiosco_comida_azul.png", 1420, 536),
    ("puesto_frutas.png", 1960, 536),
    ("quiosco_comida_abierto.png", 2180, 536),
    ("quiosco_comida_azul.png", 2840, 536),
    ("carrito_empanadas.png", 860, 600),
    ("carrito_helados.png", 1620, 600),
    ("carrito_empanadas.png", 2360, 600),
]
for name, cx, by in food_props:
    p = os.path.join(CITY_PROPS, name)
    if os.path.exists(p):
        prop_img = Image.open(p).convert("RGBA")
        if name in ["quiosco_comida_azul.png", "quiosco_comida_abierto.png", "carrito_helados.png", "carrito_empanadas.png", "carrito_salchipapas.png"]:
            prop_img = prop_img.crop((0, 0, prop_img.width // 2, prop_img.height))
        x = cx - prop_img.width // 2
        y = by - prop_img.height
        img.paste(prop_img, (x, y), prop_img)

# 9. Personajes en el Atrio y la Plaza
yat_path = os.path.join(CHAR_DIR, "yatiri_32x48.png")
if os.path.exists(yat_path):
    yat_sheet = Image.open(yat_path).convert("RGBA")
    yat_coca = yat_sheet.crop((0, 336, 32, 384))
    img.paste(yat_coca, (1460 - 16, 130 - 22), yat_coca)

    yat_baston = yat_sheet.crop((0, 0, 32, 48))
    img.paste(yat_baston, (1510 - 16, 130 - 22), yat_baston)

sam_path = os.path.join(CHAR_DIR, "samuel_villca_32x48.png")
if os.path.exists(sam_path):
    sam_sheet = Image.open(sam_path).convert("RGBA")
    sam_cell = sam_sheet.crop((0, 48, 32, 96))
    img.paste(sam_cell, (1420 - 16, 140 - 22), sam_cell)

# Cholita y Samuel en la Sagárnaga
chol_path = os.path.join(CHAR_DIR, "cholita_32x48.png")
if os.path.exists(chol_path):
    chol_sheet = Image.open(chol_path).convert("RGBA")
    chol_face_down = chol_sheet.crop((0, 0, 32, 48))
    img.paste(chol_face_down, (1014 - 16, 150 - 24), chol_face_down)

if os.path.exists(sam_path):
    sam_sheet = Image.open(sam_path).convert("RGBA")
    sam_up = sam_sheet.crop((0, 48, 32, 96))
    img.paste(sam_up, (1060 - 16, 200 - 24), sam_up)

# 10. Guardar vistas para revisión
art_dir = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524"
full_path = os.path.join(art_dir, "san_francisco_full_preview.png")
img.save(full_path)
print("Saved full preview to:", full_path)

# Detalle de la Avenida Mariscal Santa Cruz de 6 carriles y Jardinera Central (x=800..1650, y=240..510) escalado 2x
detail_avenue = img.crop((800, 240, 1650, 510))
detail_avenue_2x = detail_avenue.resize((detail_avenue.width * 2, detail_avenue.height * 2), Image.NEAREST)
avenue_crop_path = os.path.join(art_dir, "san_francisco_6lanes_median_preview.png")
detail_avenue_2x.save(avenue_crop_path)
print("Saved 6 lanes and median detail to:", avenue_crop_path)

# Detalle Atrio San Francisco con Yatiri (x=1360..1580, y=50..220) escalado 3x
detail_yatiri = img.crop((1360, 50, 1580, 220))
detail_yatiri_3x = detail_yatiri.resize((detail_yatiri.width * 3, detail_yatiri.height * 3), Image.NEAREST)
yatiri_crop_path = os.path.join(art_dir, "detalle_atrio_yatiri_baston.png")
detail_yatiri_3x.save(yatiri_crop_path)

# Detalle Acera Sur Puestos de Comida (x=600..1200, y=470..640) escalado 2x
detail_food = img.crop((600, 470, 1200, 640))
detail_food_2x = detail_food.resize((detail_food.width * 2, detail_food.height * 2), Image.NEAREST)
food_crop_path = os.path.join(art_dir, "san_francisco_south_sidewalk_food_preview.png")
detail_food_2x.save(food_crop_path)

# Detalle Calle Sagárnaga rediseñada (x=960..1180, y=0..368) escalado 2x
detail_sag = img.crop((960, 0, 1180, 368))
detail_sag_2x = detail_sag.resize((detail_sag.width * 2, detail_sag.height * 2), Image.NEAREST)
sag_crop_path = os.path.join(art_dir, "sagarnaga_redesigned_preview.png")
detail_sag_2x.save(sag_crop_path)

# Detalle Expansión a la derecha del Museo San Francisco (x=1950..2850, y=0..230)
detail_museum_right = img.crop((1950, 0, 2850, 230))
museum_crop_path = os.path.join(art_dir, "san_francisco_museum_right_expansion_preview.png")
detail_museum_right.save(museum_crop_path)
