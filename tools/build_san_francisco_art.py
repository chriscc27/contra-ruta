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
    GLASS, GLASS_DARK, RED, BLUE, YELLOW, GREEN, FONT_PATH,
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
    """Monumental Basílica Menor de San Francisco (580x330).
    Basada fielmente en la realidad y la foto 5 de Street View:
    - Cuerpo izquierdo: Espectacular Torre Campanario de piedra de 3 cuerpos con cúpula, linterna y cruz (x=24..134).
    - Cuerpo central: Portada monumental barroco-mestiza tallada en cantería con columnas salomónicas, rosetón y nichos (x=134..434).
    - Cuerpo derecho: Fachada de piedra de conexión conventual (x=434..580).
    """
    w, h = 580, 330
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # Base de sillería de piedra andesita tallada (tonos cálidos coloniales de La Paz)
    for y in range(40, h):
        for x in range(0, w):
            c = STONE.base if (x + y * 2) % 11 != 0 else STONE.shadow
            if x % 16 == 0 or (y % 12 == 0 and (x // 16) % 2 == 0):
                c = STONE.dark
            elif y % 12 == 1:
                c = STONE.hl
            px(img, x, y, c)

    # ==========================================================================
    # 1. TORRE CAMPANARIO MONUMENTAL (A LA IZQUIERDA: x=24..134, y=10..h-1)
    # ==========================================================================
    tx1, tx2 = 24, 134
    tc = (tx1 + tx2) // 2  # x=79

    # Cúpula superior, linterna y cruz de hierro (y=8..52)
    # Cruz de hierro forjado
    vline(img, tc, 6, 22, IRON.hl)
    hline(img, tc - 4, tc + 4, 11, IRON.hl)
    put_px(img, tc, 5, ramp("f8dc72", "d8ac2a", "a07a18", "60480a").hl)  # Remate dorado
    # Linterna con cupulino
    rect(img, tc - 6, 22, tc + 6, 32, STONE.hl)
    frame(img, tc - 7, 21, tc + 7, 33, OUT)
    for lx in (tc - 4, tc + 4):
        vline(img, lx, 24, 30, DARK_CONCRETE.dark)
    # Cúpula de media naranja barroca
    draw.ellipse((tc - 32, 28, tc + 32, 60), fill=STONE.shadow, outline=OUT)
    draw.chord((tc - 32, 28, tc + 32, 60), start=180, end=360, fill=STONE.hl)
    # Nervaduras de la cúpula
    for nx in (tc - 20, tc, tc + 20):
        draw.line([(nx, 30), (nx, 54)], fill=STONE.shadow)

    # 3er cuerpo de la torre (Campanario menor superior, y=56..112)
    rect(img, tx1 + 10, 56, tx2 - 10, 112, STONE.base)
    frame(img, tx1 + 9, 55, tx2 - 9, 113, OUT)
    # Cornisa saliente
    rect(img, tx1 + 6, 106, tx2 - 6, 113, STONE.hl)
    hline(img, tx1 + 5, tx2 - 5, 106, STONE.hl)
    # Arcos gemelos para campanas menores
    for ax in (tx1 + 20, tx1 + 60):
        draw.chord((ax, 64, ax + 24, 94), start=180, end=360, fill=DARK_CONCRETE.dark)
        rect(img, ax, 79, ax + 24, 102, DARK_CONCRETE.dark)
        frame(img, ax - 1, 63, ax + 25, 103, STONE.hl)
        # Campana de bronce colonial con yugo
        rect(img, ax + 4, 76, ax + 20, 80, WOOD_DARK.base)
        rect(img, ax + 6, 81, ax + 18, 95, ramp("e0b854", "b89030", "88641c", "503c10").base)
        px(img, ax + 12, 98, IRON.hl)  # Badajo

    # 2do cuerpo de la torre (Campanario mayor de San Francisco, y=113..196)
    rect(img, tx1 + 4, 113, tx2 - 4, 196, STONE.base)
    frame(img, tx1 + 3, 112, tx2 - 3, 197, OUT)
    # Pilastras en esquinas
    for px_pos in (tx1 + 6, tx2 - 16):
        rect(img, px_pos, 114, px_pos + 8, 195, STONE.hl)
        vline(img, px_pos + 9, 114, 195, STONE.shadow)
    # Cornisa intermedia
    rect(img, tx1 + 2, 188, tx2 - 2, 196, STONE.hl)
    # Gran arco central de la Campana Mayor de la Basílica
    bx = tc - 20
    draw.chord((bx, 124, bx + 40, 166), start=180, end=360, fill=DARK_CONCRETE.dark)
    rect(img, bx, 145, bx + 40, 182, DARK_CONCRETE.dark)
    frame(img, bx - 2, 122, bx + 42, 184, STONE.hl)
    # Gran campana colonial de bronce con yugo de madera
    rect(img, bx + 6, 140, bx + 34, 146, WOOD_DARK.base)
    rect(img, bx + 9, 147, bx + 31, 172, ramp("f0c860", "c89c38", "986e20", "5c4210").base)
    hline(img, bx + 7, bx + 33, 172, ramp("f0c860", "c89c38", "986e20", "5c4210").hl)
    px(img, tc, 176, IRON.hl)

    # 1er cuerpo / base de la torre (y=197..h-1)
    rect(img, tx1, 197, tx2, h - 1, STONE.base)
    frame(img, tx1 - 1, 196, tx2 + 1, h - 1, OUT)
    # Balcón de piedra con baranda
    rect(img, tx1 - 4, 194, tx2 + 4, 202, STONE.hl)
    for kx in range(tx1, tx2, 8):
        vline(img, kx, 194, 202, STONE.shadow)
    # Nicho inferior con estatua tallada de San Francisco de Asís
    draw.chord((tc - 14, 222, tc + 14, 256), start=180, end=360, fill=DARK_CONCRETE.dark)
    rect(img, tc - 14, 239, tc + 14, 290, DARK_CONCRETE.dark)
    frame(img, tc - 16, 220, tc + 16, 292, STONE.hl)
    # Escultura en piedra
    rect(img, tc - 9, 248, tc + 9, 286, WHITE_PAINT.shadow)
    put_px(img, tc, 242, ramp("f8dc72", "d8ac2a", "a07a18", "60480a").hl)  # Aureola

    # ==========================================================================
    # 2. CUERPO CENTRAL: FACHADA BARROCO-MESTIZA (x=134..434, y=48..h-1)
    # ==========================================================================
    cx1, cx2 = 134, 434
    cc = (cx1 + cx2) // 2  # x=284

    # Frontispicio superior curvilíneo barroco mestizo (y=48..116)
    draw.chord((cc - 86, 50, cc + 86, 122), start=180, end=360, fill=STONE.base)
    # Cruz central de piedra
    vline(img, cc, 38, 54, IRON.hl)
    hline(img, cc - 4, cc + 4, 43, IRON.hl)
    # Pináculos / remates piramidales con esferas
    for pin_x in (cx1 + 16, cc - 90, cc + 90, cx2 - 16):
        draw.polygon([(pin_x, 48), (pin_x - 4, 62), (pin_x + 4, 62)], fill=STONE.hl)
        put_px(img, pin_x, 46, STONE.hl)
    # Medallón barroco central con motivo franciscano
    draw.ellipse((cc - 18, 72, cc + 18, 106), fill=DARK_CONCRETE.dark, outline=STONE.hl)
    draw.ellipse((cc - 12, 78, cc + 12, 100), fill=STONE.shadow)

    # Gran cornisa tallada
    rect(img, cx1, 116, cx2, 126, STONE.hl)
    hline(img, cx1, cx2, 126, STONE.shadow)
    hline(img, cx1, cx2, 127, OUT)

    # Nivel Coral Superior (y=128..206): Gran Ventanal Choral Barroco y Hornacinas
    # Gran Ventanal coral central tallado en cantería
    wx = cc - 26
    draw.chord((wx, 134, wx + 52, 186), start=180, end=360, fill=GLASS_DARK.dark)
    rect(img, wx, 160, wx + 52, 198, GLASS_DARK.dark)
    frame(img, wx - 3, 132, wx + 55, 200, STONE.hl)
    # Rosetón barroco con vitral emplomado
    draw.ellipse((wx + 10, 146, wx + 42, 178), fill=GLASS.hl, outline=STONE.shadow)
    draw.line([(wx + 10, 162), (wx + 42, 162)], fill=DARK_CONCRETE.dark)
    draw.line([(wx + 26, 146), (wx + 26, 178)], fill=DARK_CONCRETE.dark)

    # Nichos de santos a los lados del ventanal coral
    for nx in (cc - 72, cc + 52):
        draw.chord((nx, 144, nx + 20, 170), start=180, end=360, fill=DARK_CONCRETE.dark)
        rect(img, nx, 157, nx + 20, 196, DARK_CONCRETE.dark)
        frame(img, nx - 2, 142, nx + 22, 198, STONE.hl)
        rect(img, nx + 5, 162, nx + 15, 192, WHITE_PAINT.shadow)  # Estatua

    # Cornisa intermedia tallada
    rect(img, cx1, 206, cx2, 216, STONE.hl)
    hline(img, cx1, cx2, 216, STONE.shadow)
    hline(img, cx1, cx2, 217, OUT)

    # Nivel Inferior: Gran Portada Monumental y Columnas Salomónicas (y=218..h-1)
    # Columnas salomónicas talladas (triple columna a cada lado con espirales de flora andina)
    for col_x in (cc - 110, cc - 88, cc - 66, cc + 56, cc + 78, cc + 100):
        rect(img, col_x, 218, col_x + 10, h - 8, STONE.hl)
        for cy in range(220, h - 8, 8):
            hline(img, col_x, col_x + 10, cy, STONE.shadow)
            put_px(img, col_x + 5, cy + 2, STONE.hl)

    # Gran Portal Arqueado de Medio Punto de la Basílica (x=cc-46..cc+46, y=224..h-1)
    port_x1, port_x2 = cc - 46, cc + 46
    draw.chord((port_x1, 224, port_x2, 290), start=180, end=360, fill=DARK_CONCRETE.dark)
    rect(img, port_x1, 257, port_x2, h - 1, DARK_CONCRETE.dark)
    frame(img, port_x1 - 4, 220, port_x2 + 4, h - 1, STONE.hl)
    # Arquivoltas labradas concéntricas
    draw.chord((port_x1 + 6, 230, port_x2 - 6, 292), start=180, end=360, fill=DARK_CONCRETE.dark)
    frame(img, port_x1 + 5, 228, port_x2 - 5, h - 1, STONE.base)

    # Monumental Portón colonial de dos hojas de madera maciza con tachones de bronce
    rect(img, port_x1 + 8, 260, port_x2 - 8, h - 1, WOOD_DARK.base)
    vline(img, cc, 260, h - 1, OUT)  # División central
    for gy in range(266, h - 8, 14):
        for gx in (port_x1 + 16, port_x1 + 28, port_x2 - 28, port_x2 - 16):
            px(img, gx, gy, ramp("e8c46c", "b89840", "806420", "503c10").hl)  # Clavos dorados

    # Gradas de piedra del atrio en la base de la portada
    for st in range(4):
        gy = h - 8 + st * 2
        hline(img, cx1 + 20 - st * 10, cx2 - 20 + st * 10, gy, STONE.hl)

    # ==========================================================================
    # 3. CUERPO DERECHO: CONEXIÓN CONVENTUAL (x=434..580, y=90..h-1)
    # ==========================================================================
    rect(img, cx2, 90, w - 1, h - 1, STONE.base)
    # Balustrada superior
    rect(img, cx2, 90, w - 1, 98, STONE.hl)
    for bx in range(cx2 + 4, w - 4, 8):
        vline(img, bx, 90, 98, STONE.shadow)

    # Ventanas coloniales enrejadas del piso superior
    for vx in (456, 514):
        window(img, vx, 120, 32, 42, GLASS_DARK, STONE, panes=4)
        for rx in range(vx + 3, vx + 30, 6):
            vline(img, rx, 120, 161, IRON.hl)

    # Puerta menor conventual
    door(img, 480, 230, 42, h - 231, WOOD_DARK, glass_top=False)
    # Placa tallada
    sign(img, 460, 206, 80, 15, "CONVENTO SAN FRANCISCO", ramp("3a2e24", "2a2018", "1c140e", "0e0a06"), rgb("f4dc90"))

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
    """Fondo panorámico de cielo andino paceño y siluetas urbanas (640x320).
    - Cielo azul andino limpio de mañana.
    - Silueta distante del nevado Illimani en el horizonte.
    - Siluetas lejanas de torres del centro paceño (y=190..270), sin invadir el suelo.
    """
    w, h = 640, 320
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Gradiente del cielo andino paceño (de azul cobalto profundo a azul celeste puro)
    for y in range(h):
        factor = y / float(h)
        r = int(48 * (1.0 - factor) + 165 * factor)
        g = int(100 * (1.0 - factor) + 210 * factor)
        b = int(185 * (1.0 - factor) + 244 * factor)
        hline(img, 0, w - 1, y, (r, g, b, 255))

    # 2. Silueta distante del Nevado Illimani (picos nevados icónicos de La Paz)
    snow = (245, 248, 255, 255)
    rock = (140, 165, 195, 255)
    draw.polygon([(420, 225), (460, 178), (480, 188), (510, 172), (540, 190), (570, 176), (610, 225)], fill=rock)
    draw.polygon([(450, 192), (460, 178), (470, 192)], fill=snow)
    draw.polygon([(498, 186), (510, 172), (522, 186)], fill=snow)
    draw.polygon([(558, 188), (570, 176), (582, 188)], fill=snow)

    # 3. Siluetas lejanas de rascacielos y torres del centro paceño (y=190..260)
    skyline_col1 = (115, 155, 195, 255)
    buildings = [
        (20, 208, 44), (80, 198, 38), (140, 212, 48), (220, 192, 42), (280, 205, 46),
        (350, 196, 40), (410, 210, 36)
    ]
    for bx, by, bw in buildings:
        rect(img, bx, by, bx + bw, 260, skyline_col1)
        vline(img, bx + bw // 2, by - 10, by, skyline_col1)
        for vy in range(by + 8, 256, 12):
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


def build_convento_san_francisco_largo():
    """Edificio largo del Convento de San Francisco y Casa de la Cultura Franz Tamayo detrás (440x240).
    Basado exactamente en la foto 5 del usuario:
    - En segundo plano: Fachada moderna de vidrio oscuro y parteluces de la Casa de la Cultura (x=40..390, y=14..86).
    - En primer plano: Fachada larga de sillería de piedra del Convento de San Francisco / Museo (x=0..440, y=60..h-1).
      - Balustrada de piedra con copones tallados a lo largo del alero.
      - 2do Piso: Rítmica hilera de ventanales coloniales regulares con molduras de piedra y rejas de hierro forjado.
      - Medallón escultórico central de piedra barroca con relieve.
      - 1er Piso: Arcos de piedra, portal de acceso al Museo de San Francisco y zócalo de la explanada.
    """
    w, h = 440, 240
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. EDIFICIO TRASERO: CASA DE LA CULTURA FRANZ TAMAYO (Ventanales oscuros, foto 5)
    cc_x1, cc_x2 = 40, 390
    rect(img, cc_x1, 14, cc_x2, 22, CONCRETE.base)
    hline(img, cc_x1, cc_x2, 14, CONCRETE.hl)
    hline(img, cc_x1, cc_x2, 22, OUT)
    # Muro cortina de vidrio oscuro y parteluces metálicos
    rect(img, cc_x1 + 4, 23, cc_x2 - 4, 86, GLASS_DARK.dark)
    for vx in range(cc_x1 + 4, cc_x2 - 4, 14):
        vline(img, vx, 23, 86, DARK_CONCRETE.base)
        vline(img, vx + 1, 23, 86, DARK_CONCRETE.dark)
    for fy in (44, 65):
        hline(img, cc_x1 + 4, cc_x2 - 4, fy, DARK_CONCRETE.hl)

    # 2. EDIFICIO DELANTERO: CONVENTO / MUSEO DE SAN FRANCISCO (Piedra colonial, foto 5)
    for y in range(60, h):
        for x in range(0, w):
            c = STONE.base if (x + y * 2) % 11 != 0 else STONE.shadow
            if x % 16 == 0 or (y % 12 == 0 and (x // 16) % 2 == 0):
                c = STONE.dark
            elif y % 12 == 1:
                c = STONE.hl
            px(img, x, y, c)

    # Balustrada superior de piedra con copones
    rect(img, 0, 60, w - 1, 70, STONE.hl)
    hline(img, 0, w - 1, 60, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 70, STONE.shadow)
    for bx in range(6, w - 6, 8):
        vline(img, bx, 62, 69, STONE.shadow)
    for px_pos in range(20, w - 20, 48):
        draw.polygon([(px_pos, 52), (px_pos - 4, 60), (px_pos + 4, 60)], fill=STONE.hl)
        put_px(img, px_pos, 50, STONE.hl)

    # 2do Piso: Hilera de 6 ventanales coloniales regulares con rejas (foto 5)
    win_xs = [28, 88, 148, 256, 316, 376]
    for wx in win_xs:
        window(img, wx, 82, 32, 42, GLASS_DARK, STONE, panes=4)
        rect(img, wx - 2, 78, wx + 33, 81, STONE.hl)
        for rx in range(wx + 3, wx + 30, 6):
            vline(img, rx, 82, 123, IRON.hl)

    # Medallón central de piedra tallada (reloj / escudo conventual, foto 5)
    med_cx = 202
    draw.ellipse((med_cx - 20, 84, med_cx + 20, 124), fill=DARK_CONCRETE.dark, outline=STONE.hl)
    draw.ellipse((med_cx - 14, 90, med_cx + 14, 118), fill=STONE.shadow)
    draw.ellipse((med_cx - 8, 96, med_cx + 8, 112), fill=STONE.hl)
    vline(img, med_cx, 98, 108, IRON.hl)
    hline(img, med_cx - 4, med_cx + 4, 104, IRON.hl)

    # Cornisa divisoria de planta
    rect(img, 0, 138, w - 1, 146, STONE.hl)
    hline(img, 0, w - 1, 138, STONE.hl)
    hline(img, 0, w - 1, 146, STONE.shadow)
    hline(img, 0, w - 1, 147, OUT)

    # Planta baja: Portales arqueados y acceso al Museo de San Francisco
    portal_x1, portal_x2 = 176, 228
    draw.chord((portal_x1, 156, portal_x2, 204), start=180, end=360, fill=DARK_CONCRETE.dark)
    rect(img, portal_x1, 180, portal_x2, h - 1, DARK_CONCRETE.dark)
    frame(img, portal_x1 - 3, 154, portal_x2 + 3, h - 1, STONE.hl)
    rect(img, portal_x1 + 4, 184, portal_x2 - 4, h - 1, WOOD_DARK.base)
    vline(img, (portal_x1 + portal_x2) // 2, 184, h - 1, OUT)

    # Letrero tallado en piedra: "MUSEO SAN FRANCISCO"
    sign(img, portal_x1 - 10, 148, portal_x2 - portal_x1 + 20, 14, "MUSEO SAN FRANCISCO", ramp("2c241c", "1e1812", "120e0a", "080604"), rgb("f4dc90"))

    # Ventanas arqueadas inferiores en planta baja
    for ax in (36, 100, 304, 368):
        draw.chord((ax, 162, ax + 28, 194), start=180, end=360, fill=GLASS_DARK.dark)
        rect(img, ax, 178, ax + 28, 220, GLASS_DARK.dark)
        frame(img, ax - 2, 160, ax + 30, 222, STONE.hl)
        for rx in range(ax + 3, ax + 26, 6):
            vline(img, rx, 164, 219, IRON.hl)

    rect(img, 0, h - 8, w - 1, h - 1, STONE.shadow)
    hline(img, 0, w - 1, h - 8, STONE.hl)

    return outline(img)


def build_mercado_lanza():
    """Gran edificio escalonado del Mercado Lanza con rampas, pantalla gigante y letrero rojo (440x240).
    Basado estrictamente en las fotos 2, 3 y 4 del usuario:
    - En la azotea derecha: Gigantescas letras rojas tridimensionales 'MERCADO LANZA'.
    - En la azotea izquierda: Estructura metálica con gran pantalla LED digital (Samsung / publicidad).
    - Niveles escalonados de hormigón y ventanales panorámicos de comedores y jugos.
    - Rampas exteriores peatonales icónicas con barandas metálicas.
    - Planta baja con rejas verdes de ingreso ('INGRESO') y jardineras con arbustos al frente.
    """
    w, h = 440, 240
    img = new(w, h)
    draw = ImageDraw.Draw(img)
    LANZA_CONCRETE = ramp("f2f4f8", "d8dce4", "aab2c2", "767e8e")
    LANZA_ROOF = ramp("c8ccd6", "a4abb8", "808898", "5c6474")

    # 1. PANTALLA GIGANTE LED / BILLBOARD (Azotea izquierda: x=20..150, y=8..52, foto 4)
    # Andamiaje / estructura metálica
    for sx in (26, 56, 86, 116, 144):
        draw.line([(sx, 12), (sx, 54)], fill=IRON.hl)
        draw.line([(sx - 4, 12), (sx + 4, 54)], fill=IRON.dark)
    # Pantalla LED azul con marco metálico
    rect(img, 24, 12, 146, 50, rgb("16408a"))
    frame(img, 23, 11, 147, 51, METAL.hl)
    frame(img, 22, 10, 148, 52, OUT)
    # Brillo de matriz de píxeles
    for py in range(16, 48, 4):
        hline(img, 28, 142, py, rgb("2258b8"))
    # Letras 'SAMSUNG' en la pantalla LED (foto 4)
    text(img, 62, 28, "SAMSUNG", rgb("ffffff"), shadow=rgb("0a2050"))

    # 2. LETRAS ROJAS GIGANTES 3D 'MERCADO LANZA' (Azotea derecha: x=176..424, y=14..48, fotos 3 y 4)
    f_large = ImageFont.truetype(FONT_PATH, 28)
    # Sombra 3D profunda
    draw.text((182, 18), "MERCADO LANZA", font=f_large, fill=rgb("580c0c"))
    draw.text((181, 17), "MERCADO LANZA", font=f_large, fill=rgb("8c1414"))
    # Base roja vibrante y bisel
    draw.text((180, 16), "MERCADO LANZA", font=f_large, fill=rgb("d82420"))
    draw.text((180, 15), "MERCADO LANZA", font=f_large, fill=rgb("f85048"))

    # Mástil central con bandera boliviana
    draw.line((164, 4, 164, 52), fill=IRON.hl)
    rect(img, 165, 6, 178, 11, RED.base)
    rect(img, 165, 12, 178, 17, YELLOW.base)
    rect(img, 165, 18, 178, 23, GREEN.base)
    frame(img, 164, 5, 179, 24, OUT)

    # 3. NIVEL 3: TERRAZA SUPERIOR Y COMEDORES (y=52..112, x=24..426)
    rect(img, 24, 52, 426, 112, LANZA_CONCRETE.base)
    frame(img, 23, 51, 427, 113, OUT)
    hline(img, 24, 426, 52, LANZA_CONCRETE.hl)
    # Alero y parasol de hormigón
    rect(img, 20, 50, 430, 56, LANZA_ROOF.base)
    hline(img, 20, 430, 50, LANZA_ROOF.hl)
    # Ventanales panorámicos corridos
    for wx in range(32, 416, 32):
        window(img, wx, 62, 28, 42, GLASS, WHITE_PAINT, panes=2)
        # Puestos de jugos y siluetas
        rect(img, wx + 2, 88, wx + 26, 102, ramp("f0a830", "c87818", "904808", "502404").base)

    # 4. NIVEL 2: RAMPA PEATONAL EXTERIOR Y SEGUNDO PISO (y=112..174, x=10..434)
    rect(img, 10, 112, 434, 174, LANZA_CONCRETE.base)
    frame(img, 9, 111, 435, 175, OUT)
    hline(img, 10, 434, 112, LANZA_CONCRETE.hl)

    # Rampa peatonal diagonal exterior (rasgo emblemático del Mercado Lanza, foto 3)
    draw.polygon([(10, 164), (180, 114), (180, 122), (10, 172)], fill=LANZA_CONCRETE.shadow)
    # Baranda metálica con barrotes
    draw.line([(10, 160), (180, 110)], fill=IRON.hl)
    for rx in range(16, 178, 16):
        ry = int(160 - (rx - 10) * (50.0 / 170.0))
        draw.line([(rx, ry), (rx, ry + 8)], fill=IRON.hl)

    # Segunda rampa inclinada opuesta
    draw.polygon([(434, 164), (270, 114), (270, 122), (434, 172)], fill=LANZA_CONCRETE.shadow)
    draw.line([(434, 160), (270, 110)], fill=IRON.hl)
    for rx in range(276, 430, 16):
        ry = int(110 + (rx - 270) * (50.0 / 164.0))
        draw.line([(rx, ry), (rx, ry + 8)], fill=IRON.hl)

    # Ventanales del nivel 2
    for wx in (190, 222, 254):
        window(img, wx, 124, 28, 42, GLASS, WHITE_PAINT, panes=2)
        rect(img, wx + 2, 148, wx + 26, 164, ramp("e88828", "b85810", "803808", "4c2004").base)

    # Letrero institucional
    sign(img, 130, 116, 180, 14, "MERCADO MUNICIPAL LANZA", ramp("2c3440", "1e2430", "141822", "0a0c12"), rgb("ffffff"))

    # 5. NIVEL 1: PLANTA BAJA CON REJAS VERDES DE INGRESO (y=174..224, fotos 3 y 4)
    rect(img, 0, 174, w - 1, 224, LANZA_CONCRETE.shadow)
    hline(img, 0, w - 1, 174, LANZA_CONCRETE.hl)
    for ax in (30, 140, 250, 350):
        rect(img, ax, 180, ax + 66, 224, rgb("161c24"))
        frame(img, ax - 1, 179, ax + 67, 224, OUT)
        # Portón y rejas verticales verde esmeralda (foto 3)
        for gx in range(ax + 3, ax + 64, 4):
            vline(img, gx, 182, 223, GREEN.base)
        rect(img, ax + 2, 180, ax + 64, 188, GREEN.dark)
        text(img, ax + 14, 192, "INGRESO", rgb("f8dc72"))

    # 6. JARDINERA Y ARBUSTOS FRONTALES CON ALAMBRADO (y=222..h-1, foto 4)
    # Zócalo y césped verde
    rect(img, 0, 222, w - 1, h - 1, rgb("3c7832"))
    hline(img, 0, w - 1, 222, rgb("5ca84a"))
    # Arbustos redondeados (foto 4)
    for bx in range(16, w - 16, 36):
        draw.ellipse((bx - 10, 218, bx + 10, 234), fill=GREEN.dark, outline=OUT)
        draw.chord((bx - 10, 218, bx + 10, 234), start=180, end=360, fill=GREEN.base)
        put_px(img, bx, 220, GREEN.hl)
    # Alambrado ornamental arqueado (foto 4)
    for fx in range(4, w - 4, 12):
        draw.arc((fx, 216, fx + 12, 228), start=180, end=360, fill=IRON.hl)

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

    # 4. Tejidos y aguayos multicolores colgados en las paredes laterales superiores
    for ty in (68,):
        rect(img, 2, ty, 20, ty + 36, rgb("a82828"))
        frame(img, 1, ty - 1, 21, ty + 37, OUT)
        hline(img, 2, 20, ty + 6, PALLAY_GOLD_HL)
        hline(img, 2, 20, ty + 8, PALLAY_TEAL_HL)
        hline(img, 2, 20, ty + 16, PALLAY_GOLD)
        hline(img, 2, 20, ty + 24, PALLAY_TEAL)
        hline(img, 2, 20, ty + 28, PALLAY_GOLD_HL)
        for fx in range(3, 20, 3):
            vline(img, fx, ty + 37, ty + 40, PALLAY_GOLD)

    # Pared derecha: farol colonial paceño de hierro forjado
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
    """Puesto ambulante de artesanías VERTICAL para la acera de Calle Sagárnaga (34x72).
    Orientado en vertical siguiendo el descenso de la calle:
    - Toldo superior de aguayo andino con caída hacia la calzada (y=0..16).
    - Estantería vertical de madera adosada a la pared izquierda (x=2..32, y=16..54).
    - Filas verticales de chullos de alpaca, zampoñas de caña y telares andinos.
    - Cajón mostrador inferior de madera con aguayo frontal y flecos dorados (y=54..h-1).
    """
    w, h = 34, 72
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Toldo superior inclinado de aguayo tradicional andino (y=0..16)
    for y in range(0, 15):
        c = rgb("b83228") if y % 4 != 0 else rgb("e09828")
        hline(img, 2, w - 3, y, c)
    frame(img, 1, 0, w - 2, 15, OUT)
    hline(img, 2, w - 3, 4, PALLAY_GOLD_HL)
    hline(img, 2, w - 3, 8, PALLAY_TEAL_HL)
    hline(img, 2, w - 3, 12, PALLAY_GOLD)

    # Postes verticales de madera
    rect(img, 2, 15, 5, h - 1, WOOD.base)
    rect(img, w - 6, 15, w - 3, h - 1, WOOD.base)
    vline(img, 2, 15, h - 1, OUT); vline(img, 5, 15, h - 1, OUT)
    vline(img, w - 6, 15, h - 1, OUT); vline(img, w - 3, 15, h - 1, OUT)

    # 2. Nivel 1 (y=16..30): Fila vertical de chullos de alpaca
    rect(img, 6, 16, w - 7, 30, WOOD_DARK.base)
    # Chullo rojo
    draw.polygon([(8, 22), (13, 16), (18, 22)], fill=rgb("d03028"))
    put_px(img, 13, 15, PALLAY_GOLD_HL)
    # Chullo turquesa
    draw.polygon([(20, 22), (25, 16), (30, 22)], fill=PALLAY_TEAL_HL)
    put_px(img, 25, 15, rgb("ffffff"))
    # Chullo dorado
    draw.polygon([(14, 29), (19, 23), (24, 29)], fill=PALLAY_GOLD_HL)
    put_px(img, 19, 22, rgb("d03028"))

    # Estante separador de madera
    rect(img, 4, 31, w - 5, 33, WOOD.hl)
    hline(img, 4, w - 5, 33, OUT)

    # 3. Nivel 2 (y=34..50): Zampoñas de caña y charanguito colgante
    rect(img, 6, 34, w - 7, 50, WOOD_DARK.shadow)
    # Zampoña (tubos de caña verticales)
    for zx in (8, 11, 14, 17):
        vline(img, zx, 36, 42 + (zx - 8), ramp("e0b868", "b88c40", "886024", "483010").base)
    # Charango de madera
    rect(img, 22, 36, 28, 48, WOOD.base)
    draw.ellipse([(20, 40), (30, 48)], fill=WOOD_DARK.base)
    vline(img, 25, 36, 48, IRON.hl)

    # Estante separador de madera
    rect(img, 4, 51, w - 5, 53, WOOD.hl)
    hline(img, 4, w - 5, 53, OUT)

    # 4. Mostrador inferior con aguayo frontal y flecos (y=54..h-1)
    rect(img, 2, 54, w - 3, h - 3, rgb("a02824"))
    frame(img, 1, 53, w - 2, h - 2, OUT)
    hline(img, 2, w - 3, 58, PALLAY_GOLD_HL)
    hline(img, 2, w - 3, 62, PALLAY_TEAL_HL)
    hline(img, 2, w - 3, 66, PALLAY_GOLD)
    # Flecos inferiores
    for fx in range(3, w - 3, 3):
        vline(img, fx, h - 2, h - 1, PALLAY_GOLD)

    return outline(img)


def build_manta_artesanias():
    """Aguayo ceremonial extendido en el suelo VERTICAL para Calle Sagárnaga (30x68).
    Orientado en vertical siguiendo el descenso de la calle:
    - Base de aguayo ceremonial tejida en lana roja con franjas pallay oro y turquesa.
    - Flecos en los extremos superior e inferior.
    - Recuerdos andinos alineados en vertical:
      1. Llamita de lana blanca esponjosa con borlas rojas (y=8..22).
      2. Torito de Pucará cerámico rojo y dorado (y=25..37).
      3. Ekeko / amuleto andino con billetitos y chullo (y=39..51).
      4. Zampoña en miniatura y vasija de barro paceña (y=53..61).
    """
    w, h = 30, 68
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # Manta de aguayo tejida vertical (y=4..64)
    for y in range(4, 64):
        c = rgb("922020")
        if y in (12, 13, 26, 27, 40, 41, 54, 55):
            c = PALLAY_GOLD
        elif y in (14, 28, 42, 56):
            c = PALLAY_TEAL
        elif y in (11, 25, 39, 53):
            c = PALLAY_GOLD_HL
        hline(img, 3, w - 4, y, c)
    frame(img, 2, 3, w - 3, 64, OUT)

    # Franjas verticales laterales de pallay
    vline(img, 4, 4, 63, PALLAY_GOLD_HL)
    vline(img, w - 5, 4, 63, PALLAY_GOLD_HL)

    # Flecos en los extremos superior e inferior
    for fx in range(3, w - 3, 3):
        vline(img, fx, 0, 3, PALLAY_GOLD)
        vline(img, fx, 64, 67, PALLAY_GOLD)

    # 1. LLAMITA DE LANA BLANCA ESPONJOSA CON BORLAS ROJAS (y=8..22)
    # Cuerpo lanudo blanco
    rect(img, 10, 14, 18, 20, rgb("f2eee8"))
    # Cuello largo hacia arriba
    rect(img, 15, 9, 18, 14, rgb("f2eee8"))
    # Cabeza y orejas
    rect(img, 13, 7, 19, 10, rgb("f2eee8"))
    put_px(img, 14, 6, rgb("d82420"))  # Borla roja en la oreja
    put_px(img, 16, 8, rgb("1c1818"))  # Ojo
    # Patitas
    vline(img, 11, 21, 23, rgb("dcd8d0"))
    vline(img, 17, 21, 23, rgb("dcd8d0"))

    # 2. TORITO DE PUCARÁ CERÁMICO ROJO Y DORADO (y=25..37)
    rect(img, 8, 28, 20, 35, rgb("c82824"))
    put_px(img, 10, 26, PALLAY_GOLD_HL)  # Cuerno izquierdo
    put_px(img, 18, 26, PALLAY_GOLD_HL)  # Cuerno derecho
    hline(img, 10, 18, 30, PALLAY_GOLD_HL)  # Collar decorado
    put_px(img, 14, 32, rgb("f8f6f0"))  # Detalle floral blanco

    # 3. EKEKO / AMULETO DE LA ABUNDANCIA (y=39..51)
    rect(img, 9, 43, 19, 49, rgb("2e5488"))  # Poncho azul
    rect(img, 11, 40, 17, 43, rgb("c88458"))  # Rostro
    put_px(img, 12, 38, PALLAY_GOLD_HL)  # Chullo
    put_px(img, 14, 38, rgb("d82420"))
    # Bolsitas de abundancia y billetitos
    put_px(img, 7, 45, PALLAY_GOLD_HL)
    put_px(img, 21, 45, rgb("4ca040"))
    put_px(img, 14, 48, rgb("e09028"))

    # 4. MINI ZAMPOÑA Y VASIJA DE BARRO (y=53..61)
    for zx in (7, 9, 11, 13):
        vline(img, zx, 54, 57 + (zx - 7), ramp("e0b868", "b88c40", "886024", "483010").base)
    # Vasija de barro
    draw.ellipse((17, 54, 23, 60), fill=TERRACOTTA.base, outline=OUT)
    put_px(img, 20, 56, PALLAY_GOLD_HL)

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
        ("convento_san_francisco_largo.png", build_convento_san_francisco_largo()),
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
