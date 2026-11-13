"""Genera todos los assets visuales en pixel art para la Tienda y Confitería de Doña Julia:
1. tienda_julia_facade.png (144x200 px): Fachada exterior en Bloque 3 Norte
2. tienda_julia_interior.png (480x288 px): Interior explorable del local
3. Fachadas ajustadas del Bloque 3:
   - galeria_prado_128.png (128x192 px)
   - edif_valdivia_208.png (208x256 px)
   - banco_bisa_128.png (128x200 px)
   - heladeria_bits_and_ice_96.png (96x200 px)
   - fastfood_burger_queen_96.png (96x200 px)
4. Iconos de pedidos e inventario (16x16 px):
   - icon_saltena_carne.png
   - icon_saltena_pollo.png
   - icon_llaucha.png
   - icon_cafe_negro.png
   - icon_cafe_leche.png
   - icon_diario.png
5. UI de atención:
   - order_bubble_base.png (56x32 px)
   - hud_tray.png (84x28 px)
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from city_art_lib import (  # noqa: E402
    BLACK_PAINT, CLEAR, CONCRETE, CREAM, DARK_CONCRETE, GLASS, GLASS_DARK,
    METAL, OCHRE, OUT, OUT_SOFT, RED, SILVER, STONE, WHITE_PAINT, WOOD, WOOD_DARK, YELLOW,
    Ramp, awning, bevel, door, frame, hline, new, outline,
    plaster, px, rect, rgb, ramp, save, sign, text, text_size,
    vline, window,
)

FONT_PATH = os.path.join(ROOT, "assets/fonts/m5x7/m5x7.ttf")
PROPS_DIR = os.path.join(ROOT, "assets/sprites/props/city")
ENV_DIR = os.path.join(ROOT, "assets/sprites/environments")
UI_DIR = os.path.join(ROOT, "assets/sprites/ui")

os.makedirs(PROPS_DIR, exist_ok=True)
os.makedirs(ENV_DIR, exist_ok=True)
os.makedirs(UI_DIR, exist_ok=True)

# Rampas de color temáticas
BURGUNDY = Ramp(rgb("9b2234"), rgb("781826"), rgb("54101a"), rgb("360810"))
GOLD_SIGN = Ramp(rgb("fef08a"), rgb("facc15"), rgb("ca8a04"), rgb("854d0e"))
WARM_CREAM = Ramp(rgb("fffbeb"), rgb("fef3c7"), rgb("fde68a"), rgb("f59e0b"))
TILE_WARM = Ramp(rgb("f5e6d3"), rgb("e8d5be"), rgb("cfbba2"), rgb("9e8a72"))
TILE_RED = Ramp(rgb("c27158"), rgb("a5533c"), rgb("833b27"), rgb("592416"))
DARK_WOOD = Ramp(rgb("6c482f"), rgb("4e321e"), rgb("362112"), rgb("221309"))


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


# =============================================================================
# 1. FACHADA EXTERIOR: TIENDA & CONFITERÍA DOÑA JULIA (144 x 200 px)
# =============================================================================
def build_tienda_julia_facade() -> Image.Image:
    w, h = 144, 200
    img = new(w, h)
    
    # Muro principal en tono crema clásico con estuco paceño
    wall = ramp("fdf8ee", "f4ecdc", "d8ceba", "a89e8a")
    plaster(img, 0, 10, w - 1, h - 1, wall, seed=204, stains=0.03)
    
    # Cornisa superior republicana con remate de yesería
    rect(img, 0, 0, w - 1, 10, BURGUNDY.base)
    hline(img, 0, w - 1, 0, BURGUNDY.hl)
    hline(img, 0, w - 1, 10, BURGUNDY.dark)
    cornice(img, 10, WHITE_PAINT, 5)
    
    # Pisos superiores (ventanas republicanas de guillotina con persianas y balconcillos)
    for wx in (16, 80):
        # Marco exterior de piedra blanca
        rect(img, wx - 2, 24, wx + 46, 76, WHITE_PAINT.base)
        rect(img, wx, 26, wx + 44, 74, GLASS_DARK.shadow)
        # Vidrios con reflejos
        rect(img, wx + 2, 28, wx + 20, 46, GLASS.base)
        rect(img, wx + 24, 28, wx + 42, 46, GLASS.base)
        rect(img, wx + 2, 50, wx + 20, 72, GLASS.shadow)
        rect(img, wx + 24, 50, wx + 42, 72, GLASS.shadow)
        # Barandilla de hierro forjado
        for bx in range(wx, wx + 45, 4):
            vline(img, bx, 66, 76, ramp("44403c", "292524", "1c1917", "0c0a09").base)
        hline(img, wx - 2, wx + 46, 66, WHITE_PAINT.hl)
        frame(img, wx - 2, 24, wx + 46, 76, OUT)
    
    # Friso intermedio y gran letrero iluminado
    cornice(img, 84, WHITE_PAINT, 4)
    # Letrero de madera burdeos y oro: "SNACK DOÑA JULIA"
    sign_w, sign_h = 132, 24
    sx = (w - sign_w) // 2
    sy = 92
    rect(img, sx, sy, sx + sign_w - 1, sy + sign_h - 1, BURGUNDY.base)
    rect(img, sx + 2, sy + 2, sx + sign_w - 3, sy + sign_h - 3, BURGUNDY.shadow)
    bevel(img, sx, sy, sx + sign_w - 1, sy + sign_h - 1, GOLD_SIGN)
    text(img, sx + 6, sy + 2, "SNACK & CONFITERIA", rgb("fef08a"))
    text(img, sx + 20, sy + 11, "DOÑA JULIA", rgb("ffffff"))
    frame(img, sx, sy, sx + sign_w - 1, sy + sign_h - 1, OUT)
    
    # Toldo tradicional a rayas bordó y crema (y=118..138)
    awning(img, 4, 118, w - 8, 20, BURGUNDY.base, CREAM.base, stripe=8, scallop=True)
    
    # Planta baja comercial:
    # Marco de madera oscura y pilastras
    rect(img, 4, 138, w - 5, h - 8, DARK_WOOD.base)
    for col_x in (4, 76, w - 10):
        rect(img, col_x, 138, col_x + 6, h - 8, DARK_WOOD.hl)
        vline(img, col_x + 6, 138, h - 8, DARK_WOOD.dark)
    
    # 1. Ventanal de Exhibición (lado izquierdo: x=14..72)
    # Vitrina iluminada donde se aprecian salteñas en fuentes
    rect(img, 14, 144, 72, 190, rgb("fffbeb"))  # Luz ámbar de vitrina
    rect(img, 16, 172, 70, 188, WOOD.shadow)     # Mostrador exhibidor
    # Bandejas plateadas y salteñas pixeladas
    rect(img, 20, 170, 40, 173, SILVER.hl)
    for sx_i in (22, 28, 34):
        rect(img, sx_i, 168, sx_i + 4, 171, OCHRE.base) # Salteñas doradas
    rect(img, 44, 170, 66, 173, SILVER.hl)
    for sx_i in (46, 52, 58):
        rect(img, sx_i, 168, sx_i + 4, 171, TILE_RED.hl) # Salteñas picantes
    # Vidrio con reflejos cruzados
    for d in range(0, 24, 6):
        px(img, 20 + d, 148 + d, GLASS.hl)
        px(img, 42 + d, 148 + d, GLASS.hl)
    frame(img, 14, 144, 72, 190, DARK_WOOD.dark)
    
    # 2. Puerta de Acceso Vidriada (lado derecho: x=86..132)
    door(img, 86, 142, 46, 50, DARK_WOOD, glass_top=True)
    # Cartel verde "ABIERTO" colgado de ventanilla
    rect(img, 98, 154, 120, 162, ramp("22c55e", "16a34a", "15803d", "14532d").base)
    text(img, 100, 154, "ABIERTO", rgb("ffffff"))
    # Manija de bronce
    rect(img, 88, 168, 90, 174, GOLD_SIGN.base)
    
    # Zócalo inferior de granito gris
    zocalo(img, 8, STONE)
    
    return outline(img)


# =============================================================================
# 2. INTERIOR DEL LOCAL: SNACK DOÑA JULIA (480 x 288 px)
# =============================================================================
def build_tienda_julia_interior() -> Image.Image:
    w, h = 480, 288
    img = new(w, h)
    
    # 1. Paredes: Franja superior y zócalo de madera
    # Altura de pared: y = 0..108
    wall_cream = ramp("fffdf5", "fbf3de", "ede2c2", "c7baa0")
    rect(img, 0, 0, w - 1, 108, wall_cream.base)
    for x in range(0, w, 24):
        vline(img, x, 0, 80, wall_cream.hl) # Patrón de papel tapiz fino
    
    # Zócalo inferior de madera en las paredes (y = 80..108)
    rect(img, 0, 80, w - 1, 108, DARK_WOOD.base)
    hline(img, 0, w - 1, 80, DARK_WOOD.hl)
    hline(img, 0, w - 1, 108, DARK_WOOD.dark)
    for x in range(0, w, 32):
        rect(img, x + 2, 84, x + 28, 104, DARK_WOOD.shadow)
        frame(img, x + 2, 84, x + 28, 104, DARK_WOOD.dark)
    
    # Ventana amplia hacia El Prado (x = 32..160, y = 14..72)
    rect(img, 30, 12, 162, 74, WHITE_PAINT.base)
    rect(img, 34, 16, 158, 70, GLASS.shadow)
    # Siluetas de árboles y farol exterior a través del vidrio
    rect(img, 50, 30, 80, 68, ramp("86efac", "4ade80", "22c55e", "16a34a").shadow)
    rect(img, 120, 24, 140, 68, ramp("60a5fa", "3b82f6", "1d4ed8", "1e3a8a").shadow)
    frame(img, 30, 12, 162, 74, OUT)
    vline(img, 96, 16, 70, WHITE_PAINT.hl)
    
    # Reloj de pared clásico de péndulo (x = 220, y = 16..54)
    rect(img, 220, 16, 244, 46, WOOD.base)
    rect(img, 224, 20, 240, 36, rgb("fffbeb")) # Esfera reloj
    px(img, 232, 28, OUT)                       # Centro
    vline(img, 232, 24, 28, OUT)                # Manecilla hora
    hline(img, 232, 237, 28, OUT)               # Manecilla min
    frame(img, 220, 16, 244, 46, WOOD.dark)
    vline(img, 232, 46, 54, GOLD_SIGN.base)     # Péndulo
    rect(img, 230, 52, 234, 55, GOLD_SIGN.hl)
    
    # Cuadros en pared:
    # 1. Afiche Los Kjarkas (x = 280, y = 18..52)
    rect(img, 280, 18, 320, 52, ramp("fbbf24", "f59e0b", "d97706", "92400e").base)
    rect(img, 282, 20, 318, 50, ramp("b91c1c", "991b1b", "7f1d1d", "450a0a").base)
    text(img, 285, 23, "KJARKA", rgb("fef08a"))
    frame(img, 280, 18, 320, 52, WOOD_DARK.base)
    
    # 2. Foto histórica Tranvía de La Paz (x = 340, y = 18..52)
    rect(img, 340, 18, 380, 52, ramp("d6d3d1", "a8a29e", "78716c", "44403c").base)
    rect(img, 342, 20, 378, 50, ramp("e7e5e4", "d6d3d1", "a8a29e", "57534e").shadow)
    frame(img, 340, 18, 380, 52, WOOD_DARK.base)
    
    # Puerta a cocina / trastienda de Doña Julia (x = 420..460, y = 30..108)
    rect(img, 420, 30, 460, 108, ramp("1e293b", "0f172a", "020617", "000000").base)
    # Cortina de tela floreada doblada
    rect(img, 420, 30, 445, 100, ramp("fb7185", "f43f5e", "e11d48", "9f1239").base)
    frame(img, 420, 30, 460, 108, DARK_WOOD.hl)
    
    # 2. Suelo del local: Baldosas ajedrezadas (y = 108..287)
    # Tamaño baldosa: 16x16
    for ty in range(108, h, 16):
        for tx in range(0, w, 16):
            is_dark = ((tx // 16) + (ty // 16)) % 2 == 1
            col = TILE_RED if is_dark else TILE_WARM
            rect(img, tx, ty, min(tx + 15, w - 1), min(ty + 15, h - 1), col.base)
            hline(img, tx, min(tx + 15, w - 1), ty, col.hl)
            vline(img, tx, ty, min(ty + 15, h - 1), col.hl)
            hline(img, tx, min(tx + 15, w - 1), min(ty + 15, h - 1), col.dark)
            vline(img, min(tx + 15, w - 1), ty, min(ty + 15, h - 1), col.dark)
    
    # Puerta vidriada de entrada desde la calle (esquina inferior izquierda: x = 16..64, y = 240..287)
    rect(img, 14, 236, 66, 287, DARK_WOOD.base)
    rect(img, 18, 240, 62, 284, GLASS.shadow)
    frame(img, 14, 236, 66, 287, OUT)
    # Campanilla de bronce sobre la puerta
    rect(img, 36, 230, 44, 236, GOLD_SIGN.hl)
    px(img, 40, 237, GOLD_SIGN.dark)
    
    # Mesas y Sillas en Zona de Clientes:
    # Mesa 1: x = 80, y = 140
    # Mesa 2: x = 140, y = 200
    for mx, my in ((80, 140), (140, 200)):
        # Mantel a cuadros
        rect(img, mx - 22, my - 12, mx + 22, my + 12, ramp("f87171", "ef4444", "dc2626", "991b1b").base)
        rect(img, mx - 18, my - 8, mx + 18, my + 8, WHITE_PAINT.base)
        # Florero y azucarero
        rect(img, mx - 2, my - 16, mx + 2, my - 10, ramp("38bdf8", "0284c7", "0369a1", "075985").base)
        frame(img, mx - 22, my - 12, mx + 22, my + 12, OUT)
        # Sillas
        for sx_i in (mx - 32, mx + 26):
            rect(img, sx_i, my - 6, sx_i + 8, my + 10, WOOD.base)
            rect(img, sx_i, my - 14, sx_i + 8, my - 6, WOOD.hl)
            frame(img, sx_i, my - 14, sx_i + 8, my + 10, OUT)
    
    # 3. MOSTRADOR PRINCIPAL EN L:
    # Mostrador horizontal: x = 200..460, y = 130..164
    rect(img, 200, 130, 460, 164, DARK_WOOD.base)
    # Tapa superior de madera lustrada
    rect(img, 196, 126, 464, 138, WOOD.hl)
    hline(img, 196, 464, 126, WOOD.hl)
    hline(img, 196, 464, 138, WOOD.dark)
    frame(img, 196, 126, 464, 164, OUT)
    # Zócalo y paneles frontales del mostrador
    for px_i in range(204, 450, 40):
        rect(img, px_i, 142, px_i + 32, 160, DARK_WOOD.shadow)
        frame(img, px_i, 142, px_i + 32, 160, DARK_WOOD.dark)
    
    # Banquetas altas frente al mostrador (x = 230, 290, 350, 410; y = 168)
    for bx in (230, 290, 350, 410):
        # Asiento acolchado bordó
        rect(img, bx - 8, 168, bx + 8, 176, BURGUNDY.hl)
        rect(img, bx - 8, 172, bx + 8, 176, BURGUNDY.shadow)
        frame(img, bx - 8, 168, bx + 8, 176, OUT)
        # Pata cromada
        vline(img, bx, 177, 192, SILVER.hl)
        vline(img, bx + 1, 177, 192, SILVER.shadow)
        rect(img, bx - 5, 191, bx + 6, 194, SILVER.base)
    
    # Objetos sobre el mostrador:
    # 1. Caja registradora retro (x = 420..448, y = 106..130)
    rect(img, 420, 106, 448, 128, SILVER.base)
    rect(img, 424, 110, 444, 116, ramp("facc15", "eab308", "ca8a04", "a16207").base) # Visor numérico
    rect(img, 424, 118, 444, 126, ramp("334155", "1e293b", "0f172a", "020617").base) # Teclado
    px(img, 449, 118, GOLD_SIGN.base) # Manivela
    frame(img, 420, 106, 448, 128, OUT)
    
    # 2. Servilleteros y Platillo de cambio (x = 310..340, y = 124..130)
    rect(img, 312, 122, 322, 129, SILVER.hl)
    rect(img, 330, 124, 342, 128, GOLD_SIGN.hl) # Platillo monedas
    
    # 4. ZONA DE TRABAJO TRASERA (x = 200..460, y = 80..126):
    # Estación 1: Vitrina de Empanadas (x = 210..270, y = 80..116)
    rect(img, 210, 80, 270, 116, GLASS.shadow)
    rect(img, 212, 82, 268, 114, rgb("fef9c3")) # Luz cálida interior
    # Bandeja 1 (Salteñas)
    rect(img, 216, 94, 264, 96, SILVER.hl)
    for sx_i in range(218, 262, 8):
        rect(img, sx_i, 90, sx_i + 5, 94, OCHRE.hl)
    # Bandeja 2 (Llauchas con queso)
    rect(img, 216, 108, 264, 110, SILVER.hl)
    for sx_i in range(218, 262, 9):
        rect(img, sx_i, 104, sx_i + 6, 108, TILE_RED.hl)
    frame(img, 210, 80, 270, 116, DARK_WOOD.hl)
    
    # Estación 2: Cafetera / Caldera de Cobre (x = 286..336, y = 74..116)
    # Gran samovar / caldera de cobre brillante
    copp = ramp("fdba74", "fb923c", "ea580c", "9a3412")
    rect(img, 290, 78, 332, 116, copp.base)
    rect(img, 292, 80, 300, 114, copp.hl)       # Brillo curvo
    rect(img, 322, 80, 330, 114, copp.shadow)
    # Tapa y perilla de bronce
    rect(img, 298, 72, 324, 78, GOLD_SIGN.base)
    px(img, 311, 70, GOLD_SIGN.hl)
    # Medidor de nivel de agua y grifo
    vline(img, 311, 86, 106, GLASS.hl)
    rect(img, 326, 106, 336, 110, GOLD_SIGN.base) # Caño dispensador
    # Tazas apiladas
    rect(img, 340, 92, 348, 98, WHITE_PAINT.hl)
    rect(img, 340, 100, 348, 106, WHITE_PAINT.hl)
    frame(img, 290, 78, 332, 116, OUT)
    
    # Estación 3: Estante de Periódicos (x = 360..408, y = 76..116)
    rect(img, 360, 76, 408, 116, WOOD.base)
    # Repisas inclinadas con diarios expuestos
    rect(img, 364, 82, 404, 94, WHITE_PAINT.base)
    text(img, 366, 84, "DIARIO", rgb("0f172a"))
    rect(img, 364, 98, 404, 110, CREAM.base)
    text(img, 366, 100, "PRESENCIA", rgb("0f172a"))
    frame(img, 360, 76, 408, 116, DARK_WOOD.dark)

    return outline(img)


# =============================================================================
# 3. FACHADAS REAJUSTADAS DEL BLOQUE 3 (TOTAL 800 PX)
# =============================================================================
def build_galeria_prado_128() -> Image.Image:
    """Galería comercial reducida a 128 px, conservando el portal de acceso y cartel."""
    w, h = 128, 192
    img = new(w, h)
    wall = ramp("eee2c8", "d8c8a4", "b4a27e", "7e6e52")
    teal_tr = ramp("468078", "32645e", "224844", "142e2c")
    plaster(img, 0, 12, w - 1, h - 1, wall, seed=161, stains=0.04)
    rect(img, 0, 0, w - 1, 12, teal_tr.base)
    cornice(img, 12, WHITE_PAINT, 4)
    # Letrero superior
    sign(img, 10, 18, 108, 14, "GALERIA EL PRADO", ramp("1e3a5f", "142840", "0c1a2c", "060d16"), rgb("f0d060"))
    # Ventanas piso superior
    for wx in (12, 80):
        window(img, wx, 36, 36, 40, GLASS_DARK, WHITE_PAINT, panes=2)
    # Planta baja: Gran portal de acceso hacia la galería y baños
    rect(img, 16, 92, 112, h - 6, ramp("1e222a", "14161c", "0a0c10", "040406").base)
    frame(img, 15, 91, 113, h - 5, STONE.base)
    # Cartel indicador hacia baños
    rect(img, 24, 102, 104, 116, ramp("0284c7", "0369a1", "075985", "0c4a6e").base)
    text(img, 28, 104, "BAÑOS ->", rgb("ffffff"))
    zocalo(img, 6, STONE)
    return outline(img)


def build_edif_valdivia_208() -> Image.Image:
    """Torre Inversiones Valdivia S.A. ajustada a 208 px con rampa y lobby."""
    w, h = 208, 256
    img = new(w, h)
    plaster(img, 0, 0, w - 1, h - 1, DARK_CONCRETE, seed=151, stains=0.02)
    # Muro cortina vidriado azul oscuro
    for fy in range(10, 150, 34):
        hline(img, 0, w - 1, fy - 2, CONCRETE.hl)
        for x in range(10, w - 20, 34):
            rect(img, x, fy, x + 28, fy + 24, GLASS_DARK.base)
            rect(img, x, fy + 12, x + 28, fy + 24, GLASS_DARK.shadow)
            for i in range(0, 18, 6):
                px(img, x + 3 + i // 2, fy + 2 + i // 3, GLASS.hl)
            frame(img, x - 1, fy - 1, x + 29, fy + 25, OUT)
    # Friso corporativo
    cornice(img, 148, CONCRETE, 6)
    sign(img, 14, 158, 180, 16, "INVERSIONES VALDIVIA S.A.", ramp("182840", "121e30", "0c1422", "060a12"), rgb("f0cf70"), border=rgb("9c7c32"))
    # Planta baja
    rect(img, 0, 180, w - 1, 255, CONCRETE.base)
    # Lobby de cristal
    rect(img, 16, 192, 110, 249, GLASS_DARK.shadow)
    door(img, 38, 196, 50, 53, ramp("b8c0c8", "929aa4", "68707a", "40464e"), glass_top=True)
    frame(img, 15, 191, 111, 250, OUT)
    # Cámara CCTV
    bevel(img, 94, 182, 107, 188, SILVER)
    px(img, 96, 185, RED.base)
    # Portón lateral de carga (Rampa donde descargan las cajas de archivo)
    bevel(img, 134, 168, 196, 180, ramp("d8a030", "b88220", "885e14", "52360a"))
    text(img, 146, 170, "CARGA", rgb("201810"))
    rect(img, 136, 186, 196, 250, ramp("334155", "1e293b", "0f172a", "020617").base)
    # Persianas metálicas semiabiertas
    for py_i in range(186, 216, 4):
        hline(img, 136, 196, py_i, METAL.hl)
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def build_banco_bisa_128() -> Image.Image:
    """Banco BISA reajustado a 128 px con mármol y cajeros."""
    w, h = 128, 200
    img = new(w, h)
    marble = ramp("f5ede4", "e6dcd0", "ccbfb0", "9a8c7c")
    bisa_bgy = ramp("9a2c38", "78202a", "56141c", "380a10")
    gold = ramp("fae48c", "e4c856", "b89c34", "7c641c")
    plaster(img, 0, 10, w - 1, h - 1, marble, seed=173, stains=0.01)
    cornice(img, 8, WHITE_PAINT, 5)
    # Friso superior bordó
    rect(img, 0, 14, w - 1, 38, bisa_bgy.base)
    sign(img, 14, 18, 100, 16, "BANCO BISA", bisa_bgy, gold.hl, border=gold.shadow)
    # Ventanas corporativas pisos superiores
    for wx in (12, 70):
        window(img, wx, 48, 46, 54, GLASS_DARK, WHITE_PAINT, panes=2)
    cornice(img, 110, WHITE_PAINT, 4)
    # Planta baja con cajero automático y lobby
    rect(img, 10, 122, 54, 190, GLASS_DARK.shadow)
    rect(img, 18, 140, 46, 180, ramp("0284c7", "0369a1", "075985", "0c4a6e").base)
    text(img, 24, 144, "ATM", rgb("ffffff"))
    frame(img, 10, 122, 54, 190, OUT)
    # Puerta de cristal giratoria
    rect(img, 64, 122, 118, 190, GLASS_DARK.base)
    door(img, 72, 126, 38, 66, ramp("94a3b8", "64748b", "475569", "334155"), glass_top=True)
    frame(img, 64, 122, 118, 190, OUT)
    zocalo(img, 8, STONE)
    return outline(img)


def build_bits_and_ice_160() -> Image.Image:
    """Heladería Bits & Ice completa de 160 px: tonos pastel fucsia/crema, pérgola y gran vitrina de helados."""
    w, h = 160, 200
    img = new(w, h)
    fuchsia = ramp("f43f8e", "db2777", "9d174d", "500728")
    rect(img, 0, 0, w - 1, h - 1, WHITE_PAINT.base)
    # Portal superior fucsia
    rect(img, 0, 14, w - 1, 56, fuchsia.base)
    frame(img, 0, 14, w - 1, 56, fuchsia.dark)
    sign(img, 12, 20, 136, 26, "BITS & ICE", fuchsia, rgb("ffffff"), border=rgb("fbcfe8"))
    
    # Cono de helado en pixel art en el letrero (x: 18..28, y: 22..38)
    # Barquillo
    px(img, 23, 36, rgb("d97706"))
    rect(img, 22, 33, 24, 35, rgb("f59e0b"))
    rect(img, 21, 30, 25, 32, rgb("f59e0b"))
    # Bolas de helado
    rect(img, 20, 25, 26, 29, rgb("f43f8e"))
    rect(img, 21, 22, 25, 24, rgb("38bdf8"))
    
    # Pérgola moderna blanca con listones verticales
    for px_i in range(10, w - 10, 14):
        rect(img, px_i, 56, px_i + 3, 104, WHITE_PAINT.hl)
        vline(img, px_i + 3, 56, 104, WHITE_PAINT.shadow)
        
    # Toldo curvo pastel fucsia y crema sobre el mostrador
    awning(img, 8, 102, 94, 18, fuchsia.base, rgb("fdf2f8"), stripe=8, scallop=True)
    
    # Mostrador vitrina refrigerada (x: 10..98, y: 120..192)
    rect(img, 10, 120, 98, 192, GLASS.base)
    rect(img, 12, 148, 96, 188, WHITE_PAINT.hl)
    # 6 Cubetas de helado artesanal con colores vivos
    ice_colors = [
        rgb("f43f8e"), # Fresa
        rgb("fbbf24"), # Vainilla
        rgb("38bdf8"), # Chicle
        rgb("a855f7"), # Mora
        rgb("22c55e"), # Menta
        rgb("78350f"), # Chocolate
    ]
    for i, col in enumerate(ice_colors):
        ix = 14 + i * 13
        rect(img, ix, 152, ix + 10, 168, col)
        px(img, ix + 2, 154, rgb("ffffff", 200)) # Brillo
        frame(img, ix, 152, ix + 10, 168, SILVER.shadow)
    frame(img, 10, 120, 98, 192, fuchsia.base)
    text(img, 18, 174, "HELADOS ARTESANALES", rgb("db2777"))
    
    # Puerta de cristal con manija cromada (x: 106..150, y: 114..192)
    rect(img, 106, 114, 150, 192, GLASS_DARK.shadow)
    door(img, 112, 120, 34, 72, ramp("e2e8f0", "cbd5e1", "94a3b8", "64748b"), glass_top=True)
    frame(img, 106, 114, 150, 192, fuchsia.shadow)
    
    zocalo(img, 8, STONE)
    return outline(img)


def build_burger_queen_160() -> Image.Image:
    """Burger Queen completa de 160 px: estética oficial parodia Burger King, marquesina y mostrador."""
    w, h = 160, 200
    img = new(w, h)
    b_red = ramp("ef4444", "dc2626", "991b1b", "5c0d0d")
    b_yel = ramp("fbbf24", "f59e0b", "b45309", "78350f")
    b_blu = ramp("3b82f6", "1d4ed8", "1e3a8a", "0f172a")
    rect(img, 0, 0, w - 1, h - 1, CREAM.base)
    # Marquesina superior azul marino
    rect(img, 0, 12, w - 1, 58, b_blu.base)
    frame(img, 0, 12, w - 1, 58, b_blu.dark)
    # Letrero principal
    sign(img, 10, 18, 140, 30, "BURGER QUEEN", b_red, b_yel.hl, border=b_yel.dark)
    
    # Toldo ondulado rojo y amarillo
    awning(img, 6, 68, 100, 22, b_red.base, b_yel.base, stripe=8, scallop=True)
    
    # Ventanal de pedidos al paso (x: 8..102, y: 110..192)
    rect(img, 8, 110, 102, 192, GLASS.shadow)
    # Menú luminoso superior
    rect(img, 12, 114, 98, 134, rgb("1e1b4b"))
    text(img, 16, 118, "A LA PARRILLA", rgb("fef08a"))
    text(img, 16, 126, "COMBOS · PAPAS · SODA", rgb("fca5a5"))
    # Barra de despacho en acero inoxidable
    rect(img, 12, 144, 98, 188, SILVER.base)
    frame(img, 12, 144, 98, 188, SILVER.shadow)
    # Caja registradora
    rect(img, 76, 134, 92, 144, rgb("334155"))
    px(img, 84, 136, rgb("22c55e"))
    frame(img, 8, 110, 102, 192, OUT)
    
    # Doble puerta de ingreso a salón (x: 110..152, y: 110..192)
    rect(img, 110, 110, 152, 192, GLASS_DARK.base)
    door(img, 114, 116, 34, 76, ramp("dc2626", "b91c1c", "991b1b", "7f1d1d"), glass_top=True)
    frame(img, 110, 110, 152, 192, OUT)
    
    zocalo(img, 8, DARK_CONCRETE)
    return outline(img)


def build_balaustrada_sur() -> Image.Image:
    """Balaustrada republicana modular de piedra tallada y rejería verde paceña (128x48 px)."""
    w, h = 128, 48
    img = new(w, h)
    stone_base = rgb("8c847c")
    stone_hl = rgb("ded8ce")
    stone_sh = rgb("58524a")
    iron_green = rgb("1b4332")
    iron_hl = rgb("2d6a4f")
    gold_spear = rgb("d4af37")

    # Zócalo inferior de piedra labrada (y: 34..47)
    rect(img, 0, 34, w - 1, 47, stone_base)
    hline(img, 0, w - 1, 34, stone_hl)
    hline(img, 0, w - 1, 47, stone_sh)
    # Llagas verticales de bloques de piedra cada 32 px
    for px_b in (0, 32, 64, 96):
        vline(img, px_b, 34, 47, stone_sh)

    # Pasamanos superior de piedra biselada (y: 10..15)
    rect(img, 0, 10, w - 1, 15, stone_base)
    hline(img, 0, w - 1, 10, stone_hl)
    hline(img, 0, w - 1, 15, stone_sh)

    # Pilares de piedra con remate clásico esférico cada 32 px
    for px_p in (0, 32, 64, 96, 124):
        p_w = 6 if px_p < 124 else 4
        # Pilar
        rect(img, px_p, 8, px_p + p_w, 47, stone_base)
        vline(img, px_p, 8, 47, stone_hl)
        vline(img, px_p + p_w, 8, 47, stone_sh)
        # Remate superior del pilar (capitel y esfera)
        rect(img, px_p - 1 if px_p > 0 else 0, 6, px_p + p_w + 1, 8, stone_hl)
        rect(img, px_p + 1, 1, px_p + p_w - 1, 5, stone_base)
        px(img, px_p + 2, 0, stone_hl)

    # Rejería ornamental verde paceño entre pilares (y: 16..33)
    for px_p in (0, 32, 64, 96):
        x_start = px_p + 8
        x_end = px_p + 30 if px_p < 96 else 122
        # Barra horizontal superior e inferior de hierro
        hline(img, x_start, x_end, 16, iron_hl)
        hline(img, x_start, x_end, 33, iron_green)
        # Barrotes verticales con punta de lanza dorada
        for bx in range(x_start + 2, x_end, 4):
            vline(img, bx, 17, 32, iron_green)
            px(img, bx, 16, iron_hl)
            # Punta dorada
            px(img, bx, 14, gold_spear)
            px(img, bx, 15, gold_spear)

    return img


# =============================================================================
# 4. ICONOS DE PEDIDOS (16 x 16 px)
# =============================================================================
def build_icon_saltena_carne() -> Image.Image:
    img = new(16, 16)
    # Repulgue superior oscuro
    hline(img, 4, 11, 4, rgb("5c2c16"))
    # Masa dorada con jigote picante
    rect(img, 3, 5, 12, 10, rgb("d97706"))
    rect(img, 4, 6, 11, 9, rgb("f59e0b"))
    # Sombra inferior tostada
    hline(img, 4, 11, 11, rgb("78350f"))
    # Pinta roja picante
    px(img, 7, 7, rgb("dc2626"))
    return outline(img)


def build_icon_saltena_pollo() -> Image.Image:
    img = new(16, 16)
    hline(img, 4, 11, 4, rgb("78350f"))
    rect(img, 3, 5, 12, 10, rgb("f59e0b"))
    rect(img, 4, 6, 11, 9, rgb("fbbf24"))
    hline(img, 4, 11, 11, rgb("92400e"))
    # Pinta blanca dulce
    px(img, 7, 7, rgb("ffffff"))
    return outline(img)


def build_icon_llaucha() -> Image.Image:
    img = new(16, 16)
    # Forma ovalada con queso derretido desbordante
    rect(img, 2, 5, 13, 11, rgb("ea580c"))
    rect(img, 3, 6, 12, 10, rgb("facc15")) # Queso dorado
    px(img, 6, 8, rgb("ffffff"))          # Brillo de queso
    px(img, 9, 8, rgb("ffffff"))
    # Repulgue lateral
    vline(img, 2, 6, 10, rgb("9a3412"))
    vline(img, 13, 6, 10, rgb("9a3412"))
    return outline(img)


def build_icon_cafe_negro() -> Image.Image:
    img = new(16, 16)
    # Taza de loza blanca
    rect(img, 4, 7, 11, 13, rgb("f8fafc"))
    # Café oscuro hirviendo
    rect(img, 5, 8, 10, 10, rgb("1c1917"))
    # Asa de la taza
    rect(img, 11, 8, 13, 11, rgb("f8fafc"))
    px(img, 12, 9, CLEAR)
    # Platillo
    hline(img, 3, 12, 14, rgb("e2e8f0"))
    # Vapor blanco humeante
    px(img, 6, 4, rgb("ffffff"))
    px(img, 7, 3, rgb("ffffff"))
    px(img, 9, 4, rgb("ffffff"))
    px(img, 10, 3, rgb("ffffff"))
    return outline(img)


def build_icon_cafe_leche() -> Image.Image:
    img = new(16, 16)
    rect(img, 4, 7, 11, 13, rgb("f8fafc"))
    # Café con leche espumoso
    rect(img, 5, 8, 10, 10, rgb("b45309"))
    rect(img, 6, 8, 9, 9, rgb("fde68a")) # Espuma clara
    rect(img, 11, 8, 13, 11, rgb("f8fafc"))
    px(img, 12, 9, CLEAR)
    hline(img, 3, 12, 14, rgb("e2e8f0"))
    # Vapor
    px(img, 7, 4, rgb("ffffff"))
    px(img, 9, 4, rgb("ffffff"))
    return outline(img)


def build_icon_diario() -> Image.Image:
    img = new(16, 16)
    # Tabloide blanco doblado
    rect(img, 3, 3, 13, 13, rgb("f1f5f9"))
    # Titular negro
    hline(img, 5, 11, 5, rgb("0f172a"))
    # Columnas de texto
    hline(img, 5, 11, 7, rgb("64748b"))
    hline(img, 5, 11, 9, rgb("64748b"))
    hline(img, 5, 11, 11, rgb("64748b"))
    return outline(img)


# =============================================================================
# 5. UI DE ATENCIÓN: BOCADILLO DE PEDIDOS Y BANDEJA DE SAMUEL
# =============================================================================
def build_order_bubble_base() -> Image.Image:
    """Globo de cómic en pixel art de 56x32 px con fondo marfil y piquito inferior."""
    w, h = 56, 32
    img = new(w, h)
    # Caja redondeada principal (y = 0..24)
    rect(img, 2, 0, w - 3, 24, rgb("ffffff"))
    rect(img, 0, 2, w - 1, 22, rgb("ffffff"))
    # Sombra sutil interior
    hline(img, 2, w - 3, 24, rgb("e2e8f0"))
    # Piquito inferior centrado (x = 24..30, y = 25..30)
    for dy in range(6):
        hline(img, 24 + dy, 30 - dy, 25 + dy, rgb("ffffff"))
    # Contorno oscuro de 1 px
    frame(img, 1, 1, w - 2, 23, OUT)
    vline(img, 0, 2, 22, OUT)
    vline(img, w - 1, 2, 22, OUT)
    hline(img, 2, w - 3, 0, OUT)
    # Contorno del piquito
    for dy in range(6):
        px(img, 23 + dy, 25 + dy, OUT)
        px(img, 31 - dy, 25 + dy, OUT)
    return img


def build_hud_tray() -> Image.Image:
    """Bandeja de servicio de madera de 84x28 px para el HUD con 3 huecos."""
    w, h = 84, 28
    img = new(w, h)
    # Borde de madera barnizada
    rect(img, 0, 0, w - 1, h - 1, DARK_WOOD.base)
    rect(img, 2, 2, w - 3, h - 3, WOOD.base)
    hline(img, 0, w - 1, 0, WOOD.hl)
    frame(img, 0, 0, w - 1, h - 1, OUT)
    # 3 ranuras circulares / cuadradas para ítems (x = 8, 34, 60; w = 20, h = 20)
    for sx in (6, 32, 58):
        rect(img, sx, 4, sx + 19, 23, DARK_WOOD.shadow)
        frame(img, sx, 4, sx + 19, 23, DARK_WOOD.dark)
    return img


# =============================================================================
# EJECUCIÓN PRINCIPAL Y GUARDADO
# =============================================================================
def main():
    print("Generando assets para Tienda Doña Julia...")
    
    # Fachadas
    save(build_tienda_julia_facade(), os.path.join(PROPS_DIR, "tienda_julia_facade.png"))
    save(build_tienda_julia_interior(), os.path.join(ENV_DIR, "tienda_julia_interior.png"))
    save(build_galeria_prado_128(), os.path.join(PROPS_DIR, "galeria_prado_128.png"))
    save(build_edif_valdivia_208(), os.path.join(PROPS_DIR, "edif_valdivia_208.png"))
    save(build_banco_bisa_128(), os.path.join(PROPS_DIR, "banco_bisa_128.png"))
    # Fachadas Bloque 3 expandidas
    save(build_bits_and_ice_160(), os.path.join(PROPS_DIR, "heladeria_bits_and_ice_160.png"))
    save(build_burger_queen_160(), os.path.join(PROPS_DIR, "fastfood_burger_queen_160.png"))
    save(build_balaustrada_sur(), os.path.join(PROPS_DIR, "balaustrada_sur.png"))
    
    # Iconos
    save(build_icon_saltena_carne(), os.path.join(UI_DIR, "icon_saltena_carne.png"))
    save(build_icon_saltena_pollo(), os.path.join(UI_DIR, "icon_saltena_pollo.png"))
    save(build_icon_llaucha(), os.path.join(UI_DIR, "icon_llaucha.png"))
    save(build_icon_cafe_negro(), os.path.join(UI_DIR, "icon_cafe_negro.png"))
    save(build_icon_cafe_leche(), os.path.join(UI_DIR, "icon_cafe_leche.png"))
    save(build_icon_diario(), os.path.join(UI_DIR, "icon_diario.png"))
    
    # UI
    save(build_order_bubble_base(), os.path.join(UI_DIR, "order_bubble_base.png"))
    save(build_hud_tray(), os.path.join(UI_DIR, "hud_tray.png"))
    
    print("¡Assets generados con éxito!")


if __name__ == "__main__":
    main()
