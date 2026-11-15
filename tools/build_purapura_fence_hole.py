"""Genera el sprite pixel-art profesional para la olla / corte en la reja de Pura Pura
(reja_corte_escape.png):
Cerca perimetral de malla de alambre galvanizado (malla olímpica) con postes de acero,
alambre de púas arriba, y una 'olla' / corte forzado en el alambre con extremos doblados,
revelando la noche exterior por donde escapa Samuel hacia el portón.
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROPS_DIR = os.path.join(ROOT, "assets/sprites/props/purapura")

# Paleta
OUTLINE = (20, 22, 28, 255)
POST_HL = (165, 175, 188, 255)
POST_BASE = (110, 118, 128, 255)
POST_SHADOW = (70, 76, 85, 255)
POST_DARK = (45, 50, 58, 255)

WIRE_HL = (185, 195, 205, 255)
WIRE_BASE = (130, 138, 148, 255)
WIRE_SHADOW = (85, 92, 102, 255)
WIRE_DARK = (52, 58, 66, 255)

NIGHT_SKY = (16, 22, 36, 255)
NIGHT_GLOW = (32, 44, 68, 255)
DAWN_LIGHT = (68, 92, 128, 255)
CUT_WIRE = (230, 240, 255, 255)


def build_fence_hole_sprite():
    W, H = 64, 64
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    ground_y = 60

    # 1. Postes laterales de acero (X=3 y X=60)
    for px in [2, 59]:
        # Poste vertical de tubo de acero
        draw.rectangle([px, 6, px + 2, ground_y], fill=POST_BASE)
        draw.line([(px, 6), (px, ground_y)], fill=POST_HL)
        draw.line([(px + 2, 6), (px + 2, ground_y)], fill=POST_DARK)
        # Remate superior en ángulo para alambre de púas
        draw.line([(px + 1, 6), (px - 2 if px < 30 else px + 4, 1)], fill=POST_HL, width=2)
        # Base de hormigón en el piso
        draw.rectangle([px - 2, ground_y - 2, px + 4, ground_y + 2], fill=POST_DARK)
        draw.line([(px - 2, ground_y - 2), (px + 4, ground_y - 2)], fill=POST_SHADOW)

    # 2. Alambres tensores horizontales (superior, medio, inferior)
    for ty in [10, 34, ground_y - 2]:
        draw.line([(3, ty), (60, ty)], fill=WIRE_SHADOW, width=1)
        draw.line([(3, ty - 1), (60, ty - 1)], fill=WIRE_HL, width=1)

    # 3. Alambre de púas superior (Y: 1..7)
    draw.line([(1, 3), (62, 3)], fill=WIRE_BASE, width=1)
    for bx in range(8, 58, 8):
        draw.line([(bx - 2, 1), (bx + 2, 5)], fill=WIRE_HL, width=1)
        draw.line([(bx + 2, 1), (bx - 2, 5)], fill=WIRE_HL, width=1)

    # 4. Trama de malla de alambre romboidal (X: 5..58, Y: 10..ground_y-2)
    step = 6
    for x in range(6, 60, step):
        for y in range(12, ground_y - 2, step):
            draw.line([(x, y), (x + 3, y + 3)], fill=WIRE_BASE)
            draw.line([(x + 3, y + 3), (x + 6, y)], fill=WIRE_SHADOW)
            draw.line([(x, y + 3), (x + 3, y)], fill=WIRE_BASE)
            draw.line([(x + 3, y), (x + 6, y + 3)], fill=WIRE_SHADOW)

    # 5. LA 'OLLA' / CORTE EN LA REJA (brecha circular-ovalada X: 18..46, Y: 22..58)
    cx, cy, rx, ry = 32, 40, 14, 17

    # Vano exterior: recortar la malla y dibujar el cielo nocturno y amanecer exterior
    for x in range(cx - rx, cx + rx + 1):
        for y in range(cy - ry, cy + ry + 1):
            dx = (x - cx) / float(rx)
            dy = (y - cy) / float(ry)
            d2 = dx * dx + dy * dy
            if d2 <= 0.85:
                # Exterior puro: noche con resplandor tenue del amanecer en el horizonte
                grad = (y - (cy - ry)) / float(ry * 2)
                r = int(NIGHT_SKY[0] * (1 - grad) + DAWN_LIGHT[0] * grad)
                g = int(NIGHT_SKY[1] * (1 - grad) + DAWN_LIGHT[1] * grad)
                b = int(NIGHT_SKY[2] * (1 - grad) + DAWN_LIGHT[2] * grad)
                img.putpixel((x, y), (r, g, b, 255))
            elif d2 <= 1.0:
                # Borde del corte: alambres cortados y chamuscados
                img.putpixel((x, y), OUTLINE)

    # 6. Alambres cortados y doblados hacia afuera alrededor de la olla
    cut_prongs = [
        (cx - rx + 2, cy - 8, cx - rx - 2, cy - 11),
        (cx - rx + 1, cy, cx - rx - 3, cy),
        (cx - rx + 2, cy + 8, cx - rx - 2, cy + 11),
        (cx + rx - 2, cy - 8, cx + rx + 2, cy - 11),
        (cx + rx - 1, cy, cx + rx + 3, cy),
        (cx + rx - 2, cy + 8, cx + rx + 2, cy + 11),
        (cx - 8, cy - ry + 1, cx - 11, cy - ry - 2),
        (cx, cy - ry + 1, cx, cy - ry - 3),
        (cx + 8, cy - ry + 1, cx + 11, cy - ry - 2),
        (cx - 6, cy + ry - 2, cx - 8, cy + ry + 2),
        (cx + 6, cy + ry - 2, cx + 8, cy + ry + 2),
    ]
    for x0, y0, x1, y1 in cut_prongs:
        draw.line([(x0, y0), (x1, y1)], fill=CUT_WIRE, width=1)
        draw.point((x1, y1), fill=(255, 255, 255, 255))

    # 7. Sombra de la cerca sobre el suelo
    draw.line([(0, ground_y + 1), (63, ground_y + 1)], fill=(10, 12, 16, 200), width=2)

    return img


def main():
    os.makedirs(PROPS_DIR, exist_ok=True)
    img = build_fence_hole_sprite()
    out_path = os.path.join(PROPS_DIR, "reja_corte_escape.png")
    img.save(out_path)
    print(f"Saved: {out_path} ({img.size[0]}x{img.size[1]})")

    # Preview x4
    prev = Image.new("RGBA", img.size, (25, 30, 42, 255))
    prev.alpha_composite(img)
    prev = prev.resize((img.width * 4, img.height * 4), Image.NEAREST)
    prev.save(os.path.join(PROPS_DIR, "reja_corte_escape_preview.png"))
    print("Saved preview x4")


if __name__ == "__main__":
    main()
