"""Generador de:
1. galeria_la_republica_lateral.png (96x336): Fachada lateral en profundidad que sube por la Calle Sagárnaga.
2. Carritos y quioscos animados en 2 frames (respiración pura de pixel art del vendedor, sin deformar la estructura).
"""
import os
import sys
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import (
    new, rgb, ramp, rect, hline, vline, frame, bevel, plaster,
    window, iron_balcony, sign, text, outline, px,
    WHITE_PAINT, CREAM, OCHRE, STONE, METAL, IRON, BRICK, TILE_ROOF,
    GLASS, RED, BLUE, YELLOW, GREEN, OUT
)

DEST = "assets/sprites/props/city/"
CHAR_DIR = "assets/sprites/characters/"
ALUMINIUM = ramp("d8dee4", "b4bcc4", "88929c", "58626c")

# Paleta lateral en sombra suave (perspectiva este)
CREAM_SIDE = ramp("eddcb2", "d4c094", "ad996e", "726344")
OCHRE_SIDE = ramp("d6a052", "b27e36", "865c22", "543612")
STONE_SIDE = ramp("847e78", "66625c", "4a4642", "302e2c")

def build_galeria_lateral():
    """Fachada lateral de Galería La República que sube por la acera izquierda de la Sagárnaga (96x336).
    Se extiende desde la esquina (Y=192) subiendo la pendiente empedrada hasta el fondo (Y=-140).
    """
    w, h = 96, 336
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Muro neoclásico enlucido (tono crema en sombra suave)
    plaster(img, 0, 16, w - 1, h - 1, CREAM_SIDE, seed=902, stains=0.03)

    # 2. Esquina izquierda (encuentro con fachada frontal): arista sombreada vertical
    for x in range(3):
        c = (50, 42, 38, 255) if x == 0 else (90, 80, 72, 255)
        vline(img, x, 0, h - 1, c)

    # 3. Arista derecha (encuentro con la acera empedrada de Sagárnaga)
    vline(img, w - 1, 0, h - 1, OUT)
    vline(img, w - 2, 0, h - 1, (110, 98, 86, 255))

    # 4. Zócalo / basamento de piedra granítica paceña en la base (y=h-36..h-1)
    rect(img, 0, h - 36, w - 1, h - 1, STONE_SIDE.base)
    frame(img, 0, h - 37, w - 1, h - 1, OUT)
    # Sillares de piedra
    for by in range(h - 36, h, 12):
        hline(img, 0, w - 1, by, STONE_SIDE.shadow)
        for bx in range(12, w, 24):
            vline(img, bx + (12 if (by // 12) % 2 == 0 else 0), by, by + 12, STONE_SIDE.dark)

    # 5. Cornisa superior y balaustrada neoclásica (y=0..18)
    rect(img, 0, 0, w - 1, 16, CREAM_SIDE.shadow)
    frame(img, 0, 0, w - 1, 17, OUT)
    hline(img, 0, w - 1, 2, WHITE_PAINT.hl)
    hline(img, 0, w - 1, 15, WHITE_PAINT.base)
    # Balaustres
    for bx in range(6, w - 6, 8):
        rect(img, bx, 3, bx + 3, 13, WHITE_PAINT.hl)
        vline(img, bx + 4, 3, 13, CREAM_SIDE.dark)

    # 6. Cornisas horizontales intermedias (división de pisos neoclásicos)
    # Piso 3 (y=20..110)
    # Piso 2 (y=112..200)
    # Piso 1 / Mezzanine (y=202..260)
    # Planta baja / Locales comerciales (y=262..h-37)
    for cy in (110, 200, 260):
        rect(img, 2, cy, w - 2, cy + 5, WHITE_PAINT.base)
        hline(img, 2, w - 2, cy, WHITE_PAINT.hl)
        hline(img, 2, w - 2, cy + 5, OUT)

    # 7. Ventanas neoclásicas laterales con postigos verdes y rejería de hierro
    # Piso 3: 2 ventanas
    for wx in (16, 56):
        window(img, wx, 34, 26, 44, GLASS, WHITE_PAINT, panes=4)
        # Postigos verdes coloniales a los lados
        rect(img, wx - 6, 34, wx - 1, 78, GREEN.base)
        frame(img, wx - 7, 33, wx, 79, OUT)
        rect(img, wx + 27, 34, wx + 32, 78, GREEN.base)
        frame(img, wx + 26, 33, wx + 33, 79, OUT)
        # Alféizar
        rect(img, wx - 8, 79, wx + 34, 82, WHITE_PAINT.hl)
        hline(img, wx - 9, wx + 35, 83, OUT)

    # Piso 2: Balcones franceses de hierro forjado
    for wx in (16, 56):
        window(img, wx, 124, 26, 46, GLASS, WHITE_PAINT, panes=4)
        iron_balcony(img, wx - 4, 158, 34)
        # Moldura superior
        rect(img, wx - 2, 120, wx + 28, 123, WHITE_PAINT.hl)

    # Piso 1 (Mezzanine): Ventanas de arco escarzano
    for wx in (16, 56):
        window(img, wx, 214, 26, 34, GLASS, WHITE_PAINT, panes=2)
        frame(img, wx - 1, 213, wx + 27, 248, WHITE_PAINT.hl)

    # 8. Planta Baja (y=266..h-38): Gran escaparate de Galería Sagárnaga con artesanías
    rect(img, 10, 266, w - 10, h - 42, (25, 30, 42, 255)) # interior vitrina
    frame(img, 9, 265, w - 9, h - 41, OUT)
    # Marco de madera tallada y vidrio
    frame(img, 11, 267, w - 11, h - 43, (180, 130, 60, 255))
    
    # Letrero sobre vitrina: ARTESANIAS LA REPUBLICA
    rect(img, 8, 256, w - 8, 265, (140, 30, 25, 255))
    frame(img, 7, 255, w - 7, 266, OUT)
    text(img, 12, 257, "ARTESANIAS", rgb("ffffff"))

    # Tejidos andinos y aguayos expuestos en la vitrina
    # Aguayo colgado de fondo (rojo y dorado)
    for ay in range(272, 292):
        c = (210, 45, 35, 255) if (ay // 3) % 2 == 0 else (240, 190, 50, 255)
        hline(img, 16, 44, ay, c)
    # Charango colgado
    draw.ellipse((58, 274, 68, 288), fill=(185, 110, 45, 255), outline=OUT)
    vline(img, 63, 268, 274, (120, 70, 30, 255)) # mástil
    # Chullo andino en maniquí
    draw.polygon([(78, 276), (88, 276), (83, 268)], fill=(35, 140, 130, 255))
    hline(img, 76, 90, 276, (240, 180, 50, 255))
    # Reflejo diagonal de luz sobre el cristal
    draw.line([(18, h - 44), (54, 268)], fill=(255, 255, 255, 60))
    draw.line([(32, h - 44), (68, 268)], fill=(255, 255, 255, 45))

    return outline(img)


# ==============================================================================
# ANIMATED FOOD PROPS (2 Frames: Resting & Inhale/Stir)
# ==============================================================================
from build_city_props import (
    new, rect, frame, bevel, outline, rgb, ramp, hline, vline,
    wheel, sign, text, text_size, ground_shadow,
    METAL, IRON, WOOD, WOOD_DARK, STONE, WHITE_PAINT,
    RED, BLUE, GREEN, YELLOW, GLASS, OUT
)

def get_canonical_char_crop(name):
    path = os.path.join(CHAR_DIR, name)
    if os.path.exists(path):
        im = Image.open(path).convert("RGBA")
        return im.crop((0, 4 * 48, 32, 5 * 48))
    im = Image.open(os.path.join(CHAR_DIR, "samuel_villca_32x48.png")).convert("RGBA")
    return im.crop((0, 4 * 48, 32, 5 * 48))

def build_single_carrito_helados(frame_idx=0):
    W, H = 64, 58
    img = new(W, H)
    draw = ImageDraw.Draw(img)

    # 1. Heladera vendedora (frame 0: y=8; frame 1: y=7 -> solo ella sube 1px al respirar)
    vend = get_canonical_char_crop("vendedora_32x48.png").copy()
    for y in range(vend.height):
        for x in range(vend.width):
            p = vend.getpixel((x, y))
            if p[3] == 0: continue
            if y < 7 and (p[0] > 70 and p[1] < 110):
                c = (225, 70, 115, 255) if p[0] > 110 else (175, 45, 85, 255)
                vend.putpixel((x, y), c)
            elif 18 <= y <= 38 and (p[0] > 110 and p[1] > 90 and p[2] < 90):
                c = (235, 115, 30, 255) if p[0] > 140 else (185, 80, 20, 255)
                vend.putpixel((x, y), c)

    vy = 8 if frame_idx == 0 else 7
    img.paste(vend, (2, vy), vend)

    # 2. Pushcart Chassis and Handlebars (ESTATICO AL 100%)
    hy = 32 if frame_idx == 0 else 31
    draw.line([(18, hy), (24, 32)], fill=BLUE.hl)
    draw.line([(24, 32), (28, 38)], fill=BLUE.base)
    draw.line([(18, hy), (18, 44)], fill=BLUE.shadow)

    # 3. Insulated Cooler Tub (100% IDENTICO)
    rect(img, 24, 28, 54, 46, (230, 115, 35, 255))
    frame(img, 23, 27, 55, 47, BLUE.shadow)
    frame(img, 24, 28, 54, 46, BLUE.base)
    hline(img, 25, 53, 29, (250, 150, 60, 255))
    hline(img, 25, 53, 45, (170, 75, 20, 255))
    rect(img, 23, 25, 55, 27, WOOD.base)
    frame(img, 22, 24, 56, 28, OUT)
    hline(img, 24, 54, 25, WOOD.hl)
    vline(img, 39, 25, 27, IRON.hl)
    img.putpixel((39, 30), IRON.hl)
    img.putpixel((39, 31), IRON.shadow)

    # 4. Wire basket with cone stacks (100% IDENTICO)
    for bx in (26, 32, 38, 44, 50, 52):
        vline(img, bx, 10, 24, IRON.hl)
    for by in (10, 15, 20, 24):
        hline(img, 26, 52, by, IRON.hl)
    for cx in (28, 34, 40, 46):
        for cy in range(9, 24, 3):
            hline(img, cx - 1, cx + 3, cy, (255, 225, 85, 255))
            img.putpixel((cx + 1, cy - 1), (255, 240, 140, 255))
            img.putpixel((cx, cy + 1), (235, 185, 55, 255))
            img.putpixel((cx + 1, cy + 1), (245, 205, 70, 255))
            img.putpixel((cx + 2, cy + 1), (210, 155, 40, 255))
            img.putpixel((cx + 1, cy + 2), (200, 140, 35, 255))

    # 5. Wheels & Shadow (100% IDENTICO)
    wheel(img, 31, 46, 9)
    wheel(img, 48, 46, 9)
    ground_shadow(img, 22, 58, 56)

    return img

def build_single_carrito_empanadas(frame_idx=0):
    W, H = 64, 58
    img = new(W, H)
    draw = ImageDraw.Draw(img)

    # 1. Casera de pollera (frame 0: y=8; frame 1: y=7 -> respira suave 1px)
    chol = get_canonical_char_crop("cholita_32x48.png").copy()
    cy = 8 if frame_idx == 0 else 7
    img.paste(chol, (2, cy), chol)

    # 2. Pushcart chassis
    draw.line([(18, 32), (24, 32)], fill=IRON.hl)
    draw.line([(24, 32), (28, 38)], fill=IRON.base)

    # 3. Glass showcase (100% IDENTICO)
    rect(img, 24, 34, 56, 44, WOOD.base)
    frame(img, 23, 33, 57, 45, OUT)
    hline(img, 24, 56, 35, WOOD.hl)

    rect(img, 24, 16, 56, 33, (215, 240, 245, 180))
    frame(img, 23, 15, 57, 34, ALUMINIUM.shadow)
    frame(img, 24, 16, 56, 33, ALUMINIUM.hl)

    hline(img, 25, 55, 24, ALUMINIUM.hl)
    for ex in (26, 32, 38, 44, 50):
        hline(img, ex, ex + 4, 21, (245, 195, 65, 255))
        hline(img, ex + 1, ex + 3, 20, (255, 220, 95, 255))
        img.putpixel((ex, ex % 2 + 20), (195, 120, 35, 255))
        img.putpixel((ex + 4, 21), (180, 100, 25, 255))

    hline(img, 25, 55, 33, ALUMINIUM.hl)
    for lx in (26, 33, 40, 47):
        hline(img, lx, lx + 5, 30, (235, 175, 55, 255))
        hline(img, lx + 1, lx + 4, 29, (255, 225, 110, 255))
        img.putpixel((lx + 2, 28), (255, 245, 160, 255))
        img.putpixel((lx + 3, 28), (200, 90, 25, 255))

    rect(img, 22, 12, 58, 15, (200, 45, 40, 255))
    frame(img, 21, 11, 59, 16, OUT)
    hline(img, 22, 58, 13, (245, 200, 60, 255))

    wheel(img, 31, 46, 9)
    wheel(img, 49, 46, 9)
    ground_shadow(img, 22, 58, 56)

    return img

def build_single_quiosco_abierto(frame_idx=0):
    w, h = 112, 80
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Toldos abatibles rayados (ESTATICO)
    for x in range(4, w - 4):
        c = WHITE_PAINT.hl if (x // 6) % 2 == 0 else RED.base
        vline(img, x, 4, 18, c)
    frame(img, 3, 3, w - 4, 19, OUT)
    draw.line((8, 20, 18, 32), fill=IRON.hl)
    draw.line((w - 9, 20, w - 19, 32), fill=IRON.hl)

    # 2. Cartel oficial nítido: SALCHIPAPAS (ESTATICO)
    rect(img, 16, 11, w - 17, 21, RED.shadow)
    frame(img, 15, 10, w - 16, 22, OUT)
    frame(img, 16, 11, w - 17, 21, (240, 195, 60, 255))
    text(img, 22, 13, "SALCHIPAPAS", rgb("ffffff"))

    # 3. Cuerpo del tráiler (ESTATICO)
    rect(img, 12, 22, w - 13, h - 8, CREAM.hl)
    frame(img, 11, 21, w - 12, h - 7, OUT)
    rect(img, 12, h - 18, w - 13, h - 12, RED.base)
    hline(img, 12, w - 13, h - 18, RED.hl)
    hline(img, 12, w - 13, h - 12, OUT)

    # 4. Ventana abierta iluminada (ESTATICO)
    rect(img, 16, 28, w - 17, 54, (255, 246, 225, 255))
    frame(img, 15, 27, w - 16, 55, IRON.base)

    # 5. Cocinero canonical (Frame 0: y=28; Frame 1: y=27 -> solo él respira 1px)
    pizzero = get_canonical_char_crop("pizzero_32x48.png")
    chef = pizzero.crop((0, 4, 32, 28))
    cy = 28 if frame_idx == 0 else 27
    img.paste(chef, (46, cy), chef)

    # Manos y pinzas (suben 1px junto al cocinero)
    skin = (209, 150, 106, 255)
    my = 47 if frame_idx == 0 else 46
    img.putpixel((44, my), skin)
    img.putpixel((45, my), skin)
    img.putpixel((65, my), skin)
    img.putpixel((66, my), skin)
    py0 = 48 if frame_idx == 0 else 47
    py1 = 50 if frame_idx == 0 else 49
    draw.line([(43, py0), (38, py1)], fill=ALUMINIUM.hl)

    # 6. Plancha caliente con salchipapas (ESTATICO, con chispa viva en frame 1)
    rect(img, 18, 45, 44, 53, (70, 72, 78, 255))
    frame(img, 17, 44, 45, 54, IRON.base)
    for fy in range(46, 53):
        for fx in range(19, 44):
            if (fx + fy) % 3 == 0:
                img.putpixel((fx, fy), (255, 225, 75, 255))
            elif (fx + fy) % 5 == 0:
                img.putpixel((fx, fy), (205, 50, 35, 255))
            elif (fx + fy) % 7 == 0:
                img.putpixel((fx, fy), (160, 35, 25, 255))
            else:
                img.putpixel((fx, fy), (230, 175, 50, 255))
    if frame_idx == 1:
        img.putpixel((36, 46), (255, 245, 180, 255)) # chispita de fritura

    # 7. Mostrador y botellas (ESTATICO AL 100%)
    rect(img, 16, 53, w - 17, 56, WHITE_PAINT.hl)
    hline(img, 16, w - 17, 53, WHITE_PAINT.shadow)

    bottles = [
        (70, (245, 205, 45, 255)),
        (76, (215, 35, 30, 255)),
        (82, (245, 245, 240, 255)),
        (88, (35, 145, 65, 255)),
    ]
    for bx, bcol in bottles:
        rect(img, bx, 46, bx + 4, 53, bcol)
        frame(img, bx - 1, 45, bx + 5, 53, OUT)
        img.putpixel((bx + 2, 43), bcol)
        img.putpixel((bx + 2, 44), bcol)
        img.putpixel((bx + 1, 44), bcol)

    # 8. Ruedas del tráiler (ESTATICO)
    wheel(img, 28, h - 8, 8)
    wheel(img, w - 28, h - 8, 8)
    ground_shadow(img, 12, w - 12, h - 2)

    return img

def build_single_quiosco_azul(frame_idx=0):
    w, h = 96, 76
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    blue_mid = rgb("2b5b94")
    blue_hl = rgb("457bb8")
    blue_shadow = rgb("122846")

    # 1. Chapa azul (ESTATICO)
    for x in range(6, w - 6):
        c = blue_hl if x % 4 == 0 else (blue_shadow if x % 4 == 2 else blue_mid)
        vline(img, x, 6, h - 6, c)
    frame(img, 5, 5, w - 6, h - 5, OUT)

    # 2. Toldo abatible (ESTATICO)
    for x in range(2, w - 2):
        c = blue_hl if x % 4 == 0 else blue_mid
        vline(img, x, 2, 14, c)
    frame(img, 1, 1, w - 2, 15, OUT)
    draw.line((4, 15, 12, 26), fill=IRON.hl)
    draw.line((w - 5, 15, w - 13, 26), fill=IRON.hl)

    rect(img, 14, 8, w - 15, 16, (220, 45, 35, 255))
    frame(img, 13, 7, w - 14, 17, OUT)
    text(img, 18, 9, "SALCHIPAPAS", rgb("ffffff"))

    # 3. Ventana iluminada (ESTATICO)
    rect(img, 12, 24, w - 13, 50, (255, 245, 220, 255))
    frame(img, 11, 23, w - 12, 51, IRON.base)

    # 4. Cocinero (Frame 0: y=24; Frame 1: y=23 -> solo él respira 1px)
    pizzero = get_canonical_char_crop("pizzero_32x48.png")
    chef = pizzero.crop((0, 4, 32, 28))
    cy = 24 if frame_idx == 0 else 23
    img.paste(chef, (38, cy), chef)

    # 5. Plancha y salsas (ESTATICO)
    rect(img, 14, 42, 36, 50, (65, 68, 72, 255))
    frame(img, 13, 41, 37, 51, IRON.base)
    for fy in range(43, 50):
        for fx in range(15, 36):
            if (fx + fy) % 3 == 0: img.putpixel((fx, fy), (255, 225, 75, 255))
            elif (fx + fy) % 5 == 0: img.putpixel((fx, fy), (205, 50, 35, 255))

    rect(img, 58, 41, 62, 49, (245, 205, 45, 255))
    frame(img, 57, 40, 63, 49, OUT)
    rect(img, 65, 41, 69, 49, (215, 35, 30, 255))
    frame(img, 64, 40, 70, 49, OUT)
    rect(img, 72, 41, 76, 49, (35, 145, 65, 255))
    frame(img, 71, 40, 77, 49, OUT)

    rect(img, 10, 49, w - 11, 52, WOOD.base)
    frame(img, 9, 48, w - 10, 53, OUT)
    ground_shadow(img, 6, w - 6, h - 2)

    return img

def make_two_frame_sheet(builder, w, h):
    f0 = builder(0)
    f1 = builder(1)
    sheet = Image.new("RGBA", (w * 2, h), (0, 0, 0, 0))
    sheet.paste(f0, (0, 0), f0)
    sheet.paste(f1, (w, 0), f1)
    return sheet

def main():
    os.makedirs(DEST, exist_ok=True)

    # 1. Galería lateral
    lat = build_galeria_lateral()
    p_lat = os.path.join(DEST, "galeria_la_republica_lateral.png")
    lat.save(p_lat)
    print(f"Saved {p_lat} ({lat.size})")

    # 2. Props animados en 2 frames
    sheets = [
        ("carrito_helados.png", make_two_frame_sheet(build_single_carrito_helados, 64, 58)),
        ("carrito_empanadas.png", make_two_frame_sheet(build_single_carrito_empanadas, 64, 58)),
        ("carrito_salchipapas.png", make_two_frame_sheet(build_single_carrito_empanadas, 64, 58)),
        ("quiosco_comida_azul.png", make_two_frame_sheet(build_single_quiosco_azul, 96, 76)),
        ("quiosco_comida_abierto.png", make_two_frame_sheet(build_single_quiosco_abierto, 112, 80)),
    ]
    for name, sheet in sheets:
        p = os.path.join(DEST, name)
        sheet.save(p)
        print(f"Saved animated sheet {p} ({sheet.size})")

    # Preview showcase
    preview = Image.new("RGBA", (720, 360), (45, 48, 55, 255))
    preview.paste(lat, (10, 10), lat)
    preview.paste(sheets[3][1].crop((0, 0, 96, 76)), (120, 40), sheets[3][1].crop((0, 0, 96, 76)))
    preview.paste(sheets[3][1].crop((96, 0, 192, 76)), (230, 40), sheets[3][1].crop((96, 0, 192, 76)))
    preview.paste(sheets[4][1].crop((0, 0, 112, 80)), (340, 36), sheets[4][1].crop((0, 0, 112, 80)))
    preview.paste(sheets[4][1].crop((112, 0, 224, 80)), (460, 36), sheets[4][1].crop((112, 0, 224, 80)))
    
    p_prev = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524\preview_lateral_and_animated_vendors.png"
    preview.save(p_prev)
    print(f"Saved preview to {p_prev}")

if __name__ == "__main__":
    main()
