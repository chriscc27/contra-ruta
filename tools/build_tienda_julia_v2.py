"""Generador de Arte y Props para la Confitería de Doña Julia (v2).
Crea:
1. tienda_julia_interior.png (480x288): Fondo de habitación (paredes, zócalo, ventanas, menú pizarra, fotos, piso parquet)
2. tienda_mostrador.png (260x54): Mostrador de madera y mármol con caja registradora, platillo y banquetas
3. tienda_vitrina.png (64x44): Vitrina térmica de salteñas y llauchas con luz cálida
4. tienda_cafetera.png (48x48): Máquina de café espresso de cobre y bronce con tazas
5. tienda_diarios.png (36x44): Estante de periódicos Presencia / El Diario
6. tienda_mesa.png (60x48): Mesa de café con mantel a cuadros y sillas de madera
"""
import os
import random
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

DARK_WOOD = ramp("5c3a28", "422818", "2a180e", "140a04")
GOLD_SIGN = ramp("fde047", "eab308", "a16207", "451a03")
BURGUNDY = ramp("9f1239", "881337", "4c0519", "25020c")
COPPER = ramp("fdba74", "ea580c", "9a3412", "431407")
SILVER = ramp("f1f5f9", "cbd5e1", "64748b", "1e293b")


def build_tienda_julia_interior() -> Image.Image:
    w, h = 480, 288
    img = new(w, h)

    # 1. PARED SUPERIOR (y = 0..104)
    # Revoque cálido crema con textura sutil de estuco
    wall_cream = ramp("fffdf5", "faf0dc", "ebdcc2", "cbbba0")
    rect(img, 0, 0, w - 1, 104, wall_cream.base)
    # Papel tapiz con líneas verticales finas color crema tostado
    for x in range(0, w, 16):
        vline(img, x, 0, 72, wall_cream.hl)
        vline(img, x + 1, 0, 72, wall_cream.shadow)

    # Moldura superior del techo (cornisa clásica)
    rect(img, 0, 0, w - 1, 6, WHITE_PAINT.base)
    hline(img, 0, w - 1, 0, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 6, WHITE_PAINT.shadow)

    # Zócalo inferior de madera caoba tallada (y = 72..104)
    rect(img, 0, 72, w - 1, 104, DARK_WOOD.base)
    hline(img, 0, w - 1, 72, DARK_WOOD.hl)
    hline(img, 0, w - 1, 74, DARK_WOOD.dark)
    hline(img, 0, w - 1, 104, DARK_WOOD.dark)
    # Paneles decorativos en relieve del zócalo
    for x in range(4, w - 10, 24):
        rect(img, x, 76, x + 20, 100, DARK_WOOD.shadow)
        frame(img, x, 76, x + 20, 100, DARK_WOOD.hl)

    # Ventanal hacia El Prado (x = 24..116, y = 12..66)
    rect(img, 22, 10, 118, 68, WHITE_PAINT.base)
    rect(img, 26, 14, 114, 64, GLASS_DARK.shadow)
    # Vista exterior: verde de los árboles del Prado y luz natural
    rect(img, 30, 24, 70, 62, ramp("86efac", "4ade80", "16a34a", "14532d").base)
    rect(img, 72, 18, 110, 62, ramp("93c5fd", "60a5fa", "2563eb", "1e3a8a").shadow)
    # Farol exterior visible por la ventana
    rect(img, 86, 26, 94, 34, GOLD_SIGN.base)
    # Cortinas de encaje blanco a los lados
    rect(img, 26, 14, 36, 60, WHITE_PAINT.hl)
    rect(img, 104, 14, 114, 60, WHITE_PAINT.hl)
    frame(img, 22, 10, 118, 68, OUT)
    vline(img, 70, 14, 64, WHITE_PAINT.hl)

    # Gran Pizarra de Menú Tradicional (x = 130..214, y = 14..66)
    rect(img, 130, 14, 214, 66, DARK_WOOD.base)
    frame(img, 130, 14, 214, 66, DARK_WOOD.dark)
    bevel(img, 130, 14, 214, 66, DARK_WOOD)
    # Fondo pizarra verde oscuro
    rect(img, 134, 18, 210, 62, rgb("1b2e24"))
    text(img, 138, 20, "DOÑA JULIA", rgb("fef08a"))
    text(img, 136, 29, "Salteñas . 7Bs", rgb("ffffff"))
    text(img, 136, 37, "Llauchas . 5Bs", rgb("ffffff"))
    text(img, 136, 45, "Cafe Tinto 4Bs", rgb("ffffff"))
    text(img, 136, 53, "Diario ... 3Bs", rgb("fef08a"))

    # Cuadro histórico: Fotografía del Illimani y El Prado Antiguo (x = 226..286, y = 16..62)
    rect(img, 226, 16, 286, 62, GOLD_SIGN.base)
    bevel(img, 226, 16, 286, 62, GOLD_SIGN)
    # Imagen sepia con el Illimani y tejados coloniales
    rect(img, 230, 20, 282, 58, rgb("3d2d1e"))
    # Silueta blanca del Illimani nevado
    rect(img, 240, 28, 272, 40, rgb("f5ede0"))
    px(img, 248, 24, rgb("ffffff"))
    px(img, 256, 25, rgb("ffffff"))
    px(img, 264, 26, rgb("ffffff"))
    # Base de casas paceñas
    rect(img, 232, 42, 280, 56, rgb("5a4430"))
    frame(img, 226, 16, 286, 62, OUT)

    # Reloj de péndulo clásico de caoba (x = 298..320, y = 14..54)
    rect(img, 298, 14, 320, 44, DARK_WOOD.base)
    bevel(img, 298, 14, 320, 44, DARK_WOOD)
    rect(img, 302, 18, 316, 32, rgb("fffdf0"))
    px(img, 309, 25, OUT)
    vline(img, 309, 21, 25, OUT)
    hline(img, 309, 314, 25, OUT)
    frame(img, 302, 18, 316, 32, OUT)
    # Péndulo dorado oscilando abajo
    vline(img, 309, 44, 52, GOLD_SIGN.base)
    rect(img, 307, 50, 311, 54, GOLD_SIGN.hl)

    # Apliques de bronce en pared (lámparas con luz cálida ámbar)
    for lx in (124, 220, 292, 332):
        rect(img, lx - 2, 32, lx + 2, 38, GOLD_SIGN.base)
        rect(img, lx - 4, 24, lx + 4, 32, ramp("fef08a", "fde047", "eab308", "a16207").base)
        px(img, lx, 22, rgb("ffffff"))

    # Puerta a cocina / trastienda de Doña Julia (x = 416..468, y = 24..104)
    rect(img, 416, 24, 468, 104, rgb("100a06")) # Abertura oscura
    # Resplandor cálido de los hornos de salteñas adentro
    rect(img, 420, 40, 460, 100, rgb("381408"))
    rect(img, 424, 60, 452, 96, rgb("6b200a"))
    # Cortina de tela floreada bordó y crema recogida con lazo de oro
    rect(img, 416, 24, 436, 100, BURGUNDY.base)
    for cy in range(30, 96, 10):
        px(img, 422, cy, rgb("fef08a"))
        px(img, 428, cy + 4, rgb("fef08a"))
    # Lazo recogedor dorado
    rect(img, 416, 60, 438, 64, GOLD_SIGN.hl)
    frame(img, 416, 24, 468, 104, DARK_WOOD.hl)

    # 2. SUELO DEL LOCAL: PARQUET DE MADERA LUSTRADA (y = 104..287)
    # Tablones de parquet en espiga / diagonal cálido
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

    # Puerta vidriada de entrada desde El Prado (esquina inferior izquierda: x = 16..64, y = 236..287)
    rect(img, 14, 234, 66, 287, DARK_WOOD.base)
    rect(img, 18, 238, 62, 284, GLASS_DARK.shadow)
    # Reflejo diagonal de la luz de la calle
    for d in range(0, 36, 6):
        px(img, 24 + d, 244 + d, GLASS.hl)
    frame(img, 14, 234, 66, 287, OUT)
    # Campanilla de bronce sobre la puerta con soporte curvo
    rect(img, 36, 226, 44, 234, GOLD_SIGN.hl)
    px(img, 40, 235, GOLD_SIGN.dark)

    return outline(img)


