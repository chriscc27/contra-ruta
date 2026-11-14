"""Build authentic San Francisco expansion assets matching user requirements and real photos:
1. calle_sagarnaga_bocacalle_real.png (160x224):
   - Cobblestone street continuing uphill towards the top (no house blocking, no black text sign).
   - Perspective sidewall on the left giving 3D architectural depth to Galeria La Republica (stone quoins, carved balcony, lantern).
   - Perspective stone wall on the right (San Francisco atrium/basilica side).
   - Distant uphill colonial casonas with clay tile roofs receding up the hill under Andean blue sky.
2. puesto_ambulante_sagarnaga.png (32x56):
   - Authentic wooden artisan stall with aguayo canopy, shelves of zampoñas, miniature charango, alpaca chullos, and woven blanket.
3. manta_artesanias.png (32x48):
   - Authentic woven Andean aguayo with intricate geometric pallay patterns, exhibiting ceramic Toritos de Pucara, textiles, and handicrafts.
4. edificio_vidrio_san_francisco.png (208x240):
   - 4-story modernist building with tinted teal/emerald glass curtain wall (Muro cortina de vidrio as in user photo 4).
   - Aluminium grid mullions, reflective glass glints, rooftop terrace with flagpole (La Paz flag).
5. edificios_comerciales_perez.png (220x240):
   - Commercial multi-story building connecting glass building to Mercado Lanza.
   - Ground floor shops and cafe with awnings, brick upper floors, and rooftop steel advertising billboard.
"""
import os
import sys
import math
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_city_props import (
    new, rect, frame, bevel, outline, rgb, ramp, hline, vline,
    wheel, sign, text, text_size, ground_shadow,
    METAL, IRON, WOOD, WOOD_DARK, STONE, WHITE_PAINT,
    RED, BLUE, GREEN, YELLOW, GLASS, OUT
)

DEST = "assets/sprites/props/city/"

PALLAY_RED = rgb("b82820")
PALLAY_GOLD = rgb("e09c24")
PALLAY_GOLD_HL = rgb("fcd45c")
PALLAY_TEAL = rgb("207870")
PALLAY_TEAL_HL = rgb("38aba0")
PALLAY_INDIGO = rgb("1c2854")
TILE_ROOF = ramp("c0502c", "9e3c1e", "742810", "481608")
OCHRE = ramp("dfaa5c", "bf883c", "8e6024", "5c3c14")
BRICK = ramp("a84838", "883428", "64241c", "401410")
GLASS_TEAL = ramp("6ca8a4", "467e7c", "2e5c5a", "183c3c")
GLASS_REFLECTION = (210, 245, 245, 255)
ALUMINIUM = ramp("d8dee4", "b4bcc4", "88929c", "58626c")

def px(img, x, y, c):
    img.putpixel((x, y), c)

def put_px(img, x, y, c):
    img.putpixel((x, y), c)

