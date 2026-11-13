"""Generador de Arte y Props para la Confitería de Doña Julia (v3 - Masterpiece).
Genera:
1. tienda_julia_interior.png (480x288):
   - Ventanal colonial (cielo cálido, árboles frondosos de El Prado, farol, visillos de encaje).
   - Cuadro al óleo del Illimani nevado con tejados coloniales en marco dorado.
   - Pizarra clásica 'DOÑA JULIA' con precios nítidos.
   - Reloj de péndulo y trastienda con cortina bordó.
   - Aparador trasero con mesada de mármol blanco (sin obstruir la pizarra ni el cuadro).
   - Suelo de parquet en espiga con haz de sol natural.
   - Puerta colonial vidriada con felpudo 'BIENVENIDO'.
2. tienda_mostrador.png (260x54):
   - Mostrador de caoba con tapa de mármol Carrara biselado.
   - Caja registradora mecánica clásica, platillo dorado con monedas, servilletero y azucarero.
   - Barra reposapiés de bronce tubular (sin banquetas pegadas: las banquetas son props interactivos).
3. tienda_banqueta.png (18x32):
   - Banqueta alta de bar: cojín redondo de cuero bordó con tachas doradas, tallo cromado, aro reposapiés y base con sombra de contacto.
4. tienda_mesa.png (36x38):
   - Mesa redonda de café con mantel a cuadros rojos y blancos, jarrón con kantutas, taza de café humeante y azucarero.
   - Pedestal central de hierro fundido con base trípode y sombra de suelo.
5. tienda_silla.png (20x28):
   - Silla Thonet de madera caoba curvada, asiento acolchado bordó, 4 patas torneadas con conteras doradas y sombra de suelo.
"""
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (
    OUT, ramp, rgb, new, px, rect, hline, vline, frame, bevel, plaster,
    window, shutters, door, awning, sign, text, text_size,
    darker, lighter, outline, save,
    WHITE_PAINT, CREAM, OCHRE, TERRACOTTA, COLONIAL_BLUE, COLONIAL_GREEN,
    CONCRETE, DARK_CONCRETE, GLASS, GLASS_DARK, WOOD, WOOD_DARK, IRON,
    STONE, METAL, RED, BLUE, YELLOW, GREEN, ORANGE, TEAL, BLACK_PAINT
)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BRAIN = "C:/Users/HALAN/.gemini/antigravity/brain/ac9152fe-dd72-45bd-ad8e-ea506b0ecfdd"

DARK_WOOD = ramp("5c3a28", "422818", "2a180e", "140a04")
GOLD_SIGN = ramp("fde047", "eab308", "a16207", "451a03")
BURGUNDY = ramp("9f1239", "881337", "4c0519", "25020c")
COPPER = ramp("fdba74", "ea580c", "9a3412", "431407")
SILVER = ramp("f1f5f9", "cbd5e1", "64748b", "1e293b")


