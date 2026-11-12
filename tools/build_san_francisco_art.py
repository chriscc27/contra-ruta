"""Arte para San Francisco, Sagárnaga, Retén Policial, Edificio Pepsi y Comida Callejera.

Genera props fotorrealistas de pixel art basados exactamente en las fotos de referencia:
1. galeria_la_republica.png: Esquina neoclásica de Sagárnaga y Av. Mariscal Santa Cruz.
2. calle_sagarnaga_esquina.png: Esquina colonial y boca de calle empedrada con tiendas artesanales.
3. casona_cob.png: Sede histórica de la COB con su letrero/pancarta roja y techo de tejas.
4. reten_policial.png: Retén verde de la Policía Boliviana con rejas negras y gabinete de identificación.
5. edificio_pepsi.png: Edificio comercial con el gigantesco letrero circular de Pepsi en la azotea.
6. catedral_san_francisco_grande.png: Monumental Basílica Menor de San Francisco (540x256).
7. puesto_artesanias.png: Puesto callejero con aguayos, chullos, zampoñas y artesanías andinas.
8. quiosco_comida_azul.png: Caseta callejera de chapa ondulada azul (foto 6 del usuario).
9. quiosco_comida_abierto.png: Quiosco móvil de salchipapas y hamburguesas con toldos y ruedas (foto 7 del usuario).
10. fondo_san_francisco_sky.png: Cielo andino matutino con siluetas de la ciudad paceña (sin casitas de ladrillo repetitivas).

Uso: python tools/build_san_francisco_art.py
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (
    OUT, OUT_SOFT, WHITE_PAINT, CREAM, OCHRE, TERRACOTTA, COLONIAL_BLUE,
    DARK_CONCRETE, CONCRETE, STONE, METAL, IRON, BRICK, TILE_ROOF, WOOD, WOOD_DARK,
    GLASS, GLASS_DARK, RED, BLUE, YELLOW, GREEN,
    new, rgb, ramp, rect, hline, vline, frame, bevel, plaster, bricks, tiles_roof,
    window, iron_balcony, wooden_balcony, door, sign, text, save, outline, px
)

DEST = "assets/sprites/props/city/"
POLICE_GREEN = ramp("5a8a68", "3e6c4e", "285038", "1a3624")
CORRUGATED_BLUE = ramp("4678a8", "2c5482", "1b3a60", "0f223c")
PALLAY_GOLD_HL = rgb("f8dc72")
PALLAY_GOLD = rgb("d8ac2a")
PALLAY_TEAL_HL = rgb("38a090")
PALLAY_TEAL = rgb("207868")
put_px = px


def build_galeria_la_republica():
    """Edificio neoclásico de 3 pisos en la esquina de Sagárnaga (fotos 4 y 10)."""
    w, h = 320, 224
    img = new(w, h)
    plaster(img, 0, 16, w - 1, h - 1, CREAM, seed=801, stains=0.03)
    
    # Cornisa superior con balaustrada neoclásica
    rect(img, 0, 0, w - 1, 15, CREAM.shadow)
    for x in range(4, w - 4, 8):
        rect(img, x, 3, x + 3, 12, WHITE_PAINT.hl)
        vline(img, x + 4, 3, 12, CREAM.dark)
    hline(img, 0, w - 1, 2, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 15, WHITE_PAINT.base)
    hline(img, 0, w - 1, 16, OUT)

    # 3er Piso: Ventanas rectangulares con molduras
    for x in (16, 68, 120, 172, 224, 276):
        window(img, x, 28, 28, 36, GLASS, WHITE_PAINT, panes=4)
        rect(img, x - 2, 24, x + 29, 27, WHITE_PAINT.hl)
        hline(img, x - 3, x + 30, 23, WHITE_PAINT.base)
    
    # Cornisa intermedia
    rect(img, 0, 76, w - 1, 81, WHITE_PAINT.base)
    hline(img, 0, w - 1, 76, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 81, CREAM.shadow)
    hline(img, 0, w - 1, 82, OUT)

    # 2do Piso: Ventanales de arco y balcones de hierro forjado
    for x in (16, 68, 120, 172, 224, 276):
        window(img, x, 92, 28, 44, GLASS, WHITE_PAINT, panes=4)
        iron_balcony(img, x - 4, 124, 36)

    # Cornisa baja
    rect(img, 0, 146, w - 1, 152, WHITE_PAINT.base)
    hline(img, 0, w - 1, 146, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 152, CREAM.shadow)
    hline(img, 0, w - 1, 153, OUT)

    # Planta baja: Entrada a Galería La República con arco central y locales
    sign(img, 80, 156, 160, 15, "GALERIA LA REPUBLICA", ramp("2c3038", "1e222a", "141820", "0a0c10"), rgb("f4dc90"))

    # Gran arco central de entrada a la galería
    rect(img, 110, 174, 210, h - 1, rgb("1c1a24"))
    for y in range(174, h - 1, 8):
        hline(img, 114, 206, y, rgb("2e2a3c"))
    frame(img, 109, 173, 211, h - 1, IRON.dark)
    vline(img, 130, 174, h - 1, IRON.base)
    vline(img, 190, 174, h - 1, IRON.base)

    # Locales comerciales a los lados (artesanías y cambio)
    for x0 in (12, 228):
        rect(img, x0, 174, x0 + 80, h - 1, rgb("342c28"))
        frame(img, x0 - 1, 173, x0 + 81, h - 1, OUT)
        for tx in range(x0, x0 + 81):
            c = RED.base if (tx // 8) % 2 == 0 else CREAM.hl
            vline(img, tx, 170, 174, c)
        rect(img, x0 + 4, 182, x0 + 76, 212, GLASS_DARK.hl)
        frame(img, x0 + 3, 181, x0 + 77, 213, IRON.base)

    rect(img, 0, h - 8, w - 1, h - 1, STONE.shadow)
    hline(img, 0, w - 1, h - 8, STONE.hl)
    return outline(img)


def build_casona_cob():
    """Sede histórica de la Central Obrera Boliviana (foto 7)."""
    w, h = 256, 192
    img = new(w, h)
    tiles_roof(img, 0, 0, w - 1, 24, TILE_ROOF, seed=850)
    plaster(img, 0, 24, w - 1, h - 1, WHITE_PAINT, seed=851, stains=0.04)
    hline(img, 0, w - 1, 24, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 27, WHITE_PAINT.shadow)

    # Gran pancarta roja horizontal con letras blancas "CENTRAL OBRERA BOLIVIANA - COB"
    rect(img, 24, 34, w - 25, 54, RED.base)
    frame(img, 23, 33, w - 24, 55, RED.dark)
    hline(img, 24, w - 25, 34, RED.hl)
    hline(img, 24, w - 25, 54, RED.dark)
    text(img, 40, 39, "CENTRAL OBRERA BOLIVIANA", rgb("ffffff"), shadow=RED.dark)
    sign(img, w // 2 - 24, 43, 48, 18, "C.O.B.", RED, rgb("ffffff"))

    for x in (36, 108, 180):
        window(img, x, 66, 36, 42, GLASS, WOOD_DARK, panes=4)
        wooden_balcony(img, x - 4, 94, 44, 20)

    rect(img, 0, 124, w - 1, 128, WHITE_PAINT.base)
    door(img, 106, 134, 44, 52, WOOD_DARK, glass_top=False)
    for py in (142, 154, 166, 178):
        for px_pos in (116, 124, 132, 140):
            px(img, px_pos, py, IRON.hl)

    for x in (32, 178):
        window(img, x, 138, 36, 38, GLASS, WOOD_DARK, panes=4)
        for bx in range(x + 2, x + 35, 5):
            vline(img, bx, 138, 175, IRON.hl)

    rect(img, 0, h - 8, w - 1, h - 1, STONE.shadow)
    hline(img, 0, w - 1, h - 8, STONE.hl)
    return outline(img)


def build_reten_policial():
    """Retén policial de la esquina / Av. Mariscal Santa Cruz (foto 8)."""
    w, h = 224, 192
    img = new(w, h)
    plaster(img, 0, 12, w - 1, h - 1, POLICE_GREEN, seed=880)
    rect(img, 0, 0, w - 1, 12, POLICE_GREEN.dark)
    hline(img, 0, w - 1, 0, POLICE_GREEN.hl)
    hline(img, 0, w - 1, 12, OUT)

    sign(img, 20, 18, 184, 16, "POLICIA BOLIVIANA", ramp("ffffff", "e6eae6", "c8d0c8", "98a098"), rgb("1a4a28"))
    text(img, 36, 36, "GABINETE DE IDENTIFICACION", rgb("f4f4f4"), shadow=OUT)

    for x in (24, 80, 152):
        window(img, x, 52, 34, 30, GLASS, WHITE_PAINT, panes=2)
        for bx in range(x + 4, x + 32, 6):
            vline(img, bx, 52, 81, IRON.hl)

    rect(img, 0, 94, w - 1, 100, WHITE_PAINT.base)
    for x in range(0, w, 16):
        rect(img, x, 94, x + 8, 100, GREEN.base)
    hline(img, 0, w - 1, 101, OUT)

    rect(img, 64, 110, 160, h - 1, rgb("141816"))
    frame(img, 63, 109, 161, h - 1, OUT)
    for bx in range(66, 160, 6):
        vline(img, bx, 110, h - 1, IRON.base)
        px(img, bx, 110, IRON.hl)
    rect(img, 104, 134, 120, 150, ramp("f8dc6a", "d8ac2a", "a07c1a", "604a10").base)
    text(img, 106, 138, "PB", rgb("003311"))

    rect(img, 12, 112, 48, 176, POLICE_GREEN.shadow)
    frame(img, 11, 111, 49, 177, OUT)
    rect(img, 16, 124, 44, 154, GLASS.hl)
    frame(img, 15, 123, 45, 155, IRON.base)
    text(img, 18, 114, "GUARDIA", rgb("ffffff"))

    rect(img, 108, 98, 112, 106, BLUE.base)
    rect(img, 113, 98, 117, 106, RED.base)
    px(img, 110, 99, rgb("ffffff"))
    px(img, 115, 99, rgb("ffffff"))

    rect(img, 0, h - 6, w - 1, h - 1, DARK_CONCRETE.base)
    hline(img, 0, w - 1, h - 6, DARK_CONCRETE.hl)
    return outline(img)


def build_edificio_pepsi():
    """Edificio comercial alto con el cartel circular de Pepsi en la azotea (foto 8 y 10)."""
    w, h = 224, 256
    img = new(w, h)
    
    # 1. Cartel gigante circular de PEPSI en la azotea
    for bx in (56, 80, 112, 144, 168):
        vline(img, bx, 56, 76, IRON.base)
    draw = ImageDraw.Draw(img)
    draw.line((56, 76, 112, 56), fill=IRON.shadow)
    draw.line((168, 76, 112, 56), fill=IRON.shadow)

    rect(img, 48, 8, 176, 62, WHITE_PAINT.hl)
    frame(img, 47, 7, 177, 63, OUT)
    
    cx, cy, radius = 80, 35, 20
    draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=WHITE_PAINT.base, outline=OUT)
    draw.chord((cx - radius, cy - radius, cx + radius, cy + radius), start=180, end=360, fill=RED.base)
    draw.chord((cx - radius, cy - radius, cx + radius, cy + radius), start=0, end=180, fill=BLUE.base)
    draw.rectangle((cx - radius + 2, cy - 4, cx + radius - 2, cy + 4), fill=WHITE_PAINT.hl)
    sign(img, 108, 26, 60, 18, "pepsi", ramp("184288", "103270", "0a2250", "061434"), rgb("ffffff"))

    # 2. Fachada del edificio
    bricks(img, 0, 74, w - 1, h - 1, BRICK, seed=890)
    for y in (86, 126, 166):
        for x in (16, 72, 128, 180):
            window(img, x, y, 32, 26, GLASS, WHITE_PAINT, panes=2)
            rect(img, x + 2, y + 2, x + 12, y + 18, GLASS.hl)

    cornice_y = 202
    rect(img, 0, cornice_y, w - 1, cornice_y + 4, WHITE_PAINT.base)
    hline(img, 0, w - 1, cornice_y, WHITE_PAINT.hl)

    for x0 in (12, 116):
        rect(img, x0, 212, x0 + 96, h - 1, rgb("2a2630"))
        frame(img, x0 - 1, 211, x0 + 97, h - 1, OUT)
        rect(img, x0 + 6, 220, x0 + 90, h - 6, GLASS_DARK.hl)
        text(img, x0 + 12, 214, "TIENDA COMERCIAL", rgb("f8dc6a"))

    return outline(img)


def build_catedral_san_francisco_grande():
    """Monumental Basílica Menor de San Francisco (540x256).
    Basada con fidelidad en la foto de referencia:
    - Cuerpo izquierdo: Muro de sillería de piedra del Convento con ventanas coloniales enrejadas.
    - Cuerpo central: Fachada barroco mestizo tallada en piedra con portal monumental de arco y nichos.
    - Cuerpo derecho: Espectacular torre campanario de piedra de 3 cuerpos con arcos de campanas y cúpula.
    - Extensión derecha: Museo y atrio de piedra.
    """
    w, h = 540, 256
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # Base de sillería de piedra tallada (granito/arenisca paceña barroco mestizo)
    # Color piedra cálida natural con relieve
    for y in range(40, h):
        for x in range(0, w):
            c = STONE.base if (x + y * 2) % 11 != 0 else STONE.shadow
            if (x % 16 == 0 or (y % 12 == 0 and (x // 16) % 2 == 0)):
                c = STONE.dark
            elif y % 12 == 1:
                c = STONE.hl
            px(img, x, y, c)

    # --------------------------------------------------------------------------
    # 1. TORRE CAMPANARIO MONUMENTAL (x=330..420, y=10..h-1) - ¡La joya de la plaza!
    # --------------------------------------------------------------------------
    tx1, tx2 = 330, 420
    # Cúpula superior y linterna con cruz (y=10..45)
    # Linterna y cruz
    vline(img, 375, 4, 18, IRON.hl)
    hline(img, 372, 378, 8, IRON.hl) # Cruz
    # Media naranja / cúpula barroca
    draw.ellipse((350, 14, 400, 44), fill=STONE.shadow, outline=OUT)
    draw.chord((350, 14, 400, 44), start=180, end=360, fill=STONE.hl)
    
    # 3er cuerpo de la torre (campanario superior, y=40..85)
    rect(img, tx1 + 10, 40, tx2 - 10, 85, STONE.base)
    frame(img, tx1 + 9, 39, tx2 - 9, 86, OUT)
    # Cornisa
    rect(img, tx1 + 6, 80, tx2 - 6, 86, STONE.hl)
    # Arcos para campanas superiores
    for ax in (tx1 + 22, tx1 + 54):
        draw.chord((ax, 46, ax + 18, 68), start=180, end=360, fill=DARK_CONCRETE.dark)
        rect(img, ax, 57, ax + 18, 76, DARK_CONCRETE.dark)
        # Campana de bronce
        rect(img, ax + 5, 56, ax + 13, 68, ramp("d4aa48", "a88028", "7c5c18", "4c380c").base)
        px(img, ax + 9, 70, IRON.hl) # badajo

    # 2do cuerpo de la torre (campanas mayores, y=86..145)
    rect(img, tx1 + 4, 86, tx2 - 4, 145, STONE.base)
    frame(img, tx1 + 3, 85, tx2 - 3, 146, OUT)
    # Pilastras en esquinas
    for px_pos in (tx1 + 6, tx2 - 14):
        rect(img, px_pos, 87, px_pos + 6, 144, STONE.hl)
        vline(img, px_pos + 7, 87, 144, STONE.shadow)
    # Gran arco central de campana mayor
    bx = tx1 + 32
    draw.chord((bx, 94, bx + 26, 126), start=180, end=360, fill=DARK_CONCRETE.dark)
    rect(img, bx, 110, bx + 26, 138, DARK_CONCRETE.dark)
    # Gran campana de bronce colonial
    rect(img, bx + 6, 106, bx + 20, 124, ramp("e0b854", "b89030", "88641c", "503c10").base)
    hline(img, bx + 4, bx + 22, 124, ramp("e0b854", "b89030", "88641c", "503c10").hl)

    # 1er cuerpo / base de la torre (y=146..h-1)
    rect(img, tx1, 146, tx2, h - 1, STONE.base)
    frame(img, tx1 - 1, 145, tx2 + 1, h - 1, OUT)
    # Balcón de piedra con baranda
    rect(img, tx1 - 4, 142, tx2 + 4, 148, STONE.hl)
    for kx in range(tx1, tx2, 6):
        vline(img, kx, 142, 148, STONE.shadow)
    # Nicho inferior con estatua de San Francisco de Asís
    draw.chord((tx1 + 36, 166, tx1 + 54, 190), start=180, end=360, fill=DARK_CONCRETE.dark)
    rect(img, tx1 + 36, 178, tx1 + 54, 218, DARK_CONCRETE.dark)
    # Escultura en piedra
    rect(img, tx1 + 40, 184, tx1 + 50, 214, WHITE_PAINT.shadow)
    put_px(img, tx1 + 45, 180, ramp("e8c46c", "b89840", "806420", "503c10").hl) # nimbo

    # --------------------------------------------------------------------------
    # 2. CUERPO CENTRAL DE LA BASÍLICA (x=110..330, y=50..h-1)
    # --------------------------------------------------------------------------
    cx1, cx2 = 110, 330
    # Espadaña / Frontispicio barroco mestizo superior (y=50..100)
    # Frontón curvilíneo partido con cruz
    draw.chord((cx1 + 60, 52, cx2 - 60, 102), start=180, end=360, fill=STONE.base)
    vline(img, 220, 42, 54, IRON.hl)
    hline(img, 217, 223, 46, IRON.hl) # Cruz central
    
    # Cornisa barroca tallada con relieves
    rect(img, cx1, 98, cx2, 106, STONE.hl)
    hline(img, cx1, cx2, 106, STONE.shadow)
    hline(img, cx1, cx2, 107, OUT)

    # Ventanal coral central tallado en cantería (y=112..152)
    wx = 202
    draw.chord((wx, 112, wx + 36, 148), start=180, end=360, fill=GLASS_DARK.dark)
    rect(img, wx, 130, wx + 36, 154, GLASS_DARK.dark)
    frame(img, wx - 2, 110, wx + 38, 156, STONE.hl)
    # Vidriera emplomada / rosetón barroco
    draw.ellipse((wx + 8, 122, wx + 28, 142), fill=GLASS.hl, outline=STONE.shadow)

    # Gran Portada Monumental Barroco-Mestiza (y=156..h-1)
    # Columnas salomónicas talladas a los costados
    for col_x in (150, 172, 268, 290):
        rect(img, col_x, 158, col_x + 8, h - 8, STONE.hl)
        for cy in range(160, h - 8, 8):
            hline(img, col_x, col_x + 8, cy, STONE.shadow)
            put_px(img, col_x + 4, cy + 2, STONE.hl)

    # Gran Arco de Medio Punto / Portal de la Basílica (x=190..250, y=164..h-1)
    port_x1, port_x2 = 190, 250
    draw.chord((port_x1, 164, port_x2, 214), start=180, end=360, fill=DARK_CONCRETE.dark)
    rect(img, port_x1, 189, port_x2, h - 1, DARK_CONCRETE.dark)
    frame(img, port_x1 - 3, 162, port_x2 + 3, h - 1, STONE.hl)

    # Gran portón de madera maciza colonial con tachonaduras de bronce
    rect(img, port_x1 + 4, 192, port_x2 - 4, h - 1, WOOD_DARK.base)
    vline(img, 220, 192, h - 1, OUT) # División de dos hojas
    for gy in range(198, h - 6, 12):
        for gx in (198, 208, 232, 242):
            px(img, gx, gy, ramp("e8c46c", "b89840", "806420", "503c10").hl)

    # Gradas de piedra en la base del portal
    for st in range(3):
        gy = h - 6 + st * 2
        hline(img, cx1 + 20 - st * 8, cx2 - 20 + st * 8, gy, STONE.hl)

    # --------------------------------------------------------------------------
    # 3. CUERPO IZQUIERDO: MURO DE CONVENTO Y ARCO SAGÁRNAGA (x=0..110, y=70..h-1)
    # --------------------------------------------------------------------------
    rect(img, 0, 70, cx1, h - 1, STONE.base)
    # Ventanas coloniales del 2do piso
    for vx in (24, 70):
        window(img, vx, 96, 26, 36, GLASS_DARK, STONE, panes=4)
        for rx in range(vx + 3, vx + 24, 5):
            vline(img, rx, 96, 131, IRON.hl)

    # Puerta conventual menor
    door(img, 36, 182, 34, h - 183, WOOD_DARK, glass_top=False)
    # Letrero del Museo de San Francisco
    sign(img, 20, 160, 68, 14, "MUSEO SAN FRANCISCO", ramp("3a2e24", "2a2018", "1c140e", "0e0a06"), rgb("f4dc90"))

    # --------------------------------------------------------------------------
    # 4. CUERPO DERECHO: CONVENTO Y CONEXIÓN CAMACHO (x=420..540, y=70..h-1)
    # --------------------------------------------------------------------------
    rect(img, 420, 70, w - 1, h - 1, STONE.base)
    for vx in (440, 488):
        window(img, vx, 96, 26, 36, GLASS_DARK, STONE, panes=4)
        for rx in range(vx + 3, vx + 24, 5):
            vline(img, rx, 96, 131, IRON.hl)
    door(img, 456, 182, 38, h - 183, WOOD_DARK, glass_top=False)

    return outline(img)


def build_calle_sagarnaga_esquina():
    """Esquina arquitectónica colonial y embocadura de Calle Sagárnaga (256x224).
    Reemplaza el antiguo decal trapezoidal por una verdadera esquina paceña:
    - Casona colonial con balcones de madera tallada y techos de teja.
    - Tiendas artesanales en planta baja con aguayos y prendas colgadas.
    - Acera de piedra y calle empedrada que sube hacia los talleres.
    """
    w, h = 256, 224
    img = new(w, h)
    
    # Techo de tejas coloniales
    tiles_roof(img, 0, 0, w - 1, 26, TILE_ROOF, seed=770)
    
    # Fachada colonial ocre cálido paceño
    plaster(img, 0, 26, w - 1, h - 1, OCHRE, seed=771, stains=0.03)
    
    # Cornisa superior
    rect(img, 0, 24, w - 1, 28, WHITE_PAINT.base)
    hline(img, 0, w - 1, 24, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 28, OCHRE.shadow)

    # Piso superior: Balcones de madera tallada coloniales
    for x in (20, 96, 172):
        window(img, x, 44, 32, 42, GLASS, WOOD_DARK, panes=4)
        wooden_balcony(img, x - 4, 72, 40, 18)

    # Letrero de esquina oficial paceño
    sign(img, 84, 114, 88, 14, "CALLE SAGARNAGA", ramp("18304a", "102034", "0c1828", "060c14"), rgb("ffffff"))

    # Planta baja: Tiendas artesanales auténticas
    for x0, name, aw_col in ((12, "ARTESANIAS SAGARNAGA", RED), (136, "TEJIDOS Y AGUAYOS", COLONIAL_BLUE)):
        rect(img, x0, 134, x0 + 108, h - 1, rgb("30241c"))
        frame(img, x0 - 1, 133, x0 + 109, h - 1, OUT)
        # Toldo andino a rayas
        for tx in range(x0, x0 + 109):
            col = aw_col.base if (tx // 6) % 2 == 0 else PALLAY_GOLD_HL if (tx // 6) % 4 == 1 else CREAM.hl
            vline(img, tx, 128, 134, col)
        # Cartel de la tienda
        sign(img, x0 + 4, 136, 100, 11, name, ramp("342820", "261c16", "1a120e", "0c0806"), rgb("f8dc72"))
        
        # Muestra de aguayos y telares colgados en vitrina
        for k in range(4):
            ax = x0 + 8 + k * 24
            rect(img, ax, 154, ax + 18, 196, [RED.base, rgb("208878"), rgb("e09028"), rgb("883078")][k])
            frame(img, ax - 1, 153, ax + 19, 197, OUT)
            # Rayas geométricas del aguayo
            hline(img, ax, ax + 18, 164, PALLAY_GOLD_HL)
            hline(img, ax, ax + 18, 176, PALLAY_TEAL_HL)
            hline(img, ax, ax + 18, 186, PALLAY_GOLD_HL)

    # Acera basal de piedra
    rect(img, 0, h - 8, w - 1, h - 1, STONE.shadow)
    hline(img, 0, w - 1, h - 8, STONE.hl)
    return outline(img)


def build_puesto_artesanias():
    """Puesto de artesanías andinas de la Sagárnaga (96x64).
    Toldo con sombrilla, aguayos colgados, charangos y chullos de alpaca.
    """
    w, h = 96, 64
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # Sombrilla / toldo andino curvado (x=8..88, y=4..24)
    for x in range(10, 86):
        stripe = (x // 8) % 4
        c = RED.base if stripe == 0 else PALLAY_GOLD if stripe == 1 else PALLAY_TEAL if stripe == 2 else CREAM.hl
        y_top = int(12 - 6 * math.sin((x - 10) / 76.0 * math.pi))
        vline(img, x, y_top, 24, c)
    hline(img, 10, 86, 24, OUT)
    frame(img, 9, 6, 87, 25, OUT)

    # Poste central de madera
    vline(img, 48, 24, h - 1, WOOD.base)
    vline(img, 49, 24, h - 1, WOOD.shadow)

    # Estante de madera para artesanías (x=12..84, y=28..h-1)
    rect(img, 14, 30, 82, 54, WOOD.base)
    frame(img, 13, 29, 83, 55, WOOD.shadow)

    # Aguayos y telares exhibidos doblados
    for i, col in enumerate([RED.base, rgb("208878"), PALLAY_GOLD, rgb("883078"), rgb("2868b0")]):
        bx = 16 + i * 13
        rect(img, bx, 32, bx + 11, 46, col)
        hline(img, bx, bx + 11, 38, PALLAY_GOLD_HL)
        frame(img, bx - 1, 31, bx + 12, 47, OUT)

    # Chullos de alpaca colgando de los bordes
    for cx in (14, 26, 68, 80):
        rect(img, cx, 24, cx + 6, 32, rgb("d89848"))
        put_px(img, cx + 3, 33, rgb("d89848")) # borla
        put_px(img, cx + 3, 23, OUT)

    # Pequeños charangos de madera colgados al centro
    for ch_x in (40, 54):
        rect(img, ch_x, 34, ch_x + 5, 48, WOOD_DARK.base)
        draw.ellipse((ch_x - 1, 42, ch_x + 6, 50), fill=WOOD.base, outline=OUT)
        vline(img, ch_x + 2, 34, 48, IRON.hl) # cuerdas

    return outline(img)


def build_quiosco_comida_azul():
    """Caseta de comida callejera de chapa ondulada azul (96x72).
    Basada exactamente en la foto 6 del usuario:
    - Chapa de calamina ondulada galvanizada pintada de azul profundo.
    - Barra de candado, visera superior con alero, mostrador abatible.
    """
    w, h = 96, 72
    img = new(w, h)

    # Alero / techo de calamina azul sobresaliente (y=6..14)
    rect(img, 4, 6, w - 5, 14, CORRUGATED_BLUE.hl)
    frame(img, 3, 5, w - 4, 15, OUT)
    # Ondas de calamina en el techo
    for x in range(6, w - 6, 4):
        vline(img, x, 6, 14, CORRUGATED_BLUE.shadow)
        vline(img, x + 1, 6, 14, CORRUGATED_BLUE.hl)

    # Cuerpo principal de chapa azul ondulada (y=15..h-4)
    for x in range(8, w - 8):
        c = CORRUGATED_BLUE.base
        if x % 3 == 0:
            c = CORRUGATED_BLUE.hl
        elif x % 3 == 2:
            c = CORRUGATED_BLUE.shadow
        vline(img, x, 15, h - 4, c)
    frame(img, 7, 14, w - 8, h - 3, OUT)

    # Ventana de atención / mostrador central
    rect(img, 18, 24, w - 19, 46, rgb("1a202c"))
    frame(img, 17, 23, w - 18, 47, IRON.base)
    
    # Barra de seguridad de acero con candado (foto 6)
    hline(img, 14, w - 15, 35, IRON.hl)
    rect(img, w // 2 - 4, 33, w // 2 + 3, 39, ramp("e0b040", "b08020", "805810", "4c3408").base) # Candado dorado

    # Mostrador inferior con repisa de acero inoxidable
    rect(img, 14, 46, w - 15, 50, METAL.hl)
    hline(img, 14, w - 15, 50, METAL.shadow)

    # Base con patas metálicas elevadas sobre la acera (foto 6)
    for bx in (12, w - 16):
        rect(img, bx, h - 4, bx + 5, h - 1, DARK_CONCRETE.dark)

    return outline(img)


def build_quiosco_comida_abierto():
    """Quiosco móvil de salchipapas y hamburguesas (112x80).
    Basado exactamente en la foto 7 del usuario:
    - Remolque blanco/crema con ruedas pequeñas y patas estabilizadoras.
    - Toldos laterales abatibles con brazos de soporte metálicos.
    - Mostrador iluminado con vitrina de comida caliente, botellas de salsas.
    - Letrero superior: SALCHIPAPAS · HAMBURGUESAS.
    """
    w, h = 112, 80
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Toldos abatibles desplegados hacia arriba (foto 7, y=4..20)
    for x in range(4, w - 4):
        c = WHITE_PAINT.hl if (x // 6) % 2 == 0 else RED.base
        vline(img, x, 4, 18, c)
    frame(img, 3, 3, w - 4, 19, OUT)
    # Brazos metálicos de soporte del toldo
    draw.line((8, 20, 20, 34), fill=IRON.hl)
    draw.line((w - 9, 20, w - 21, 34), fill=IRON.hl)

    # 2. Cartel publicitario del menú
    sign(img, 18, 12, w - 36, 12, "SALCHIPAPAS - HAMBURGUESAS", RED, rgb("ffffff"))

    # 3. Estructura del quiosco móvil crema/blanco (y=20..h-8)
    rect(img, 12, 20, w - 13, h - 8, CREAM.hl)
    frame(img, 11, 19, w - 12, h - 7, OUT)

    # 4. Vitrina de vidrio iluminada con comida caliente (y=28..52)
    rect(img, 18, 28, w - 19, 50, rgb("fff8dc"))
    frame(img, 17, 27, w - 18, 51, IRON.base)
    # Luz cálida interior
    rect(img, 20, 30, w - 21, 48, rgb("fffae8"))
    
    # Salchichas doradas y papas fritas en la bandeja
    for sx in range(24, w - 24, 8):
        rect(img, sx, 42, sx + 5, 46, ramp("c85030", "9c3418", "6c200c", "401004").base)
        px(img, sx + 2, 41, ramp("f8c040", "c89020", "886010", "4c3408").hl)

    # Mostrador de atención con botellas de salsas (mostaza, kétchup, llajwa)
    rect(img, 14, 50, w - 15, 54, METAL.hl)
    # Botellas dosificadoras de plástico (roja, amarilla, verde)
    put_px(img, 24, 48, RED.base); put_px(img, 24, 49, RED.base)
    put_px(img, 28, 48, YELLOW.base); put_px(img, 28, 49, YELLOW.base)
    put_px(img, 32, 48, GREEN.base); put_px(img, 32, 49, GREEN.base)

    # Faldón inferior del remolque con franja roja decorativa
    rect(img, 12, 56, w - 13, 62, RED.base)
    hline(img, 12, w - 13, 56, RED.hl)

    # 5. Ruedas pequeñas de remolque en la base (foto 7)
    for wx in (26, w - 32):
        draw.ellipse((wx - 6, h - 14, wx + 6, h - 2), fill=DARK_CONCRETE.dark, outline=OUT)
        draw.ellipse((wx - 3, h - 11, wx + 3, h - 5), fill=METAL.base)

    return outline(img)


def build_fondo_san_francisco_sky():
    """Fondo panorámico de cielo andino paceño y siluetas urbanas (640x192).
    - Cielo azul andino limpio de mañana.
    - Silueta distante del nevado Illimani en el horizonte.
    - Siluetas lejanas de torres del centro paceño (y=65..110), sin invadir el suelo.
    """
    w, h = 640, 192
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Gradiente del cielo andino paceño (de azul cobalto profundo a azul celeste puro)
    for y in range(h):
        factor = y / float(h)
        r = int(52 * (1.0 - factor) + 160 * factor)
        g = int(105 * (1.0 - factor) + 205 * factor)
        b = int(185 * (1.0 - factor) + 242 * factor)
        hline(img, 0, w - 1, y, (r, g, b, 255))

    # 2. Silueta distante del Nevado Illimani (picos nevados icónicos de La Paz)
    snow = (245, 248, 255, 255)
    rock = (140, 165, 195, 255)
    # Pico Sur (6438m), Central y Norte
    draw.polygon([(420, 95), (460, 48), (480, 58), (510, 42), (540, 60), (570, 46), (610, 95)], fill=rock)
    draw.polygon([(450, 62), (460, 48), (470, 62)], fill=snow)
    draw.polygon([(498, 56), (510, 42), (522, 56)], fill=snow)
    draw.polygon([(558, 58), (570, 46), (582, 58)], fill=snow)

    # 3. Siluetas lejanas de rascacielos y torres del centro paceño (y=65..110)
    skyline_col1 = (115, 155, 195, 255)
    buildings = [
        (20, 68, 44), (80, 58, 38), (140, 72, 48), (220, 52, 42), (280, 65, 46),
        (350, 56, 40), (410, 70, 36)
    ]
    for bx, by, bw in buildings:
        rect(img, bx, by, bx + bw, 110, skyline_col1)
        vline(img, bx + bw // 2, by - 10, by, skyline_col1)
        # Ventanitas sutiles
        for vy in range(by + 8, 106, 12):
            for vx in range(bx + 4, bx + bw - 4, 8):
                rect(img, vx, vy, vx + 3, vy + 5, (160, 195, 230, 255))

    return img


def build_casa_roja_colonial():
    """Casona colonial roja ubicada entre el Edificio Pepsi y Galería La República (foto 5)."""
    w, h = 224, 192
    img = new(w, h)
    RED_HOUSE = ramp("b2322a", "8a201c", "641412", "3c0a0a")
    
    # Techo de tejas coloniales
    tiles_roof(img, 0, 0, w - 1, 24, TILE_ROOF, seed=862)
    # Fachada roja colonial
    plaster(img, 0, 24, w - 1, h - 1, RED_HOUSE, seed=863, stains=0.03)
    
    # Cornisa superior en blanco/crema
    rect(img, 0, 24, w - 1, 28, WHITE_PAINT.base)
    hline(img, 0, w - 1, 24, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 28, RED_HOUSE.shadow)

    # 2do Piso: 3 Ventanales coloniales con molduras blancas y postigos de madera
    for x in (24, 96, 168):
        window(img, x, 44, 32, 42, GLASS, WOOD_DARK, panes=4)
        # Moldura decorativa superior
        rect(img, x - 2, 40, x + 33, 43, WHITE_PAINT.hl)
        iron_balcony(img, x - 4, 76, 40)

    # Cornisa divisoria
    rect(img, 0, 114, w - 1, 118, WHITE_PAINT.base)
    hline(img, 0, w - 1, 114, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 118, RED_HOUSE.shadow)

    # Planta baja: Puerta colonial de madera y tiendas
    door(img, 92, 126, 40, h - 127, WOOD_DARK, glass_top=False)
    for x0 in (16, 148):
        rect(img, x0, 128, x0 + 60, h - 1, rgb("261c18"))
        frame(img, x0 - 1, 127, x0 + 61, h - 1, OUT)
        # Toldo
        for tx in range(x0, x0 + 61):
            c = WHITE_PAINT.hl if (tx // 6) % 2 == 0 else OCHRE.base
            vline(img, tx, 124, 128, c)
        rect(img, x0 + 4, 136, x0 + 56, 180, GLASS_DARK.hl)
        frame(img, x0 + 3, 135, x0 + 57, 181, IRON.base)

    rect(img, 0, h - 8, w - 1, h - 1, STONE.shadow)
    hline(img, 0, w - 1, h - 8, STONE.hl)
    return outline(img)


def build_mercado_lanza():
    """Moderno edificio escalonado del Mercado Lanza con rampas y ventanales (fotos 2, 3 y 4)."""
    w, h = 320, 240
    img = new(w, h)
    draw = ImageDraw.Draw(img)
    LANZA_CONCRETE = ramp("f0f2f6", "d4d8e0", "a8b0c0", "788090")

    # 1. Mástil central con la bandera boliviana (Rojo, Amarillo, Verde, foto 3)
    draw.line((160, 4, 160, 44), fill=IRON.hl)
    # Bandera ondeando
    rect(img, 161, 6, 185, 12, RED.base)
    rect(img, 161, 13, 185, 19, YELLOW.base)
    rect(img, 161, 20, 185, 26, GREEN.base)
    frame(img, 160, 5, 186, 27, OUT)

    # 2. Niveles escalonados del Mercado Lanza (arquitectura moderna de hormigón y vidrio)
    # Nivel 3 (Terraza superior, y=36..90, x=40..280)
    rect(img, 40, 36, 280, 90, LANZA_CONCRETE.base)
    frame(img, 39, 35, 281, 91, OUT)
    hline(img, 40, 280, 36, LANZA_CONCRETE.hl)
    # Ventanales corridos (ribbon windows)
    for x in range(48, 272, 28):
        window(img, x, 48, 24, 28, GLASS, WHITE_PAINT, panes=2)
        # Siluetas de puestos de jugos / comida en la terraza
        rect(img, x + 2, 64, x + 22, 74, ramp("f0a830", "c87818", "904808", "502404").base)

    # Nivel 2 (Cuerpo intermedio con rampa peatonal, y=90..160)
    rect(img, 10, 90, w - 11, 160, LANZA_CONCRETE.base)
    frame(img, 9, 89, w - 10, 161, OUT)
    hline(img, 10, w - 11, 90, LANZA_CONCRETE.hl)

    # Rampa peatonal inclinada exterior (rasgo icónico del Mercado Lanza, foto 3)
    draw.polygon([(10, 140), (140, 92), (140, 98), (10, 146)], fill=LANZA_CONCRETE.shadow)
    # Barandilla metálica de la rampa
    draw.line([(10, 136), (140, 88)], fill=IRON.hl)
    for rx in range(20, 135, 20):
        ry = int(136 - (rx - 10) * (48.0 / 130.0))
        draw.line([(rx, ry), (rx, ry + 6)], fill=IRON.hl)

    # Gran ventanal corrido del nivel 2
    for x in range(148, w - 24, 30):
        window(img, x, 104, 26, 38, GLASS, WHITE_PAINT, panes=2)
        # Mostradores de comida caliente iluminados
        rect(img, x + 2, 126, x + 24, 140, ramp("e88828", "b85810", "803808", "4c2004").base)

    # Letrero institucional
    sign(img, 70, 94, 180, 14, "MERCADO MUNICIPAL LANZA", ramp("2c3440", "1e2430", "141822", "0a0c12"), rgb("ffffff"))

    # Nivel 1 (Planta baja y accesos peatonales, y=160..h-1)
    rect(img, 0, 160, w - 1, h - 1, LANZA_CONCRETE.shadow)
    hline(img, 0, w - 1, 160, LANZA_CONCRETE.hl)
    # Grandes portales de acceso al mercado
    for ax in (30, 130, 230):
        rect(img, ax, 172, ax + 60, h - 1, rgb("1c2028"))
        frame(img, ax - 1, 171, ax + 61, h - 1, OUT)
        # Rejas abiertas y cortina enrollable metálica
        rect(img, ax + 2, 173, ax + 58, 185, METAL.base)
        for ry in range(174, 185, 3):
            hline(img, ax + 2, ax + 58, ry, METAL.hl)
        text(img, ax + 8, 188, "INGRESO", rgb("f8dc72"))

    return outline(img)


def build_bocacalle_sagarnaga():
    """Bocacalle / intersección abierta hacia Calle Sagárnaga (160x224).
    - Calzada colonial de adoquines de granito con perspectiva hacia arriba.
    - Aceras elevadas de piedra en ambos lados.
    - Tejidos y aguayos colgados en las paredes de las casonas laterales.
    - Casonas coloniales con techos de teja y balcones al fondo que suben la colina.
    - Letrero colonial arqueado en hierro forjado: CALLE SAGÁRNAGA.
    """
    w, h = 160, 224
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Fondo superior: casonas coloniales y cielo andino que suben la colina (y=0..64)
    # Cielo matutino
    for y in range(0, 36):
        factor = y / 36.0
        r = int(70 * (1.0 - factor) + 160 * factor)
        g = int(120 * (1.0 - factor) + 205 * factor)
        b = int(195 * (1.0 - factor) + 242 * factor)
        hline(img, 24, w - 25, y, (r, g, b, 255))

    # Casonas coloniales al fondo (y=20..64)
    # Techos de teja roja en pendiente
    draw.polygon([(24, 38), (80, 22), (135, 38)], fill=TILE_ROOF.base)
    draw.line([(24, 38), (80, 22)], fill=TILE_ROOF.hl)
    draw.line([(80, 22), (135, 38)], fill=TILE_ROOF.shadow)
    # Fachadas coloniales blanca y terracota al fondo
    rect(img, 30, 38, 78, 64, WHITE_PAINT.shadow)
    rect(img, 79, 38, 130, 64, OCHRE.base)
    # Balconcitos de madera al fondo
    rect(img, 44, 46, 64, 54, WOOD_DARK.base)
    rect(img, 92, 46, 114, 54, WOOD_DARK.base)
    for bx in (48, 56, 96, 106):
        vline(img, bx, 46, 54, WOOD_DARK.hl)

    # 2. Calzada central empedrada (adoquines coloniales de granito, x=26..133, y=60..h-1)
    stone_dark = rgb("38383c")
    stone_base = rgb("7c7a78")
    stone_hl = rgb("a4a29e")
    stone_shadow = rgb("5c5a58")
    stone_warm = rgb("8c8478")

    # Trazar adoquines en hileras escalonadas (patrón colonial)
    for y in range(60, h):
        row_idx = (y - 60) // 5
        row_y = (y - 60) % 5
        is_seam_y = (row_y == 0)
        offset_x = 0 if row_idx % 2 == 0 else 6

        for x in range(26, w - 26):
            if is_seam_y:
                px(img, x, y, stone_dark)
                continue
            is_seam_x = ((x + offset_x) % 12 == 0)
            if is_seam_x:
                px(img, x, y, stone_dark)
            elif row_y == 1:
                # Borde superior iluminado del adoquín
                px(img, x, y, stone_hl if (x + y) % 3 != 0 else stone_base)
            elif row_y == 4 or (x + offset_x) % 12 == 11:
                # Sombra inferior y lateral del adoquín
                px(img, x, y, stone_shadow)
            else:
                # Cuerpo del adoquín de granito
                px(img, x, y, stone_base if (x * 7 + y) % 5 != 0 else stone_warm)

    # 3. Aceras de piedra laterales elevadas (x=0..25 y x=134..159)
    # Acera izquierda (junto a Galería La República)
    rect(img, 0, 0, 23, h - 1, CONCRETE.base)
    vline(img, 24, 0, h - 1, CONCRETE.hl)
    vline(img, 25, 0, h - 1, OUT)

    # Acera derecha (junto a Basílica de San Francisco)
    rect(img, w - 24, 0, w - 1, h - 1, CONCRETE.base)
    vline(img, w - 25, 0, h - 1, CONCRETE.hl)
    vline(img, w - 26, 0, h - 1, OUT)

    # 4. Tejidos y aguayos multicolores colgados en las paredes laterales (iconografía Sagárnaga)
    # En la pared izquierda: tapices y aguayos colgados en exhibición
    for ty in (68, 120, 172):
        # Manta de aguayo colgada (ancho 18, alto 36)
        rect(img, 2, ty, 20, ty + 36, rgb("a82828"))
        frame(img, 1, ty - 1, 21, ty + 37, OUT)
        # Franjas tradicionales pallay (oro y turquesa)
        hline(img, 2, 20, ty + 6, PALLAY_GOLD_HL)
        hline(img, 2, 20, ty + 8, PALLAY_TEAL_HL)
        hline(img, 2, 20, ty + 16, PALLAY_GOLD)
        hline(img, 2, 20, ty + 24, PALLAY_TEAL)
        hline(img, 2, 20, ty + 28, PALLAY_GOLD_HL)
        # Flecos colgantes
        for fx in range(3, 20, 3):
            vline(img, fx, ty + 37, ty + 40, PALLAY_GOLD)

    # En la pared derecha: aguayo andino y farol colonial paceño
    rect(img, w - 21, 140, w - 3, 180, rgb("284a88"))
    frame(img, w - 22, 139, w - 2, 181, OUT)
    hline(img, w - 21, w - 3, 148, PALLAY_GOLD_HL)
    hline(img, w - 21, w - 3, 164, PALLAY_GOLD_HL)

    # Farol colonial paceño de hierro forjado en la esquina derecha
    vline(img, w - 16, 40, 88, IRON.dark)
    vline(img, w - 15, 40, 88, IRON.hl)
    draw.polygon([(w - 20, 32), (w - 11, 32), (w - 13, 42), (w - 18, 42)], fill=YELLOW.hl, outline=OUT)
    put_px(img, w - 16, 30, IRON.hl)

    # 5. Letrero colonial arqueado de hierro forjado: "CALLE SAGÁRNAGA"
    draw.line([(26, 44), (133, 44)], fill=IRON.hl)
    sign(img, 30, 48, 100, 16, "CALLE SAGARNAGA", ramp("18304a", "102034", "0c1828", "060c14"), rgb("ffffff"))
    text(img, 122, 51, "▲", rgb("f8dc72"))

    return img


def build_puesto_ambulante_sagarnaga():
    """Puesto callejero ambulante de artesanías en Calle Sagárnaga (64x52).
    - Tarima de madera rústica con toldo de aguayo tradicional.
    - Filas de chullos de alpaca de colores, mini-charangos y zampoñas.
    - Manta de aguayo frontal con flecos.
    """
    w, h = 64, 52
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # Toldo superior de aguayo andino con caída ondulada
    for y in range(0, 14):
        rect(img, 2, y, w - 3, y + 1, rgb("b83228") if y % 4 != 0 else rgb("e09828"))
    frame(img, 1, 0, w - 2, 14, OUT)
    hline(img, 2, w - 3, 4, PALLAY_GOLD_HL)
    hline(img, 2, w - 3, 8, PALLAY_TEAL_HL)

    # Postes de soporte de madera
    rect(img, 4, 14, 7, 36, WOOD.base)
    rect(img, w - 8, 14, w - 5, 36, WOOD.base)
    vline(img, 4, 14, 36, OUT); vline(img, 7, 14, 36, OUT)
    vline(img, w - 8, 14, 36, OUT); vline(img, w - 5, 14, 36, OUT)

    # Repisa de exposición con chullos de alpaca de colores
    rect(img, 6, 16, w - 7, 24, WOOD_DARK.base)
    # Chullo rojo
    draw.polygon([(10, 22), (16, 16), (22, 22)], fill=rgb("d03028"))
    put_px(img, 16, 15, PALLAY_GOLD_HL) # borla
    # Chullo turquesa
    draw.polygon([(26, 22), (32, 16), (38, 22)], fill=PALLAY_TEAL_HL)
    put_px(img, 32, 15, rgb("ffffff"))
    # Chullo dorado
    draw.polygon([(42, 22), (48, 16), (54, 22)], fill=PALLAY_GOLD_HL)
    put_px(img, 48, 15, rgb("d03028"))

    # Zampoña (flauta de pan) y charanguito colgante
    for zx in (12, 15, 18):
        vline(img, zx, 26, 32 + (zx - 12), ramp("e0b868", "b88c40", "886024", "483010").base)
    rect(img, 46, 26, 52, 34, WOOD.base) # Charango
    draw.ellipse([(44, 28), (54, 34)], fill=WOOD_DARK.base)

    # Mostrador inferior con aguayo tradicional paceño (y=34..h-1)
    rect(img, 2, 34, w - 3, h - 1, rgb("a02824"))
    frame(img, 1, 33, w - 2, h - 1, OUT)
    hline(img, 2, w - 3, 38, PALLAY_GOLD_HL)
    hline(img, 2, w - 3, 42, PALLAY_TEAL_HL)
    hline(img, 2, w - 3, 46, PALLAY_GOLD)

    return outline(img)


def build_manta_artesanias():
    """Aguayo extendido en el suelo con artesanías y recuerdos andinos (48x32).
    - Manta ceremonial paceña con flecos.
    - Miniaturas de Toritos de Pucará, llamitas de lana esponjosa y amuletos.
    """
    w, h = 48, 32
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # Manta de aguayo tejida (y=6..h-1)
    for y in range(8, h - 1):
        dy = y - 8
        c = rgb("8c2020")
        if dy in (3, 11, 19):
            c = PALLAY_GOLD
        elif dy in (5, 13):
            c = PALLAY_TEAL
        elif dy in (4, 12):
            c = PALLAY_GOLD_HL
        hline(img, 4, w - 5, y, c)
    frame(img, 3, 7, w - 4, h - 1, OUT)

    # Flecos en los extremos
    for fy in range(9, h - 2, 3):
        put_px(img, 2, fy, PALLAY_GOLD)
        put_px(img, w - 4, fy, PALLAY_GOLD)

    # Artesanías sobre la manta:
    # 1. Llamita de lana blanca esponjosa con borlas rojas
    rect(img, 8, 12, 14, 20, rgb("f0ede6"))
    vline(img, 14, 8, 14, rgb("f0ede6")) # Cuello
    rect(img, 12, 6, 16, 9, rgb("f0ede6")) # Cabeza
    put_px(img, 13, 5, rgb("d42824")) # Borla en oreja
    put_px(img, 15, 7, rgb("1a1818")) # Ojo
    # Patitas
    vline(img, 9, 21, 23, rgb("dcd8d0"))
    vline(img, 13, 21, 23, rgb("dcd8d0"))

    # 2. Torito de Pucará cerámico rojo y dorado
    rect(img, 22, 12, 28, 19, rgb("c83228"))
    put_px(img, 24, 10, PALLAY_GOLD_HL) # Cuerno
    put_px(img, 27, 10, PALLAY_GOLD_HL) # Cuerno
    hline(img, 23, 27, 15, PALLAY_GOLD_HL) # Pechera decorada

    # 3. Ekeko / amuleto de la abundancia con bolsitas
    rect(img, 34, 11, 40, 18, rgb("305488")) # Ponchito azul
    rect(img, 35, 7, 39, 10, rgb("c88458")) # Rostrito
    put_px(img, 36, 5, PALLAY_GOLD_HL) # Chullito
    put_px(img, 38, 5, rgb("d42824"))
    # Canastitas y billetitos en miniatura
    put_px(img, 33, 14, PALLAY_GOLD_HL)
    put_px(img, 41, 14, rgb("58a848"))

    return outline(img)


def main():
    os.makedirs(DEST, exist_ok=True)
    items = [
        ("galeria_la_republica.png", build_galeria_la_republica()),
        ("casa_roja_colonial.png", build_casa_roja_colonial()),
        ("casona_cob.png", build_casona_cob()),
        ("reten_policial.png", build_reten_policial()),
        ("edificio_pepsi.png", build_edificio_pepsi()),
        ("calle_sagarnaga_bocacalle_real.png", build_bocacalle_sagarnaga()),
        ("puesto_ambulante_sagarnaga.png", build_puesto_ambulante_sagarnaga()),
        ("manta_artesanias.png", build_manta_artesanias()),
        ("catedral_san_francisco_grande.png", build_catedral_san_francisco_grande()),
        ("calle_sagarnaga_esquina.png", build_calle_sagarnaga_esquina()),
        ("puesto_artesanias.png", build_puesto_artesanias()),
        ("quiosco_comida_azul.png", build_quiosco_comida_azul()),
        ("quiosco_comida_abierto.png", build_quiosco_comida_abierto()),
        ("mercado_lanza.png", build_mercado_lanza()),
        ("fondo_san_francisco_sky.png", build_fondo_san_francisco_sky()),
    ]
    for name, img in items:
        out_path = os.path.join(DEST, name)
        save(img, out_path)
        print(f"Generated {out_path} ({img.width}x{img.height})")


if __name__ == "__main__":
    main()