# ==============================================================================
# 1. BOCACALLE CALLE SAGÁRNAGA (160 x 368)
# ==============================================================================
def build_bocacalle_sagarnaga():
    """Bocacalle / intersección abierta hacia Calle Sagárnaga (160x368):
    - Calzada empedrada colonial continua que sube sin interrupción hasta el borde superior (y=0..h-1).
    - Textura de adoquines uniforme con la paleta de piedra natural del juego.
    - Acera izquierda puramente de losas grises (stone_tile de tiles_base) con bordillo de piedra.
    - Acera y basamento de piedra de San Francisco a la derecha.
    - Sin casitas intermedias ni muros amarillos invasivos.
    """
    w, h = 160, 368
    img = new(w, h)
    tiles = Image.open("assets/sprites/environments/tiles_base.png").convert("RGBA")
    stone_tile = tiles.crop((96, 0, 128, 32))
    stone_alt = tiles.crop((128, 0, 160, 32))

    # A. Acera izquierda (x=0..27) - Losas de piedra gris del juego
    for ty in range(0, h, 32):
        t = stone_alt if (ty // 32) % 2 == 1 else stone_tile
        img.paste(t.crop((0, 0, 28, min(32, h - ty))), (0, ty))

    # Bordillo izquierdo (x=28..31)
    C_MORTAR = rgb("44403e")
    for y in range(h):
        img.putpixel((28, y), rgb("b2a49a"))
        img.putpixel((29, y), rgb("867876"))
        img.putpixel((30, y), rgb("584c4e"))
        img.putpixel((31, y), C_MORTAR)

    # Bordillo derecho (x=134..137)
    for y in range(h):
        img.putpixel((134, y), C_MORTAR)
        img.putpixel((135, y), rgb("584c4e"))
        img.putpixel((136, y), rgb("867876"))
        img.putpixel((137, y), rgb("b2a49a"))

    # Basamento de piedra de San Francisco a la derecha (x=138..159)
    for ty in range(0, h, 32):
        t = stone_tile if (ty // 32) % 2 == 1 else stone_alt
        img.paste(t.crop((0, 0, 22, min(32, h - ty))), (138, ty))
    for y in range(h):
        img.putpixel((138, y), rgb("584c4e"))

    # B. Calzada empedrada colonial uniforme (x=32..133)
    C_BASE = rgb("867876")
    C_WARM = rgb("8e827e")
    C_COOL = rgb("7c7270")
    C_HL = rgb("a69a94")
    C_SHADOW = rgb("625856")

    row_h = 4
    for y in range(h):
        row_idx = y // row_h
        row_y = y % row_h
        offset_x = (row_idx * 5) % 8
        is_seam_y = (row_y == 0)
        for x in range(32, 134):
            if is_seam_y:
                img.putpixel((x, y), C_MORTAR)
                continue
            is_seam_x = ((x + offset_x) % 8 == 0)
            if is_seam_x:
                img.putpixel((x, y), C_MORTAR)
            elif row_y == 1:
                c = C_HL if (x + y) % 3 != 0 else C_BASE
                img.putpixel((x, y), c)
            elif row_y == row_h - 1 or (x + offset_x) % 8 == 7:
                img.putpixel((x, y), C_SHADOW)
            else:
                c = C_BASE if (x * 7 + y * 13) % 4 != 0 else C_WARM
                img.putpixel((x, y), c)

    return img


# ==============================================================================
# 2. PUESTO AMBULANTE ARTESANÍAS SAGÁRNAGA (32 x 56)
# ==============================================================================
def build_puesto_ambulante_sagarnaga():
    """Puesto de madera con artesanías andinas auténticas (chullos, zampoñas, aguayos)."""
    w, h = 32, 56
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Toldo superior de aguayo andino (y=0..12)
    for y in range(0, 12):
        c = PALLAY_RED if y % 3 != 0 else PALLAY_GOLD
        hline(img, 2, w - 3, y, c)
    frame(img, 1, 0, w - 2, 12, OUT)
    hline(img, 2, w - 3, 3, PALLAY_GOLD_HL)
    hline(img, 2, w - 3, 7, PALLAY_TEAL_HL)

    # Postes de madera
    vline(img, 2, 12, h - 1, WOOD.base)
    vline(img, w - 3, 12, h - 1, WOOD.base)

    # 2. Estantería superior (y=13..32): Chullos de lana de alpaca y zampoñas
    rect(img, 4, 13, w - 5, 32, WOOD_DARK.base)
    # Fila de chullos multicolores con orejeras
    for cx, c_main, c_trim in [(6, PALLAY_RED, PALLAY_GOLD_HL), (14, PALLAY_TEAL, PALLAY_GOLD_HL), (22, PALLAY_GOLD, PALLAY_RED)]:
        draw.polygon([(cx, 20), (cx + 3, 15), (cx + 6, 20)], fill=c_main)
        put_px(img, cx + 3, 14, c_trim) # pompón
        hline(img, cx, cx + 6, 20, c_trim)
        vline(img, cx + 1, 21, 23, c_main) # orejera izq
        vline(img, cx + 5, 21, 23, c_main) # orejera der

    # Fila de zampoñas de caña (y=24..31)
    for zx in (7, 10, 13, 18, 21, 24):
        vline(img, zx, 24, 28 + (zx % 4), ramp("e4bc6e", "bc8e44", "8a6226", "4a3212").base)

    # 3. Mostrador inferior cubierto con aguayo tradicional (y=32..h-1)
    rect(img, 3, 32, w - 4, h - 3, PALLAY_RED)
    frame(img, 2, 31, w - 3, h - 2, OUT)
    hline(img, 3, w - 4, 36, PALLAY_GOLD_HL)
    hline(img, 3, w - 4, 40, PALLAY_TEAL_HL)
    hline(img, 3, w - 4, 46, PALLAY_GOLD)
    hline(img, 3, w - 4, 50, PALLAY_INDIGO)

    # Charanguito de madera colgado al frente
    draw.ellipse([(12, 38), (19, 47)], fill=WOOD.base, outline=OUT)
    vline(img, 15, 34, 46, WOOD_DARK.hl)
    put_px(img, 15, 42, rgb("1a1816")) # boca de resonancia

    # Flecos dorados
    for fx in range(4, w - 4, 3):
        vline(img, fx, h - 2, h - 1, PALLAY_GOLD_HL)

    return outline(img)


# ==============================================================================
# 3. MANTA DE ARTESANÍAS EN EL SUELO (32 x 48)
# ==============================================================================
def build_manta_artesanias():
    """Aguayo ceremonial extendido en el suelo con artesanías andinas auténticas."""
    w, h = 32, 48
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # Base de aguayo extendido (y=2..h-3)
    for y in range(2, h - 2):
        c = PALLAY_INDIGO if y in (10, 11, 24, 25, 38, 39) else PALLAY_RED
        if y in (12, 26, 40): c = PALLAY_GOLD_HL
        elif y in (14, 28, 42): c = PALLAY_TEAL_HL
        hline(img, 3, w - 4, y, c)

    frame(img, 2, 1, w - 3, h - 2, OUT)
    # Flecos laterales
    for fy in range(3, h - 3, 4):
        put_px(img, 1, fy, PALLAY_GOLD_HL)
        put_px(img, w - 2, fy, PALLAY_GOLD_HL)

    # 1. Torito de Pucará cerámico tradicional (x=6..14, y=6..18)
    rect(img, 7, 10, 13, 16, rgb("b82c24"))
    draw.polygon([(7, 10), (10, 6), (13, 10)], fill=rgb("b82c24"))
    put_px(img, 8, 7, PALLAY_GOLD_HL)  # cuerno izq
    put_px(img, 12, 7, PALLAY_GOLD_HL) # cuerno der
    hline(img, 8, 12, 13, PALLAY_GOLD_HL)
    hline(img, 9, 11, 15, PALLAY_TEAL_HL)

    # 2. Faja andina tejida ceremonial (x=18..27, y=5..18) - Reemplaza la llama con tejido realista
    for fy in range(6, 18):
        c = PALLAY_TEAL if fy % 4 == 0 else (PALLAY_GOLD_HL if fy % 4 == 2 else PALLAY_RED)
        hline(img, 19, 26, fy, c)
    frame(img, 18, 5, 27, 18, OUT)
    # Flecos dorados
    for fx in range(19, 27, 2):
        put_px(img, fx, 19, PALLAY_GOLD_HL)

    # 3. Zampoña artesanal en miniatura (x=7..15, y=24..34)
    for zx in range(8, 14):
        vline(img, zx, 24, 27 + (zx - 8), ramp("e0b464", "b8883c", "865a22", "4c3010").base)
    hline(img, 7, 14, 27, PALLAY_RED) # cinta

    # 4. Vasija de barro paceña (x=18..26, y=24..34)
    draw.ellipse([(18, 26), (26, 33)], fill=rgb("b05834"), outline=OUT)
    hline(img, 20, 24, 25, rgb("b05834"))
    hline(img, 20, 24, 29, PALLAY_GOLD_HL) # greca decorativa

    # 5. Bolsitas de hojas de coca y amuletos (x=8..24, y=37..44)
    rect(img, 8, 38, 14, 43, PALLAY_TEAL)
    frame(img, 7, 37, 15, 44, OUT)
    rect(img, 17, 38, 23, 43, PALLAY_GOLD)
    frame(img, 16, 37, 24, 44, OUT)

    return outline(img)


# ==============================================================================
# 4. EDIFICIO MURO CORTINA DE VIDRIO "CASA DE RETIRO" (208 x 240)
# ==============================================================================
def build_edificio_vidrio_san_francisco():
    """Edificio moderno de 4 pisos con frontis de vidrio verde azulado reflectante (User Photo 4)."""
    w, h = 208, 240
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Estructura de hormigón y pretil superior blanco (y=20..h-1)
    rect(img, 4, 24, w - 5, h - 1, WHITE_PAINT.shadow)
    frame(img, 3, 23, w - 4, h - 1, OUT)

    # Terraza superior y baranda / mástil de bandera (y=0..24)
    # Mástil central (x=104, y=0..24)
    vline(img, 104, 2, 24, ALUMINIUM.hl)
    # Bandera paceña roja y verde (y=3..15, x=105..128)
    for by in range(3, 10):
        hline(img, 105, 126, by, (200, 35, 30, 255)) # Rojo
    for by in range(10, 16):
        hline(img, 105, 126, by, (35, 140, 60, 255))  # Verde
    put_px(img, 104, 1, ALUMINIUM.hl)

    # Letrero sobre friso superior blanco: CASA DE RETIRO SAN FRANCISCO
    rect(img, 10, 26, w - 11, 38, WHITE_PAINT.hl)
    frame(img, 9, 25, w - 10, 39, OUT)
    sign(img, 24, 28, w - 48, 10, "CASA DE RETIRO", ramp("3a444a", "263036", "1a2228", "0e1418"), rgb("ffffff"))

    # 2. Fachada de Muro Cortina de Vidrio (y=40..200, x=8..w-9)
    # Marco exterior de aluminio
    rect(img, 8, 40, w - 9, 200, ALUMINIUM.shadow)
    frame(img, 7, 39, w - 8, 201, OUT)

    # Grilla de paneles de vidrio verde azulado (4 pisos x 10 columnas)
    cols = 10
    rows = 4
    col_w = (w - 20) / cols
    row_h = (160 - 4) / rows

    for r in range(rows):
        y1 = int(42 + r * row_h)
        y2 = int(42 + (r + 1) * row_h - 2)
        for c in range(cols):
            x1 = int(10 + c * col_w)
            x2 = int(10 + (c + 1) * col_w - 2)

            # Vidrio verde azulado reflectante
            for py in range(y1, y2 + 1):
                factor = (py - y1) / float(y2 - y1)
                # Gradiente con reflejo de cielo y edificios
                if factor < 0.35:
                    col = GLASS_TEAL.hl
                elif factor < 0.7:
                    col = GLASS_TEAL.base
                else:
                    col = GLASS_TEAL.shadow
                hline(img, x1, x2, py, col)

            # Reflejo diagonal de luz solar andina (glint)
            for diag in range(0, (x2 - x1) + (y2 - y1)):
                gx = x1 + diag // 2
                gy = y1 + diag // 3
                if x1 <= gx <= x2 and y1 <= gy <= y2:
                    if (gx + gy) % 7 == 0:
                        img.putpixel((gx, gy), GLASS_REFLECTION)

            # Marco de aluminio de cada ventana
            frame(img, x1 - 1, y1 - 1, x2 + 1, y2 + 1, ALUMINIUM.base)

    # 3. Planta baja comercial con puertas de vidrio y escalinata (y=202..h-1)
    rect(img, 8, 202, w - 9, h - 8, (215, 218, 222, 255))
    # Puertas dobles de vidrio
    for dx in (40, 110):
        rect(img, dx, 206, dx + 44, h - 8, (60, 95, 105, 255))
        frame(img, dx - 1, 205, dx + 45, h - 7, ALUMINIUM.hl)
        vline(img, dx + 22, 206, h - 8, ALUMINIUM.hl)
        # Tiradores
        vline(img, dx + 20, 218, 226, ALUMINIUM.hl)
        vline(img, dx + 24, 218, 226, ALUMINIUM.hl)

    # Escalinatas de granito al pie
    for sy in range(h - 7, h):
        hline(img, 4, w - 5, sy, STONE.base if sy % 2 == 0 else STONE.hl)

    return img


# ==============================================================================
# 5. EDIFICIOS COMERCIALES DE PÉREZ VELASCO (220 x 240)
# ==============================================================================
def build_edificios_comerciales_perez():
    """Edificios comerciales paceños que conectan con Mercado Lanza (User Photo 4):
    - Edificio ocre y ladrillo de 4 pisos con tiendas a la calle.
    - Gran valla publicitaria en la azotea con marco de acero reticulado (Paceña / Tigo).
    - Negocios y cafetería con toldo rojo y amarillo a la calle.
    """
    w, h = 220, 240
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Gran valla publicitaria en la azotea sobre estructura de acero (y=0..46)
    # Estructura reticulada de acero
    for lx in (24, 70, 120, 170):
        vline(img, lx, 14, 46, IRON.hl)
    draw.line([(24, 46), (70, 14)], fill=IRON.base)
    draw.line([(70, 14), (120, 46)], fill=IRON.base)
    draw.line([(120, 46), (170, 14)], fill=IRON.base)

    # Panel publicitario panorámico paceño (x=18..198, y=4..38)
    rect(img, 20, 6, 196, 36, (22, 54, 110, 255)) # Azul Paceña/Tigo
    frame(img, 19, 5, 197, 37, OUT)
    hline(img, 20, 196, 6, ALUMINIUM.hl)
    sign(img, 30, 10, 156, 14, "CERVEZA PACENA", RED, rgb("ffffff"))
    sign(img, 45, 25, 126, 9, "TRADICION DESDE 1886", ramp("e09c24", "bc7a14", "885208", "4e2c04"), rgb("ffffff"))

    # 2. Fachada de 3 pisos: ladrillo paceño y molduras de hormigón (y=46..200)
    # Cuerpo del edificio
    rect(img, 4, 46, w - 5, 200, BRICK.base)
    frame(img, 3, 45, w - 4, 201, OUT)

    # Cornisas horizontales de hormigón blanco
    rect(img, 2, 46, w - 3, 52, WHITE_PAINT.hl)
    frame(img, 1, 45, w - 2, 53, OUT)
    rect(img, 3, 100, w - 4, 104, WHITE_PAINT.base)
    rect(img, 3, 150, w - 4, 154, WHITE_PAINT.base)

    # Ventanas del 3er piso (y=60..94) y 2do piso (y=110..144)
    for wy in (60, 110):
        for wx in (18, 64, 110, 156):
            rect(img, wx, wy, wx + 32, wy + 32, GLASS.base)
            frame(img, wx - 1, wy - 1, wx + 33, wy + 33, OUT)
            # Cortinas interiores cálidas
            rect(img, wx, wy, wx + 6, wy + 26, (230, 220, 190, 255))
            rect(img, wx + 26, wy, wx + 32, wy + 26, (230, 220, 190, 255))
            # Cruceta blanca
            vline(img, wx + 16, wy, wy + 32, WHITE_PAINT.hl)
            hline(img, wx, wx + 32, wy + 16, WHITE_PAINT.hl)
            # Alféizar de piedra
            rect(img, wx - 2, wy + 33, wx + 34, wy + 35, WHITE_PAINT.hl)

    # 3. Planta baja: Comercios, cafetería y farmacia a la calle (y=155..h-1)
    rect(img, 4, 155, w - 5, h - 1, (225, 220, 210, 255))
    frame(img, 3, 154, w - 4, h - 1, OUT)

    # Negocio 1: Cafetería / Salteñería con toldo a rayas amarillo y rojo (x=10..106)
    sign(img, 14, 158, 88, 11, "CAFE SAN FRANCISCO", ramp("88241c", "681812", "4c100c", "300806"), rgb("ffffff"))
    # Toldo inclinado
    for tx in range(12, 104):
        c = YELLOW.base if (tx // 6) % 2 == 0 else RED.base
        vline(img, tx, 171, 182, c)
    frame(img, 11, 170, 105, 183, OUT)
    # Vitrina y puerta
    rect(img, 14, 184, 60, h - 6, (80, 115, 130, 255)) # vitrina
    frame(img, 13, 183, 61, h - 5, OUT)
    rect(img, 68, 184, 100, h - 6, WOOD_DARK.base)      # puerta
    frame(img, 67, 183, 101, h - 5, OUT)

    # Negocio 2: Farmacia / Galería comercial (x=114..w-10)
    sign(img, 120, 158, 88, 11, "FARMACIA PEREZ", ramp("185834", "104024", "0c2c18", "061a0c"), rgb("ffffff"))
    # Vitrina grande iluminada
    rect(img, 120, 174, 170, h - 6, (240, 245, 250, 255))
    frame(img, 119, 173, 171, h - 5, OUT)
    # Estantes interiores con frascos
    for ey in (184, 196, 208, 220):
        hline(img, 122, 168, ey, (180, 190, 200, 255))
    # Puerta de entrada
    rect(img, 176, 174, 204, h - 6, (60, 95, 105, 255))
    frame(img, 175, 173, 205, h - 5, ALUMINIUM.hl)

    # Acera base
    for ay in range(h - 5, h):
        hline(img, 4, w - 5, ay, (150, 145, 140, 255))

    return img


def main():
    assets = [
        ("calle_sagarnaga_bocacalle_real.png", build_bocacalle_sagarnaga()),
        ("puesto_ambulante_sagarnaga.png", build_puesto_ambulante_sagarnaga()),
        ("manta_artesanias.png", build_manta_artesanias()),
        ("edificio_vidrio_san_francisco.png", build_edificio_vidrio_san_francisco()),
        ("edificios_comerciales_perez.png", build_edificios_comerciales_perez()),
    ]
    for name, img in assets:
        p = os.path.join(DEST, name)
        img.save(p)
        print(f"Saved {p} ({img.size})")

    # Generate a showcase artifact
    showcase = Image.new("RGBA", (720, 260), (45, 48, 55, 255))
    # Paste all 5 assets onto showcase
    # 1. Sagarnaga
    sag = assets[0][1]
    showcase.paste(sag, (10, 15), sag)
    # 2. Puesto & Manta
    puesto = assets[1][1]
    manta = assets[2][1]
    showcase.paste(puesto, (180, 80), puesto)
    showcase.paste(manta, (220, 90), manta)
    # 3. Edificio Vidrio
    vidrio = assets[3][1]
    showcase.paste(vidrio, (265, 10), vidrio)
    # 4. Edificios Comerciales
    comercial = assets[4][1]
    showcase.paste(comercial, (485, 10), comercial)

    art_dir = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524"
    art_path = os.path.join(art_dir, "san_francisco_expansion_showcase.png")
    showcase.save(art_path)
    print(f"Saved showcase to {art_path}")

if __name__ == "__main__":
    main()