def build_tienda_mostrador() -> Image.Image:
    """Mostrador principal de madera caoba con tapa de mármol blanco, caja registradora y platillo."""
    w, h = 260, 54
    img = new(w, h)

    # 1. Tapa superior de mármol blanco Carrara con bisel (y = 6..18)
    rect(img, 0, 6, w - 1, 18, WHITE_PAINT.base)
    hline(img, 0, w - 1, 6, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 18, WHITE_PAINT.shadow)
    # Vetas sutiles de mármol gris
    for mx in range(12, w - 20, 28):
        px(img, mx, 10, SILVER.base)
        px(img, mx + 1, 11, SILVER.base)
        px(img, mx + 2, 12, SILVER.base)

    # 2. Frente del mostrador en madera oscura caoba (y = 18..46)
    rect(img, 2, 18, w - 3, 46, DARK_WOOD.base)
    # Paneles decorativos rehundidos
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
    # Visor numérico superior
    rect(img, 216, 2, 240, 6, rgb("fffdf0"))
    text(img, 218, 2, "0.00", rgb("1b2e24"))
    # Filas de teclas redondas
    for kx in range(214, 244, 4):
        px(img, kx, 9, WHITE_PAINT.hl)
        px(img, kx, 12, WHITE_PAINT.hl)
    # Manivela lateral
    rect(img, 247, 6, 250, 10, GOLD_SIGN.hl)
    frame(img, 210, 0, 246, 16, OUT)

    # 5. Platillo de cambio de bronce dorado para cobrar (x = 176..196, y = 8..16)
    rect(img, 176, 9, 196, 15, GOLD_SIGN.base)
    hline(img, 177, 195, 9, GOLD_SIGN.hl)
    hline(img, 177, 195, 15, GOLD_SIGN.dark)
    # Monedas brillantes en el platillo
    px(img, 184, 11, SILVER.hl)
    px(img, 188, 12, GOLD_SIGN.hl)
    px(img, 191, 11, SILVER.hl)

    # 6. Servilletero metálico y azucarero (x = 136..156, y = 6..16)
    rect(img, 136, 6, 146, 15, SILVER.base)
    rect(img, 138, 8, 144, 13, WHITE_PAINT.hl) # Servilletas
    frame(img, 136, 6, 146, 15, OUT)
    # Azucarero
    rect(img, 150, 7, 156, 15, GLASS.base)
    rect(img, 151, 6, 155, 7, SILVER.hl)

    # 7. Cuatro banquetas altas de bar con asiento acolchado bordó (x = 24, 76, 128, 180; y = 24..53)
    for bx in (24, 76, 128, 180):
        # Asiento acolchado redondo
        rect(img, bx - 8, 26, bx + 8, 34, BURGUNDY.hl)
        rect(img, bx - 8, 30, bx + 8, 34, BURGUNDY.shadow)
        frame(img, bx - 8, 26, bx + 8, 34, OUT)
        # Pata cromada tubular y base
        vline(img, bx, 35, 50, SILVER.hl)
        vline(img, bx + 1, 35, 50, SILVER.shadow)
        rect(img, bx - 6, 49, bx + 7, 52, SILVER.base)

    return outline(img)


