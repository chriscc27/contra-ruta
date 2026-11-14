"""Generate Unified Masterpiece Galería La República for Contra-Ruta.
320x336 single, cohesive, grand neoclassical building.
Spans Av. Mariscal Santa Cruz / Pérez Velasco (X=672..992) and rises up Calle Sagárnaga (Y=192..-144).
100% uniform architecture:
- Grand 4-tier neoclassical facade (Planta Baja, Piano Nobile con balcones de hierro, 2do Piso, Ático y Mansarda).
- Full-height rusticated Andean granite quoins (sillares almohadillados) on corners (x=0..15 and x=304..319).
- Monumental neoclassical balustrade with stone urns/copones on roofline.
- Prominent embossed gold sign: GALERIA LA REPUBLICA.
- Grand arched central entrance and symmetrical artisan boutiques.
- Cohesive color scheme: Warm cream/ochre plaster, off-white limestone moldings, Andean grey granite, bronze/wrought iron.
"""
from __future__ import annotations
import os
from PIL import Image, ImageDraw

DEST = "assets/sprites/props/city/galeria_la_republica.png"

# Palettes
def rgb(h: str) -> tuple[int, int, int, int]:
    h = h.lstrip('#')
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)

OUTLINE = rgb("121418")
OUTLINE_SOFT = rgb("282c34")

# Cream / Sandstone Plaster
CREAM_HL = rgb("f6f0e2")
CREAM_BASE = rgb("e6dbc8")
CREAM_SHADOW = rgb("cca785")
CREAM_DARK = rgb("b08f70")

# Off-white Limestone Moldings & Cornices
STONE_WHITE_HL = rgb("fbfaf6")
STONE_WHITE_BASE = rgb("e8e3d5")
STONE_WHITE_SHADOW = rgb("baa28d")
STONE_WHITE_DARK = rgb("8c7664")

# Granite Plinth & Quoins
GRANITE_HL = rgb("b8bcc4")
GRANITE_BASE = rgb("8c929c")
GRANITE_SHADOW = rgb("5c626c")
GRANITE_DARK = rgb("383e46")

# Wrought Iron & Metal
IRON_HL = rgb("6a7280")
IRON_BASE = rgb("363b44")
IRON_DARK = rgb("1a1d22")

# Glass / Windows
GLASS_HL = rgb("d4e8f8")
GLASS_MID = rgb("8bb8db")
GLASS_DARK = rgb("467096")
GLASS_DEEP = rgb("20344c")

# Bronze / Gold Sign
GOLD_HL = rgb("ffea9f")
GOLD_BASE = rgb("e2b243")
GOLD_DARK = rgb("9a6d18")
SIGN_BG = rgb("181a1f")


def put_px(img: Image.Image, x: int, y: int, col: tuple[int, int, int, int]):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), col)


def rect(img: Image.Image, x1: int, y1: int, x2: int, y2: int, col: tuple[int, int, int, int]):
    draw = ImageDraw.Draw(img)
    draw.rectangle([x1, y1, x2, y2], fill=col)


def hline(img: Image.Image, x1: int, x2: int, y: int, col: tuple[int, int, int, int]):
    draw = ImageDraw.Draw(img)
    draw.line([(x1, y), (x2, y)], fill=col)


def vline(img: Image.Image, x: int, y1: int, y2: int, col: tuple[int, int, int, int]):
    draw = ImageDraw.Draw(img)
    draw.line([(x, y1), (x, y2)], fill=col)


def frame(img: Image.Image, x1: int, y1: int, x2: int, y2: int, col: tuple[int, int, int, int]):
    draw = ImageDraw.Draw(img)
    draw.rectangle([x1, y1, x2, y2], outline=col)


