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

STEEL_HL = (170, 178, 186, 255)
STEEL_BASE = (136, 144, 152, 255)
STEEL_SHADOW = (106, 112, 120, 255)
STEEL_DARK = (70, 76, 84, 255)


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


def build_puerta_boveda(open_=False):
    W, H = 64, 88
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Marco de acero
    draw.rectangle([1, 1, W - 2, H - 1], outline=STEEL_DARK)
    draw.rectangle([2, 2, W - 3, H - 2], outline=STEEL_BASE)

    cx, cy, R = 32, 44, 25
    if not open_:
        # Disco de la puerta blindada
        draw.ellipse([cx - R, cy - R, cx + R, cy + R], fill=STEEL_BASE, outline=OUT)
        draw.ellipse([cx - R + 3, cy - R + 3, cx + R - 3, cy + R - 3], outline=STEEL_HL)
        # Volante
        for a in (45, 135, 225, 315):
            rad = math.radians(a)
            x1 = cx + int(math.cos(rad) * 11)
            y1 = cy + 4 + int(math.sin(rad) * 11)
            draw.line([(cx, cy + 4), (x1, y1)], fill=(216, 220, 224, 255), width=2)
        draw.ellipse([cx - 3, cy + 1, cx + 3, cy + 7], fill=GOLD_BASE)
        # Dial
        draw.ellipse([cx - 6, cy - 20, cx + 6, cy - 8], fill=(42, 44, 48, 255))
        draw.ellipse([cx - 4, cy - 18, cx + 4, cy - 10], outline=(184, 188, 194, 255))
    else:
        # VANO ABIERTO TRANSPARENTE: El círculo interior es TRANSPARENTE
        # Bisagras pesadas a la derecha
        for hy in (28, 54):
            draw.rectangle([cx + R - 3, hy, cx + R + 4, hy + 8], fill=STEEL_HL, outline=OUT)
        # Hoja abierta abatida a la derecha
        draw.rectangle([cx + R + 2, cy - R + 6, cx + R + 14, cy + R - 6], fill=STEEL_BASE, outline=OUT)
        draw.line([(cx + R + 4, cy - R + 8), (cx + R + 4, cy + R - 8)], fill=STEEL_HL)
        # Marco del vano abierto
        draw.ellipse([cx - R, cy - R, cx + R, cy + R], outline=STEEL_DARK, width=3)
        draw.ellipse([cx - R + 2, cy - R + 2, cx + R - 2, cy + R - 2], outline=STEEL_HL, width=1)

    return img


def save(img, name):
    p = os.path.join(PROPS_DIR, name + ".png")
    img.save(p)
    print(f"Saved: {p} ({img.size[0]}x{img.size[1]})")


def main():
    os.makedirs(PROPS_DIR, exist_ok=True)
    save(build_puerta_interior(False), "puerta_interior")
    save(build_puerta_interior(True), "puerta_interior_abierta")
    save(build_puerta_boveda(False), "puerta_boveda")
    save(build_puerta_boveda(True), "puerta_boveda_abierta")


if __name__ == "__main__":
    main()
