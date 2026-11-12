"""Generador de la Bocacalle de Calle Bueno y fachadas de relleno continuo para El Prado.

Crea:
- bocacalle_bueno.png (128x200): Vista en perspectiva de la Calle Bueno hacia Av. Camacho/centro,
  con rascacielos al fondo, calzada de asfalto, veredas laterales y flancos de edificios reales.
- casona_prado_128.png (128x200): Casona neoclásica parisina del Prado para cerrar el bloque oeste.
- edif_guise_128.png (128x200): Edificio comercial de oficinas 1970 para cerrar el bloque este.
- libreria_sur_128.png (128x174): Librería tradicional de la Acera Sur.
- galeria_comercial_sur_128.png (128x174): Pasaje comercial de la Acera Sur frente a la Bueno.
- banco_sur_128.png (128x174): Sucursal bancaria de piedra de la Acera Sur.
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (
    OUT, ramp, rgb, new, px, rect, hline, vline, frame, bevel, plaster, bricks,
    window, shutters, door, rolling_shutter, awning, sign, text, text_size,
    darker, lighter, outline, save,
    WHITE_PAINT, CREAM, OCHRE, TERRACOTTA, COLONIAL_BLUE, COLONIAL_GREEN, PINK,
    CONCRETE, DARK_CONCRETE, GLASS, GLASS_DARK, BRICK, WOOD, WOOD_DARK, IRON,
    STONE, METAL, RED, BLUE, YELLOW, GREEN, ORANGE, TEAL, BLACK_PAINT
)

D = "assets/sprites/props/city/"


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


def goods(img, x0, y0, x1, y1, seed, palette=None):
    rng = random.Random(seed)
    palette = palette or [RED.base, YELLOW.base, BLUE.base, GREEN.base, ORANGE.base, WHITE_PAINT.hl]
    rect(img, x0, y0, x1, y1, rgb("3a2e2a"))
    for y in range(y0 + 2, y1 - 1, 7):
        hline(img, x0, x1, y + 5, WOOD.shadow)
        x = x0 + 1
        while x < x1 - 2:
            w = rng.randint(2, 4)
            h = rng.randint(3, 5)
            c = rng.choice(palette)
            rect(img, x, y + 5 - h, min(x + w - 1, x1 - 1), y + 4, c)
            px(img, x, y + 5 - h, lighter(c, 1.25))
            x += w + 1


def bocacalle_bueno():
    """Calle Bueno (128x200): auténtica avenida que corta El Prado hacia Camacho."""
    img = new(128, 200)

    # 1. Cielo de tarde en el cañón urbano (y = 0..65)
    sky_top = rgb("6a88a8")
    sky_mid = rgb("829eb8")
    sky_bot = rgb("9cb4c6")
    for y in range(0, 20):
        hline(img, 0, 127, y, sky_top)
    for y in range(20, 42):
        hline(img, 0, 127, y, sky_mid)
    for y in range(42, 65):
        hline(img, 0, 127, y, sky_bot)

    # Pico nevado distante en el centro del corte (x = 56..72, y = 14..28)
    for dy in range(12):
        w = int(dy * 1.3)
        hline(img, 64 - w, 64 + w, 16 + dy, rgb("f2f6fc"))
        px(img, 64 - w, 16 + dy, rgb("b4c4d4"))
        px(img, 64 + w, 16 + dy, rgb("8ca0b6"))

    # 2. Skyline de rascacielos del centro paceño (y = 20..80)
    # Torre izquierda (Banco / torre moderna de cristal turquesa)
    rect(img, 28, 22, 54, 75, rgb("3c5464"))
    rect(img, 30, 24, 52, 75, rgb("527488"))
    for fy in range(26, 70, 7):
        hline(img, 30, 52, fy, rgb("344856"))
        for fx in range(32, 52, 5):
            rect(img, fx, fy + 1, fx + 3, fy + 5, rgb("82a8be") if (fx + fy) % 3 == 0 else rgb("62869c"))
    # Antena en la torre
    vline(img, 41, 10, 21, rgb("d8e0e8"))
    px(img, 41, 9, rgb("e83030"))  # baliza roja

    # Torre derecha (Edificio Telecom / concreto y vidrio oscuro)
    rect(img, 72, 28, 98, 75, rgb("34363e"))
    rect(img, 74, 30, 96, 75, rgb("484a54"))
    for fy in range(32, 70, 8):
        hline(img, 74, 96, fy, rgb("2b2d34"))
        for fx in range(76, 95, 6):
            rect(img, fx, fy + 1, fx + 4, fy + 6, rgb("22242a"))
            px(img, fx + 1, fy + 2, rgb("ffd060") if (fx * 3 + fy) % 7 == 0 else rgb("404856"))
    # Antena derecha
    vline(img, 85, 18, 27, rgb("c0c4ce"))

    # Silueta de edificios intermedios al fondo de la calle (y = 58..78)
    rect(img, 52, 52, 74, 76, rgb("424c58"))
    for fx in (55, 61, 67):
        rect(img, fx, 56, fx + 3, 62, rgb("84a0b4"))

    # 3. Flancos laterales en perspectiva de los edificios esquineros
    # Flanco izquierdo (Casa Machicado - Neoclásico piedra & crema)
    for y in range(45, 200):
        # Pared lateral va desde x=0 hasta x=24
        rect(img, 0, y, 22, y, CREAM.base if y % 2 == 0 else CREAM.hl)
    # Almohadillado / esquineros de piedra en la arista (x = 18..24)
    for y in range(48, 200, 10):
        c = STONE.hl if (y // 10) % 2 == 0 else STONE.base
        rect(img, 18, y, 24, min(y + 8, 199), c)
        vline(img, 24, y, min(y + 8, 199), OUT)
    # Molduras horizontales
    for my in (50, 92, 136):
        rect(img, 0, my, 24, my + 3, WHITE_PAINT.base)
        hline(img, 0, 24, my, WHITE_PAINT.hl)
        hline(img, 0, 24, my + 3, OUT)
    # Ventanas laterales en perspectiva
    for wy in (58, 102):
        rect(img, 3, wy, 15, wy + 26, rgb("2a382c"))
        rect(img, 5, wy + 2, 13, wy + 24, GLASS_DARK.base)
        frame(img, 3, wy, 15, wy + 26, WHITE_PAINT.base)
        hline(img, 3, 15, wy + 14, WHITE_PAINT.base)
    # Placa azul esmaltada oficial de la esquina
    rect(img, 2, 144, 21, 155, rgb("1c3a64"))
    frame(img, 2, 144, 21, 155, rgb("ffffff"))
    tw, _ = text_size("BUENO")
    text(img, 3, 146, "BUENO", rgb("ffffff"))

    # Flanco derecho (Galería El Prado - Moderno ladrillo/cemento oscuro)
    for y in range(42, 200):
        rect(img, 105, y, 127, y, DARK_CONCRETE.base if y % 2 == 0 else DARK_CONCRETE.shadow)
    vline(img, 104, 42, 199, OUT)
    # Franjas de ventanas modernas en el flanco derecho
    for fy in range(48, 130, 24):
        rect(img, 108, fy, 126, fy + 16, rgb("222830"))
        rect(img, 109, fy + 2, 125, fy + 14, TEAL.shadow)
        px(img, 114, fy + 4, TEAL.hl)
        px(img, 115, fy + 5, TEAL.hl)
    # Vitrina lateral iluminada en planta baja
    rect(img, 107, 146, 126, 186, rgb("30221a"))
    rect(img, 109, 149, 124, 182, rgb("f4e8c8"))
    for gy in (154, 164, 174):
        hline(img, 110, 123, gy, WOOD.shadow)
        px(img, 113, gy - 2, RED.base)
        px(img, 117, gy - 2, BLUE.base)
        px(img, 120, gy - 2, YELLOW.base)

    # 4. Calzada de asfalto y veredas de Calle Bueno en perspectiva
    asphalt = rgb("383c44")
    asphalt_dark = rgb("2c2e34")
    curb_hl = rgb("c8ccd4")
    curb_sh = rgb("6e727a")
    walk_base = rgb("8a8e96")

    for y in range(76, 200):
        # Perspectiva: a y=76 el asfalto mide 48 px (x=40..88)
        # a y=200 el asfalto mide 68 px (x=30..98)
        t = (y - 76) / 124.0
        x_left_curb = int(38 - t * 10)
        x_right_curb = int(90 + t * 10)

        # Vereda izquierda
        rect(img, 24, y, x_left_curb - 2, y, walk_base)
        # Bordillo izquierdo
        px(img, x_left_curb - 1, y, curb_hl)
        px(img, x_left_curb, y, curb_sh)

        # Calzada de asfalto
        rect(img, x_left_curb + 1, y, x_right_curb - 2, y, asphalt if y % 3 else asphalt_dark)

        # Bordillo derecho
        px(img, x_right_curb - 1, y, curb_sh)
        px(img, x_right_curb, y, curb_hl)
        # Vereda derecha
        rect(img, x_right_curb + 1, y, 104, y, walk_base)

    # Línea divisoria central discontinua de la Calle Bueno
    for y in range(80, 188, 12):
        vline(img, 64, y, min(y + 6, 186), rgb("e8eaee"))

    # Farol urbano verde en la vereda derecha de Calle Bueno (x = 94, y = 138)
    vline(img, 95, 110, 146, rgb("2c4e36"))
    rect(img, 93, 106, 97, 110, rgb("223e2a"))
    rect(img, 94, 108, 96, 109, rgb("fff4b8"))

    # Poste de señalética vial en la vereda izquierda (x = 32, y = 152)
    vline(img, 31, 134, 160, rgb("70747e"))
    rect(img, 27, 130, 35, 137, rgb("1c4e8a"))
    frame(img, 27, 130, 35, 137, rgb("ffffff"))

    # 5. Vehículo en perspectiva sobre la calzada (y = 96..114)
    # Minibus paceño celeste alejándose hacia Camacho (x = 54..74)
    rect(img, 55, 96, 73, 112, rgb("3a86c8"))      # carrocería celeste
    rect(img, 55, 94, 73, 97, rgb("f4f6fa"))       # techo blanco
    rect(img, 57, 98, 71, 104, rgb("202832"))      # luneta trasera
    px(img, 62, 100, rgb("5890b8"))                # reflejo vidrio
    px(img, 66, 100, rgb("5890b8"))
    rect(img, 55, 105, 73, 106, rgb("d82a2a"))     # franja roja paceña
    rect(img, 56, 108, 59, 111, rgb("e82020"))     # luz trasera izq
    rect(img, 69, 108, 72, 111, rgb("e82020"))     # luz trasera der
    rect(img, 62, 108, 66, 111, rgb("fff4b8"))     # placa
    rect(img, 56, 112, 59, 114, rgb("1a1a1e"))     # llanta izq
    rect(img, 69, 112, 72, 114, rgb("1a1a1e"))     # llanta der
    hline(img, 55, 73, 114, rgb("1a1c22"))          # sombra en el asfalto

    # 6. Conexión del borde inferior (y = 190..199) con El Prado
    # Las veredas de Calle Bueno se abren en curva hacia la acera de El Prado
    for dy in range(8):
        curb_y = 192 + dy
        if curb_y < 200:
            rect(img, 0, curb_y, 20 - dy * 2, curb_y, walk_base)
            px(img, 21 - dy * 2, curb_y, curb_hl)
            rect(img, 108 + dy * 2, curb_y, 127, curb_y, walk_base)
            px(img, 107 + dy * 2, curb_y, curb_hl)

    return outline(img)


def casona_prado_128():
    """Casona neoclásica del Prado (128x200): cierra el Bloque 1/2 en la acera norte."""
    img = new(128, 204)
    plaster(img, 0, 8, 127, 203, CREAM, seed=241, stains=0.03)
    # Mansarda superior con tejado pizarra
    rect(img, 4, 8, 123, 30, rgb("3a404c"))
    for mx in (20, 64, 100):
        rect(img, mx, 14, mx + 16, 28, WHITE_PAINT.base)
        window(img, mx + 2, 16, 12, 10, GLASS, WHITE_PAINT, panes=2)
    cornice(img, 30, WHITE_PAINT, 5)

    # Piso superior con balcones de hierro forjado
    for wx in (16, 76):
        window(img, wx, 42, 36, 42, GLASS, WHITE_PAINT, panes=4)
        shutters(img, wx, 42, 36, 42, COLONIAL_GREEN)
        # Baranda de hierro forjado
        rect(img, wx - 2, 68, wx + 38, 84, rgb("22262a"))
        for bx in range(wx, wx + 37, 4):
            vline(img, bx, 70, 83, rgb("707680"))
    cornice(img, 96, WHITE_PAINT, 4)

    # Letrero elegante de café tradicional
    sign(img, 14, 106, 100, 14, "CAFÉ DEL PRADO", ramp("3a5c40", "28442e", "1c3020", "102014"), rgb("f6e8b8"))
    awning(img, 10, 124, 108, 10, rgb("2a5c36"), rgb("f4eed8"), stripe=9)

    # Planta baja: vitrina de pastelería y puerta vidriada
    rect(img, 10, 138, 68, 196, rgb("302420"))
    goods(img, 14, 144, 64, 190, seed=242, palette=[rgb("d88a3a"), rgb("f4b0c0"), rgb("e8d080"), WHITE_PAINT.hl])
    door(img, 76, 138, 42, 58, WOOD_DARK, glass_top=True)
    zocalo(img, 6, STONE)
    return outline(img)


def edif_guise_128():
    """Edificio comercial de oficinas 1970 (128x200): cierra el Bloque 3/4 en la acera norte."""
    img = new(128, 202)
    plaster(img, 0, 0, 127, 201, CONCRETE, seed=261, stains=0.02, cracks=False)
    # Bandas de ventanas horizontales ribbon con vidrio ahumado
    for fy in range(12, 120, 28):
        hline(img, 0, 127, fy - 2, DARK_CONCRETE.hl)
        rect(img, 8, fy, 119, fy + 18, GLASS_DARK.shadow)
        rect(img, 8, fy, 119, fy + 8, GLASS_DARK.base)
        for i in range(12, 110, 16):
            vline(img, i, fy, fy + 18, DARK_CONCRETE.base)
            px(img, i + 4, fy + 3, TEAL.hl)
        frame(img, 7, fy - 1, 120, fy + 19, OUT)
    cornice(img, 128, DARK_CONCRETE, 4)

    sign(img, 12, 136, 104, 14, "AGENCIA DE VIAJES", ramp("1e4a7a", "143458", "0e243c", "081626"), rgb("f4f6fa"))
    rect(img, 8, 154, 70, 194, rgb("202632"))
    # Posters turísticos en la vitrina (Illimani, Titicaca)
    rect(img, 14, 160, 36, 186, rgb("3a6ea5"))
    rect(img, 42, 160, 64, 186, rgb("d48838"))
    door(img, 78, 154, 42, 42, METAL, glass_top=True)
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def libreria_sur_128():
    """Librería tradicional (Acera Sur, 128x172): libros, vitrina de madera y toldo."""
    img = new(128, 172)
    plaster(img, 0, 8, 127, 171, OCHRE, seed=381, stains=0.03)
    cornice(img, 8, WHITE_PAINT, 4)
    window(img, 16, 24, 38, 38, GLASS, WHITE_PAINT, panes=4)
    window(img, 74, 24, 38, 38, GLASS, WHITE_PAINT, panes=4)
    cornice(img, 74, WHITE_PAINT, 3)
    sign(img, 8, 82, 112, 14, "LOS LIBROS DEL PRADO", ramp("4a3024", "362218", "24160e", "160c08"), rgb("ffe288"))
    awning(img, 6, 100, 116, 8, rgb("96323a"), rgb("f6ece0"), stripe=8)
    rect(img, 10, 112, 74, 164, rgb("2e201a"))
    goods(img, 14, 118, 70, 158, seed=382, palette=[rgb("3a6ea5"), rgb("d45040"), rgb("e0b440"), rgb("3a9460")])
    door(img, 84, 112, 36, 54, WOOD_DARK, glass_top=True)
    zocalo(img, 6, STONE)
    return outline(img)


def galeria_comercial_sur_128():
    """Galería comercial tradicional (Acera Sur, 128x174): frente a Calle Bueno."""
    img = new(128, 174)
    plaster(img, 0, 8, 127, 173, STONE, seed=391, stains=0.03)
    cornice(img, 8, WHITE_PAINT, 4)
    for wx in (16, 76):
        window(img, wx, 24, 36, 36, GLASS, WHITE_PAINT, panes=4, lit=True)
    cornice(img, 72, WHITE_PAINT, 4)
    sign(img, 12, 80, 104, 14, "PASAJES DEL SUR", DARK_CONCRETE, rgb("f6e4a8"))
    # Arco de ingreso a la galería peatonal sur
    rect(img, 40, 100, 88, 166, rgb("221816"))
    for k in range(24):
        yy = 100 - int((1 - ((k - 24) / 24.0) ** 2) ** 0.5 * 8)
        vline(img, 40 + k, yy, 100, rgb("221816"))
        vline(img, 88 - k, yy, 100, rgb("221816"))
    frame(img, 39, 92, 89, 167, WHITE_PAINT.hl)
    # Lámpara sobre el pasaje
    px(img, 64, 104, rgb("fff4b8"))
    px(img, 64, 105, rgb("ffd860"))
    # Vitrinas a los lados
    goods(img, 8, 110, 36, 162, seed=392, palette=[GOLD_BAR if False else rgb("d8a840"), WHITE_PAINT.hl, RED.base])
    goods(img, 92, 110, 120, 162, seed=393, palette=[BLUE.base, TEAL.base, YELLOW.base])
    zocalo(img, 6, STONE)
    return outline(img)


def banco_sur_128():
    """Sucursal bancaria de piedra con reloj (Acera Sur, 128x172)."""
    img = new(128, 172)
    plaster(img, 0, 6, 127, 171, DARK_CONCRETE, seed=401, stains=0.02)
    cornice(img, 6, WHITE_PAINT, 4)
    # Reloj redondo en la fachada
    rect(img, 56, 18, 72, 34, rgb("ffffff"))
    frame(img, 56, 18, 72, 34, rgb("30323a"))
    px(img, 64, 26, rgb("101014"))
    vline(img, 64, 21, 25, rgb("101014"))
    hline(img, 64, 69, 26, rgb("101014"))

    for wx in (12, 82):
        window(img, wx, 42, 34, 30, GLASS_DARK, WHITE_PAINT, panes=2)
    cornice(img, 82, WHITE_PAINT, 4)
    sign(img, 14, 90, 100, 14, "CAJA DE AHORROS", ramp("183e28", "102c1c", "0a1e12", "041008"), rgb("f4f6fa"))
    door(img, 46, 114, 36, 52, METAL, glass_top=True)
    goods(img, 10, 118, 40, 162, seed=402, palette=[WHITE_PAINT.hl, BLUE.base])
    goods(img, 88, 118, 118, 162, seed=403, palette=[WHITE_PAINT.hl, GREEN.base])
    zocalo(img, 6, DARK_CONCRETE)
    return outline(img)


def main():
    save(bocacalle_bueno(), os.path.join(D, "bocacalle_bueno.png"))
    save(casona_prado_128(), os.path.join(D, "casona_prado_128.png"))
    save(edif_guise_128(), os.path.join(D, "edif_guise_128.png"))
    save(libreria_sur_128(), os.path.join(D, "libreria_sur_128.png"))
    save(galeria_comercial_sur_128(), os.path.join(D, "galeria_comercial_sur_128.png"))
    save(banco_sur_128(), os.path.join(D, "banco_sur_128.png"))
    print("All nuevo Prado facades generated successfully!")


if __name__ == "__main__":
    main()