def build_tienda_vitrina() -> Image.Image:
    """Vitrina térmica exhibidora de vidrio con salteñas y llauchas calientes."""
    w, h = 64, 44
    img = new(w, h)

    # Base de acero y madera
    rect(img, 2, 34, w - 3, h - 2, DARK_WOOD.base)
    frame(img, 2, 34, w - 3, h - 2, OUT)

    # Vidrio curvado con luz cálida interior
    rect(img, 2, 4, w - 3, 34, GLASS.shadow)
    rect(img, 4, 6, w - 5, 32, rgb("fef9c3")) # Resplandor dorado cálido

    # Nivel 1 (Superior): Bandeja de Salteñas doradas
    rect(img, 6, 16, w - 7, 18, SILVER.hl)
    # 4 Salteñas con repulgue característico
    for sx in (8, 20, 32, 44):
        # Masa dorada horneada
        rect(img, sx, 10, sx + 9, 15, OCHRE.base)
        rect(img, sx + 1, 11, sx + 8, 14, OCHRE.hl)
        # Repulgue trenzado arriba
        for rx in range(sx, sx + 9, 2):
            px(img, rx, 10, ramp("b45309", "92400e", "78350f", "451a03").base)
        # Indicador de picante / carne vs pollo
        px(img, sx + 5, 12, RED.hl if sx < 30 else YELLOW.hl)

    # Nivel 2 (Inferior): Bandeja de Llauchas con queso derretido
    rect(img, 6, 30, w - 7, 32, SILVER.hl)
    # 4 Llauchas redondas y esponjosas
    for lx in (9, 21, 33, 45):
        rect(img, lx, 23, lx + 8, 29, ramp("fde68a", "fcd34d", "f59e0b", "d97706").base)
        # Queso gratinado tostado en la superficie
        px(img, lx + 2, 24, ramp("ea580c", "c2410c", "9a3412", "7c2d12").base)
        px(img, lx + 5, 25, ramp("ea580c", "c2410c", "9a3412", "7c2d12").base)

    # Reflejos cruzados en el vidrio frontal
    for d in range(0, 24, 6):
        px(img, 8 + d, 8 + d, WHITE_PAINT.hl)
        px(img, 28 + d, 8 + d, WHITE_PAINT.hl)

    frame(img, 2, 4, w - 3, 34, DARK_WOOD.hl)
    return outline(img)


