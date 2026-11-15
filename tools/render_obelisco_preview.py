from PIL import Image
import os

W, H = 1920, 768
img = Image.new("RGBA", (W, H), (170, 183, 181, 255))

CITY_PROPS = "assets/sprites/props/city/"
CHAR_DIR = "assets/sprites/characters/"
TILES_BASE = "assets/sprites/environments/tiles_base.png"
VEH_DIR = "assets/sprites/vehicles/v2/"

# 1. Suelo base: 24 filas x 32 px = 768 px
if os.path.exists(TILES_BASE):
    tiles = Image.open(TILES_BASE).convert("RGBA")
    grass_0 = tiles.crop((0, 0, 32, 32))
    stone_tile = tiles.crop((96, 0, 128, 32))
    stone_alt = tiles.crop((128, 0, 160, 32))
    curb_north = tiles.crop((0, 32, 32, 64))
    asphalt = tiles.crop((0, 64, 32, 96))
    asphalt_dash = tiles.crop((64, 64, 96, 96))
    cross_stripe = tiles.crop((96, 64, 128, 96))
    plaza_tile_1 = tiles.crop((32, 32, 64, 64))
    plaza_tile_2 = tiles.crop((64, 32, 96, 64))

    cols = W // 32
    rows = H // 32
    crossings = [19, 46]

    for cy in range(rows):
        for cx in range(cols):
            x = cx * 32
            y = cy * 32
            is_cross = (cx in crossings or (cx - 1) in crossings)

            if cy <= 6:
                # Acera norte
                t = stone_alt if (cx * 7 + cy * 13) % 5 == 0 else stone_tile
                img.paste(t, (x, y))
            elif cy == 7:
                img.paste(curb_north, (x, y))
            elif 8 <= cy <= 10:
                # Calzada superior (hacia la izquierda, subida a San Pedro)
                if is_cross:
                    img.paste(cross_stripe, (x, y))
                elif cy == 9:
                    t = asphalt_dash if cx % 2 == 0 else asphalt
                    img.paste(t, (x, y))
                else:
                    img.paste(asphalt, (x, y))
            elif 11 <= cy <= 15:
                # Paseo central del Obelisco
                t = plaza_tile_2 if (cx + cy) % 6 != 0 else plaza_tile_1
                img.paste(t, (x, y))
            elif 16 <= cy <= 18:
                # Calzada inferior (hacia la derecha, bajada a San Francisco/Pérez)
                if is_cross:
                    img.paste(cross_stripe, (x, y))
                elif cy == 17:
                    t = asphalt_dash if cx % 2 == 0 else asphalt
                    img.paste(t, (x, y))
                else:
                    img.paste(asphalt, (x, y))
            elif cy == 19:
                # Bahía de parada de la 131 entre col 6 y 16, resto bordillo
                if 6 <= cx <= 16:
                    img.paste(asphalt, (x, y))
                elif is_cross:
                    img.paste(cross_stripe, (x, y))
                else:
                    img.paste(curb_north, (x, y))
            else:
                # Acera sur (filas 20..23)
                t = plaza_tile_2 if (cx + cy) % 5 == 0 else plaza_tile_1
                img.paste(t, (x, y))

# Línea roja de parada en bordillo sur
for rx in range(180, 500):
    img.putpixel((rx, 638), (220, 40, 40, 255))
    img.putpixel((rx, 639), (180, 30, 30, 255))

# 2. Fachadas superiores
facades = [
    ("comunicaciones_camacho.png", 224, 224),
    ("esquina_telecom_obelisco.png", 704, 224),
    ("torre_azul_obelisco.png", 960, 224),
    ("comercios_obelisco.png", 1120, 224),
    ("correos_obelisco.png", 1376, 224),
    ("ministerio_obelisco.png", 1792, 224),
]
for name, cx, by in facades:
    p = os.path.join(CITY_PROPS, name)
    if os.path.exists(p):
        prop_img = Image.open(p).convert("RGBA")
        x = cx - prop_img.width // 2
        y = by - prop_img.height
        img.paste(prop_img, (x, y), prop_img)

