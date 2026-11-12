"""Genera las fachadas renovadas y el personaje de Bloque 2 de El Prado:
- edif_16julio_discolandia.png (224x204)
- heladeria_brosso.png (192x208)
- cine_monje.png (192x200)
- pizzeria_pelis.png (192x200)
- pizzero_32x48.png (hoja 32x48 de NPC)
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from city_art_lib import (  # noqa: E402
    BLACK_PAINT, CONCRETE, CREAM, DARK_CONCRETE, GLASS, GLASS_DARK,
    OCHRE, OUT, RED, SILVER, STONE, WHITE_PAINT, WOOD, WOOD_DARK, YELLOW,
    Ramp, awning, bevel, door, frame, hline, new, outline,
    plaster, px, rect, rgb, save, sign, text, text_size,
    vline, window,
)


def zocalo(img, h=8, r=STONE):
    """Zócalo de piedra al pie del muro."""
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


def pilasters(img, xs, y0, y1, r=WHITE_PAINT, w=4):
    for x in xs:
        rect(img, x, y0, x + w - 1, y1, r.base)
        vline(img, x, y0, y1, r.hl)
        vline(img, x + w - 1, y0, y1, r.shadow)

from npc_pixel_lib import (  # noqa: E402
    H, OUTLINE, SHEET_H, SHEET_W, SKIN_WARM, W,
    RAMP_DARK_PANTS, RAMP_HAIR_DARK_BROWN, RAMP_SHOES_DARK,
    enforce_outline, get_frame_bob, load_samuel_sheet,
    put_px, recolor_from_samuel,
)


def iter_cells(sam: Image.Image):
    for r in range(8):
        for c in range(4):
            src = sam.crop((c * W, r * H, (c + 1) * W, (r + 1) * H))
            yield r, c, src, get_frame_bob(src)


def front_idle_cell(sam: Image.Image, col: int) -> tuple[Image.Image, int]:

    src = sam.crop((col * W, 4 * H, (col + 1) * W, 5 * H))
    return src, get_frame_bob(src)


TEAL_DECÓ = Ramp(rgb("589e94"), rgb("3c7874"), rgb("274e4c"), rgb("162e2c"))
CREAM_DECÓ = Ramp(rgb("fffaf0"), rgb("f5eedc"), rgb("d6c8b0"), rgb("8e7c64"))
BURGUNDY_DECÓ = Ramp(rgb("a43240"), rgb("82222d"), rgb("5c141d"), rgb("3c0a10"))
GOLD_DECÓ = Ramp(rgb("fae078"), rgb("e2b838"), rgb("a47e1c"), rgb("664a0a"))

PEACH_BROSSO = Ramp(rgb("ffcca8"), rgb("f6ae84"), rgb("d47e54"), rgb("8c4a2a"))
YELLOW_BROSSO = Ramp(rgb("fff082"), rgb("fed330"), rgb("d4a212"), rgb("866206"))
RED_BROSSO = Ramp(rgb("ff4a4a"), rgb("e62222"), rgb("ab1414"), rgb("6e0a0a"))

PIZZA_RED = Ramp(rgb("e63a3a"), rgb("ba2228"), rgb("84141a"), rgb("4e080c"))
PIZZA_BLUE = Ramp(rgb("2c4482"), rgb("1c2c5c"), rgb("121c3c"), rgb("0a1024"))
PIZZA_CRUST = Ramp(rgb("f4c46c"), rgb("d89c38"), rgb("aa6e1c"), rgb("6a4008"))


def build_edif_16julio_discolandia() -> Image.Image:
    """Edificio 16 de Julio ajustado a 224 px de ancho."""
    w, h = 224, 204
    img = new(w, h)
    plaster(img, 0, 0, w - 1, h - 1, CREAM, seed=221, stains=0.02, cracks=False)

    # Nervaduras verticales ocre características de la foto aérea
    for bx in range(8, w - 16, 26):
        rect(img, bx, 8, bx + 16, 136, OCHRE.base)
        vline(img, bx, 8, 136, OCHRE.hl)
        for fy in range(14, 132, 24):
            window(img, bx + 2, fy, 12, 16, GLASS_DARK, WHITE_PAINT, panes=1, lit=(bx + fy) % 36 == 0)

    cornice(img, 138, DARK_CONCRETE, 5)

    # Marquesina negra clásica de DISCOLANDIA
    rect(img, 4, 144, w - 5, 162, BLACK_PAINT.base)
    frame(img, 4, 144, w - 5, 162, rgb("d8a840"))
    sign(img, 12, 146, 110, 14, "DISCOLANDIA", BLACK_PAINT, rgb("f8e278"), border=rgb("d8a840"))
    sign(img, 128, 146, 88, 14, "EDIF. 16 DE JULIO", Ramp(rgb("58462c"), rgb("3e301e"), rgb("2a2014"), rgb("18120a")), rgb("f6ecd0"))

    # Vidriera de discos LPs / folklore + entrada comercial
    rect(img, 10, 166, 124, 198, rgb("221c20"))
    for dx in range(16, 88, 13):
        col = [RED.base, rgb("4287f5"), YELLOW.base, rgb("42b883")][(dx // 13) % 4]
        rect(img, dx, 171, dx + 9, 181, col)
        rect(img, dx + 3, 174, dx + 6, 178, BLACK_PAINT.base)
        rect(img, dx, 184, dx + 9, 194, [rgb("f59e0b"), WHITE_PAINT.hl, TEAL_DECÓ.base][(dx // 13) % 3])

    door(img, 94, 168, 28, 30, WOOD_DARK, glass_top=True)
    door(img, 140, 168, 42, 30, GLASS_DARK, glass_top=True)
    zocalo(img, 6, STONE)
    return outline(img)


def build_heladeria_brosso() -> Image.Image:
    """Heladería Brosso (parodia Brossolandia): torre de juegos vidriada, huellas de oso y letrero 3D."""
    w, h = 192, 208
    img = new(w, h)

    # 1. Cuerpo principal melocotón durazno
    plaster(img, 0, 36, w - 1, h - 1, PEACH_BROSSO, seed=331, stains=0.015, cracks=False)

    # 2. Torre / cubo vidriado de juegos infantiles en terraza ("BROSSOLANDIA") a la izquierda (x: 10..88, y: 0..68)
    rect(img, 10, 8, 88, 68, rgb("1c2838"))
    frame(img, 10, 8, 88, 68, rgb("f5a623"))
    # Paneles de colores translúcidos del pelotero y tobogán infantil
    for py in range(12, 64, 14):
        for px_col in range(14, 84, 18):
            panel_c = [
                rgb("ff4d6d", 220), rgb("ffbe0b", 220), rgb("00b4d8", 220), rgb("70e000", 220)
            ][((py + px_col) // 14) % 4]
            rect(img, px_col, py, px_col + 14, py + 11, panel_c)
            # Brillo de vidrio
            px(img, px_col + 2, py + 2, rgb("ffffff", 240))
            frame(img, px_col, py, px_col + 14, py + 11, rgb("1a202c"))

    # Letrero curvado de BROSSOLANDIA en la cima de la torre
    sign(img, 6, 2, 94, 12, "BROSSOLANDIA", RED_BROSSO, YELLOW_BROSSO.hl, border=YELLOW_BROSSO.base)

    # 3. Piso superior derecho (balcón y ventanales de confitería con arco)
    rect(img, 98, 14, 182, 64, CREAM.hl)
    frame(img, 98, 14, 182, 64, PEACH_BROSSO.shadow)
    window(img, 106, 20, 68, 38, GLASS, WHITE_PAINT, panes=4, lit=True)
    # Siluetas de comensales sentados
    px(img, 120, 42, rgb("4a2818"))
    px(img, 121, 42, rgb("4a2818"))
    px(img, 150, 42, rgb("22304a"))
    px(img, 151, 42, rgb("22304a"))

    # 4. Estampados de huellas de oso en la fachada (pisos 1 y 2)
    def draw_bear_paw(cx, cy, scale=1):
        c_paw = PEACH_BROSSO.shadow
        c_hl = PEACH_BROSSO.hl
        # Almohadilla central
        rect(img, cx - 4 * scale, cy - 2 * scale, cx + 4 * scale, cy + 3 * scale, c_paw)
        rect(img, cx - 3 * scale, cy - 3 * scale, cx + 3 * scale, cy - 2 * scale, c_hl)
        # 4 dedos
        for dx, dy in ((-5, -5), (-2, -7), (2, -7), (5, -5)):
            rect(img, cx + dx * scale - 1, cy + dy * scale - 1, cx + dx * scale + 1, cy + dy * scale + 1, c_paw)
            px(img, cx + dx * scale, cy + dy * scale - 1, c_hl)

    draw_bear_paw(46, 92, scale=1)
    draw_bear_paw(152, 90, scale=1)
    draw_bear_paw(174, 118, scale=1)

    # Ventanales del 1er piso con vista a la Alameda
    window(img, 18, 76, 56, 32, GLASS, WHITE_PAINT, panes=2, lit=True)
    window(img, 96, 76, 80, 32, GLASS, WHITE_PAINT, panes=4, lit=True)

    cornice(img, 114, DARK_CONCRETE, 4)

    # 5. Gran Rótulo volumétrico 3D "BROSSO" sobre marquesina (x: 28..164, y: 118..146)
    rect(img, 24, 120, 168, 144, RED_BROSSO.dark)
    frame(img, 24, 120, 168, 144, YELLOW_BROSSO.base)
    rect(img, 26, 122, 166, 142, RED_BROSSO.base)
    # Sombras y letras volumétricas amarillas y rojas infladas estilo 3D
    tw, _ = text_size("BROSSO")
    text(img, 96 - tw // 2 + 2, 127 + 2, "BROSSO", rgb("4a0608"))
    text(img, 96 - tw // 2 + 1, 127 + 1, "BROSSO", YELLOW_BROSSO.shadow)
    text(img, 96 - tw // 2, 127, "BROSSO", YELLOW_BROSSO.hl)
    text(img, 96 - tw // 2 + 1, 127, "BROSSO", YELLOW_BROSSO.hl)

    # Toldo marquesina a rayas rojo y amarillo abajo del letrero
    awning(img, 16, 148, 160, 14, RED_BROSSO.base, YELLOW_BROSSO.base, stripe=8, scallop=True)

    # 6. Planta baja: Vitrinas con afiches de helados gigantes, copas sundae y entrada
    rect(img, 12, 166, 180, 202, rgb("22181c"))
    # Vitrina izquierda: afiche copa de helado con cereza
    rect(img, 18, 170, 68, 198, GLASS_DARK.base)
    frame(img, 18, 170, 68, 198, WHITE_PAINT.base)
    # Copa de vidrio con bolas tricolor (frutilla, vainilla, menta/chocolate)
    rect(img, 38, 188, 48, 196, GLASS.hl)  # tallo
    rect(img, 32, 180, 54, 188, GLASS.hl)  # copa
    px(img, 38, 176, rgb("ff4d6d"))        # bola frutilla
    px(img, 39, 176, rgb("ff4d6d"))
    px(img, 48, 176, rgb("ffe066"))        # bola vainilla
    px(img, 49, 176, rgb("ffe066"))
    px(img, 43, 172, rgb("5c3a21"))        # bola chocolate
    px(img, 44, 172, rgb("5c3a21"))
    px(img, 43, 169, rgb("e60000"))        # cereza roja arriba
    px(img, 44, 169, rgb("e60000"))
    text(img, 22, 171, "COPAS", YELLOW_BROSSO.hl)

    # Puerta central de vidrio
    door(img, 78, 168, 36, 34, Ramp(rgb("f0ede6"), rgb("d6d0c4"), rgb("9a9488"), rgb("565046")), glass_top=True)

    # Vitrina derecha: sundaes y barquillos
    rect(img, 124, 170, 174, 198, GLASS_DARK.base)
    frame(img, 124, 170, 174, 198, WHITE_PAINT.base)
    text(img, 130, 171, "HELADOS", YELLOW_BROSSO.hl)
    # Cono de barquillo
    px(img, 148, 188, rgb("d4a212"))
    px(img, 149, 188, rgb("d4a212"))
    px(img, 148, 182, rgb("ff4d6d"))
    px(img, 149, 182, rgb("ff4d6d"))
    px(img, 148, 177, rgb("2ec4b6"))
    px(img, 149, 177, rgb("2ec4b6"))

    zocalo(img, 6, STONE)
    return outline(img)


def build_cine_monje() -> Image.Image:
    """Cine Monje Campero (Art Déco Streamline 1941, El Prado) según foto de referencia."""
    w, h = 192, 200
    img = new(w, h)

    # 1. Revoque crema Art Déco
    plaster(img, 0, 16, w - 1, h - 1, CREAM_DECÓ, seed=141, stains=0.02, cracks=False)

    # 2. Coronamiento Art Déco escalonado con molduras turquesa y asta de bandera
    rect(img, 0, 12, w - 1, 20, TEAL_DECÓ.base)
    rect(img, 32, 6, w - 33, 14, TEAL_DECÓ.hl)
    rect(img, 64, 0, w - 65, 8, CREAM_DECÓ.hl)
    frame(img, 64, 0, w - 65, 8, TEAL_DECÓ.dark)
    # Asta de bandera metálica en el centro superior
    vline(img, 96, 0, 10, SILVER.hl)
    px(img, 96, 0, GOLD_DECÓ.hl)
    # Banderín boliviano diminuto en el asta
    rect(img, 97, 1, 102, 2, RED.base)
    rect(img, 97, 3, 102, 4, YELLOW.base)
    rect(img, 97, 5, 102, 6, rgb("2b9348"))

    # Estrías verticales Art Déco en los extremos
    pilasters(img, [6, 28, w - 29, w - 7], 18, 186, TEAL_DECÓ, 3)

    # 3. Ventanales verticales y molduras del 2do piso
    for vx in (14, w - 24):
        window(img, vx, 28, 12, 44, GLASS, TEAL_DECÓ, panes=2, lit=True)

    # Franjas decorativas horizontales Streamline en el cuerpo central
    for fy in (32, 44, 56):
        hline(img, 36, w - 37, fy, TEAL_DECÓ.base)
        hline(img, 36, w - 37, fy + 1, TEAL_DECÓ.dark)

    # Año de fundación en bronce grabado
    tw_yr, _ = text_size("1941")
    text(img, 96 - tw_yr // 2, 48, "1941", GOLD_DECÓ.base)

    # 4. Gran Marquesina curva volada de cine (x: 20..172, y: 76..112)
    bevel(img, 20, 76, w - 21, 112, BURGUNDY_DECÓ)
    frame(img, 20, 76, w - 21, 112, GOLD_DECÓ.base)
    # Bombillas de iluminación incandescente alrededor de la marquesina
    for bx in range(24, w - 23, 6):
        px(img, bx, 77, GOLD_DECÓ.hl)
        px(img, bx, 111, GOLD_DECÓ.hl)
    for by in range(80, 108, 6):
        px(img, 21, by, GOLD_DECÓ.hl)
        px(img, w - 22, by, GOLD_DECÓ.hl)

    # Fondo blanco crema de la marquesina
    rect(img, 26, 82, w - 27, 106, rgb("fffbf2"))
    frame(img, 26, 82, w - 27, 106, BURGUNDY_DECÓ.dark)

    # Letrero de marquesina
    tw1, _ = text_size("CINE MONJE CAMPERO")
    text(img, 96 - tw1 // 2, 85, "CINE MONJE CAMPERO", BURGUNDY_DECÓ.dark)

    tw2, _ = text_size("HOY: GRAN ESTRENO")
    text(img, 96 - tw2 // 2, 96, "HOY: GRAN ESTRENO", RED.base)

    # 5. Carteleras verticales de afiches de estreno a los lados
    # Izquierda
    bevel(img, 8, 124, 38, 176, GOLD_DECÓ)
    rect(img, 11, 128, 35, 172, rgb("1c2838"))
    # Afiche de película
    rect(img, 14, 132, 32, 156, rgb("e76f51"))
    text(img, 15, 160, "TANDA", GOLD_DECÓ.hl)

    # Derecha
    bevel(img, w - 39, 124, w - 9, 176, GOLD_DECÓ)
    rect(img, w - 36, 128, w - 12, 172, rgb("1c2838"))
    # Afiche de película
    rect(img, w - 33, 132, w - 15, 156, rgb("2a9d8f"))
    text(img, w - 31, 160, "18:00", GOLD_DECÓ.hl)

    # 6. Planta baja: Lobby, Boletería central y Doble Puerta de Bronce
    rect(img, 44, 124, w - 45, 192, rgb("1f1618"))

    # Puerta izquierda y derecha
    door(img, 48, 136, 28, 56, BURGUNDY_DECÓ, glass_top=True)
    door(img, w - 76, 136, 28, 56, BURGUNDY_DECÓ, glass_top=True)

    # Boletería central hexagonal con marco de bronce dorado
    bevel(img, 82, 130, 110, 192, GOLD_DECÓ)
    rect(img, 86, 138, 106, 156, GLASS.hl)  # cristal de ventanilla
    frame(img, 86, 138, 106, 156, GOLD_DECÓ.dark)
    tw_b, _ = text_size("BOLETOS")
    text(img, 96 - tw_b // 2, 126, "BOLETOS", rgb("fff2c4"))

    zocalo(img, 6, BURGUNDY_DECÓ)
    return outline(img)


def build_pizzeria_pelis() -> Image.Image:
    """Pizzería Pelis (parodia Eli's en esquina Art Déco roja y blanca, Av. 16 de Julio esq. Bueno)."""
    w, h = 192, 200
    img = new(w, h)

    # 1. Fachada curva ochava en blanco perla y gris
    plaster(img, 0, 12, w - 1, h - 1, WHITE_PAINT, seed=441, stains=0.015, cracks=False)

    # Molduras superiores y bandas horizontales estilo náutico Streamline
    rect(img, 0, 10, w - 1, 16, PIZZA_RED.base)
    hline(img, 0, w - 1, 18, PIZZA_RED.hl)
    for fy in (36, 52):
        hline(img, 10, w - 11, fy, Ramp(rgb("8298b4"), rgb("5c7492"), rgb("3e526c"), rgb("26364a")).base)

    # Balcón curvo superior en la ochava derecha (x: 100..182, y: 26..68)
    rect(img, 100, 26, 182, 64, CREAM.hl)
    frame(img, 100, 26, 182, 64, PIZZA_RED.base)
    # Ventanal curvo con ojos de buey redondos Art Déco
    window(img, 108, 30, 48, 30, GLASS, WHITE_PAINT, panes=2, lit=True)
    # Ojo de buey redondo a la derecha
    for r_cir in range(1, 8):
        for deg in range(0, 360, 15):
            rad = math.radians(deg)
            px(img, 168 + int(math.cos(rad) * r_cir), 45 + int(math.sin(rad) * r_cir), GLASS.hl if r_cir < 6 else PIZZA_RED.base)

    # Ventana estándar a la izquierda
    window(img, 16, 28, 44, 34, GLASS, WHITE_PAINT, panes=2, lit=True)

    cornice(img, 72, DARK_CONCRETE, 4)

    # 2. Gran Medallón luminoso circular de Neón "PELIS PIZZAS DESDE 1942" (x: 36..156, y: 68..108)
    bevel(img, 36, 68, 156, 108, PIZZA_BLUE)
    frame(img, 36, 68, 156, 108, PIZZA_RED.hl)
    # Aro de neón rojo
    for bx in range(38, 155):
        px(img, bx, 70, rgb("ff333a"))
        px(img, bx, 106, rgb("ff333a"))
    for by in range(70, 107):
        px(img, 38, by, rgb("ff333a"))
        px(img, 154, by, rgb("ff333a"))

    tw_p, _ = text_size("PELIS · PIZZAS")
    text(img, 96 - tw_p // 2, 73, "PELIS · PIZZAS", rgb("ffffff"))

    tw_d, _ = text_size("DESDE 1942")
    text(img, 96 - tw_d // 2, 84, "DESDE 1942", YELLOW.hl)

    tw_m, _ = text_size("EL PRADO")
    text(img, 96 - tw_m // 2, 95, "EL PRADO", PIZZA_RED.hl)

    # 3. Toldo a rayas anchas rojas y blancas con flecos ondeados (x: 8..184, y: 110..136)
    awning(img, 8, 110, 176, 22, PIZZA_RED.base, WHITE_PAINT.hl, stripe=8, scallop=True)

    # 4. Planta baja: Ventanales con pizzas doradas calientes, bandejas y puerta de vidrio
    rect(img, 10, 140, 182, 194, rgb("221816"))

    # Ventanal izquierdo: expositor de pizzas
    rect(img, 14, 144, 104, 190, GLASS_DARK.base)
    frame(img, 14, 144, 104, 190, WHITE_PAINT.base)
    # Bandejas redondas con pizzas con queso y pepperoni
    for px_pos, col_detail in ((36, rgb("a8181e")), (76, rgb("327832"))):
        # Bandeja metálica
        rect(img, px_pos - 14, 168, px_pos + 14, 184, SILVER.base)
        # Masa y queso fundido
        rect(img, px_pos - 12, 170, px_pos + 12, 182, PIZZA_CRUST.base)
        rect(img, px_pos - 10, 172, px_pos + 10, 180, rgb("fce068"))
        # Rodajas de pepperoni / aceitunas
        px(img, px_pos - 5, 175, col_detail)
        px(img, px_pos + 4, 175, col_detail)
        px(img, px_pos, 178, col_detail)

    text(img, 24, 146, "2x1 PIZZAS", YELLOW.hl)

    # Puerta de vidrio y acceso a la derecha
    door(img, 118, 144, 42, 48, Ramp(rgb("f4f4f4"), rgb("d0d0d4"), rgb("888890"), rgb("404048")), glass_top=True)
    tw_ent, _ = text_size("ENTRADA")
    text(img, 139 - tw_ent // 2, 148, "ENTRADA", rgb("ffffff"))

    zocalo(img, 6, PIZZA_RED)
    return outline(img)


def build_pizzero_sheet() -> Image.Image:
    """Genera la hoja de sprites 32x48 del Maestro Pizzero de Pelis."""
    sam = load_samuel_sheet()
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))

    RAMP_APRON_RED = PIZZA_RED
    RAMP_WHITE_CHEF = WHITE_PAINT

    for r, c, src, bob in iter_cells(sam):
        if r in (3, 7):
            src, bob = front_idle_cell(sam, c)
            draw_row = 4
        else:
            draw_row = r

        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_DARK_BROWN,
            torso_ramp=RAMP_WHITE_CHEF,
            pants_ramp=RAMP_DARK_PANTS,
            shoe_ramp=RAMP_SHOES_DARK,
        )

        # Delantal rojo brillante sobre el torso
        if draw_row in (0, 4):
            # Pechera del delantal
            rect(f, 13, 20 + bob, 19, 31 + bob, RAMP_APRON_RED.base)
            hline(f, 13, 19, 20 + bob, RAMP_APRON_RED.hl)
            # Bolsillo frontal blanco para la libreta de pedidos
            rect(f, 15, 24 + bob, 17, 28 + bob, WHITE_PAINT.hl)
        elif draw_row in (2, 6):  # lado
            rect(f, 15, 20 + bob, 20, 31 + bob, RAMP_APRON_RED.base)
            hline(f, 15, 20, 20 + bob, RAMP_APRON_RED.hl)

        # Gorro de cocinero blanco tradicional (toque blanche)
        if draw_row in (0, 4):
            rect(f, 11, 4 + bob, 21, 10 + bob, WHITE_PAINT.hl)
            hline(f, 10, 22, 10 + bob, WHITE_PAINT.base)
            # Frunces superiores del gorro
            for hx in (12, 15, 18, 20):
                put_px(f, hx, 3 + bob, WHITE_PAINT.hl)
                put_px(f, hx, 4 + bob, WHITE_PAINT.base)
        elif draw_row in (1, 5):  # espalda
            rect(f, 11, 4 + bob, 21, 10 + bob, WHITE_PAINT.base)
            hline(f, 10, 22, 10 + bob, WHITE_PAINT.shadow)
        elif draw_row in (2, 6):  # perfil
            rect(f, 13, 4 + bob, 21, 10 + bob, WHITE_PAINT.hl)
            hline(f, 12, 22, 10 + bob, WHITE_PAINT.base)
            put_px(f, 15, 3 + bob, WHITE_PAINT.hl)
            put_px(f, 19, 3 + bob, WHITE_PAINT.hl)

        # Fila 3: sostiene bandeja / porción de pizza humeante
        if r == 3:
            # Bandeja plateada
            rect(f, 20, 24 + bob, 27, 26 + bob, SILVER.hl)
            # Porción de pizza triangular
            put_px(f, 23, 23 + bob, PIZZA_CRUST.base)
            put_px(f, 24, 23 + bob, rgb("fce068"))
            put_px(f, 25, 23 + bob, rgb("ba2228"))
            # Humito
            if c % 2 == 0:
                put_px(f, 24, 21 + bob, rgb("ffffff", 180))

        # Fila 7: saludando con pala o guante
        elif r == 7 and c in (1, 2):
            rect(f, 22, 16 + bob, 24, 20 + bob, WHITE_PAINT.hl)

        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    return sheet


def build_heladero_sheet() -> Image.Image:
    """Genera la hoja de sprites 32x48 del Heladero de Brosso."""
    sam = load_samuel_sheet()
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))

    RAMP_SHIRT_RED = RED_BROSSO

    for r, c, src, bob in iter_cells(sam):
        if r in (3, 7):
            src, bob = front_idle_cell(sam, c)
            draw_row = 4
        else:
            draw_row = r

        f = recolor_from_samuel(
            src, draw_row, c,
            skin_ramp=SKIN_WARM,
            hair_ramp=RAMP_HAIR_DARK_BROWN,
            torso_ramp=RAMP_SHIRT_RED,
            pants_ramp=RAMP_DARK_PANTS,
            shoe_ramp=RAMP_SHOES_DARK,
        )

        # Visera / gorra roja y amarilla de Brosso
        if draw_row in (0, 4):
            rect(f, 11, 5 + bob, 21, 9 + bob, RED_BROSSO.base)
            hline(f, 10, 22, 9 + bob, YELLOW_BROSSO.hl)
        elif draw_row in (1, 5):
            rect(f, 11, 5 + bob, 21, 9 + bob, RED_BROSSO.dark)
        elif draw_row in (2, 6):
            rect(f, 13, 5 + bob, 21, 9 + bob, RED_BROSSO.base)
            hline(f, 11, 22, 9 + bob, YELLOW_BROSSO.hl)

        # Delantal crema con detalle rojo
        if draw_row in (0, 4):
            rect(f, 14, 21 + bob, 18, 30 + bob, CREAM.hl)
            put_px(f, 16, 24 + bob, RED_BROSSO.base)
        elif draw_row in (2, 6):
            rect(f, 16, 21 + bob, 19, 30 + bob, CREAM.hl)

        # Fila 3: sostiene copa de helado tricolor
        if r == 3:
            # Copa de vidrio
            rect(f, 21, 25 + bob, 25, 27 + bob, GLASS.hl)
            put_px(f, 23, 28 + bob, GLASS.base)
            # Helado frutilla / vainilla / cereza
            put_px(f, 22, 23 + bob, rgb("ff4d6d"))
            put_px(f, 24, 23 + bob, rgb("ffe066"))
            put_px(f, 23, 21 + bob, rgb("e60000"))

        enforce_outline(f)
        sheet.paste(f, (c * W, r * H))

    return sheet


def main():
    print("Construyendo fachadas y personajes de Bloque 2 de El Prado...")
    save(build_edif_16julio_discolandia(), "assets/sprites/props/city/edif_16julio_discolandia.png", preview=2)
    save(build_heladeria_brosso(), "assets/sprites/props/city/heladeria_brosso.png", preview=2)
    save(build_cine_monje(), "assets/sprites/props/city/cine_monje.png", preview=2)
    save(build_pizzeria_pelis(), "assets/sprites/props/city/pizzeria_pelis.png", preview=2)

    pizzero = build_pizzero_sheet()
    save(pizzero, "assets/sprites/characters/pizzero_32x48.png", preview=2)

    heladero = build_heladero_sheet()
    save(heladero, "assets/sprites/characters/heladero_32x48.png", preview=2)
    print("¡Bloque 2 generado exitosamente!")



if __name__ == "__main__":
    main()