def build_tienda_cafetera() -> Image.Image:
    """Cafetera italiana comercial de cobre y bronce con tazas de porcelana blanca."""
    w, h = 48, 48
    img = new(w, h)

    # Base de acero inox
    rect(img, 4, 38, w - 5, 46, SILVER.base)
    hline(img, 4, w - 5, 38, SILVER.hl)
    hline(img, 4, w - 5, 46, SILVER.dark)

    # Caldera cilíndrica de cobre brillante (x = 8..40, y = 14..38)
    rect(img, 8, 14, 39, 38, COPPER.base)
    rect(img, 12, 16, 20, 36, COPPER.hl) # Curva de brillo brillante
    rect(img, 30, 16, 36, 36, COPPER.shadow)

    # Cúpula superior de bronce con águila/remate
    rect(img, 12, 8, 35, 14, GOLD_SIGN.base)
    bevel(img, 12, 8, 35, 14, GOLD_SIGN)
    px(img, 23, 6, GOLD_SIGN.hl)
    px(img, 24, 5, GOLD_SIGN.hl)

    # Dos manómetros redondos de presión con aguja roja
    for gx in (16, 29):
        rect(img, gx, 20, gx + 6, 26, WHITE_PAINT.base)
        px(img, gx + 3, 23, RED.hl)
        frame(img, gx, 20, gx + 6, 26, GOLD_SIGN.dark)

    # Boquillas de extracción y vapor cromadas
    rect(img, 12, 32, 18, 37, SILVER.hl)
    rect(img, 28, 32, 34, 37, SILVER.hl)
    # Palancas de vapor
    rect(img, 4, 22, 8, 25, DARK_WOOD.base)
    rect(img, 39, 22, 43, 25, DARK_WOOD.base)

    # Tazas de porcelana blanca apiladas sobre la rejilla superior
    for tx in (14, 26):
        rect(img, tx, 2, tx + 6, 7, WHITE_PAINT.base)
        hline(img, tx, tx + 6, 2, GOLD_SIGN.hl) # Ribete de oro en taza
        px(img, tx + 7, 4, WHITE_PAINT.hl)      # Asa taza

    return outline(img)


