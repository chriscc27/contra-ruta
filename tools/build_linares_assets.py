"""Generador de assets para el escenario Calle Linares de Noche (Contra-Ruta).

Genera:
- Canopia de sombrillas multicolores con pompones y cables de acero.
- Sombrillas individuales (amarilla, roja, verde, azul, morada) con borlas de lana.
- Canopia de aguayos andinos suspendidos.
- 10 fachadas coloniales y negocios reales de Calle Linares.
- 4 murales andinos urbanos (Street Art Paceño).

Salida:
- assets/sprites/props/linares/*.png
- assets/sprites/props/murals/*.png
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (
    OUT, OUT_SOFT, Ramp, ramp, rgb, new, px, rect, hline, vline, frame, bevel,
    plaster, bricks, tiles_roof, tin_roof, window, shutters, iron_balcony,
    wooden_balcony, door, rolling_shutter, awning, sign, text, text_size,
    darker, lighter, outline, save,
    WHITE_PAINT, CREAM, OCHRE, TERRACOTTA, COLONIAL_BLUE, COLONIAL_GREEN, PINK,
    CONCRETE, DARK_CONCRETE, GLASS, GLASS_DARK, BRICK, WOOD, WOOD_DARK, IRON,
    TILE_ROOF, TIN, STONE, METAL, RED, BLUE, YELLOW, GREEN, ORANGE, TEAL,
    BLACK_PAINT, SILVER,
)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LINARES_DIR = os.path.join(ROOT, "assets", "sprites", "props", "linares")
MURALS_DIR = os.path.join(ROOT, "assets", "sprites", "props", "murals")
os.makedirs(LINARES_DIR, exist_ok=True)
os.makedirs(MURALS_DIR, exist_ok=True)

FONT_PATH = os.path.join(ROOT, "assets", "fonts", "m5x7", "m5x7.ttf")


def draw_pompoms(img, cx, cy, colors, count=5, length=12):
    """Dibuja tiras de pompones de lana andina colgantes con pequeñas borlas."""
    for i in range(count):
        ox = (i - count // 2) * 4
        x = cx + ox
        # Hilo colgante
        for y in range(cy, cy + length):
            if (y - cy) % 2 == 0:
                px(img, x, y, (220, 210, 190, 255))
        # Pompones redondos de colores
        c = colors[i % len(colors)]
        py = cy + length - 2
        rect(img, x - 1, py, x + 1, py + 2, c)
        px(img, x, py - 1, lighter(c, 1.2))
        px(img, x, py + 3, darker(c, 0.7))


def make_single_umbrella(color_name, c_ramp):
    """Crea una sombrilla individual 48x48 vista 3/4 desde arriba/frontal."""
    w, h = 48, 48
    img = new(w, h)
    cx, top = 24, 6
    half = 18

    # Cúpula de la sombrilla en gajos
    for row in range(12):
        span = int(half * math.sin((row + 2) / 14.0 * (math.pi / 2)))
        y = top + row
        for x in range(cx - span, cx + span + 1):
            rel_x = x - cx
            # Gajos alternados de sombra y luz
            gajo = (rel_x + 32) // 5
            if gajo % 2 == 0:
                col = c_ramp.hl if row < 4 else c_ramp.base
            else:
                col = c_ramp.base if row < 4 else c_ramp.shadow
            
            # Brillo superior
            if row <= 1:
                col = lighter(col, 1.25)
            # Borde curvo
            if abs(rel_x) == span:
                col = OUT_SOFT
            px(img, x, y, col)

    # Varillas y luces LED en el borde inferior
    led_color = (255, 245, 180, 255)
    for x in range(cx - half, cx + half + 1, 3):
        px(img, x, top + 12, OUT)
        # LED encendido en la punta de cada varilla
        px(img, x, top + 11, led_color)

    # Borlas y pompones colgando del centro y extremos
    pompom_palette = [RED.base, YELLOW.base, GREEN.base, BLUE.base, ORANGE.base, PINK.base]
    draw_pompoms(img, cx, top + 13, pompom_palette, count=5, length=14)

    # Punta central metálica superior
    px(img, cx, top - 1, SILVER.hl)
    px(img, cx, top - 2, SILVER.base)

    outline(img, OUT)
    return img


def make_umbrella_cluster():
    """Cluster continuo de sombrillas multicolores suspendidas con cables (192x64)."""
    w, h = 192, 64
    img = new(w, h)

    # Cables tensores horizontales
    for y in (8, 24):
        for x in range(w):
            if (x + y) % 3 != 0:
                px(img, x, y, (90, 85, 95, 200))

    colors = [
        ("amarillo", YELLOW),
        ("rojo", RED),
        ("verde", GREEN),
        ("azul", BLUE),
        ("morado", ramp("b470e0", "9040c0", "682894", "441666")),
        ("naranja", ORANGE),
    ]

    # Distribución escalonada de 5 sombrillas con solapamiento
    offsets = [
        (22, 10, colors[0][1]),
        (58, 6, colors[1][1]),
        (96, 12, colors[2][1]),
        (134, 8, colors[3][1]),
        (170, 14, colors[4][1]),
    ]

    for cx, top, c_ramp in offsets:
        sub = make_single_umbrella("", c_ramp)
        img.paste(sub, (cx - 24, top - 6), sub)

    # Guirnalda de luces LED colgantes entre sombrillas
    rng = random.Random(42)
    for x in range(10, w - 10, 8):
        gy = 28 + int(math.sin(x * 0.1) * 4)
        px(img, x, gy, (255, 240, 150, 255))
        px(img, x, gy + 1, (255, 210, 80, 200))

    return img


def make_aguayo_canopy():
    """Canopia suspendida de mantas de aguayo andino (160x48)."""
    w, h = 160, 48
    img = new(w, h)

    # Tiras de aguayo con franjas geométricas
    aguayo_stripes = [
        RED.base, ORANGE.base, YELLOW.base, GREEN.base, TEAL.base,
        COLONIAL_BLUE.base, PINK.base, RED.base, YELLOW.base
    ]

    # Módulos triangulares/romboidales
    for module_x in range(0, w, 32):
        for y in range(4, 28):
            row_span = int(14 * math.sin((y - 4) / 24.0 * math.pi))
            col = aguayo_stripes[(y // 3) % len(aguayo_stripes)]
            for x in range(module_x + 16 - row_span, module_x + 16 + row_span + 1):
                if 0 <= x < w:
                    c = col
                    # Guardas geométricas negras/blancas
                    if (x + y) % 6 == 0:
                        c = (240, 235, 220, 255)
                    elif (x - y) % 6 == 0:
                        c = (30, 24, 28, 255)
                    px(img, x, y, c)
        
        # Flecos colgantes de lana al final del rombo
        for fx in range(module_x + 10, module_x + 23, 2):
            vline(img, fx, 28, 36, (220, 180, 80, 255))
            px(img, fx, 37, (200, 50, 50, 255))

    # Cables superiores
    hline(img, 0, w - 1, 4, IRON.base)
    return img


# ==============================================================================
# FACHADAS Y NEGOCIOS DE CALLE LINARES
# ==============================================================================

def make_artesanias_illimani():
    """Fachada emblemática de Artesanías Illimani (160x144)."""
    w, h = 160, 144
    img = new(w, h)
    
    # Techo colonial
    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=12)
    # Pared crema colonial con zócalo verde petróleo
    plaster(img, 0, 15, w - 1, h - 1, CREAM, seed=7)
    # Zócalo verde
    rect(img, 0, h - 18, w - 1, h - 1, rgb("2a5c54"))
    hline(img, 0, w - 1, h - 18, rgb("3e7c72"))
    
    # Gran cartel central 'ARTESANIAS ILLIMANI'
    # Base blanca con ribete rojo y amarillo
    sign_y = 20
    rect(img, 12, sign_y, w - 13, sign_y + 18, (245, 245, 245, 255))
    frame(img, 12, sign_y, w - 13, sign_y + 18, RED.base)
    frame(img, 14, sign_y + 2, w - 15, sign_y + 16, YELLOW.base)
    # Texto 'ARTESANIAS ILLIMANI'
    text(img, 18, sign_y + 4, "ARTESANIAS ILLIMANI", BLUE.base)

    # Balcón de madera superior en piso 2
    wooden_balcony(img, 16, 44, 48, 24, r=WOOD)
    window(img, 84, 44, 26, 26, glass=GLASS, panes=4, lit=True)
    window(img, 120, 44, 26, 26, glass=GLASS, panes=4, lit=True)

    # Planta baja: Gran portal y vitrina de artesanías
    # Puerta colonial en arco
    door(img, 16, 78, 38, h - 79, r=WOOD_DARK, arch=True)
    
    # Vitrina de textiles (chompas de alpaca, aguayos)
    bevel(img, 68, 76, w - 16, h - 12, WOOD)
    rect(img, 72, 80, w - 20, h - 16, rgb("2e2428"))
    
    # Prendas dobladas en estantes y maniquíes miniatura
    garment_colors = [RED.base, YELLOW.base, COLONIAL_BLUE.base, ORANGE.base, GREEN.base, WHITE_PAINT.hl]
    for row_y in (84, 98, 112):
        hline(img, 72, w - 20, row_y + 8, WOOD.shadow)
        for gx in range(76, w - 24, 12):
            c = garment_colors[(gx + row_y) % len(garment_colors)]
            rect(img, gx, row_y, gx + 9, row_y + 6, c)
            px(img, gx + 2, row_y + 1, lighter(c, 1.3))
    
    # Faroles coloniales en las esquinas
    px(img, 8, 48, (255, 220, 120, 255))
    px(img, w - 8, 48, (255, 220, 120, 255))

    outline(img, OUT)
    return img


def make_cafe_typica():
    """Cafetería de Especialidad 'Typica del Mundo' (144x144)."""
    w, h = 144, 144
    img = new(w, h)

    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=33)
    plaster(img, 0, 15, w - 1, h - 1, ramp("e8ded0", "d4c8b6", "a89c8a", "726858"), seed=19)
    rect(img, 0, h - 16, w - 1, h - 1, rgb("3a483a"))

    # Cartel de madera con letras doradas
    sign(img, 14, 20, w - 28, 16, "TYPICA CAFE", WOOD_DARK, YELLOW.hl)

    # Balcón de hierro en segundo piso con plantas florecidas
    iron_balcony(img, 24, 46, 42)
    window(img, 26, 42, 38, 28, glass=GLASS, lit=True)
    # Macetas con flores rojas en la baranda
    for fx in (28, 38, 48, 58):
        rect(img, fx, 52, fx + 4, 55, TERRACOTTA.base)
        px(img, fx + 2, 51, RED.hl)

    window(img, 86, 42, 38, 28, glass=GLASS, panes=4, lit=True)

    # Planta baja: entrada de cafetería con ventanal cálido
    door(img, 16, 78, 34, h - 79, r=WOOD, arch=True)
    
    # Gran ventana de tostaduría con mesas y tazas
    bevel(img, 60, 76, w - 16, h - 12, WOOD_DARK)
    rect(img, 64, 80, w - 20, h - 16, rgb("3e2e24"))
    # Pizarrón de tiza interior con menú
    rect(img, 68, 84, 96, 108, rgb("1c2420"))
    text(img, 70, 86, "CARANAVI", WHITE_PAINT.base)
    text(img, 70, 96, "V60 / SUBMARINO", YELLOW.base)

    # Mesita exterior con taza humeante
    bevel(img, 106, 110, 126, 114, WOOD)
    vline(img, 116, 115, h - 1, IRON.base)
    # Taza de café
    rect(img, 114, 106, 118, 109, WHITE_PAINT.hl)
    px(img, 116, 104, (200, 200, 200, 180)) # Humito

    outline(img, OUT)
    return img


def make_lutheria_condor():
    """Taller de luthería andina 'El Cóndor' (128x144)."""
    w, h = 128, 144
    img = new(w, h)

    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=51)
    plaster(img, 0, 15, w - 1, h - 1, OCHRE, seed=15)
    rect(img, 0, h - 16, w - 1, h - 1, STONE.base)

    sign(img, 10, 20, w - 20, 16, "LUTHERIA EL CONDOR", WOOD, WHITE_PAINT.hl)

    # Ventanas piso 2 con postigos de madera
    window(img, 18, 44, 28, 26, glass=GLASS, lit=True)
    shutters(img, 18, 44, 28, 26, WOOD_DARK)

    window(img, 78, 44, 28, 26, glass=GLASS, lit=True)
    shutters(img, 78, 44, 28, 26, WOOD_DARK)

    # Planta baja: Taller con instrumentos colgados
    door(img, 14, 78, 34, h - 79, r=WOOD_DARK)
    
    # Vitrina con charangos y quenas
    bevel(img, 56, 76, w - 14, h - 12, WOOD)
    rect(img, 60, 80, w - 18, h - 16, rgb("32221c"))

    # Charangos dibujados en la vitrina
    for cx in (66, 82, 98):
        # Cuerpo en forma de 8
        rect(img, cx - 3, 94, cx + 3, 104, (190, 120, 60, 255))
        rect(img, cx - 2, 88, cx + 2, 93, (160, 90, 40, 255))
        # Mástil
        vline(img, cx, 80, 87, (130, 70, 30, 255))
        # Clavijero
        rect(img, cx - 2, 78, cx + 2, 80, (220, 210, 180, 255))

    outline(img, OUT)
    return img


def make_joyeria_chakana():
    """Joyería y Platería Colonial 'Chakana 925' (128x144)."""
    w, h = 128, 144
    img = new(w, h)

    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=88)
    plaster(img, 0, 15, w - 1, h - 1, WHITE_PAINT, seed=4)
    rect(img, 0, h - 16, w - 1, h - 1, rgb("323440"))

    sign(img, 12, 20, w - 24, 16, "CHAKANA 925 - PLATA", BLACK_PAINT, SILVER.hl)

    wooden_balcony(img, 24, 44, 80, 24, r=WOOD_DARK)

    # Planta baja: escaparate elegante con rejas de hierro
    door(img, 14, 78, 32, h - 79, r=WOOD)

    bevel(img, 54, 76, w - 14, h - 12, IRON)
    rect(img, 58, 80, w - 18, h - 16, rgb("1a1e28"))
    
    # Joyas de plata brillando (topos de cholita, cruces)
    for jx in (68, 84, 100):
        # Chakana brillante
        px(img, jx, 92, SILVER.hl)
        px(img, jx - 1, 93, SILVER.hl)
        px(img, jx + 1, 93, SILVER.hl)
        px(img, jx, 94, SILVER.hl)
        # Topo de plata (cuchara alfiler tradicional)
        rect(img, jx - 2, 102, jx + 2, 105, SILVER.hl)
        vline(img, jx, 106, 114, SILVER.base)

    # Reja protectora exterior
    for rx in range(58, w - 18, 6):
        vline(img, rx, 80, h - 16, (80, 85, 95, 180))

    outline(img, OUT)
    return img


def make_taller_mascaras():
    """Taller de Máscaras Folclóricas 'La Diablada' (128x144)."""
    w, h = 128, 144
    img = new(w, h)

    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=102)
    plaster(img, 0, 15, w - 1, h - 1, TERRACOTTA, seed=22)
    rect(img, 0, h - 16, w - 1, h - 1, STONE.base)

    sign(img, 10, 20, w - 20, 16, "MASCARAS DIABLADA", RED, YELLOW.hl)

    window(img, 20, 44, 34, 26, glass=GLASS, panes=4, lit=True)
    window(img, 74, 44, 34, 26, glass=GLASS, panes=4, lit=True)

    door(img, 14, 78, 34, h - 79, r=WOOD_DARK)

    # Vitrina con máscaras de diablo policromadas
    bevel(img, 56, 76, w - 14, h - 12, WOOD)
    rect(img, 60, 80, w - 18, h - 16, rgb("241a20"))

    # Máscara central de diablo con cuernos dorados
    mx, my = 88, 96
    rect(img, mx - 8, my - 6, mx + 8, my + 6, RED.base)
    # Cuernos dorados curvados
    px(img, mx - 9, my - 9, YELLOW.hl)
    px(img, mx - 10, my - 12, YELLOW.hl)
    px(img, mx + 9, my - 9, YELLOW.hl)
    px(img, mx + 10, my - 12, YELLOW.hl)
    # Ojos saltones
    px(img, mx - 4, my - 2, (255, 255, 255, 255))
    px(img, mx - 4, my - 1, (20, 20, 20, 255))
    px(img, mx + 4, my - 2, (255, 255, 255, 255))
    px(img, mx + 4, my - 1, (20, 20, 20, 255))
    # Colmillos
    px(img, mx - 3, my + 4, (250, 250, 250, 255))
    px(img, mx + 3, my + 4, (250, 250, 250, 255))

    outline(img, OUT)
    return img


def make_chifleria_benita():
    """Chiflería y Medicina Tradicional 'Doña Benita & Kallawayas' (128x144)."""
    w, h = 128, 144
    img = new(w, h)

    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=67)
    plaster(img, 0, 15, w - 1, h - 1, ramp("ebd6b4", "d2bc98", "a89270", "726048"), seed=39)
    rect(img, 0, h - 16, w - 1, h - 1, STONE.base)

    sign(img, 10, 20, w - 20, 16, "CHIFLERIA BENITA", ramp("684078", "4e2c5c", "381e44", "24122c"), YELLOW.hl)

    window(img, 18, 44, 28, 26, glass=GLASS, lit=True)
    window(img, 78, 44, 28, 26, glass=GLASS, lit=True)

    door(img, 14, 78, 34, h - 79, r=WOOD)

    # Mostrador y canastas de hierbas aromáticas
    bevel(img, 56, 76, w - 14, h - 12, WOOD_DARK)
    rect(img, 60, 80, w - 18, h - 16, rgb("2e2a22"))

    # Canastas con hierbas y paquetes de incienso
    herbs = [GREEN.base, (180, 160, 90, 255), (140, 110, 70, 255)]
    for bx in (66, 84, 102):
        # Canasta de mimbre
        rect(img, bx - 5, 96, bx + 5, 106, (150, 100, 50, 255))
        # Hierba sobresaliendo
        rect(img, bx - 4, 90, bx + 4, 95, herbs[(bx // 10) % len(herbs)])

    # Brasero exterior humeante
    rect(img, 46, h - 14, 52, h - 8, IRON.base)
    px(img, 49, h - 16, RED.hl) # Brasa
    px(img, 49, h - 19, (200, 200, 200, 150)) # Humo

    outline(img, OUT)
    return img


def make_ferreteria_tuerca():
    """Ferretería Tradicional 'La Tuerca de Oro' (128x144)."""
    w, h = 128, 144
    img = new(w, h)

    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=90)
    plaster(img, 0, 15, w - 1, h - 1, CONCRETE, seed=44)
    rect(img, 0, h - 16, w - 1, h - 1, DARK_CONCRETE.base)

    sign(img, 10, 20, w - 20, 16, "FERRETERIA LA TUERCA", DARK_CONCRETE, YELLOW.hl)

    window(img, 20, 44, 32, 26, glass=GLASS, panes=4, lit=True)
    window(img, 76, 44, 32, 26, glass=GLASS, panes=4, lit=True)

    # Planta baja: Ventanilla enrejada para atención nocturna
    door(img, 14, 78, 30, h - 79, r=WOOD_DARK)

    # Ventanilla de despacho protegida
    bevel(img, 52, 76, w - 14, h - 12, WOOD_DARK)
    rect(img, 56, 80, w - 18, h - 16, rgb("26282e"))

    # Foco pelado colgante
    vline(img, 84, 80, 87, IRON.base)
    px(img, 84, 88, (255, 240, 140, 255))
    px(img, 83, 89, (255, 220, 100, 200))
    px(img, 85, 89, (255, 220, 100, 200))

    # Reja gruesa de atención
    for rx in range(56, w - 18, 5):
        vline(img, rx, 80, h - 16, IRON.base)
    hline(img, 56, w - 18, 98, IRON.base)

    outline(img, OUT)
    return img


def make_porton_choco():
    """Portón Colonial Secreto (Zaguán de El Choco) (112x144)."""
    w, h = 112, 144
    img = new(w, h)

    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=11)
    plaster(img, 0, 15, w - 1, h - 1, ramp("bca894", "9e8a76", "7c6a58", "524436"), seed=9)
    rect(img, 0, h - 16, w - 1, h - 1, STONE.base)

    # Ventana pequeña con reja de fierro en piso 2
    window(img, 40, 36, 32, 26, glass=GLASS_DARK, panes=4, lit=False)
    for rx in range(40, 72, 6):
        vline(img, rx, 36, 62, IRON.base)

    # Gran portón colonial macizo de roble
    door_w = 54
    door_x = (w - door_w) // 2
    bevel(img, door_x, 72, door_x + door_w - 1, h - 2, WOOD_DARK)
    vline(img, w // 2, 73, h - 3, (25, 15, 10, 255))

    # Clavos de forja
    for cy in range(78, h - 8, 12):
        for cx in (door_x + 8, door_x + 20, door_x + 34, door_x + 46):
            px(img, cx, cy, IRON.hl)
            px(img, cx + 1, cy, IRON.shadow)

    # Aldaba de bronce y mirilla enrejada
    rect(img, w // 2 - 8, 88, w // 2 + 8, 96, (20, 20, 20, 255))
    for mx in range(w // 2 - 6, w // 2 + 7, 3):
        vline(img, mx, 88, 96, IRON.base)

    # Aldaba
    px(img, door_x + door_w - 10, 104, YELLOW.hl)
    px(img, door_x + door_w - 10, 105, YELLOW.base)

    # Farol colonial apagado / tenue sobre el portón
    rect(img, w // 2 - 4, 64, w // 2 + 4, 70, (40, 40, 45, 255))
    px(img, w // 2, 67, (200, 160, 80, 150))

    outline(img, OUT)
    return img


def make_casona_balcon():
    """Casona colonial con balcón corrido tallado (128x144)."""
    w, h = 128, 144
    img = new(w, h)

    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=27)
    plaster(img, 0, 15, w - 1, h - 1, CREAM, seed=13)
    rect(img, 0, h - 16, w - 1, h - 1, STONE.base)

    # Balcón de madera tallada que ocupa casi todo el ancho
    wooden_balcony(img, 12, 36, w - 24, 28, r=WOOD)

    door(img, 18, 76, 36, h - 77, r=WOOD, arch=True)
    window(img, 68, 76, 44, 38, glass=GLASS, panes=4, lit=True)

    outline(img, OUT)
    return img


# ==============================================================================
# MURALES Y GRAFITIS ANDINOS URBANOS (STREET ART)
# ==============================================================================

def make_mural_condor():
    """Mural 'El Vuelo del Cóndor y la Chakana' (96x64)."""
    w, h = 96, 64
    img = new(w, h)

    # Fondo de muro de adobe envejecido
    plaster(img, 0, 0, w - 1, h - 1, ramp("cca882", "af8c68", "886b4e", "5a4530"), seed=7)
    frame(img, 0, 0, w - 1, h - 1, OUT)

    cx, cy = w // 2, 28

    # Chakana central (Cruz Andina escalonada)
    chakana_c = TEAL.hl
    for step in range(3):
        sw = 6 + step * 6
        sh = 18 - step * 4
        rect(img, cx - sw, cy - sh // 2, cx + sw, cy + sh // 2, TEAL.base)
    # Centro dorado de la chakana
    rect(img, cx - 3, cy - 3, cx + 3, cy + 3, YELLOW.hl)

    # Alas del Cóndor desplegadas a los lados en estilo precolombino
    for i in range(1, 16):
        wing_y = cy - 8 + int(math.sin(i * 0.3) * 6)
        span = 14 + i * 2
        # Plumas izquierdas
        rect(img, cx - span - 3, wing_y - 2, cx - span, wing_y + 4, OCHRE.hl)
        px(img, cx - span - 4, wing_y + 5, RED.hl)
        # Plumas derechas
        rect(img, cx + span, wing_y - 2, cx + span + 3, wing_y + 4, OCHRE.hl)
        px(img, cx + span + 4, wing_y + 5, RED.hl)

    # Cabeza del Cóndor arriba
    rect(img, cx - 4, cy - 18, cx + 4, cy - 11, (245, 245, 245, 255))
    rect(img, cx + 3, cy - 16, cx + 7, cy - 13, YELLOW.hl) # Pico
    px(img, cx - 1, cy - 16, (20, 20, 20, 255)) # Ojo
    # Collar de plumas blancas
    rect(img, cx - 6, cy - 11, cx + 6, cy - 9, (250, 250, 250, 255))

    # Grafiti inferior
    text(img, 10, h - 12, "RESISTENCIA ANDINA", YELLOW.hl)

    return img


def make_mural_cholita():
    """Mural 'La Cholita Galáctica' (96x64)."""
    w, h = 96, 64
    img = new(w, h)

    # Fondo nocturno cósmico
    rect(img, 0, 0, w - 1, h - 1, rgb("1c1830"))
    frame(img, 0, 0, w - 1, h - 1, OUT)

    # Estrellas de fondo
    rng = random.Random(99)
    for _ in range(25):
        px(img, rng.randint(2, w - 3), rng.randint(2, h - 16), (240, 230, 255, rng.randint(140, 255)))

    cx, cy = w // 2, 28

    # Sombrero bombín ladeado
    rect(img, cx - 9, cy - 22, cx + 5, cy - 20, (30, 25, 30, 255))
    rect(img, cx - 6, cy - 26, cx + 2, cy - 22, (20, 16, 20, 255))
    hline(img, cx - 6, cx + 2, cy - 23, OCHRE.hl) # Cinta dorada

    # Rostro de perfil / semi-perfil
    rect(img, cx - 6, cy - 19, cx + 5, cy - 7, (215, 165, 120, 255))
    # Gafas de sol oscuras futuristas
    rect(img, cx - 5, cy - 16, cx + 4, cy - 12, (15, 15, 25, 255))
    hline(img, cx - 4, cx + 3, cy - 15, TEAL.hl) # Reflejo cian
    # Labios
    px(img, cx, cy - 9, RED.hl)

    # Trenzas largas decoradas con tullmas doradas
    for ty in range(cy - 6, cy + 14):
        px(img, cx - 8, ty, (15, 15, 15, 255))
        px(img, cx + 7, ty, (15, 15, 15, 255))
        if ty % 5 == 0:
            px(img, cx - 8, ty, YELLOW.hl)
            px(img, cx + 7, ty, YELLOW.hl)

    # Manta galáctica ondeante
    for my in range(cy - 6, cy + 18):
        m_span = (my - cy + 8) * 2
        for mx in range(cx - m_span, cx + m_span + 1):
            if 0 <= mx < w:
                col = (140, 50, 160, 255) if (mx + my) % 4 == 0 else (60, 120, 200, 255)
                px(img, mx, my, col)

    # Lettering grafiti inferior
    text(img, 8, h - 12, "JAQI KAMANI", YELLOW.hl)

    return img


def make_mural_diablada():
    """Mural 'La Máscara del Diablo Neón' (96x64)."""
    w, h = 96, 64
    img = new(w, h)

    rect(img, 0, 0, w - 1, h - 1, rgb("1e1624"))
    frame(img, 0, 0, w - 1, h - 1, OUT)

    cx, cy = w // 2, 28

    # Rostro feroz de dragón/diablo
    rect(img, cx - 14, cy - 12, cx + 14, cy + 12, RED.base)
    frame(img, cx - 14, cy - 12, cx + 14, cy + 12, (255, 60, 80, 255))

    # Cuernos dorados enrollados
    for i in range(12):
        hx_l = cx - 14 - int(i * 1.2)
        hx_r = cx + 14 + int(i * 1.2)
        hy = cy - 12 - i
        rect(img, hx_l - 2, hy, hx_l + 2, hy + 2, YELLOW.hl)
        rect(img, hx_r - 2, hy, hx_r + 2, hy + 2, YELLOW.hl)

    # Ojos saltones de esfera
    for ex in (cx - 7, cx + 7):
        rect(img, ex - 4, cy - 6, ex + 4, cy + 2, (250, 250, 250, 255))
        rect(img, ex - 2, cy - 4, ex + 2, cy, (20, 20, 20, 255))
        px(img, ex - 1, cy - 3, (255, 255, 100, 255))

    # Nariz y fauces abiertas con colmillos
    rect(img, cx - 8, cy + 4, cx + 8, cy + 10, (15, 15, 15, 255))
    # Colmillos afilados
    for fx in (cx - 6, cx - 2, cx + 2, cx + 6):
        vline(img, fx, cy + 3, cy + 6, (255, 255, 255, 255))

    # Llamas de fuego saliendo de la boca
    for fy in range(cy + 11, cy + 19):
        rect(img, cx - 6, fy, cx + 6, fy, (255, 140, 30, 255))

    text(img, 18, h - 11, "LA DIABLADA", (255, 200, 50, 255))

    return img


def make_mural_illimani():
    """Mural 'El Guardián Illimani' (96x64)."""
    w, h = 96, 64
    img = new(w, h)

    # Cielo nocturno degradado
    for y in range(h):
        c_val = int(25 + y * 0.4)
        hline(img, 0, w - 1, y, (15, 20, c_val + 20, 255))
    frame(img, 0, 0, w - 1, h - 1, OUT)

    # Luna llena gigante andina
    lx, ly, lr = 70, 20, 14
    for y in range(ly - lr, ly + lr + 1):
        for x in range(lx - lr, lx + lr + 1):
            if (x - lx) ** 2 + (y - ly) ** 2 <= lr ** 2:
                px(img, x, y, (255, 250, 210, 255))

    # Los 3 picos nevados del Illimani
    peaks = [(22, 18), (48, 14), (74, 20)]
    for px_center, py_top in peaks:
        for y in range(py_top, h - 12):
            span = int((y - py_top) * 1.1)
            for x in range(px_center - span, px_center + span + 1):
                if 0 <= x < w:
                    # Nieve blanca arriba, montaña azul abajo
                    is_snow = (y - py_top) < 14
                    if is_snow:
                        col = (245, 245, 255, 255) if x <= px_center else (200, 210, 235, 255)
                    else:
                        col = (45, 55, 95, 255) if x <= px_center else (30, 38, 70, 255)
                    px(img, x, y, col)

    # Silueta de teleférico / cables
    for cx in range(0, w, 4):
        cy = 38 + int(math.sin(cx * 0.05) * 5)
        px(img, cx, cy, (220, 210, 230, 180))

    text(img, 12, h - 11, "ACHACHILA ILLIMANI", (200, 220, 255, 255))

    return img


def make_bolardo_colonial():
    """Bolardo cilíndrico colonial paceño (8x24) en azul y amarillo reflectante."""
    w, h = 8, 24
    img = new(w, h)
    rect(img, 1, h - 4, w - 2, h - 1, STONE.base)
    px(img, 1, h - 4, STONE.hl)
    px(img, w - 2, h - 4, STONE.shadow)
    
    c_blue = ramp("2c4d6f", "1e354d", "142333", "0b141f")
    rect(img, 2, 6, w - 3, h - 5, c_blue.base)
    vline(img, 2, 6, h - 5, c_blue.hl)
    vline(img, w - 3, 6, h - 5, c_blue.shadow)
    
    rect(img, 2, 4, w - 3, 5, YELLOW.base)
    px(img, 2, 4, YELLOW.hl)
    rect(img, 3, 1, 4, 3, YELLOW.base)
    px(img, 3, 1, YELLOW.hl)
    outline(img, OUT)
    return img


def make_puesto_api_bajo():
    """Puesto callejero bajo de Doña Tomasa (48x32) con aguayo y ollas humeantes."""
    w, h = 48, 32
    img = new(w, h)
    bevel(img, 2, 14, w - 3, h - 1, WOOD_DARK)
    aguayo_colors = [RED.base, YELLOW.base, BLUE.base, ramp("1e8a4a", "146836", "0e4a26", "082e18").base]
    for i in range(4, w - 4):
        c = aguayo_colors[(i // 5) % len(aguayo_colors)]
        vline(img, i, 16, h - 2, c)
    for i in range(4, w - 4, 2):
        px(img, i, h - 1, (220, 210, 180, 255))
        
    rect(img, 6, 4, 18, 14, ramp("b0b5ba", "8c9298", "64696e", "404448").base)
    rect(img, 7, 2, 17, 3, ramp("d0d5da", "b0b5ba", "8c9298", "64696e").base)
    px(img, 12, 1, ramp("e0e5ea", "c0c5ca", "9ca2a8", "74797e").base)
    px(img, 12, 0, (255, 255, 255, 180))
    
    rect(img, 20, 4, 32, 14, ramp("b0b5ba", "8c9298", "64696e", "404448").base)
    rect(img, 21, 2, 31, 3, ramp("d0d5da", "b0b5ba", "8c9298", "64696e").base)
    px(img, 26, 1, ramp("e0e5ea", "c0c5ca", "9ca2a8", "74797e").base)
    px(img, 26, 0, (255, 255, 255, 180))
    
    rect(img, 34, 6, 44, 14, WOOD.base)
    rect(img, 35, 3, 39, 7, YELLOW.hl)
    rect(img, 40, 2, 44, 6, YELLOW.base)
    outline(img, OUT)
    return img


def make_arco_colonial_final():
    """Remate de esquina y arco colonial (64x144) para cerrar la acera a 2400 px."""
    w, h = 64, 144
    img = new(w, h)
    tiles_roof(img, 0, 0, w - 1, 14, TILE_ROOF, seed=77)
    plaster(img, 0, 15, w - 1, h - 1, ramp("dcd2c4", "c2b6a4", "9a8e7c", "6a6050"), seed=12)
    rect(img, 0, h - 16, w - 1, h - 1, STONE.base)
    bevel(img, 8, 32, w - 9, h - 1, STONE)
    rect(img, 12, 38, w - 13, h - 2, rgb("12141a"))
    rect(img, 28, 22, 36, 30, IRON.base)
    px(img, 32, 26, YELLOW.hl)
    outline(img, OUT)
    return img


# ==============================================================================
# MAIN
# ==============================================================================

def main():
    print("=== Generando Assets de Calle Linares de Noche ===")

    # 1. Canopia aérea y sombrillas
    print("- Canopia de sombrillas...")
    canopy = make_umbrella_cluster()
    save(canopy, os.path.join(LINARES_DIR, "sombrillas_canopy.png"))

    aguayo = make_aguayo_canopy()
    save(aguayo, os.path.join(LINARES_DIR, "aguayo_canopy.png"))

    single_colors = [
        ("amarilla", YELLOW),
        ("roja", RED),
        ("verde", GREEN),
        ("azul", BLUE),
        ("morada", ramp("b470e0", "9040c0", "682894", "441666")),
    ]
    for name, c_ramp in single_colors:
        u = make_single_umbrella(name, c_ramp)
        save(u, os.path.join(LINARES_DIR, f"sombrilla_{name}.png"))

    # 2. Fachadas y comercios de Calle Linares
    print("- Fachadas y comercios...")
    save(make_artesanias_illimani(), os.path.join(LINARES_DIR, "artesanias_illimani.png"))
    save(make_cafe_typica(), os.path.join(LINARES_DIR, "cafe_typica_mundo.png"))
    save(make_lutheria_condor(), os.path.join(LINARES_DIR, "lutheria_condor.png"))
    save(make_joyeria_chakana(), os.path.join(LINARES_DIR, "joyeria_chakana.png"))
    save(make_taller_mascaras(), os.path.join(LINARES_DIR, "taller_mascaras.png"))
    save(make_chifleria_benita(), os.path.join(LINARES_DIR, "chifleria_benita.png"))
    save(make_ferreteria_tuerca(), os.path.join(LINARES_DIR, "ferreteria_tuerca_oro.png"))
    save(make_porton_choco(), os.path.join(LINARES_DIR, "porton_choco_secreto.png"))
    save(make_casona_balcon(), os.path.join(LINARES_DIR, "casona_balcon_tallado.png"))
    save(make_arco_colonial_final(), os.path.join(LINARES_DIR, "arco_colonial_final.png"))
    save(make_bolardo_colonial(), os.path.join(LINARES_DIR, "bolardo_colonial.png"))
    save(make_puesto_api_bajo(), os.path.join(LINARES_DIR, "puesto_api_bajo.png"))

    # 3. Murales y grafitis andinos
    print("- Murales de Street Art Paceño...")
    save(make_mural_condor(), os.path.join(MURALS_DIR, "mural_condor_chakana.png"))
    save(make_mural_cholita(), os.path.join(MURALS_DIR, "mural_cholita_galactica.png"))
    save(make_mural_diablada(), os.path.join(MURALS_DIR, "mural_diablada_neon.png"))
    save(make_mural_illimani(), os.path.join(MURALS_DIR, "mural_illimani.png"))

    print("=== Generación completada exitosamente ===")


if __name__ == "__main__":
    main()
