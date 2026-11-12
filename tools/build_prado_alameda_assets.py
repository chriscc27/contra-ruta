"""Genera los nuevos assets para la ampliación monumental de El Prado y La Alameda:
1. puesto_pizzacono.png (54x44)
2. heladeria_bits_and_ice.png (112x200)
3. fastfood_burger_queen.png (112x200)
4. banco_bisa_144.png (144x200)
5. galeria_prado_192.png (192x192)
6. jardinera_alameda_rejas.png (128x40)
7. arbol_prado_frondoso.png (64x96)
8. farol_prado_5globos.png (32x64)
9. banca_alameda.png (44x24)
10. paloma_prado.png (48x16 - 4 frames de 12x16)
"""
import math
import os
import random
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from city_art_lib import (  # noqa: E402
    BLACK_PAINT, CONCRETE, CREAM, DARK_CONCRETE, GLASS, GLASS_DARK,
    OCHRE, OUT, RED, SILVER, STONE, WHITE_PAINT, WOOD, WOOD_DARK, YELLOW,
    Ramp, awning, bevel, door, frame, hline, new, outline,
    plaster, px, rect, rgb, save, sign, text, text_size,
    vline, window,
)

FUCHSIA_BITS = Ramp(rgb("f43f8e"), rgb("db2777"), rgb("9d174d"), rgb("500728"))
BURGER_YELLOW = Ramp(rgb("fbbf24"), rgb("f59e0b"), rgb("b45309"), rgb("78350f"))
BURGER_BLUE = Ramp(rgb("3b82f6"), rgb("1d4ed8"), rgb("1e3a8a"), rgb("0f172a"))
BURGER_RED = Ramp(rgb("ef4444"), rgb("dc2626"), rgb("991b1b"), rgb("5c0d0d"))
BISA_BURGUNDY = Ramp(rgb("9a2c38"), rgb("78202a"), rgb("56141c"), rgb("380a10"))
IRON_GREEN = Ramp(rgb("34d399"), rgb("10b981"), rgb("047857"), rgb("064e3b"))
PARK_GREEN = Ramp(rgb("4ade80"), rgb("22c55e"), rgb("15803d"), rgb("14532d"))
DARK_LEAF = Ramp(rgb("22c55e"), rgb("16a34a"), rgb("166534"), rgb("052e16"))


def zocalo(img, h=8, r=STONE):
    y0 = img.height - h
    rect(img, 0, y0, img.width - 1, img.height - 1, r.base)
    hline(img, 0, img.width - 1, y0, r.hl)
    for x in range(0, img.width, 16):
        vline(img, x, y0 + 1, img.height - 1, r.shadow)
    hline(img, 0, img.width - 1, img.height - 1, r.dark)


def cornice(img, y, r=WHITE_PAINT, h=4):
    rect(img, 0, y, img.width - 1, y + h - 1, r.base)
    hline(img, 0, img.width - 1, y, r.hl)
    hline(img, 0, img.width - 1, y + h - 1, r.shadow)
    hline(img, 0, img.width - 1, y + h, OUT)