# 3. Monumento del Obelisco y paseo central
mon_p = os.path.join(CITY_PROPS, "monumento_obelisco.png")
if os.path.exists(mon_p):
    mon = Image.open(mon_p).convert("RGBA")
    img.paste(mon, (1792 - mon.width // 2, 496 - mon.height), mon)

# 4. Mobiliario del paseo central
paseo_props = [
    ("jardinera_flores.png", 1712, 488),
    ("jardinera_flores.png", 1872, 488),
    ("banca.png", 368, 488),
    ("banca.png", 688, 488),
    ("banca.png", 1328, 488),
    ("arbusto_paseo_obelisco.png", 288, 488),
    ("arbusto_paseo_obelisco.png", 784, 488),
    ("arbusto_paseo_obelisco.png", 928, 488),
    ("arbusto_paseo_obelisco.png", 1056, 488),
    ("farol.png", 176, 412),
    ("farol.png", 864, 412),
    ("farol.png", 1312, 412),
    ("farol.png", 1824, 412),
]
for name, cx, by in paseo_props:
    p = os.path.join(CITY_PROPS, name)
    if os.path.exists(p):
        prop_img = Image.open(p).convert("RGBA")
        x = cx - prop_img.width // 2
        y = by - prop_img.height
        img.paste(prop_img, (x, y), prop_img)

# 5. Mobiliario de la Acera Sur (filas 20..23, Y=640..768)
sur_props = [
    ("farol.png", 140, 656),
    ("farol.png", 500, 656),
    ("farol.png", 880, 656),
    ("farol.png", 1240, 656),
    ("farol.png", 1600, 656),
    ("banca.png", 580, 692),
    ("banca.png", 960, 692),
    ("banca.png", 1360, 692),
    ("puesto_periodicos.png", 760, 668),
    ("telefono.png", 1040, 664),
    ("jardinera_flores.png", 820, 692),
    ("jardinera_flores.png", 1520, 692),
    ("arbol_sucre.png", 200, 704),
    ("arbol_sucre.png", 736, 704),
    ("arbol_sucre.png", 1456, 704),
    ("arbol_sucre.png", 1856, 704),
    ("senal_parada.png", 500, 656),
    ("carrito_helados.png", 1100, 676),
]
for name, cx, by in sur_props:
    p = os.path.join(CITY_PROPS, name)
    if os.path.exists(p):
        prop_img = Image.open(p).convert("RGBA")
        if name in ["carrito_helados.png", "carrito_empanadas.png"]:
            prop_img = prop_img.crop((0, 0, prop_img.width // 2, prop_img.height))
        x = cx - prop_img.width // 2
        y = by - prop_img.height
        img.paste(prop_img, (x, y), prop_img)

# 6. Minibús 131 de Don Torrico en la bahía de la calzada inferior, MIRANDO A LA DERECHA (v2/minibus_131.png)
bus_p = os.path.join(VEH_DIR, "minibus_131.png")
if os.path.exists(bus_p):
    bus_img = Image.open(bus_p).convert("RGBA")
    bus_half = bus_img.crop((0, 0, bus_img.width // 2, bus_img.height))
    bx = 340 - bus_half.width // 2
    by = 626 - bus_half.height
    img.paste(bus_half, (bx, by), bus_half)

# Tráfico en la calzada inferior pasando junto a la 131 hacia la derecha
traffic_lower = [
    ("pumakatari.png", 750, 540),
    ("taxi_radio.png", 1200, 540),
    ("micro_azul.png", 1600, 540),
    ("auto_rojo.png", 950, 576),
    ("minibus_celeste.png", 1400, 576),
]
for name, vx, vy in traffic_lower:
    vp = os.path.join(VEH_DIR, name)
    if os.path.exists(vp):
        vi = Image.open(vp).convert("RGBA")
        if vi.width > 120 and "pumakatari" not in name and "micro" not in name:
            vi = vi.crop((0, 0, vi.width // 2, vi.height))
        elif "pumakatari" in name:
            vi = vi.crop((0, 0, vi.width // 2, vi.height))
        elif "micro" in name:
            vi = vi.crop((0, 0, vi.width // 2, vi.height))
        img.paste(vi, (vx - vi.width // 2, vy - vi.height), vi)

# 7. Don Torrico en la puerta, Samuel y pasajeros en la acera sur
torrico_p = os.path.join(CHAR_DIR, "torrico_32x48.png")
if os.path.exists(torrico_p):
    t_sheet = Image.open(torrico_p).convert("RGBA")
    t_down = t_sheet.crop((0, 0, 32, 48))
    img.paste(t_down, (276 - 16, 652 - 44), t_down)

sam_p = os.path.join(CHAR_DIR, "samuel_villca_32x48.png")
if os.path.exists(sam_p):
    s_sheet = Image.open(sam_p).convert("RGBA")
    s_face_right = s_sheet.crop((0, 96, 32, 144))
    img.paste(s_face_right, (331 - 16, 656 - 44), s_face_right)

# Pasajeros esperando
pas_p = os.path.join(CHAR_DIR, "pasajero_32x48.png")
if os.path.exists(pas_p):
    p_sheet = Image.open(pas_p).convert("RGBA")
    p_down = p_sheet.crop((0, 0, 32, 48))
    for px, py in [(220, 656), (382, 664), (430, 656)]:
        img.paste(p_down, (px - 16, py - 44), p_down)

# Policía de tránsito vigilando
pol_p = os.path.join(CHAR_DIR, "policia_transito_32x48.png")
if os.path.exists(pol_p):
    pol_sheet = Image.open(pol_p).convert("RGBA")
    pol_down = pol_sheet.crop((0, 0, 32, 48))
    img.paste(pol_down, (520 - 16, 656 - 44), pol_down)

# Guardar previews
art_dir = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524"
full_ob_path = os.path.join(art_dir, "preview_obelisco_full.png")
img.save(full_ob_path)
print("Saved full obelisco preview to:", full_ob_path)

# Detalle de la parada de la 131 en la calzada inferior y acera sur (x=100..750, y=500..740) escalado 2x
detail_parada = img.crop((100, 500, 750, 740))
detail_parada_2x = detail_parada.resize((detail_parada.width * 2, detail_parada.height * 2), Image.NEAREST)
parada_path = os.path.join(art_dir, "preview_obelisco_parada_131.png")
detail_parada_2x.save(parada_path)
print("Saved parada 131 detail to:", parada_path)