def build_tienda_julia_interior() -> Image.Image:
    w, h = 480, 288
    img = new(w, h)

    # 1. PARED SUPERIOR (y = 0..104)
    wall_cream = ramp("fffdf5", "faf0dc", "ebdcc2", "cbbba0")
    rect(img, 0, 0, w - 1, 104, wall_cream.base)
    for x in range(0, w, 16):
        vline(img, x, 0, 72, wall_cream.hl)
        vline(img, x + 1, 0, 72, wall_cream.shadow)

    # Moldura superior del techo (cornisa clásica blanca)
    rect(img, 0, 0, w - 1, 6, WHITE_PAINT.base)
    hline(img, 0, w - 1, 0, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 6, WHITE_PAINT.shadow)

    # Zócalo inferior de madera caoba tallada (y = 72..104)
    rect(img, 0, 72, w - 1, 104, DARK_WOOD.base)
    hline(img, 0, w - 1, 72, DARK_WOOD.hl)
    hline(img, 0, w - 1, 74, DARK_WOOD.dark)
    hline(img, 0, w - 1, 104, DARK_WOOD.dark)
    for x in range(4, w - 10, 24):
        rect(img, x, 76, x + 20, 100, DARK_WOOD.shadow)
        frame(img, x, 76, x + 20, 100, DARK_WOOD.hl)

    # -------------------------------------------------------------------------
    # VENTANAL HACIA EL PRADO (x = 20..122, y = 8..70)
    # -------------------------------------------------------------------------
    rect(img, 20, 8, 122, 70, DARK_WOOD.dark)
    rect(img, 22, 10, 120, 68, WHITE_PAINT.base)
    # Cielo degradé de atardecer
    sky_top = rgb("60a5fa")
    sky_mid = rgb("93c5fd")
    sky_low = rgb("fef08a")
    for y in range(12, 66):
        t = (y - 12) / 54.0
        col = sky_top if t < 0.40 else (sky_mid if t < 0.70 else sky_low)
        hline(img, 24, 118, y, col)

    # Arboleda orgánica de El Prado (copas redondeadas con sombreado foliar)
    tree_d = rgb("14532d")
    tree_m = rgb("16a34a")
    tree_l = rgb("4ade80")
    tree_hl = rgb("86efac")

    def draw_canopy(cx, cy, r):
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                if dx * dx + dy * dy <= r * r:
                    x = cx + dx
                    y = cy + dy
                    if 24 <= x <= 118 and 12 <= y <= 65:
                        if dy < -r // 2:
                            c = tree_hl
                        elif dy < 0:
                            c = tree_l
                        elif dy > r // 3:
                            c = tree_d
                        else:
                            c = tree_m
                        px(img, x, y, c)

    draw_canopy(38, 52, 18)
    draw_canopy(52, 44, 15)
    draw_canopy(84, 48, 16)
    draw_canopy(100, 52, 18)

    # Troncos de árboles
    vline(img, 45, 52, 65, DARK_WOOD.dark)
    vline(img, 92, 52, 65, DARK_WOOD.dark)

    # Farol clásico de hierro forjado
    vline(img, 68, 38, 65, IRON.dark)
    rect(img, 65, 32, 71, 38, GOLD_SIGN.base)
    px(img, 68, 34, rgb("ffffff"))

    # Reflejo diagonal de luz sobre el cristal
    for d in range(0, 36, 6):
        px(img, 36 + d, 16 + d, rgb("ffffff"))
        px(img, 76 + d, 16 + d, rgb("ffffff"))

    # Cortinas de encaje blanco con ondas
    for cy in range(12, 66):
        cw = 6 + (cy % 3)
        hline(img, 24, 24 + cw, cy, WHITE_PAINT.hl)
        px(img, 24 + cw + 1, cy, WHITE_PAINT.shadow)
        cw2 = 6 + ((cy + 1) % 3)
        hline(img, 118 - cw2, 118, cy, WHITE_PAINT.hl)
        px(img, 118 - cw2 - 1, cy, WHITE_PAINT.shadow)
    rect(img, 30, 42, 33, 45, GOLD_SIGN.hl)
    rect(img, 109, 42, 112, 45, GOLD_SIGN.hl)

    # 6 cristales con marcos blancos (3 columnas x 2 filas)
    frame(img, 22, 10, 120, 68, WHITE_PAINT.dark)
    vline(img, 54, 10, 68, WHITE_PAINT.hl)
    vline(img, 55, 10, 68, WHITE_PAINT.shadow)
    vline(img, 87, 10, 68, WHITE_PAINT.hl)
    vline(img, 88, 10, 68, WHITE_PAINT.shadow)
    hline(img, 22, 120, 38, WHITE_PAINT.hl)
    hline(img, 22, 120, 39, WHITE_PAINT.shadow)
    frame(img, 20, 8, 122, 70, OUT)

    # -------------------------------------------------------------------------
    # PIZARRA TRADICIONAL DE MENÚ (x = 130..214, y = 14..66)
    # -------------------------------------------------------------------------
    rect(img, 130, 14, 214, 66, DARK_WOOD.base)
    frame(img, 130, 14, 214, 66, DARK_WOOD.dark)
    bevel(img, 130, 14, 214, 66, DARK_WOOD)
    rect(img, 134, 18, 210, 62, rgb("162e20"))
    frame(img, 134, 18, 210, 62, rgb("2e4a36"))
    text(img, 138, 20, "DOÑA JULIA", rgb("fde047"))
    hline(img, 138, 204, 27, rgb("a16207"))
    text(img, 136, 29, "Salteñas ... 7Bs", rgb("ffffff"))
    text(img, 136, 37, "Llauchas ... 5Bs", rgb("ffffff"))
    text(img, 136, 45, "Café Tinto . 4Bs", rgb("ffffff"))
    text(img, 136, 53, "El Diario .. 3Bs", rgb("fde047"))

    # -------------------------------------------------------------------------
    # CUADRO AL ÓLEO DEL ILLIMANI (x = 226..286, y = 16..62)
    # -------------------------------------------------------------------------
    rect(img, 226, 16, 286, 62, GOLD_SIGN.base)
    bevel(img, 226, 16, 286, 62, GOLD_SIGN)
    rect(img, 230, 20, 282, 58, rgb("4a3525"))
    rect(img, 230, 20, 282, 34, rgb("fbcfe8"))
    rect(img, 230, 26, 282, 34, rgb("fed7aa"))
    for px_i, py_i in [
        (242, 29), (243, 28), (244, 27), (245, 26), (246, 27),
        (254, 25), (255, 24), (256, 23), (257, 24), (258, 25),
        (268, 28), (269, 27), (270, 28), (271, 29)
    ]:
        px(img, px_i, py_i, rgb("ffffff"))
    rect(img, 240, 29, 274, 38, rgb("ffffff"))
    rect(img, 242, 33, 276, 42, rgb("cbd5e1"))
    rect(img, 232, 42, 280, 50, rgb("854d0e"))
    rect(img, 232, 50, 280, 56, rgb("9a3412"))
    for tx in range(234, 278, 6):
        px(img, tx, 49, rgb("ffffff"))
    frame(img, 226, 16, 286, 62, OUT)

    # -------------------------------------------------------------------------
    # RELOJ DE PÉNDULO CLÁSICO (x = 298..320, y = 14..54)
    # -------------------------------------------------------------------------
    rect(img, 298, 14, 320, 44, DARK_WOOD.base)
    bevel(img, 298, 14, 320, 44, DARK_WOOD)
    rect(img, 302, 18, 316, 32, rgb("fffdf0"))
    px(img, 309, 25, OUT)
    vline(img, 309, 21, 25, OUT)
    hline(img, 309, 314, 25, OUT)
    frame(img, 302, 18, 316, 32, OUT)
    vline(img, 309, 44, 52, GOLD_SIGN.base)
    rect(img, 307, 50, 311, 54, GOLD_SIGN.hl)

    # Apliques de bronce en pared
    for lx in (124, 220, 292, 332):
        rect(img, lx - 2, 32, lx + 2, 38, GOLD_SIGN.base)
        rect(img, lx - 4, 24, lx + 4, 32, ramp("fef08a", "fde047", "eab308", "a16207").base)
        px(img, lx, 22, rgb("ffffff"))

    # -------------------------------------------------------------------------
    # PUERTA A COCINA / TRASHIENDA (x = 416..468, y = 24..104)
    # -------------------------------------------------------------------------
    rect(img, 416, 24, 468, 104, rgb("100a06"))
    rect(img, 420, 40, 460, 100, rgb("381408"))
    rect(img, 424, 60, 452, 96, rgb("6b200a"))
    rect(img, 416, 24, 436, 100, BURGUNDY.base)
    for cy in range(30, 96, 10):
        px(img, 422, cy, rgb("fef08a"))
        px(img, 428, cy + 4, rgb("fef08a"))
    rect(img, 416, 60, 438, 64, GOLD_SIGN.hl)
    frame(img, 416, 24, 468, 104, DARK_WOOD.hl)

    # -------------------------------------------------------------------------
    # APARADOR / MUEBLE TRASERO INTEGRADO (y = 86..104, x = 160..404)
    # Mesada de mármol blanco Carrara limpia donde apoyan vitrina, cafetera y diarios
    # -------------------------------------------------------------------------
    rect(img, 156, 92, 404, 104, WHITE_PAINT.base)
    hline(img, 156, 404, 92, WHITE_PAINT.hl)
    hline(img, 156, 404, 104, WHITE_PAINT.shadow)
    for mx in range(160, 400, 32):
        px(img, mx, 96, SILVER.base)
        px(img, mx + 1, 97, SILVER.base)
        px(img, mx + 2, 98, SILVER.base)

    # -------------------------------------------------------------------------
    # 2. SUELO DEL LOCAL: PARQUET DE MADERA LUSTRADA EN ESPIGA (y = 104..287)
    # -------------------------------------------------------------------------
    oak_a = rgb("b8824a")
    oak_b = rgb("a2703c")
    oak_c = rgb("8e5e30")
    grout = rgb("503216")
    gloss = rgb("d4a062")

    for ty in range(104, h, 8):
        for tx in range(0, w, 16):
            board_idx = ((tx // 16) + (ty // 8)) % 3
            col = oak_a if board_idx == 0 else (oak_b if board_idx == 1 else oak_c)
            rect(img, tx, ty, min(tx + 15, w - 1), min(ty + 7, h - 1), col)
            hline(img, tx, min(tx + 15, w - 1), ty, gloss if board_idx == 0 else col)
            hline(img, tx, min(tx + 15, w - 1), min(ty + 7, h - 1), grout)
            vline(img, min(tx + 15, w - 1), ty, min(ty + 7, h - 1), grout)

    # Suave haz de luz natural del ventanal cayendo en diagonal
    for dy in range(104, 240):
        start_x = int(24 + (dy - 104) * 0.35)
        end_x = int(120 + (dy - 104) * 0.50)
        for dx in range(start_x, min(end_x, w)):
            cur = img.getpixel((dx, dy))
            img.putpixel((dx, dy), (
                min(cur[0] + 16, 255),
                min(cur[1] + 16, 255),
                min(cur[2] + 10, 255),
                255
            ))

    # -------------------------------------------------------------------------
    # PUERTA DE ENTRADA DESDE EL PRADO (x = 14..66, y = 234..287)
    # -------------------------------------------------------------------------
    rect(img, 18, 224, 62, 236, rgb("a16207"))
    rect(img, 20, 226, 60, 234, rgb("78350f"))
    for mx in range(22, 59, 2):
        px(img, mx, 229, rgb("fde047"))
        px(img, mx, 231, rgb("fde047"))

    # Puerta colonial vidriada con marco de caoba y dos hojas
    rect(img, 14, 234, 66, 287, DARK_WOOD.base)
    frame(img, 14, 234, 66, 287, DARK_WOOD.dark)
    # Hoja izquierda
    rect(img, 16, 236, 38, 285, DARK_WOOD.shadow)
    rect(img, 18, 238, 36, 260, GLASS_DARK.shadow) # Vidrio superior
    rect(img, 18, 264, 36, 283, DARK_WOOD.base)    # Tablero inferior
    frame(img, 18, 264, 36, 283, DARK_WOOD.hl)
    # Hoja derecha
    rect(img, 42, 236, 64, 285, DARK_WOOD.shadow)
    rect(img, 44, 238, 62, 260, GLASS_DARK.shadow) # Vidrio superior
    rect(img, 44, 264, 62, 283, DARK_WOOD.base)    # Tablero inferior
    frame(img, 44, 264, 62, 283, DARK_WOOD.hl)
    # Manilla doble de bronce
    rect(img, 38, 260, 42, 264, GOLD_SIGN.hl)
    # Destellos de luz en cristales
    for d in range(0, 16, 4):
        px(img, 20 + d, 240 + d, GLASS.hl)
        px(img, 46 + d, 240 + d, GLASS.hl)
    frame(img, 14, 234, 66, 287, OUT)

    # Campanilla de bronce de bienvenida
    rect(img, 36, 226, 44, 234, GOLD_SIGN.hl)
    px(img, 40, 235, GOLD_SIGN.dark)

    return outline(img)


def build_tienda_mesa() -> Image.Image:
    """Mesa redonda bistró de café con mantel a cuadros rojos y crema (36 x 38 px).
    Base en y = 37. Origen en pie central (18, 38)."""
    w, h = 36, 38
    img = new(w, h)

    # Sombra de contacto suave en el suelo
    rect(img, 6, 35, 30, 37, rgb("382010"))

    # Pedestal central de hierro fundido con base trípode
    vline(img, 18, 24, 35, IRON.base)
    rect(img, 13, 34, 23, 36, IRON.dark)
    px(img, 12, 36, GOLD_SIGN.base)
    px(img, 24, 36, GOLD_SIGN.base)

    # Mantel con caída y drapeado a cuadros (y = 16..28)
    rect(img, 4, 16, 32, 28, RED.base)
    for y in range(16, 29, 3):
        for x in range(4, 33, 3):
            if ((x // 3) + (y // 3)) % 2 == 0:
                rect(img, x, y, min(x + 2, 32), min(y + 2, 28), CREAM.base)
            else:
                rect(img, x, y, min(x + 2, 32), min(y + 2, 28), RED.dark)
    for x in range(4, 33, 4):
        px(img, x + 1, 29, CREAM.hl)
        px(img, x + 2, 29, CREAM.hl)
    frame(img, 4, 16, 32, 28, OUT)

    # Tapa superior redonda (y = 10..19)
    rect(img, 5, 10, 31, 19, RED.base)
    for y in range(10, 20, 3):
        for x in range(5, 32, 3):
            if ((x // 3) + (y // 3)) % 2 == 0:
                rect(img, x, y, min(x + 2, 31), min(y + 2, 19), CREAM.base)
            else:
                rect(img, x, y, min(x + 2, 31), min(y + 2, 19), RED.base)
    hline(img, 7, 29, 10, CREAM.hl)
    frame(img, 5, 10, 31, 19, OUT)

    # Florero de cerámica con kantutas
    rect(img, 16, 5, 19, 10, ramp("0284c7", "0369a1", "075985", "0c4a6e").base)
    px(img, 17, 3, RED.hl)
    px(img, 18, 3, YELLOW.hl)
    px(img, 17, 2, GREEN.base)
    frame(img, 16, 5, 19, 10, OUT)

    # Taza de café con ribete dorado y humo sutil
    rect(img, 9, 12, 13, 15, WHITE_PAINT.base)
    hline(img, 9, 13, 12, GOLD_SIGN.hl)
    px(img, 14, 13, WHITE_PAINT.hl)
    px(img, 11, 10, rgb("e2e8f0"))
    frame(img, 9, 12, 13, 15, OUT)

    # Azucarero
    rect(img, 23, 12, 26, 15, GLASS.base)
    px(img, 24, 11, SILVER.hl)
    frame(img, 23, 12, 26, 15, OUT)

    return outline(img)


def build_tienda_silla() -> Image.Image:
    """Silla Thonet de café tradicional de madera caoba con asiento acolchado bordó (20 x 28 px).
    Base en y = 27. Origen en (10, 28)."""
    w, h = 20, 28
    img = new(w, h)

    # Sombra de contacto
    rect(img, 3, 25, 17, 27, rgb("382010"))

    # Respaldo curvado Thonet
    rect(img, 5, 2, 15, 6, DARK_WOOD.hl)
    rect(img, 4, 4, 6, 16, DARK_WOOD.base)
    rect(img, 14, 4, 16, 16, DARK_WOOD.base)
    vline(img, 10, 6, 16, DARK_WOOD.dark)

    # Asiento acolchado bordó redondo (y = 15..20)
    rect(img, 3, 15, 17, 20, BURGUNDY.hl)
    rect(img, 3, 18, 17, 20, BURGUNDY.shadow)
    frame(img, 3, 15, 17, 20, OUT)

    # 4 patas torneadas con conteras doradas
    vline(img, 4, 21, 26, DARK_WOOD.base)
    px(img, 4, 26, GOLD_SIGN.hl)
    vline(img, 16, 21, 26, DARK_WOOD.base)
    px(img, 16, 26, GOLD_SIGN.hl)
    vline(img, 7, 20, 24, DARK_WOOD.dark)
    vline(img, 13, 20, 24, DARK_WOOD.dark)
    frame(img, 4, 2, 16, 16, OUT)

    return outline(img)


def build_tienda_banqueta() -> Image.Image:
    """Banqueta alta de bar con asiento acolchado bordó, tachas de bronce y pie cromado (18 x 32 px).
    Base en y = 31. Origen en (9, 32)."""
    w, h = 18, 32
    img = new(w, h)

    # Sombra de contacto
    rect(img, 2, 29, 15, 31, rgb("382010"))

    # Asiento acolchado redondo de cuero bordó (y = 2..9)
    rect(img, 2, 2, 15, 8, BURGUNDY.hl)
    rect(img, 2, 6, 15, 9, BURGUNDY.shadow)
    for tx in (3, 6, 9, 12, 14):
        px(img, tx, 6, GOLD_SIGN.hl)
    frame(img, 2, 2, 15, 9, OUT)

    # Tallo cromado
    vline(img, 8, 10, 28, SILVER.hl)
    vline(img, 9, 10, 28, SILVER.shadow)

    # Aro reposapiés de bronce
    rect(img, 4, 20, 13, 22, GOLD_SIGN.base)
    hline(img, 4, 13, 20, GOLD_SIGN.hl)
    frame(img, 4, 20, 13, 22, OUT)

    # Base redonda cromada pesada
    rect(img, 3, 27, 14, 30, SILVER.base)
    hline(img, 4, 13, 27, SILVER.hl)
    frame(img, 3, 27, 14, 30, OUT)

    return outline(img)


def build_tienda_mostrador() -> Image.Image:
    """Mostrador principal de madera caoba con tapa de mármol blanco, caja registradora y platillo.
    Sin banquetas pegadas para permitir banquetas como props independientes interactivos. (260 x 54 px)."""
    w, h = 260, 54
    img = new(w, h)

    # 1. Tapa superior de mármol blanco Carrara con bisel (y = 6..18)
    rect(img, 0, 6, w - 1, 18, WHITE_PAINT.base)
    hline(img, 0, w - 1, 6, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 18, WHITE_PAINT.shadow)
    for mx in range(12, w - 20, 28):
        px(img, mx, 10, SILVER.base)
        px(img, mx + 1, 11, SILVER.base)
        px(img, mx + 2, 12, SILVER.base)

    # 2. Frente del mostrador en madera caoba (y = 18..46)
    rect(img, 2, 18, w - 3, 46, DARK_WOOD.base)
    for px_i in range(10, w - 50, 36):
        rect(img, px_i, 22, px_i + 28, 42, DARK_WOOD.shadow)
        frame(img, px_i, 22, px_i + 28, 42, DARK_WOOD.hl)

    # 3. Zócalo y barra reposapiés de bronce tubular (y = 46..53)
    rect(img, 0, 46, w - 1, 53, DARK_WOOD.dark)
    rect(img, 8, 48, w - 12, 51, GOLD_SIGN.base)
    hline(img, 8, w - 12, 48, GOLD_SIGN.hl)

    # 4. Caja registradora mecánica clásica de bronce (x = 210..246, y = 0..18)
    rect(img, 210, 0, 246, 16, GOLD_SIGN.base)
    bevel(img, 210, 0, 246, 16, GOLD_SIGN)
    # Visor digital / ventanilla verde oscuro retro biselada para display interactivo en tiempo real
    rect(img, 215, 2, 241, 7, rgb("122418"))
    frame(img, 215, 2, 241, 7, rgb("26442c"))
    hline(img, 216, 240, 2, rgb("0c1910"))
    for kx in range(214, 244, 4):
        px(img, kx, 9, WHITE_PAINT.hl)
        px(img, kx, 12, WHITE_PAINT.hl)
    rect(img, 247, 6, 250, 10, GOLD_SIGN.hl)
    frame(img, 210, 0, 246, 16, OUT)

    # 5. Platillo de cambio de bronce dorado para cobrar (x = 176..196, y = 8..16)
    rect(img, 176, 9, 196, 15, GOLD_SIGN.base)
    hline(img, 177, 195, 9, GOLD_SIGN.hl)
    hline(img, 177, 195, 15, GOLD_SIGN.dark)
    px(img, 184, 11, SILVER.hl)
    px(img, 188, 12, GOLD_SIGN.hl)
    px(img, 191, 11, SILVER.hl)

    # 6. Servilletero metálico y azucarero (x = 136..156, y = 6..16)
    rect(img, 136, 6, 146, 15, SILVER.base)
    rect(img, 138, 8, 144, 13, WHITE_PAINT.hl)
    frame(img, 136, 6, 146, 15, OUT)
    rect(img, 150, 7, 156, 15, GLASS.base)
    rect(img, 151, 6, 155, 7, SILVER.hl)

    return outline(img)


def main():
    print("Construyendo nuevos assets y props de la Confitería (v3 Masterpiece)...")

    # 1. Interior room background
    interior = build_tienda_julia_interior()
    save(interior, "assets/sprites/environments/tienda_julia_interior.png", preview=2)

    # 2. Mostrador prop (limpio sin banquetas pegadas)
    mostrador = build_tienda_mostrador()
    save(mostrador, "assets/sprites/props/city/tienda_mostrador.png", preview=2)

    # 3. Mesa bistró prop (redonda 36x38)
    mesa = build_tienda_mesa()
    save(mesa, "assets/sprites/props/city/tienda_mesa.png", preview=2)

    # 4. Silla Thonet prop (20x28)
    silla = build_tienda_silla()
    save(silla, "assets/sprites/props/city/tienda_silla.png", preview=2)

    # 5. Banqueta alta de bar prop (18x32)
    banqueta = build_tienda_banqueta()
    save(banqueta, "assets/sprites/props/city/tienda_banqueta.png", preview=2)

    print("¡Todos los assets de Confitería v3 generados con éxito!")


if __name__ == "__main__":
    main()
