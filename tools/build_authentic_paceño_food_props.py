"""Authentic, highly detailed La Paz street food props matching the game's 16-bit art style:
- Uses the canonical NPC anatomy and pixel art for all vendors and cooks.
- Carrito de helados: Full 48px vendor with pink hat, orange apron, real facial features, pushing a detailed 2-wheeled pushcart with insulated cooler and stacks of waffle cones.
- Carrito de empanadas: Full 48px cholita vendor with bowler hat and shawl attending a pushcart with glass display case of baked empanadas and llauchas.
- Quiosco de salchipapas abierto & azul: Canonical chef character with toque blanche, white jacket, realistic eyes/face frying on the plancha with sauce bottles and clean 'SALCHIPAPAS' banner.
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_city_props import (
    new, rect, frame, bevel, outline, rgb, ramp, hline, vline,
    wheel, sign, text, text_size, ground_shadow,
    METAL, IRON, WOOD, WOOD_DARK, STONE, WHITE_PAINT,
    RED, BLUE, GREEN, YELLOW, GLASS, OUT
)

DEST = "assets/sprites/props/city/"
CHAR_DIR = "assets/sprites/characters/"

# Canonical colors
DARK_CONCRETE = ramp("787672", "585652", "3e3c38", "242220")
CREAM = ramp("f6ecd0", "e2d2ae", "b8a682", "807254")
ALUMINIUM = ramp("d8dee4", "b4bcc4", "88929c", "58626c")

def get_canonical_char_crop(name):
    path = os.path.join(CHAR_DIR, name)
    if os.path.exists(path):
        im = Image.open(path).convert("RGBA")
        return im.crop((0, 4 * 48, 32, 5 * 48))
    # Fallback to Samuel
    im = Image.open(os.path.join(CHAR_DIR, "samuel_villca_32x48.png")).convert("RGBA")
    return im.crop((0, 4 * 48, 32, 5 * 48))

# ==============================================================================
# 1. AUTHENTIC ICE CREAM CART (Helados de Canela / Barquillos)
# ==============================================================================
def build_carrito_helados():
    W, H = 64, 58
    img = new(W, H)
    draw = ImageDraw.Draw(img)

    # 1. Heladera (vendedora) canonical 48px character (x=2..34, y=8..56)
    vend = get_canonical_char_crop("vendedora_32x48.png").copy()
    # Recolor hat to pink and dress to orange apron
    for y in range(vend.height):
        for x in range(vend.width):
            p = vend.getpixel((x, y))
            if p[3] == 0: continue
            # Hat
            if y < 7 and (p[0] > 70 and p[1] < 110):
                c = (225, 70, 115, 255) if p[0] > 110 else (175, 45, 85, 255)
                vend.putpixel((x, y), c)
            # Apron
            elif 18 <= y <= 38 and (p[0] > 110 and p[1] > 90 and p[2] < 90):
                c = (235, 115, 30, 255) if p[0] > 140 else (185, 80, 20, 255)
                vend.putpixel((x, y), c)

    # Paste vendor
    img.paste(vend, (2, 8), vend)

    # 2. Pushcart Chassis and Handlebars (Blue steel tubing)
    # Handlebars reaching vendor's hands (x=16..24, y=30..36)
    draw.line([(18, 32), (24, 32)], fill=BLUE.hl)
    draw.line([(24, 32), (28, 38)], fill=BLUE.base)
    draw.line([(18, 32), (18, 44)], fill=BLUE.shadow)

    # 3. Insulated Cooler Tub (Orange body with blue steel trim, x=22..54, y=26..46)
    rect(img, 24, 28, 54, 46, (230, 115, 35, 255))
    frame(img, 23, 27, 55, 47, BLUE.shadow)
    frame(img, 24, 28, 54, 46, BLUE.base)
    # Shading on cooler body
    hline(img, 25, 53, 29, (250, 150, 60, 255))
    hline(img, 25, 53, 45, (170, 75, 20, 255))
    # Wooden top lids with hinges
    rect(img, 23, 25, 55, 27, WOOD.base)
    frame(img, 22, 24, 56, 28, OUT)
    hline(img, 24, 54, 25, WOOD.hl)
    vline(img, 39, 25, 27, IRON.hl) # middle seam/hinge
    # Latch
    put_px = img.putpixel
    put_px((39, 30), IRON.hl)
    put_px((39, 31), IRON.shadow)

    # 4. Wire basket on top packed with stacks of waffle cones (barquillos) (x=26..52, y=8..24)
    # Wire basket frame
    for bx in (26, 32, 38, 44, 50, 52):
        vline(img, bx, 10, 24, IRON.hl)
    for by in (10, 15, 20, 24):
        hline(img, 26, 52, by, IRON.hl)
    # Stacks of golden waffle cones (barquillos) inside the basket
    for cx in (28, 34, 40, 46):
        # 4 tall cone stacks
        for cy in range(9, 24, 3):
            # Cone rim
            hline(img, cx - 1, cx + 3, cy, (255, 225, 85, 255))
            put_px((cx + 1, cy - 1), (255, 240, 140, 255))
            # Cone body
            put_px((cx, cy + 1), (235, 185, 55, 255))
            put_px((cx + 1, cy + 1), (245, 205, 70, 255))
            put_px((cx + 2, cy + 1), (210, 155, 40, 255))
            put_px((cx + 1, cy + 2), (200, 140, 35, 255))

    # 5. Bicycle spoked wheels (x=24..40 and x=40..56, y=36..56)
    wheel(img, 31, 46, 9)
    wheel(img, 48, 46, 9)

    # Ground shadow under cart
    ground_shadow(img, 22, 58, 56)

    return img


# ==============================================================================
# 2. AUTHENTIC EMPANADA AMBULANTE PUSHCART (Llauchas & Empanadas)
# ==============================================================================
def build_carrito_empanadas():
    W, H = 64, 58
    img = new(W, H)
    draw = ImageDraw.Draw(img)

    # 1. Casera de pollera canonical 48px character (x=2..34, y=8..56)
    chol = get_canonical_char_crop("cholita_32x48.png").copy()
    img.paste(chol, (2, 8), chol)

    # 2. Pushcart chassis and frame
    draw.line([(18, 32), (24, 32)], fill=IRON.hl)
    draw.line([(24, 32), (28, 38)], fill=IRON.base)

    # 3. Glass display showcase with tiered shelves (x=22..56, y=14..44)
    # Wooden counter base
    rect(img, 24, 34, 56, 44, WOOD.base)
    frame(img, 23, 33, 57, 45, OUT)
    hline(img, 24, 56, 35, WOOD.hl)

    # Glass cabinet with metal frame
    rect(img, 24, 16, 56, 33, (215, 240, 245, 180)) # glass
    frame(img, 23, 15, 57, 34, ALUMINIUM.shadow)
    frame(img, 24, 16, 56, 33, ALUMINIUM.hl)

    # Shelf 1 (y=23): Baked golden empanadas and tucumanas
    hline(img, 25, 55, 24, ALUMINIUM.hl)
    for ex in (26, 32, 38, 44, 50):
        # Golden crescent empanada with repulgue (crimp)
        hline(img, ex, ex + 4, 21, (245, 195, 65, 255))
        hline(img, ex + 1, ex + 3, 20, (255, 220, 95, 255))
        img.putpixel((ex, ex % 2 + 20), (195, 120, 35, 255)) # browned crust
        img.putpixel((ex + 4, 21), (180, 100, 25, 255))

    # Shelf 2 (y=32): Plump hot llauchas with blistered cheese tops
    hline(img, 25, 55, 33, ALUMINIUM.hl)
    for lx in (26, 33, 40, 47):
        # Oval llaucha
        hline(img, lx, lx + 5, 30, (235, 175, 55, 255))
        hline(img, lx + 1, lx + 4, 29, (255, 225, 110, 255))
        img.putpixel((lx + 2, 28), (255, 245, 160, 255)) # bubbling cheese
        img.putpixel((lx + 3, 28), (200, 90, 25, 255))  # ají amarillo drop

    # Metal roof with aguayo runner
    rect(img, 22, 12, 58, 15, (200, 45, 40, 255))
    frame(img, 21, 11, 59, 16, OUT)
    hline(img, 22, 58, 13, (245, 200, 60, 255))

    # 4. Spoked bicycle wheels (x=24..40 and x=42..58, y=36..56)
    wheel(img, 31, 46, 9)
    wheel(img, 49, 46, 9)

    # Ground shadow
    ground_shadow(img, 22, 58, 56)

    return img


# ==============================================================================
# 3. QUIOSCO MÓVIL DE SALCHIPAPAS ABIERTO (112 x 80)
# ==============================================================================
def build_quiosco_comida_abierto():
    w, h = 112, 80
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Toldos abatibles rayados rojo y blanco (y=4..18)
    for x in range(4, w - 4):
        c = WHITE_PAINT.hl if (x // 6) % 2 == 0 else RED.base
        vline(img, x, 4, 18, c)
    frame(img, 3, 3, w - 4, 19, OUT)
    draw.line((8, 20, 18, 32), fill=IRON.hl)
    draw.line((w - 9, 20, w - 19, 32), fill=IRON.hl)

    # 2. Cartel oficial nítido: SALCHIPAPAS
    rect(img, 16, 11, w - 17, 21, RED.shadow)
    frame(img, 15, 10, w - 16, 22, OUT)
    frame(img, 16, 11, w - 17, 21, (240, 195, 60, 255)) # Marco dorado
    text(img, 22, 13, "SALCHIPAPAS", rgb("ffffff"))

    # 3. Cuerpo del tráiler / quiosco (y=22..h-8)
    rect(img, 12, 22, w - 13, h - 8, CREAM.hl)
    frame(img, 11, 21, w - 12, h - 7, OUT)
    # Franja decorativa roja
    rect(img, 12, h - 18, w - 13, h - 12, RED.base)
    hline(img, 12, w - 13, h - 18, RED.hl)
    hline(img, 12, w - 13, h - 12, OUT)

    # 4. Ventana de atención abierta con luz cálida interior (y=28..54, x=16..w-17)
    rect(img, 16, 28, w - 17, 54, (255, 246, 225, 255))
    frame(img, 15, 27, w - 16, 55, IRON.base)

    # 5. Cocinero canonical (pecho y cabeza de pizzero_32x48.png con gorro de chef y rasgos reales)
    pizzero = get_canonical_char_crop("pizzero_32x48.png")
    # Extraer cabeza y torso superior (y=4..28)
    chef = pizzero.crop((0, 4, 32, 28))
    # Pegar al cocinero en la ventana (x=46, y=28)
    img.paste(chef, (46, 28), chef)

    # Manos del cocinero sosteniendo pinzas sobre la plancha
    skin = (209, 150, 106, 255)
    img.putpixel((44, 47), skin)
    img.putpixel((45, 47), skin)
    img.putpixel((65, 47), skin)
    img.putpixel((66, 47), skin)
    draw.line([(43, 48), (38, 50)], fill=ALUMINIUM.hl) # pinzas metálicas

    # 6. Plancha caliente con salchipapas friéndose (x=18..44, y=44..54)
    rect(img, 18, 45, 44, 53, (70, 72, 78, 255))
    frame(img, 17, 44, 45, 54, IRON.base)
    for fy in range(46, 53):
        for fx in range(19, 44):
            if (fx + fy) % 3 == 0:
                img.putpixel((fx, fy), (255, 225, 75, 255)) # papas fritas doradas
            elif (fx + fy) % 5 == 0:
                img.putpixel((fx, fy), (205, 50, 35, 255))   # rodajas de salchicha
            elif (fx + fy) % 7 == 0:
                img.putpixel((fx, fy), (160, 35, 25, 255))   # doradito de plancha
            else:
                img.putpixel((fx, fy), (230, 175, 50, 255))

    # 7. Botellas dispensadoras de salsas sobre el mostrador (x=68..92, y=42..54)
    # Mostrador blanco
    rect(img, 16, 53, w - 17, 56, WHITE_PAINT.hl)
    hline(img, 16, w - 17, 53, WHITE_PAINT.shadow)

    bottles = [
        (70, (245, 205, 45, 255), "mostaza"),
        (76, (215, 35, 30, 255), "ketchup"),
        (82, (245, 245, 240, 255), "mayonesa"),
        (88, (35, 145, 65, 255), "llajua"),
    ]
    for bx, bcol, _ in bottles:
        # Cuerpo cilíndrico de la botella
        rect(img, bx, 46, bx + 4, 53, bcol)
        frame(img, bx - 1, 45, bx + 5, 53, OUT)
        # Pico vertedor cónico
        img.putpixel((bx + 2, 43), bcol)
        img.putpixel((bx + 2, 44), bcol)
        img.putpixel((bx + 1, 44), bcol)

    # 8. Ruedas del tráiler en la base (x=24 y x=w-32)
    wheel(img, 28, h - 8, 8)
    wheel(img, w - 28, h - 8, 8)

    # Sombra del suelo
    ground_shadow(img, 12, w - 12, h - 2)

    return img


# ==============================================================================
# 4. CASETA DE COMIDA AZUL (96 x 76)
# ==============================================================================
def build_quiosco_comida_azul():
    w, h = 96, 76
    img = new(w, h)
    draw = ImageDraw.Draw(img)

    # 1. Chapa de calamina azul ondulada (y=6..h-6)
    blue_deep = rgb("1b3d68")
    blue_mid = rgb("2b5b94")
    blue_hl = rgb("457bb8")
    blue_shadow = rgb("122846")

    for x in range(6, w - 6):
        c = blue_hl if x % 4 == 0 else (blue_shadow if x % 4 == 2 else blue_mid)
        vline(img, x, 6, h - 6, c)
    frame(img, 5, 5, w - 6, h - 5, OUT)

    # 2. Toldo abatible de chapa levantado hacia arriba
    for x in range(2, w - 2):
        c = blue_hl if x % 4 == 0 else blue_mid
        vline(img, x, 2, 14, c)
    frame(img, 1, 1, w - 2, 15, OUT)
    draw.line((4, 15, 12, 26), fill=IRON.hl)
    draw.line((w - 5, 15, w - 13, 26), fill=IRON.hl)

    # Letrero: SALCHIPAPAS AL PASO
    rect(img, 14, 8, w - 15, 16, (220, 45, 35, 255))
    frame(img, 13, 7, w - 14, 17, OUT)
    text(img, 18, 9, "SALCHIPAPAS", rgb("ffffff"))

    # 3. Ventana abierta iluminada cálida (y=24..50, x=12..w-13)
    rect(img, 12, 24, w - 13, 50, (255, 245, 220, 255))
    frame(img, 11, 23, w - 12, 51, IRON.base)

    # 4. Cocinero canonical dentro
    pizzero = get_canonical_char_crop("pizzero_32x48.png")
    chef = pizzero.crop((0, 4, 32, 28))
    img.paste(chef, (38, 24), chef)

    # 5. Plancha y salsas
    rect(img, 14, 42, 36, 50, (65, 68, 72, 255))
    frame(img, 13, 41, 37, 51, IRON.base)
    for fy in range(43, 50):
        for fx in range(15, 36):
            if (fx + fy) % 3 == 0: img.putpixel((fx, fy), (255, 225, 75, 255))
            elif (fx + fy) % 5 == 0: img.putpixel((fx, fy), (205, 50, 35, 255))

    # Botellas de salsa
    rect(img, 58, 41, 62, 49, (245, 205, 45, 255))
    frame(img, 57, 40, 63, 49, OUT)
    rect(img, 65, 41, 69, 49, (215, 35, 30, 255))
    frame(img, 64, 40, 70, 49, OUT)
    rect(img, 72, 41, 76, 49, (35, 145, 65, 255))
    frame(img, 71, 40, 77, 49, OUT)

    # Mostrador de madera
    rect(img, 10, 49, w - 11, 52, WOOD.base)
    frame(img, 9, 48, w - 10, 53, OUT)

    # Sombra
    ground_shadow(img, 6, w - 6, h - 2)

    return img


def main():
    props = [
        ("carrito_helados.png", build_carrito_helados()),
        ("carrito_salchipapas.png", build_carrito_empanadas()),
        ("carrito_empanadas.png", build_carrito_empanadas()),
        ("quiosco_comida_azul.png", build_quiosco_comida_azul()),
        ("quiosco_comida_abierto.png", build_quiosco_comida_abierto()),
    ]
    for name, img in props:
        p = os.path.join(DEST, name)
        img.save(p)
        print(f"Saved {p} ({img.size})")

    # Showcase
    showcase = Image.new("RGBA", (580, 160), (45, 48, 55, 255))
    showcase.paste(props[0][1], (10, 50), props[0][1])
    showcase.paste(props[2][1], (90, 50), props[2][1])
    showcase.paste(props[3][1], (170, 40), props[3][1])
    showcase.paste(props[4][1], (280, 36), props[4][1])

    # Also paste Señora and Samuel for scale comparison
    sam = Image.open(os.path.join(CHAR_DIR, "samuel_villca_32x48.png")).crop((0, 4*48, 32, 5*48))
    senora = Image.open(os.path.join(CHAR_DIR, "senora_32x48.png")).crop((0, 4*48, 32, 5*48))
    showcase.paste(senora, (410, 60), senora)
    showcase.paste(sam, (450, 60), sam)

    showcase_path = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524\street_food_props_showcase.png"
    showcase.save(showcase_path)
    print(f"Saved showcase to {showcase_path}")

if __name__ == "__main__":
    main()
