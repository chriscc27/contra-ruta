"""Regenera las puertas de Pura Pura con vano 100% transparente al abrirse,
evitando que el personaje quede oculto o desaparezca al cruzarlas.
Puerta interior ejecutiva de doble hoja (64x64) para cubrir exactamente
los 2 tiles del muro divisorio del despacho sin dejar huecos negros laterales.
"""
import os
import math
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROPS_DIR = os.path.join(ROOT, "assets/sprites/props/purapura")

OUT = (34, 26, 30, 255)
WOOD_DARK_HL = (122, 82, 54, 255)
WOOD_DARK_BASE = (92, 60, 38, 255)
WOOD_DARK_SHADOW = (66, 40, 26, 255)
WOOD_DARK_DARK = (42, 24, 16, 255)

LEAF_HL = (180, 128, 88, 255)
LEAF_BASE = (150, 100, 64, 255)
LEAF_SHADOW = (116, 76, 48, 255)
LEAF_DARK = (78, 50, 32, 255)

GOLD_HL = (246, 222, 144, 255)
GOLD_BASE = (222, 186, 92, 255)

STEEL_HL = (188, 196, 206, 255)
STEEL_BASE = (130, 138, 148, 255)
STEEL_SHADOW = (92, 98, 108, 255)
STEEL_DARK = (58, 64, 72, 255)
STEEL_DARKER = (38, 42, 48, 255)
DEEP_VOID = (16, 18, 24, 255)


def build_puerta_interior(open_=False):
    W, H = 64, 64
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Marco exterior macizo de madera noble (64x64)
    # Lintel superior
    draw.rectangle([0, 0, W - 1, 6], fill=WOOD_DARK_BASE)
    draw.line([(0, 0), (W - 1, 0)], fill=WOOD_DARK_HL)
    draw.line([(0, 6), (W - 1, 6)], fill=WOOD_DARK_DARK)
    # Jambas laterales
    draw.rectangle([0, 0, 5, H - 1], fill=WOOD_DARK_BASE)
    draw.line([(0, 0), (0, H - 1)], fill=WOOD_DARK_HL)
    draw.line([(5, 6), (5, H - 1)], fill=WOOD_DARK_SHADOW)
    draw.rectangle([W - 6, 0, W - 1, H - 1], fill=WOOD_DARK_BASE)
    draw.line([(W - 6, 6), (W - 6, H - 1)], fill=WOOD_DARK_HL)
    draw.line([(W - 1, 0), (W - 1, H - 1)], fill=WOOD_DARK_DARK)

    # Contornos de carpintería
    draw.rectangle([0, 0, W - 1, H - 1], outline=OUT)

    if not open_:
        # Doble hoja cerrada de despacho ejecutivo
        # Hoja izquierda: x = 6 a 31
        draw.rectangle([6, 7, 31, H - 1], fill=LEAF_BASE)
        # Molduras hoja izquierda
        for (y0, y1) in [(11, 28), (34, H - 6)]:
            draw.rectangle([10, y0, 27, y1], outline=LEAF_SHADOW)
            draw.line([(10, y0), (27, y0)], fill=LEAF_HL)
            draw.line([(10, y0), (10, y1)], fill=LEAF_HL)
        # Manija dorada izquierda
        draw.rectangle([28, 33, 30, 36], fill=GOLD_BASE)
        draw.point((29, 33), GOLD_HL)

        # Hoja derecha: x = 32 a 57
        draw.rectangle([32, 7, 57, H - 1], fill=LEAF_BASE)
        # Molduras hoja derecha
        for (y0, y1) in [(11, 28), (34, H - 6)]:
            draw.rectangle([36, y0, 53, y1], outline=LEAF_SHADOW)
            draw.line([(36, y0), (53, y0)], fill=LEAF_HL)
            draw.line([(36, y0), (36, y1)], fill=LEAF_HL)
        # Manija dorada derecha
        draw.rectangle([33, 33, 35, 36], fill=GOLD_BASE)
        draw.point((34, 33), GOLD_HL)

        # Junta central entre hojas
        draw.line([(31, 7), (31, H - 1)], fill=LEAF_DARK)
        draw.line([(32, 7), (32, H - 1)], fill=OUT)
        # Contornos de hojas
        draw.rectangle([6, 7, 31, H - 1], outline=OUT)
        draw.rectangle([32, 7, 57, H - 1], outline=OUT)
    else:
        # HOJAS ABIERTAS ABATIDAS A LOS LADOS:
        # El vano central (x=14 a 49) es 100% TRANSPARENTE
        # Hoja izquierda abierta recogida contra jamba izquierda
        draw.rectangle([6, 7, 13, H - 1], fill=LEAF_SHADOW)
        draw.line([(13, 7), (13, H - 1)], fill=LEAF_HL)
        draw.rectangle([6, 7, 13, H - 1], outline=OUT)
        # Picaporte visible
        draw.rectangle([12, 33, 13, 35], fill=GOLD_BASE)

        # Hoja derecha abierta recogida contra jamba derecha
        draw.rectangle([50, 7, 57, H - 1], fill=LEAF_SHADOW)
        draw.line([(50, 7), (50, H - 1)], fill=LEAF_BASE)
        draw.rectangle([50, 7, 57, H - 1], outline=OUT)
        # Picaporte visible
        draw.rectangle([50, 33, 51, 35], fill=GOLD_BASE)

        # Reborde superior e inferior del vano abierto
        draw.line([(14, 7), (49, 7)], fill=WOOD_DARK_DARK)

    return img