def build_tienda_diarios() -> Image.Image:
    """Estante exhibidor de madera con periódicos Presencia, El Diario y Hoy."""
    w, h = 36, 44
    img = new(w, h)

    # Estructura de madera oscura
    rect(img, 2, 2, w - 3, h - 2, DARK_WOOD.base)
    frame(img, 2, 2, w - 3, h - 2, DARK_WOOD.hl)

    # Diario 1: "PRESENCIA" (superior)
    rect(img, 6, 6, w - 7, 16, WHITE_PAINT.base)
    rect(img, 8, 8, w - 9, 10, rgb("1e293b")) # Cabecera oscura "PRESENCIA"
    # Columnas de noticias pixeladas
    for y in (12, 14):
        hline(img, 8, 16, y, rgb("64748b"))
        hline(img, 20, 28, y, rgb("64748b"))

    # Diario 2: "EL DIARIO" (medio)
    rect(img, 6, 18, w - 7, 28, WHITE_PAINT.base)
    rect(img, 8, 20, w - 9, 22, rgb("15803d")) # Cabecera verde tradicional
    for y in (24, 26):
        hline(img, 8, 26, y, rgb("64748b"))

    # Diario 3: "HOY" (inferior)
    rect(img, 6, 30, w - 7, 40, WHITE_PAINT.base)
    rect(img, 8, 32, w - 9, 34, rgb("b91c1c")) # Cabecera roja
    hline(img, 8, 24, 37, rgb("64748b"))

    return outline(img)


def build_tienda_mesa() -> Image.Image:
    """Mesa redonda de café con mantel a cuadros rojos y blancos, florero y 2 sillas."""
    w, h = 60, 48
    img = new(w, h)

    # Silla Izquierda (x = 4..16, y = 14..42)
    rect(img, 4, 14, 14, 38, DARK_WOOD.base)
    # Respaldo con barrotes de madera curvada
    rect(img, 4, 14, 14, 24, DARK_WOOD.hl)
    vline(img, 7, 16, 24, DARK_WOOD.dark)
    vline(img, 11, 16, 24, DARK_WOOD.dark)
    frame(img, 4, 14, 14, 38, OUT)

    # Silla Derecha (x = 46..56, y = 14..42)
    rect(img, 46, 14, 56, 38, DARK_WOOD.base)
    rect(img, 46, 14, 56, 24, DARK_WOOD.hl)
    vline(img, 49, 16, 24, DARK_WOOD.dark)
    vline(img, 53, 16, 24, DARK_WOOD.dark)
    frame(img, 46, 14, 56, 38, OUT)

    # Mesa Central (x = 16..44, y = 16..46)
    # Mantel a cuadros rojos y blancos
    rect(img, 16, 18, 44, 40, RED.base)
    for y in range(20, 39, 4):
        for x in range(18, 43, 4):
            rect(img, x, y, x + 1, y + 1, WHITE_PAINT.hl)
    frame(img, 16, 18, 44, 40, OUT)

    # Florero de cerámica con flores andinas (kantutas rojas y amarillas)
    rect(img, 28, 12, 32, 20, ramp("38bdf8", "0284c7", "0369a1", "075985").base)
    px(img, 29, 10, RED.hl)
    px(img, 31, 10, YELLOW.hl)
    px(img, 30, 8, GREEN.base)

    # Pata central de hierro fundido
    vline(img, 30, 41, 46, IRON.base)
    rect(img, 26, 45, 34, 47, IRON.dark)

    return outline(img)


def main():
    print("Construyendo nuevos assets de Tienda Doña Julia (v2)...")

    # 1. Interior room background
    interior = build_tienda_julia_interior()
    save(interior, "assets/sprites/environments/tienda_julia_interior.png", preview=2)

    # 2. Mostrador prop
    mostrador = build_tienda_mostrador()
    save(mostrador, "assets/sprites/props/city/tienda_mostrador.png", preview=2)

    # 3. Vitrina prop
    vitrina = build_tienda_vitrina()
    save(vitrina, "assets/sprites/props/city/tienda_vitrina.png", preview=2)

    # 4. Cafetera prop
    cafetera = build_tienda_cafetera()
    save(cafetera, "assets/sprites/props/city/tienda_cafetera.png", preview=2)

    # 5. Diarios prop
    diarios = build_tienda_diarios()
    save(diarios, "assets/sprites/props/city/tienda_diarios.png", preview=2)

    # 6. Mesa prop
    mesa = build_tienda_mesa()
    save(mesa, "assets/sprites/props/city/tienda_mesa.png", preview=2)

    print("Assets de Doña Julia generados con exito!")


if __name__ == "__main__":
    main()