# 1. Puesto Pizza Cono Puerquito (54 x 44)
def build_puesto_pizzacono() -> Image.Image:
    w, h = 54, 44
    img = new(w, h)
    # Cuerpo modular negro mate
    bevel(img, 2, 8, w - 3, h - 1, Ramp(rgb("3f3f46"), rgb("27272a"), rgb("18181b"), rgb("09090b")))

    # Marquesina saliente negra
    rect(img, 0, 4, w - 1, 10, rgb("18181b"))
    hline(img, 0, w - 1, 4, rgb("52525b"))
    hline(img, 0, w - 1, 10, rgb("09090b"))

    # Rótulo "PIZZA CONO PUERQUITO"
    rect(img, 16, 5, w - 2, 9, rgb("09090b"))
    tw1, _ = text_size("PIZZA CONO")
    text(img, 18, 5, "PIZZA CONO", rgb("f59e0b"))

    # Logo Chanchito Rosa a la izquierda (x: 2..14, y: 5..17)
    # Cabeza rosa
    rect(img, 3, 5, 13, 15, rgb("f472b6"))
    frame(img, 3, 5, 13, 15, rgb("be185d"))
    # Hocico ovalado
    rect(img, 6, 10, 10, 13, rgb("fbcfe8"))
    frame(img, 6, 10, 10, 13, rgb("be185d"))
    px(img, 7, 11, rgb("be185d"))
    px(img, 9, 11, rgb("be185d"))
    # Orejitas puntiagudas
    px(img, 4, 4, rgb("f472b6"))
    px(img, 12, 4, rgb("f472b6"))
    # Ojos y sonrisa
    px(img, 5, 8, rgb("09090b"))
    px(img, 11, 8, rgb("09090b"))
    hline(img, 6, 10, 14, rgb("be185d"))

    # Mostrador vidriado con iluminación ámbar
    rect(img, 4, 13, w - 5, 30, rgb("1c1917"))
    frame(img, 4, 13, w - 5, 30, rgb("44403c"))

    # 3 Lámparas colgantes triangulares cálidas
    for lx in (14, 28, 42):
        vline(img, lx, 11, 13, rgb("78716c"))
        px(img, lx, 14, rgb("fbbf24"))
        px(img, lx - 1, 15, rgb("f59e0b"))
        px(img, lx + 1, 15, rgb("f59e0b"))
        # Resplandor cálido
        rect(img, lx - 3, 16, lx + 3, 22, rgb("fef08a", 80))

    # Conos de pizza en soporte exhibidor
    for cx in (12, 22, 32, 42):
        # Cono de masa dorada
        px(img, cx, 26, rgb("d97706"))
        px(img, cx - 1, 25, rgb("d97706"))
        px(img, cx + 1, 25, rgb("d97706"))
        px(img, cx - 2, 24, rgb("d97706"))
        px(img, cx + 2, 24, rgb("d97706"))
        # Queso fundido rebosando
        rect(img, cx - 2, 21, cx + 2, 23, rgb("fef08a"))
        # Pepperoni / aceituna
        px(img, cx, 22, rgb("dc2626"))

    # Tabique frontal con precio 5 Bs
    rect(img, 4, 31, w - 5, 42, rgb("27272a"))
    tw5, _ = text_size("5 Bs.")
    text(img, 28 - tw5 // 2, 33, "5 Bs.", rgb("facc15"))

    return outline(img)


# 2. Heladería Bits and Ice (112 x 200)
def build_heladeria_bits_and_ice() -> Image.Image:
    w, h = 112, 200
    img = new(w, h)
    # Fachada blanca satinada moderna con detalles fucsias
    plaster(img, 0, 16, w - 1, h - 1, WHITE_PAINT, seed=511, stains=0.01, cracks=False)

    # Corona fucsia superior
    rect(img, 0, 12, w - 1, 24, FUCHSIA_BITS.base)
    hline(img, 0, w - 1, 12, FUCHSIA_BITS.hl)

    # Pérgola moderna blanca con vigas transversales (y: 28..46)
    rect(img, 6, 28, w - 7, 34, WHITE_PAINT.hl)
    frame(img, 6, 28, w - 7, 34, WHITE_PAINT.shadow)
    for bx in range(12, w - 10, 12):
        vline(img, bx, 26, 48, WHITE_PAINT.hl)
        vline(img, bx + 1, 26, 48, WHITE_PAINT.shadow)
        # Buganvilias colgantes fucsias
        px(img, bx, 49, FUCHSIA_BITS.hl)
        px(img, bx + 1, 50, FUCHSIA_BITS.base)
        px(img, bx - 1, 50, FUCHSIA_BITS.dark)

    # Ventanales panorámicos del piso superior
    window(img, 14, 54, 38, 28, GLASS, WHITE_PAINT, panes=2, lit=True)
    window(img, 60, 54, 38, 28, GLASS, WHITE_PAINT, panes=2, lit=True)

    cornice(img, 86, WHITE_PAINT, 4)

    # Gran Marquesina y frontis rosa fucsia "bits & ice" (y: 92..132)
    bevel(img, 6, 92, w - 7, 132, FUCHSIA_BITS)
    rect(img, 10, 96, w - 11, 128, FUCHSIA_BITS.base)

    tw_b, _ = text_size("bits & ice")
    text(img, w // 2 - tw_b // 2 + 1, 102 + 1, "bits & ice", rgb("500728"))
    text(img, w // 2 - tw_b // 2, 102, "bits & ice", rgb("ffffff"))

    tw_sub, _ = text_size("HELADOS & PALETAS")
    text(img, w // 2 - tw_sub // 2, 116, "HELADOS & PALETAS", rgb("fdf2f8"))

    # Planta baja: vitrina panorámica de helados soft y paletas artesanales
    rect(img, 8, 136, w - 9, 194, rgb("1c1917"))
    # Vitrina izquierda
    rect(img, 12, 140, 58, 190, GLASS_DARK.base)
    frame(img, 12, 140, 58, 190, WHITE_PAINT.base)
    # Botes de helado artesanal multicolor (frutilla, pistacho, vainilla, mora)
    for ix, col_ice in ((20, rgb("f472b6")), (30, rgb("86efac")), (40, rgb("fef08a")), (50, rgb("c084fc"))):
        rect(img, ix - 3, 172, ix + 3, 184, SILVER.base)
        rect(img, ix - 2, 168, ix + 2, 174, col_ice)

    text(img, 18, 142, "SABORES", FUCHSIA_BITS.hl)

    # Puerta de cristal templado a la derecha
    door(img, 66, 140, 36, 52, Ramp(rgb("f4f4f5"), rgb("e4e4e7"), rgb("a1a1aa"), rgb("52525b")), glass_top=True)
    text(img, 72, 144, "PASE", rgb("ffffff"))

    zocalo(img, 6, FUCHSIA_BITS)
    return outline(img)


# 3. Fast-Food Burger Queen (112 x 200)
def build_fastfood_burger_queen() -> Image.Image:
    w, h = 112, 200
    img = new(w, h)
    # Fachada crema limpia con molduras fast-food
    plaster(img, 0, 16, w - 1, h - 1, CREAM, seed=611, stains=0.01, cracks=False)

    # Cornisa roja superior
    rect(img, 0, 12, w - 1, 20, BURGER_RED.base)
    hline(img, 0, w - 1, 12, BURGER_RED.hl)

    # Ventanas del 1er piso con marcos azul marino
    window(img, 12, 28, 40, 32, GLASS, BURGER_BLUE, panes=2, lit=True)
    window(img, 60, 28, 40, 32, GLASS, BURGER_BLUE, panes=2, lit=True)

    cornice(img, 64, BURGER_YELLOW, 4)

    # Gran Medallón y rótulo icónico de BURGER QUEEN (y: 72..124)
    bevel(img, 6, 72, w - 7, 124, BURGER_YELLOW)
    frame(img, 6, 72, w - 7, 124, BURGER_BLUE.base)
    rect(img, 10, 76, w - 11, 120, rgb("ffffff"))

    # Arcos circulares azules arriba y abajo
    hline(img, 16, w - 17, 78, BURGER_BLUE.base)
    hline(img, 16, w - 17, 118, BURGER_BLUE.base)

    tw_q, _ = text_size("BURGER")
    text(img, w // 2 - tw_q // 2 + 1, 84 + 1, "BURGER", rgb("7f1d1d"))
    text(img, w // 2 - tw_q // 2, 84, "BURGER", BURGER_RED.base)

    tw_k, _ = text_size("QUEEN")
    text(img, w // 2 - tw_k // 2 + 1, 96 + 1, "QUEEN", rgb("7f1d1d"))
    text(img, w // 2 - tw_k // 2, 96, "QUEEN", BURGER_RED.base)

    tw_sub2, _ = text_size("A LA PARRILLA")
    text(img, w // 2 - tw_sub2 // 2, 108, "A LA PARRILLA", BURGER_YELLOW.dark)

    # Toldo marquesina azul y rojo
    awning(img, 4, 126, w - 8, 14, BURGER_RED.base, BURGER_YELLOW.base, stripe=8, scallop=True)

    # Planta baja: mostrador de hamburguesas a la parrilla y pedidos
    rect(img, 8, 144, w - 9, 194, rgb("18181b"))

    # Ventanal de despacho
    rect(img, 12, 148, 56, 190, GLASS_DARK.base)
    frame(img, 12, 148, 56, 190, BURGER_YELLOW.base)
    # Bandeja con hamburguesa doble y cono de papas fritas
    # Pan y carne
    rect(img, 24, 172, 38, 175, rgb("d97706"))  # pan superior
    rect(img, 25, 176, 37, 178, rgb("451a03"))  # carne
    rect(img, 24, 179, 38, 180, rgb("facc15"))  # queso cheddar
    rect(img, 25, 181, 37, 183, rgb("451a03"))  # 2da carne
    rect(img, 24, 184, 38, 187, rgb("b45309"))  # pan base
    # Cono de papas rojas con papas amarillas
    rect(img, 44, 176, 52, 186, BURGER_RED.base)
    for fx in range(45, 52, 2):
        vline(img, fx, 170, 175, rgb("facc15"))

    text(img, 16, 150, "COMBOS", BURGER_YELLOW.hl)

    # Puerta vidriada a la derecha
    door(img, 68, 148, 36, 46, Ramp(rgb("f4f4f5"), rgb("e4e4e7"), rgb("a1a1aa"), rgb("52525b")), glass_top=True)

    zocalo(img, 6, BURGER_RED)
    return outline(img)


# 4. Banco BISA ajustado a 144 px (144 x 200)
def build_banco_bisa_144() -> Image.Image:
    w, h = 144, 200
    img = new(w, h)
    plaster(img, 0, 16, w - 1, h - 1, CREAM, seed=711, stains=0.015, cracks=False)

    # Corona corporativa BISA en borgoña oscuro
    rect(img, 0, 12, w - 1, 24, BISA_BURGUNDY.base)
    hline(img, 0, w - 1, 12, BISA_BURGUNDY.hl)

    # Ventanales de oficinas del banco
    for vx in (14, 46, 82, 114):
        window(img, vx, 32, 18, 36, GLASS_DARK, WHITE_PAINT, panes=2, lit=(vx % 2 == 0))

    cornice(img, 76, WHITE_PAINT, 4)

    # Rótulo institucional BANCO BISA
    bevel(img, 10, 84, w - 11, 114, BISA_BURGUNDY)
    frame(img, 10, 84, w - 11, 114, rgb("eab308"))
    tw_bisa, _ = text_size("BANCO BISA")
    text(img, w // 2 - tw_bisa // 2, 94, "BANCO BISA", rgb("ffffff"))
    tw_dir, _ = text_size("AV. 16 DE JULIO 1628")
    text(img, w // 2 - tw_dir // 2, 104, "AV. 16 DE JULIO 1628", rgb("fef08a"))

    # Planta baja: cajeros automáticos Banred y puerta blindada
    rect(img, 10, 124, w - 11, 194, rgb("1c1917"))
    # Cajero automático
    rect(img, 16, 134, 52, 188, DARK_CONCRETE.base)
    frame(img, 16, 134, 52, 188, rgb("eab308"))
    rect(img, 22, 142, 46, 156, rgb("3b82f6"))  # pantalla azul
    text(img, 24, 146, "BANRED", rgb("ffffff"))
    rect(img, 26, 166, 42, 174, SILVER.base)    # teclado/ranura

    # Puerta de cristal y marco de bronce
    door(img, 68, 130, 64, 64, Ramp(rgb("e2b838"), rgb("ca8a04"), rgb("854d0e"), rgb("422006")), glass_top=True)

    zocalo(img, 6, BISA_BURGUNDY)
    return outline(img)


# 5. Galería El Prado ajustada a 192 px (192 x 192)
def build_galeria_prado_192() -> Image.Image:
    w, h = 192, 192
    img = new(w, h)
    wall = Ramp(rgb("eee2c8"), rgb("d8c8a4"), rgb("b4a27e"), rgb("7e6e52"))
    teal_tr = Ramp(rgb("468078"), rgb("32645e"), rgb("224844"), rgb("142e2c"))

    plaster(img, 0, 12, w - 1, h - 1, wall, seed=161, stains=0.03)
    rect(img, 0, 0, w - 1, 12, teal_tr.base)
    cornice(img, 12, WHITE_PAINT, 4)

    for x in (16, 60, 104, 148):
        window(img, x, 24, 28, 34, GLASS, WHITE_PAINT, panes=4, curtain=rgb("e4d0b0"))

    cornice(img, 66, WHITE_PAINT, 3)
    sign(img, 20, 72, w - 40, 15, "GALERÍA EL PRADO", teal_tr, rgb("f8ecd0"), border=rgb("c8a85a"))

    # Sastrería y librería
    rect(img, 12, 96, 96, 184, rgb("322a26"))
    frame(img, 11, 95, 97, 185, OUT)
    text(img, 16, 98, "SASTRERÍA", rgb("f8ecd0"))
    text(img, 16, 108, "LIBRERÍA", rgb("f8ecd0"))

    # Pasaje a baños
    rect(img, 116, 96, 176, 184, rgb("1c1917"))
    frame(img, 116, 96, 176, 184, OUT)
    sign(img, 120, 102, 52, 12, "BAÑOS ->", WHITE_PAINT, rgb("1c1917"))
    door(img, 126, 120, 38, 64, WOOD, glass_top=False)

    zocalo(img, 6, STONE)
    return outline(img)


# 6. Jardinera Republicana con Rejas de Hierro Verde (128 x 40)
def build_jardinera_alameda_rejas() -> Image.Image:
    w, h = 128, 40
    img = new(w, h)

    # 1. Murete de piedra basalto labrada en la base (y: 22..38)
    rect(img, 2, 22, w - 3, h - 2, STONE.base)
    frame(img, 2, 22, w - 3, h - 2, STONE.dark)
    hline(img, 2, w - 3, 22, STONE.hl)
    for bx in range(2, w - 2, 16):
        vline(img, bx, 23, h - 3, STONE.shadow)

    # 2. Cantero interior con tierra negra y césped volumétrico elevado
    rect(img, 4, 16, w - 5, 26, rgb("2e241c"))
    rect(img, 4, 12, w - 5, 22, PARK_GREEN.base)
    # Setos podados perimetrales con florecillas
    for gx in range(4, w - 4, 2):
        c_grass = PARK_GREEN.hl if gx % 4 == 0 else PARK_GREEN.base
        px(img, gx, 11, c_grass)
        px(img, gx, 12, c_grass)

    # Flores rojas, amarillas y violetas intercaladas
    rng = random.Random(888)
    for _ in range(24):
        fx = rng.randint(8, w - 9)
        fy = rng.randint(14, 20)
        f_col = [rgb("ef4444"), rgb("facc15"), rgb("c084fc"), rgb("f472b6")][rng.randint(0, 3)]
        px(img, fx, fy, f_col)
        px(img, fx, fy - 1, f_col)

    # 3. Rejas de hierro forjado verde esmeralda con puntas de lanza doradas (y: 0..22)
    # Pasamanos superior y medio
    hline(img, 0, w - 1, 4, IRON_GREEN.dark)
    hline(img, 0, w - 1, 5, IRON_GREEN.base)
    hline(img, 0, w - 1, 14, IRON_GREEN.base)

    # Barrotes verticales con puntas de lanza
    for rx in range(3, w - 2, 6):
        vline(img, rx, 4, 22, IRON_GREEN.base)
        vline(img, rx + 1, 4, 22, IRON_GREEN.dark)
        # Punta de lanza dorada
        px(img, rx, 1, rgb("facc15"))
        px(img, rx, 2, rgb("f59e0b"))
        px(img, rx + 1, 2, rgb("b45309"))
        px(img, rx - 1, 3, rgb("facc15"))
        px(img, rx + 1, 3, rgb("facc15"))

    # Postes de hierro esquineros más robustos
    for px_corner in (0, w - 2):
        rect(img, px_corner, 2, px_corner + 1, 23, IRON_GREEN.hl)
        rect(img, px_corner, 0, px_corner + 1, 2, rgb("facc15"))

    return outline(img)


# 7. Árbol Frondoso del Prado (64 x 96)
def build_arbol_prado_frondoso() -> Image.Image:
    w, h = 64, 96
    img = new(w, h)

    # Sombra suave proyectada en el suelo
    for sx in range(12, w - 12):
        for sy in range(h - 10, h - 2):
            if ((sx - w // 2) / 18) ** 2 + ((sy - (h - 6)) / 4) ** 2 <= 1.0:
                px(img, sx, sy, rgb("1c1917", 90))

    # Tronco nudoso y raíces
    rect(img, 28, 52, 35, h - 6, WOOD_DARK.base)
    vline(img, 28, 52, h - 6, WOOD_DARK.hl)
    vline(img, 35, 52, h - 6, WOOD_DARK.dark)
    # Raíces
    px(img, 26, h - 5, WOOD_DARK.base)
    px(img, 27, h - 6, WOOD_DARK.base)
    px(img, 36, h - 6, WOOD_DARK.base)
    px(img, 37, h - 5, WOOD_DARK.base)

    # Gran copa frondosa en capas orgánicas (círculos concéntricos con textura de hojas)
    copa_cx, copa_cy = 32, 34
    copa_rx, copa_ry = 28, 30

    rng = random.Random(999)
    for y in range(2, 64):
        for x in range(2, w - 2):
            dx = (x - copa_cx) / copa_rx
            dy = (y - copa_cy) / copa_ry
            d = dx * dx + dy * dy
            if d <= 1.0:
                # Luz arriba a la izquierda
                if dy < -0.3 and dx < 0.1:
                    c = DARK_LEAF.hl if rng.random() < 0.75 else DARK_LEAF.base
                elif dy > 0.2 or dx > 0.3:
                    c = DARK_LEAF.dark if rng.random() < 0.75 else DARK_LEAF.shadow
                else:
                    c = DARK_LEAF.base if rng.random() < 0.6 else DARK_LEAF.shadow

                # Pequeños racimos de luz
                if rng.random() < 0.12 and y < 40 and x < 40:
                    c = rgb("86efac")
                px(img, x, y, c)

    return outline(img)


# 8. Farol Republicano de 5 Globos (32 x 64)
def build_farol_prado_5globos() -> Image.Image:
    w, h = 32, 64
    img = new(w, h)

    # Base de hierro fundido verde oscuro
    cx = 16
    rect(img, cx - 4, h - 8, cx + 4, h - 1, IRON_GREEN.dark)
    rect(img, cx - 2, h - 16, cx + 2, h - 8, IRON_GREEN.base)
    vline(img, cx - 1, 20, h - 16, IRON_GREEN.base)
    vline(img, cx, 20, h - 16, IRON_GREEN.hl)
    vline(img, cx + 1, 20, h - 16, IRON_GREEN.dark)

    # Brazos curvos de hierro hacia los 4 lados
    hline(img, cx - 10, cx + 10, 22, IRON_GREEN.base)
    vline(img, cx - 10, 16, 22, IRON_GREEN.base)
    vline(img, cx + 10, 16, 22, IRON_GREEN.base)
    hline(img, cx - 5, cx + 5, 25, IRON_GREEN.base)
    vline(img, cx - 5, 18, 25, IRON_GREEN.base)
    vline(img, cx + 5, 18, 25, IRON_GREEN.base)

    # 5 Globos luminosos esféricos blancos opalinos
    def draw_globe(gx, gy):
        rect(img, gx - 2, gy - 2, gx + 2, gy + 2, rgb("ffffff"))
        px(img, gx - 1, gy - 1, rgb("fef08a"))
        frame(img, gx - 2, gy - 2, gx + 2, gy + 2, rgb("e2e8f0"))
        # Base de fijación de bronce
        px(img, gx, gy + 3, rgb("ca8a04"))

    # Globo central superior
    draw_globe(cx, 10)
    # Globos laterales
    draw_globe(cx - 10, 15)
    draw_globe(cx + 10, 15)
    draw_globe(cx - 5, 18)
    draw_globe(cx + 5, 18)

    return outline(img)


# 9. Banca de la Alameda (44 x 24)
def build_banca_alameda() -> Image.Image:
    w, h = 44, 24
    img = new(w, h)

    # Patas y apoyabrazos de hierro forjado verde
    for px_leg in (3, w - 5):
        rect(img, px_leg, 8, px_leg + 2, h - 2, IRON_GREEN.dark)
        px(img, px_leg + 1, 7, IRON_GREEN.hl)
        px(img, px_leg + 1, h - 1, IRON_GREEN.dark)

    # Tablones de teca barnizada del respaldo
    for by in (4, 8, 12):
        hline(img, 1, w - 2, by, WOOD.base)
        hline(img, 1, w - 2, by + 1, WOOD.shadow)
        px(img, 1, by, WOOD.hl)
        px(img, w - 2, by, WOOD.hl)

    # Asiento horizontal
    rect(img, 0, 15, w - 1, 18, WOOD.base)
    hline(img, 0, w - 1, 15, WOOD.hl)
    hline(img, 0, w - 1, 18, WOOD_DARK.dark)

    return outline(img)


# 10. Hoja de Palomas de El Prado (48 x 16 - 4 frames de 12x16)
def build_paloma_prado() -> Image.Image:
    w_frame, h_frame = 12, 16
    img = new(w_frame * 4, h_frame)

    # Frame 0: Idle pie
    f0 = 0 * w_frame
    rect(img, f0 + 4, 8, f0 + 8, 12, rgb("94a3b8"))     # cuerpo gris azulado
    rect(img, f0 + 3, 5, f0 + 6, 8, rgb("64748b"))      # cabeza y cuello
    px(img, f0 + 5, 6, rgb("10b981"))                   # tornasol verde cuello
    px(img, f0 + 2, 7, rgb("d97706"))                   # piquito
    px(img, f0 + 4, 5, rgb("0f172a"))                   # ojito
    rect(img, f0 + 5, 13, f0 + 5, 15, rgb("e11d48"))    # patitas rojas
    rect(img, f0 + 7, 13, f0 + 7, 15, rgb("e11d48"))
    px(img, f0 + 9, 11, rgb("334155"))                  # cola

    # Frame 1: Picoteando en el suelo
    f1 = 1 * w_frame
    rect(img, f1 + 3, 9, f1 + 7, 13, rgb("94a3b8"))     # cuerpo inclinado
    rect(img, f1 + 1, 10, f1 + 4, 13, rgb("64748b"))    # cabeza agachada
    px(img, f1, 14, rgb("d97706"))                      # pico tocando suelo
    px(img, f1 + 2, 11, rgb("0f172a"))                  # ojito
    rect(img, f1 + 5, 14, f1 + 5, 15, rgb("e11d48"))    # patitas
    rect(img, f1 + 7, 14, f1 + 7, 15, rgb("e11d48"))
    px(img, f1 + 8, 9, rgb("334155"))                   # cola elevada

    # Frame 2: Vuelo - alas arriba
    f2 = 2 * w_frame
    rect(img, f2 + 4, 6, f2 + 8, 11, rgb("94a3b8"))     # cuerpo
    rect(img, f2 + 3, 4, f2 + 6, 7, rgb("64748b"))      # cabeza
    px(img, f2 + 2, 5, rgb("d97706"))                   # pico
    # Alas abiertas hacia arriba
    rect(img, f2 + 5, 1, f2 + 8, 5, rgb("cbd5e1"))
    rect(img, f2 + 7, 2, f2 + 10, 6, rgb("64748b"))
    px(img, f2 + 9, 10, rgb("334155"))                  # cola

    # Frame 3: Vuelo - alas extendidas planeando
    f3 = 3 * w_frame
    rect(img, f3 + 3, 6, f3 + 8, 10, rgb("94a3b8"))
    rect(img, f3 + 1, 5, f3 + 4, 8, rgb("64748b"))
    px(img, f3, 6, rgb("d97706"))
    # Alas horizontales
    hline(img, f3 + 2, f3 + 10, 7, rgb("cbd5e1"))
    hline(img, f3 + 3, f3 + 11, 8, rgb("64748b"))
    px(img, f3 + 9, 8, rgb("334155"))

    return outline(img)


def main():
    print("Construyendo assets monumentales para El Prado y La Alameda...")
    save(build_puesto_pizzacono(), "assets/sprites/props/city/puesto_pizzacono.png", preview=2)
    save(build_heladeria_bits_and_ice(), "assets/sprites/props/city/heladeria_bits_and_ice.png", preview=2)
    save(build_fastfood_burger_queen(), "assets/sprites/props/city/fastfood_burger_queen.png", preview=2)
    save(build_banco_bisa_144(), "assets/sprites/props/city/banco_bisa_144.png", preview=2)
    save(build_galeria_prado_192(), "assets/sprites/props/city/galeria_prado_192.png", preview=2)
    save(build_jardinera_alameda_rejas(), "assets/sprites/props/city/jardinera_alameda_rejas.png", preview=2)
    save(build_arbol_prado_frondoso(), "assets/sprites/props/city/arbol_prado_frondoso.png", preview=2)
    save(build_farol_prado_5globos(), "assets/sprites/props/city/farol_prado_5globos.png", preview=2)
    save(build_banca_alameda(), "assets/sprites/props/city/banca_alameda.png", preview=2)
    save(build_paloma_prado(), "assets/sprites/characters/paloma_prado.png", preview=2)
    print("¡Assets generados exitosamente!")


if __name__ == "__main__":
    main()
