"""Renders visual verification images for El Prado v3 fixes:
1. Bloque 3: Valdivia -> Bits & Ice (160 px) -> Burger Queen (160 px), NO Banco BISA.
2. Bloque 4: Hotel Plaza with integrated Pizza Cono Puerquito & seller -> Basilica Maria Auxiliadora.
3. Acera Sur: Clean wide republican promenade with stone balustrade, NO inverted buildings.
4. Trafico Real: High minibus density (>50%), varied vehicles, perfectly confined within asphalt lanes.
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BRAIN = "C:/Users/HALAN/.gemini/antigravity/brain/ac9152fe-dd72-45bd-ad8e-ea506b0ecfdd"
TILES_PRADO = os.path.join(ROOT, "assets/sprites/environments/tiles_prado.png")
PROPS_CITY = os.path.join(ROOT, "assets/sprites/props/city")
CHARS = os.path.join(ROOT, "assets/sprites/characters")
VEHICLES_DIR = os.path.join(ROOT, "assets/sprites/vehicles/v2")


def build_background_canvas(start_x, width_px=960, height_px=960):
    tiles = Image.open(TILES_PRADO).convert("RGBA")
    canvas = Image.new("RGBA", (width_px, height_px), (30, 32, 40, 255))
    tw, th = 32, 32

    # Tile mapping:
    # 0..8: North sidewalk (Y=0..288)
    # 9..12: North road (Y=288..416)
    # 13: North curb (Y=416..448)
    # 14..18: Paseo Central (Y=448..608)
    # 19: South curb (Y=608..640)
    # 20..23: South road (Y=640..768)
    # 24..29: South sidewalk (Y=768..960)

    # Coordenadas exactas en tiles_prado.png:
    # (0, 0): Paseo granito/rosado v0
    # (1, 0): Paseo granito/rosado v1
    # (2, 0): Baldosa acera normal
    # (3, 0): Baldosa acera desgastada
    # (5, 0): Asfalto puro denso
    # (0, 1): Cordon Norte (con sombra hacia abajo)
    # (1, 1): Cordon Sur (con sombra hacia arriba/abajo)

    tile_vereda_n = tiles.crop((64, 0, 96, 32))      # (2, 0)
    tile_asfalto = tiles.crop((160, 0, 192, 32))     # (5, 0)
    tile_cordon_n = tiles.crop((0, 32, 32, 64))      # (0, 1)
    tile_paseo_v0 = tiles.crop((0, 0, 32, 32))       # (0, 0)
    tile_paseo_v1 = tiles.crop((32, 0, 64, 32))      # (1, 0)
    tile_cordon_s = tiles.crop((32, 32, 64, 64))     # (1, 1)
    tile_vereda_s = tiles.crop((64, 0, 96, 32))      # (2, 0)

    for cy in range(30):
        y_px = cy * 32
        for cx in range(width_px // 32):
            x_px = cx * 32
            if cy < 9:
                canvas.paste(tile_vereda_n, (x_px, y_px))
            elif 9 <= cy <= 12:
                canvas.paste(tile_asfalto, (x_px, y_px))
            elif cy == 13:
                canvas.paste(tile_cordon_s, (x_px, y_px))
            elif 14 <= cy <= 18:
                p_tile = tile_paseo_v0 if (cx + cy) % 2 == 0 else tile_paseo_v1
                canvas.paste(p_tile, (x_px, y_px))
            elif cy == 19:
                canvas.paste(tile_cordon_n, (x_px, y_px))
            elif 20 <= cy <= 23:
                canvas.paste(tile_asfalto, (x_px, y_px))
            else:
                canvas.paste(tile_vereda_s, (x_px, y_px))

    # Pintar lineas viales
    draw = ImageDraw.Draw(canvas)
    # Calzada norte lineas punteadas: Y=334, Y=370
    for ly in (334, 370):
        for lx in range(0, width_px, 32):
            draw.line([(lx, ly), (lx + 16, ly)], fill=(240, 240, 245, 200), width=2)
    # Calzada sur lineas punteadas: Y=686, Y=722
    for ly in (686, 722):
        for lx in range(0, width_px, 32):
            draw.line([(lx, ly), (lx + 16, ly)], fill=(240, 240, 245, 200), width=2)

    return canvas


def render_bloque3_validation():
    # Width 960 px covers X=1760..2720 (Tienda Julia, Valdivia, Bits & Ice, Burger Queen)
    canvas = build_background_canvas(1760, 960, 960)

    # Fachadas norte:
    # Tienda Julia (144 px) en x=40
    julia_facade = Image.open(os.path.join(PROPS_CITY, "tienda_julia_facade.png")).convert("RGBA")
    canvas.paste(julia_facade, (30, 210 - julia_facade.height), julia_facade)

    # Valdivia (208 px) en x=174
    valdivia = Image.open(os.path.join(PROPS_CITY, "edif_valdivia_208.png")).convert("RGBA")
    canvas.paste(valdivia, (174, 210 - valdivia.height), valdivia)

    # Bits & Ice 160 px en x=382
    bits_ice = Image.open(os.path.join(PROPS_CITY, "heladeria_bits_and_ice_160.png")).convert("RGBA")
    canvas.paste(bits_ice, (382, 210 - bits_ice.height), bits_ice)

    # Burger Queen 160 px en x=542
    bq = Image.open(os.path.join(PROPS_CITY, "fastfood_burger_queen_160.png")).convert("RGBA")
    canvas.paste(bq, (542, 210 - bq.height), bq)

    # Calle Bueno (bocacalle) en x=702
    bocacalle = Image.open(os.path.join(PROPS_CITY, "bocacalle_bueno.png")).convert("RGBA")
    canvas.paste(bocacalle, (702, 210 - bocacalle.height), bocacalle)

    # Hotel Plaza al lado derecho en x=830
    hotel = Image.open(os.path.join(PROPS_CITY, "hotel_plaza.png")).convert("RGBA")
    canvas.paste(hotel, (830, 210 - hotel.height), hotel)

    # Personajes acera norte
    sam_sheet = Image.open(os.path.join(CHARS, "samuel_villca_32x48.png")).convert("RGBA")
    sam = sam_sheet.crop((0, 0, 32, 48))
    canvas.paste(sam, (440, 225), sam)

    escolta_sheet = Image.open(os.path.join(CHARS, "escolta_32x48.png")).convert("RGBA")
    escolta = escolta_sheet.crop((0, 0, 32, 48))
    canvas.paste(escolta, (260, 225), escolta)

    # Trafico variado con minibuses en calzada norte (Y=316, 352, 388, van a la izquierda)
    mb_celeste = Image.open(os.path.join(VEHICLES_DIR, "minibus_celeste_izq.png")).convert("RGBA")
    mb_verde = Image.open(os.path.join(VEHICLES_DIR, "minibus_verde_izq.png")).convert("RGBA")
    mb_rojo = Image.open(os.path.join(VEHICLES_DIR, "minibus_rojo_izq.png")).convert("RGBA")
    auto_gris = Image.open(os.path.join(VEHICLES_DIR, "auto_gris_izq.png")).convert("RGBA")
    taxi_izq = Image.open(os.path.join(VEHICLES_DIR, "taxi_blanco_izq.png")).convert("RGBA")

    canvas.paste(mb_celeste, (100, 300), mb_celeste)
    canvas.paste(auto_gris, (340, 335), auto_gris)
    canvas.paste(mb_verde, (580, 300), mb_verde)
    canvas.paste(mb_rojo, (200, 370), mb_rojo)
    canvas.paste(taxi_izq, (760, 335), taxi_izq)

    # Paseo central con jardineras, faroles, arboles
    arbol = Image.open(os.path.join(PROPS_CITY, "arbol_prado_frondoso.png")).convert("RGBA")
    jardin = Image.open(os.path.join(PROPS_CITY, "jardinera_alameda_rejas.png")).convert("RGBA")
    banca = Image.open(os.path.join(PROPS_CITY, "banca_alameda.png")).convert("RGBA")
    farol = Image.open(os.path.join(PROPS_CITY, "farol_prado_5globos.png")).convert("RGBA")

    for jx in (120, 420, 720):
        canvas.paste(jardin, (jx, 455), jardin)
    for bx in (260, 560):
        canvas.paste(banca, (bx, 530), banca)
    for ax in (200, 680):
        canvas.paste(arbol, (ax, 435), arbol)
    for fx in (100, 380, 660):
        canvas.paste(farol, (fx, 435), farol)

    # Calzada sur (Y=668, 704, 740, van a la derecha)
    mb_131 = Image.open(os.path.join(VEHICLES_DIR, "minibus_131.png")).convert("RGBA")
    vagoneta = Image.open(os.path.join(VEHICLES_DIR, "vagoneta_plata.png")).convert("RGBA")
    micro_azul = Image.open(os.path.join(VEHICLES_DIR, "micro_azul.png")).convert("RGBA")
    auto_rojo = Image.open(os.path.join(VEHICLES_DIR, "auto_rojo.png")).convert("RGBA")

    canvas.paste(micro_azul, (80, 650), micro_azul)
    canvas.paste(mb_131, (420, 685), mb_131)
    canvas.paste(vagoneta, (680, 720), vagoneta)
    canvas.paste(auto_rojo, (200, 720), auto_rojo)

    # Acera sur despejada con balaustradas republicanas en Y=912
    bal = Image.open(os.path.join(PROPS_CITY, "balaustrada_sur.png")).convert("RGBA")
    for bx in range(0, 960, 128):
        canvas.paste(bal, (bx, 912), bal)

    # Personajes y props en Acera Sur
    anticuchera = Image.open(os.path.join(CHARS, "anticuchera_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(anticuchera, (320, 840), anticuchera)

    out_path = os.path.join(BRAIN, "v3_bloque3_bits_burgerqueen.png")
    canvas.save(out_path)
    canvas.resize((960 * 2, 960 * 2), Image.NEAREST).save(os.path.join(BRAIN, "v3_bloque3_bits_burgerqueen_x2.png"))
    print("Saved Bloque 3 preview to:", out_path)


def render_bloque4_hotel_plaza():
    # Width 960 px covers Hotel Plaza + Maria Auxiliadora (X=2400..3200)
    canvas = build_background_canvas(2400, 960, 960)

    # Hotel Plaza (288 px) en x=80
    hotel = Image.open(os.path.join(PROPS_CITY, "hotel_plaza.png")).convert("RGBA")
    canvas.paste(hotel, (80, 210 - hotel.height), hotel)

    # Vendedor NPC en la ventana de Pizza Cono (x=80 + 172 = 252, Y=178)
    pizzero = Image.open(os.path.join(CHARS, "oficinista_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(pizzero, (252, 168), pizzero)

    # Basilica Maria Auxiliadora (240 px) en x=380
    maria = Image.open(os.path.join(PROPS_CITY, "basilica_maria_aux.png")).convert("RGBA")
    canvas.paste(maria, (380, 210 - maria.height), maria)

    # Personajes acera norte
    sam_sheet = Image.open(os.path.join(CHARS, "samuel_villca_32x48.png")).convert("RGBA")
    sam = sam_sheet.crop((0, 0, 32, 48))
    canvas.paste(sam, (252, 225), sam)

    # Trafico calzada norte
    mb_131_izq = Image.open(os.path.join(VEHICLES_DIR, "minibus_131_izq.png")).convert("RGBA")
    mb_verde_izq = Image.open(os.path.join(VEHICLES_DIR, "minibus_verde_izq.png")).convert("RGBA")
    puma_izq = Image.open(os.path.join(VEHICLES_DIR, "pumakatari_izq.png")).convert("RGBA")
    canvas.paste(mb_131_izq, (140, 300), mb_131_izq)
    canvas.paste(puma_izq, (450, 335), puma_izq)
    canvas.paste(mb_verde_izq, (720, 370), mb_verde_izq)

    # Paseo central con faroles, arboles, bancas y palomas
    arbol = Image.open(os.path.join(PROPS_CITY, "arbol_prado_frondoso.png")).convert("RGBA")
    jardin = Image.open(os.path.join(PROPS_CITY, "jardinera_alameda_rejas.png")).convert("RGBA")
    banca = Image.open(os.path.join(PROPS_CITY, "banca_alameda.png")).convert("RGBA")
    for jx in (140, 480):
        canvas.paste(jardin, (jx, 455), jardin)
    for bx in (280, 620):
        canvas.paste(banca, (bx, 530), banca)
    for ax in (380, 760):
        canvas.paste(arbol, (ax, 435), arbol)

    # Calzada sur
    mb_celeste = Image.open(os.path.join(VEHICLES_DIR, "minibus_celeste.png")).convert("RGBA")
    mb_rojo = Image.open(os.path.join(VEHICLES_DIR, "minibus_rojo.png")).convert("RGBA")
    taxi_radio = Image.open(os.path.join(VEHICLES_DIR, "taxi_radio.png")).convert("RGBA")
    canvas.paste(mb_celeste, (100, 650), mb_celeste)
    canvas.paste(taxi_radio, (400, 685), taxi_radio)
    canvas.paste(mb_rojo, (680, 720), mb_rojo)

    # Acera sur balaustrada
    bal = Image.open(os.path.join(PROPS_CITY, "balaustrada_sur.png")).convert("RGBA")
    for bx in range(0, 960, 128):
        canvas.paste(bal, (bx, 912), bal)

    out_path = os.path.join(BRAIN, "v3_bloque4_hotel_plaza.png")
    canvas.save(out_path)
    canvas.resize((960 * 2, 960 * 2), Image.NEAREST).save(os.path.join(BRAIN, "v3_bloque4_hotel_plaza_x2.png"))
    print("Saved Bloque 4 preview to:", out_path)


if __name__ == "__main__":
    render_bloque3_validation()
    render_bloque4_hotel_plaza()