def draw_window(img: Image.Image, x: int, y: int, w: int, h: int, arched: bool = False, pediment: str = "triangle"):
    # Window opening
    rect(img, x, y, x + w - 1, y + h - 1, GLASS_DEEP)
    # Glass panes
    rect(img, x + 2, y + 2, x + w - 3, y + h - 3, GLASS_DARK)
    rect(img, x + 3, y + 3, x + w // 2 - 2, y + h // 2 - 2, GLASS_MID)
    rect(img, x + w // 2 + 1, y + 3, x + w - 4, y + h // 2 - 2, GLASS_MID)
    # Highlights
    hline(img, x + 4, x + w // 2 - 3, y + 4, GLASS_HL)
    hline(img, x + w // 2 + 2, x + w - 5, y + 4, GLASS_HL)
    vline(img, x + 4, y + 4, y + h // 2 - 3, GLASS_HL)
    
    # Wooden/stone mullions (cross)
    vline(img, x + w // 2 - 1, y + 2, y + h - 3, STONE_WHITE_BASE)
    vline(img, x + w // 2, y + 2, y + h - 3, STONE_WHITE_HL)
    hline(img, x + 2, x + w - 3, y + h // 2 - 1, STONE_WHITE_BASE)
    hline(img, x + 2, x + w - 3, y + h // 2, STONE_WHITE_HL)

    # Frame & architrave
    frame(img, x - 1, y - 1, x + w, y + h, STONE_WHITE_BASE)
    hline(img, x - 1, x + w, y - 1, STONE_WHITE_HL)
    vline(img, x - 1, y - 1, y + h, STONE_WHITE_HL)
    hline(img, x - 1, x + w, y + h, STONE_WHITE_DARK)
    vline(img, x + w, y - 1, y + h, STONE_WHITE_DARK)

    # Stone sill at bottom
    rect(img, x - 3, y + h, x + w + 2, y + h + 2, STONE_WHITE_BASE)
    hline(img, x - 3, x + w + 2, y + h, STONE_WHITE_HL)
    hline(img, x - 3, x + w + 2, y + h + 2, STONE_WHITE_DARK)

    # Pediment on top
    if pediment == "triangle":
        # Triangular pediment
        peak_x = x + w // 2
        for py in range(5):
            hw = py * (w // 2 + 2) // 4
            hline(img, peak_x - hw, peak_x + hw, y - 6 + py, STONE_WHITE_BASE)
        hline(img, peak_x - w // 2 - 2, peak_x + w // 2 + 2, y - 2, STONE_WHITE_DARK)
        hline(img, peak_x - w // 2 - 2, peak_x + w // 2 + 2, y - 3, STONE_WHITE_HL)
        # Pediment border
        draw = ImageDraw.Draw(img)
        draw.line([(peak_x - w // 2 - 2, y - 2), (peak_x, y - 7)], fill=STONE_WHITE_HL)
        draw.line([(peak_x, y - 7), (peak_x + w // 2 + 2, y - 2)], fill=STONE_WHITE_DARK)
    elif pediment == "segmental":
        # Curved/segmental pediment
        peak_x = x + w // 2
        draw = ImageDraw.Draw(img)
        draw.chord([x - 3, y - 8, x + w + 2, y], 180, 360, fill=STONE_WHITE_BASE, outline=STONE_WHITE_HL)
        hline(img, x - 3, x + w + 2, y - 2, STONE_WHITE_DARK)
    elif pediment == "cornice":
        # Straight horizontal cornice hood
        rect(img, x - 3, y - 4, x + w + 2, y - 2, STONE_WHITE_BASE)
        hline(img, x - 4, x + w + 3, y - 4, STONE_WHITE_HL)
        hline(img, x - 3, x + w + 2, y - 2, STONE_WHITE_DARK)


def draw_iron_balcony(img: Image.Image, x: int, y: int, w: int, h: int = 14):
    # Balcony base slab
    rect(img, x, y + h - 3, x + w - 1, y + h - 1, STONE_WHITE_BASE)
    hline(img, x, x + w - 1, y + h - 3, STONE_WHITE_HL)
    hline(img, x, x + w - 1, y + h - 1, STONE_WHITE_DARK)
    # Supporting brackets (ménsulas)
    for bx in (x + 3, x + w - 5):
        rect(img, bx, y + h, bx + 2, y + h + 3, STONE_WHITE_BASE)
        vline(img, bx, y + h, y + h + 3, STONE_WHITE_HL)
        vline(img, bx + 2, y + h, y + h + 3, STONE_WHITE_DARK)
    # Top handrail
    hline(img, x + 1, x + w - 2, y, IRON_HL)
    hline(img, x + 1, x + w - 2, y + 1, IRON_BASE)
    # Bottom rail
    hline(img, x + 1, x + w - 2, y + h - 4, IRON_BASE)
    # Baluster spindles & decorative scrolls
    for sx in range(x + 3, x + w - 2, 4):
        vline(img, sx, y + 1, y + h - 4, IRON_BASE)
        vline(img, sx + 1, y + 2, y + h - 5, IRON_HL)


def draw_quoins(img: Image.Image, x_start: int, y_top: int, y_bottom: int, is_right: bool):
    """Draw rusticated stone quoins (sillares de esquina almohadillados)."""
    block_h = 14
    y = y_top
    idx = 0
    while y < y_bottom:
        h_actual = min(block_h, y_bottom - y)
        w_block = 16 if (idx % 2 == 0) else 11
        if is_right:
            x1 = 320 - w_block
            x2 = 319
        else:
            x1 = x_start
            x2 = x_start + w_block - 1
            
        rect(img, x1, y, x2, y + h_actual - 1, GRANITE_BASE)
        # Beveled edges (almohadillado)
        hline(img, x1, x2, y, GRANITE_HL)
        vline(img, x1, y, y + h_actual - 1, GRANITE_HL if not is_right else GRANITE_BASE)
        hline(img, x1, x2, y + h_actual - 1, GRANITE_DARK)
        vline(img, x2, y, y + h_actual - 1, GRANITE_DARK)
        # Deep mortar joint
        hline(img, x1, x2, y + h_actual - 1, OUTLINE_SOFT)
        
        y += block_h
        idx += 1


def build_unified_galeria():
    W, H = 320, 336
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 1. Base Wall Plaster (full width, full height)
    rect(img, 0, 16, W - 1, H - 1, CREAM_BASE)
    # Subtle plaster weathering & texture
    for y in range(16, H - 1, 2):
        shade = CREAM_HL if (y // 4) % 2 == 0 else CREAM_BASE
        hline(img, 16, W - 17, y, shade)

    # -------------------------------------------------------------
    # 2. ROOF BALUSTRADE & ATTIC CORNICE (y = 0..24)
    # -------------------------------------------------------------
    # Top railing
    rect(img, 0, 2, W - 1, 5, STONE_WHITE_BASE)
    hline(img, 0, W - 1, 2, STONE_WHITE_HL)
    hline(img, 0, W - 1, 5, STONE_WHITE_DARK)
    # Balusters (balaustrada corrida)
    for bx in range(18, W - 18, 6):
        rect(img, bx, 6, bx + 2, 14, STONE_WHITE_BASE)
        vline(img, bx, 6, 14, STONE_WHITE_HL)
        vline(img, bx + 2, 6, 14, STONE_WHITE_DARK)
    # Balustrade bottom plinth
    rect(img, 0, 15, W - 1, 18, STONE_WHITE_BASE)
    hline(img, 0, W - 1, 15, STONE_WHITE_HL)
    hline(img, 0, W - 1, 18, STONE_WHITE_DARK)

    # Corner Finials / Urns (Copones neoclásicos)
    for ux in (8, W - 10):
        # Pedestal
        rect(img, ux - 5, 0, ux + 4, 15, STONE_WHITE_BASE)
        frame(img, ux - 5, 0, ux + 4, 15, STONE_WHITE_HL)
        # Urn
        draw.ellipse([ux - 4, 1, ux + 3, 8], fill=STONE_WHITE_HL, outline=STONE_WHITE_DARK)
        rect(img, ux - 2, 8, ux + 1, 11, STONE_WHITE_BASE)

    # -------------------------------------------------------------
    # 3. ATTIC / 4TH LEVEL (y = 19..85)
    # -------------------------------------------------------------
    # 6 Mansard / Attic Windows (even spacing across 320px)
    # Window centers: x = 32, 80, 128, 192, 240, 288
    attic_xs = [22, 70, 118, 182, 230, 278]
    for wx in attic_xs:
        draw_window(img, wx, 32, 20, 26, arched=True, pediment="segmental")

    # Neoclassical pilasters between attic bays
    for px in (56, 104, 160, 216, 264):
        rect(img, px - 2, 20, px + 2, 80, STONE_WHITE_BASE)
        vline(img, px - 2, 20, 80, STONE_WHITE_HL)
        vline(img, px + 2, 20, 80, STONE_WHITE_DARK)

    # -------------------------------------------------------------
    # 4. MAIN UPPER CORNICE (y = 86..96) - Monumental entablature
    # -------------------------------------------------------------
    rect(img, 0, 86, W - 1, 95, STONE_WHITE_BASE)
    hline(img, 0, W - 1, 86, STONE_WHITE_HL)
    hline(img, 0, W - 1, 87, STONE_WHITE_HL)
    hline(img, 0, W - 1, 94, STONE_WHITE_DARK)
    hline(img, 0, W - 1, 95, OUTLINE_SOFT)
    # Carved modillions / brackets
    for mx in range(8, W - 8, 8):
        rect(img, mx, 88, mx + 3, 93, STONE_WHITE_HL)
        vline(img, mx + 3, 88, 93, STONE_WHITE_DARK)

    # -------------------------------------------------------------
    # 5. 3RD FLOOR / SEGUNDO PISO (y = 97..161)
    # -------------------------------------------------------------
    # 6 Rectangular neoclassical windows with triangular pediments
    floor3_xs = [20, 68, 116, 184, 232, 280]
    for idx, wx in enumerate(floor3_xs):
        ped = "triangle" if idx % 2 == 0 else "cornice"
        draw_window(img, wx, 112, 24, 34, arched=False, pediment=ped)

    # -------------------------------------------------------------
    # 6. INTERMEDIATE CORNICE (y = 162..171)
    # -------------------------------------------------------------
    rect(img, 0, 162, W - 1, 169, STONE_WHITE_BASE)
    hline(img, 0, W - 1, 162, STONE_WHITE_HL)
    hline(img, 0, W - 1, 169, STONE_WHITE_DARK)
    hline(img, 0, W - 1, 170, OUTLINE_SOFT)
    # Dentil band
    for dx in range(6, W - 6, 6):
        rect(img, dx, 164, dx + 2, 167, STONE_WHITE_HL)
        vline(img, dx + 2, 164, 167, STONE_WHITE_DARK)

    # -------------------------------------------------------------
    # 7. 2ND FLOOR / PIANO NOBILE (y = 172..245)
    # -------------------------------------------------------------
    # 6 Grand French windows with wrought iron balconies
    floor2_xs = [20, 68, 116, 184, 232, 280]
    for idx, wx in enumerate(floor2_xs):
        ped = "segmental" if idx % 2 == 0 else "triangle"
        draw_window(img, wx, 186, 24, 40, arched=False, pediment=ped)
        draw_iron_balcony(img, wx - 4, 218, 32, h=13)

    # -------------------------------------------------------------
    # 8. LOWER ENTABLATURE & SIGN FASCIA (y = 246..263)
    # -------------------------------------------------------------
    # Lower stone cornice
    rect(img, 0, 246, W - 1, 250, STONE_WHITE_BASE)
    hline(img, 0, W - 1, 246, STONE_WHITE_HL)
    hline(img, 0, W - 1, 250, STONE_WHITE_DARK)

    # Grand Signboard: GALERIA LA REPUBLICA (centered across facade)
    sign_w = 200
    sign_x = (W - sign_w) // 2
    sign_y = 252
    rect(img, sign_x, sign_y, sign_x + sign_w - 1, sign_y + 14, SIGN_BG)
    frame(img, sign_x, sign_y, sign_x + sign_w - 1, sign_y + 14, GOLD_BASE)
    hline(img, sign_x + 1, sign_x + sign_w - 2, sign_y + 1, GOLD_HL)
    hline(img, sign_x + 1, sign_x + sign_w - 2, sign_y + 13, GOLD_DARK)

    # Letters: GALERIA LA REPUBLICA in pixel font
    text = "G A L E R I A   L A   R E P U B L I C A"
    try:
        from PIL import ImageFont
        font = ImageFont.truetype("assets/fonts/m5x7/m5x7.ttf", 16)
        bb = draw.textbbox((0, 0), text, font=font)
        tx = sign_x + (sign_w - (bb[2] - bb[0])) // 2
        draw.text((tx + 1, sign_y + 1), text, fill=GOLD_DARK, font=font)
        draw.text((tx, sign_y), text, fill=GOLD_HL, font=font)
    except Exception:
        # Fallback manual text
        draw.text((sign_x + 12, sign_y), text, fill=GOLD_HL)

    # -------------------------------------------------------------
    # 9. PLANTA BAJA / GROUND FLOOR (y = 264..335)
    # -------------------------------------------------------------
    # A. Gran Arco Central de Entrada (x = 118..202, w = 85)
    arch_x1, arch_x2 = 118, 201
    rect(img, arch_x1, 266, arch_x2, 326, rgb("16141c"))
    # Classical stone arch surround
    draw.chord([arch_x1 - 2, 260, arch_x2 + 2, 290], 180, 360, fill=STONE_WHITE_BASE, outline=STONE_WHITE_HL)
    rect(img, arch_x1 - 4, 275, arch_x1, 326, STONE_WHITE_BASE)
    rect(img, arch_x2, 275, arch_x2 + 4, 326, STONE_WHITE_BASE)
    # Keystones (dovelas y clave central)
    rect(img, 157, 258, 163, 266, STONE_WHITE_HL)
    hline(img, 157, 163, 266, STONE_WHITE_DARK)
    # Interior depth & bronze gate grille
    for gy in range(278, 326, 8):
        hline(img, arch_x1 + 4, arch_x2 - 4, gy, rgb("2e2a3c"))
    for gx in (138, 158, 178):
        vline(img, gx, 276, 326, IRON_BASE)

    # B. Locales Comerciales Laterales Simétricos (Artesanías, Platería, Libros)
    # Left Storefront (x = 18..110)
    # Right Storefront (x = 210..302)
    for sx1, sx2 in ((18, 110), (210, 302)):
        # Wooden/bronze frame
        rect(img, sx1, 266, sx2, 325, rgb("2c221c"))
        frame(img, sx1, 266, sx2, 325, OUTLINE)
        # Striped canvas awning over each boutique
        for ax in range(sx1, sx2 + 1):
            col = rgb("9e2420") if (ax // 6) % 2 == 0 else CREAM_HL
            vline(img, ax, 266, 273, col)
        hline(img, sx1, sx2, 273, rgb("6c1410"))
        # Boutique display windows
        win_x1, win_x2 = sx1 + 6, sx2 - 6
        rect(img, win_x1, 278, win_x2, 318, rgb("1a1e28"))
        frame(img, win_x1, 278, win_x2, 318, IRON_BASE)
        # Warm interior shop lighting & display wares
        rect(img, win_x1 + 2, 280, win_x2 - 2, 314, rgb("2d3448"))
        # Goods on display (aguayos, books, craft ceramics)
        if sx1 < 100:
            # Aguayo stripes
            for ay in (286, 292, 298, 304):
                hline(img, win_x1 + 4, win_x2 - 4, ay, GOLD_BASE if ay % 4 == 0 else rgb("c84030"))
        else:
            # Silver craft & ceramics
            for ox in range(win_x1 + 8, win_x2 - 8, 14):
                rect(img, ox, 294, ox + 6, 310, GRANITE_HL)
                put_px(img, ox + 3, 292, GOLD_HL)
        # Glass reflection diagonal
        draw.line([(win_x1 + 4, 314), (win_x1 + 24, 280)], fill=GLASS_HL)
        # Wooden lower stall panel
        rect(img, sx1 + 2, 319, sx2 - 2, 325, rgb("3c2d24"))

    # C. Granite Foundation / Zócalo de piedra labrada (y = 326..335)
    rect(img, 0, 326, W - 1, 335, GRANITE_BASE)
    hline(img, 0, W - 1, 326, GRANITE_HL)
    hline(img, 0, W - 1, 331, GRANITE_DARK)
    hline(img, 0, W - 1, 335, OUTLINE)
    # Foundation stone seams
    for fx in range(16, W - 16, 20):
        vline(img, fx, 327, 334, GRANITE_DARK)

    # -------------------------------------------------------------
    # 10. FULL-HEIGHT RUSTICATED QUOINS (x = 0..15 and x = 304..319)
    # -------------------------------------------------------------
    draw_quoins(img, 0, 16, 326, is_right=False)
    draw_quoins(img, 304, 16, 326, is_right=True)

    # -------------------------------------------------------------
    # 11. FINAL CLEAN OUTLINE
    # -------------------------------------------------------------
    # Crisp building edges
    vline(img, 0, 2, H - 1, OUTLINE)
    vline(img, W - 1, 2, H - 1, OUTLINE)
    hline(img, 0, W - 1, 2, OUTLINE)
    hline(img, 0, W - 1, H - 1, OUTLINE)

    return img


if __name__ == "__main__":
    b = build_unified_galeria()
    os.makedirs(os.path.dirname(DEST), exist_ok=True)
    b.save(DEST)
    print(f"Saved {DEST} ({b.size})")

    # Also save a 2x preview to inspect
    art_dir = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524"
    prev_path = os.path.join(art_dir, "galeria_la_republica_unified_preview.png")
    b.resize((b.width * 2, b.height * 2), Image.NEAREST).save(prev_path)
    print(f"Saved preview: {prev_path}")