def draw_vault_frame(draw, W, H):
    # Marco macizo de acero empotrado en el muro de Pura Pura
    draw.rectangle([1, 1, W - 2, H - 1], fill=STEEL_SHADOW)
    draw.rectangle([1, 1, W - 2, H - 1], outline=OUT)
    draw.line([(2, 2), (W - 3, 2)], fill=STEEL_HL)
    draw.line([(2, 2), (2, H - 2)], fill=STEEL_HL)
    draw.line([(W - 3, 2), (W - 3, H - 2)], fill=STEEL_DARK)
    draw.line([(2, H - 2), (W - 3, H - 2)], fill=STEEL_DARK)

    # Remaches industriales reforzados
    for x in range(6, W - 5, 8):
        for y in (5, H - 6):
            draw.point((x, y), STEEL_HL)
            draw.point((x + 1, y + 1), STEEL_DARKER)
    for y in range(12, H - 10, 10):
        for x in (5, W - 6):
            draw.point((x, y), STEEL_HL)
            draw.point((x + 1, y + 1), STEEL_DARKER)


def build_puerta_boveda(open_=False):
    W, H = 64, 88
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw_vault_frame(draw, W, H)

    cx, cy, R = 30, 44, 23
    if not open_:
        # 1. Anillo exterior y disco blindado cerrado
        draw.ellipse([cx - R, cy - R, cx + R, cy + R], fill=STEEL_DARK, outline=OUT)
        draw.ellipse([cx - R + 2, cy - R + 2, cx + R - 2, cy + R - 2], fill=STEEL_BASE, outline=OUT)
        draw.ellipse([cx - R + 4, cy - R + 4, cx + R - 4, cy + R - 4], fill=STEEL_SHADOW, outline=STEEL_DARKER)
        draw.ellipse([cx - R + 6, cy - R + 6, cx + R - 6, cy + R - 6], fill=STEEL_BASE, outline=OUT)

        # Pernos radiales de bloqueo
        for a in range(0, 360, 30):
            rad = math.radians(a)
            px = cx + int(math.cos(rad) * (R - 4))
            py = cy + int(math.sin(rad) * (R - 4))
            draw.point((px, py), STEEL_HL)

        # Bisagras pesadas a la derecha
        for hy in (24, 56):
            draw.rectangle([cx + R - 3, hy - 1, cx + R + 4, hy + 7], fill=STEEL_SHADOW, outline=OUT)
            draw.line([(cx + R - 2, hy), (cx + R + 3, hy)], fill=STEEL_HL)
            draw.line([(cx + R + 1, hy - 1), (cx + R + 1, hy + 7)], fill=STEEL_HL)

        # Volante de cierre de 4 rayos
        for a in (45, 135, 225, 315):
            rad = math.radians(a)
            x1 = cx + int(math.cos(rad) * 11)
            y1 = cy + 4 + int(math.sin(rad) * 11)
            draw.line([(cx, cy + 4), (x1, y1)], fill=(224, 228, 234, 255), width=2)
            draw.line([(cx, cy + 4), (x1, y1)], fill=OUT)
            draw.line([(cx - 1, cy + 4), (x1 - 1, y1)], fill=(224, 228, 234, 255))
        draw.ellipse([cx - 4, cy + 1, cx + 4, cy + 7], fill=GOLD_BASE, outline=OUT)
        draw.point((cx - 1, cy + 3), GOLD_HL)

        # Dial de combinación numérica
        draw.ellipse([cx - 6, cy - 16, cx + 6, cy - 6], fill=STEEL_DARKER, outline=OUT)
        draw.ellipse([cx - 4, cy - 14, cx + 4, cy - 8], fill=(50, 54, 62, 255), outline=STEEL_HL)
        draw.point((cx, cy - 17), (220, 60, 50, 255))
        draw.point((cx, cy - 11), STEEL_HL)
    else:
        # 1. Collar exterior cilíndrico del vano de la bóveda
        draw.ellipse([cx - R, cy - R, cx + R, cy + R], fill=STEEL_DARK, outline=OUT)
        draw.ellipse([cx - R + 2, cy - R + 2, cx + R - 2, cy + R - 2], fill=STEEL_BASE, outline=OUT)
        draw.ellipse([cx - R + 3, cy - R + 3, cx + R - 3, cy + R - 3], fill=STEEL_SHADOW)
        draw.ellipse([cx - R + 4, cy - R + 4, cx + R - 4, cy + R - 4], fill=DEEP_VOID, outline=OUT)

        # Gradiente de profundidad en el interior de la bóveda
        for y in range(cy - R + 5, cy + R - 4):
            for x in range(cx - R + 5, cx + R - 4):
                dx = x - cx
                dy = y - cy
                if dx * dx + dy * dy < (R - 5) * (R - 5):
                    t = (dy + R) / (2.0 * R)
                    r = int(14 + t * 20)
                    g = int(16 + t * 22)
                    b = int(22 + t * 28)
                    draw.point((x, y), (r, g, b, 255))

        # Alojamientos cilíndricos para los pernos de seguridad
        for a in range(0, 360, 30):
            rad = math.radians(a)
            hx = cx + int(math.cos(rad) * (R - 3))
            hy = cy + int(math.sin(rad) * (R - 3))
            draw.point((hx, hy), DEEP_VOID)
            draw.point((hx, hy + 1), STEEL_DARKER)

        # Umbral de suelo de acero en la base del portal
        draw.line([(cx - 15, cy + R - 3), (cx + 15, cy + R - 3)], fill=STEEL_BASE)
        draw.line([(cx - 15, cy + R - 2), (cx + 15, cy + R - 2)], fill=STEEL_HL)
        draw.line([(cx - 15, cy + R - 1), (cx + 15, cy + R - 1)], fill=OUT)

        # 2. Bisagras dobles articuladas hacia la hoja abierta
        for hy in (22, 58):
            draw.rectangle([cx + R - 3, hy - 1, cx + R + 2, hy + 7], fill=STEEL_SHADOW, outline=OUT)
            draw.line([(cx + R - 2, hy), (cx + R + 1, hy)], fill=STEEL_HL)
            draw.rectangle([cx + R + 1, hy + 1, cx + R + 6, hy + 5], fill=STEEL_BASE, outline=OUT)
            draw.line([(cx + R + 2, hy + 2), (cx + R + 5, hy + 2)], fill=STEEL_HL)

        # 3. HOJA DE LA PUERTA BLINDADA (abierta hacia la derecha, vista en 3/4)
        hx0, hx1 = 52, 62
        hy0, hy1 = 17, 71
        # Silueta en 3/4 de la puerta pesada
        draw.ellipse([hx0, hy0, hx1 + 3, hy1], fill=STEEL_BASE, outline=OUT)
        draw.ellipse([hx0 + 1, hy0 + 1, hx1 + 2, hy1 - 1], outline=STEEL_HL)
        draw.ellipse([hx0 + 3, hy0 + 3, hx1, hy1 - 3], fill=STEEL_SHADOW, outline=STEEL_DARKER)

        # Canto grueso de la puerta que mira hacia el vano
        draw.rectangle([hx0 - 1, hy0 + 6, hx0 + 2, hy1 - 6], fill=STEEL_DARK, outline=OUT)
        draw.line([(hx0, hy0 + 7), (hx0, hy1 - 7)], fill=STEEL_HL)

        # Pernos de cierre cromados proyectados desde el canto hacia el vano
        for by in (25, 35, 44, 53, 63):
            draw.rectangle([hx0 - 4, by - 1, hx0 - 1, by + 1], fill=(228, 234, 242, 255), outline=OUT)
            draw.line([(hx0 - 3, by), (hx0 - 1, by)], fill=(255, 255, 255, 255))
            draw.point((hx0 - 4, by + 1), STEEL_DARKER)

        # Volante y mecanismo en la cara visible de la puerta
        mcy = (hy0 + hy1) // 2
        mcx = hx0 + 4
        draw.ellipse([mcx - 2, mcy - 8, mcx + 3, mcy + 8], fill=STEEL_DARK, outline=OUT)
        draw.line([(mcx, mcy - 7), (mcx, mcy + 7)], fill=STEEL_HL)
        draw.line([(mcx - 2, mcy), (mcx + 3, mcy)], fill=(220, 224, 230, 255))
        draw.ellipse([mcx - 1, mcy - 2, mcx + 2, mcy + 2], fill=GOLD_BASE, outline=OUT)

    # Placa de fabricante dorada en la base
    draw.rectangle([18, H - 9, 40, H - 5], fill=GOLD_BASE, outline=OUT)
    draw.line([(19, H - 8), (39, H - 8)], fill=GOLD_HL)

    return img


def save(img, name):
    p = os.path.join(PROPS_DIR, name + ".png")
    img.save(p)
    preview = img.resize((img.width * 2, img.height * 2), Image.NEAREST)
    prev_p = os.path.join(PROPS_DIR, name + "_preview.png")
    preview.save(prev_p)
    print(f"Saved: {p} ({img.size[0]}x{img.size[1]})")


def main():
    os.makedirs(PROPS_DIR, exist_ok=True)
    save(build_puerta_interior(False), "puerta_interior")
    save(build_puerta_interior(True), "puerta_interior_abierta")
    save(build_puerta_boveda(False), "puerta_boveda")
    save(build_puerta_boveda(True), "puerta_boveda_abierta")


if __name__ == "__main__":
    main()
