"""Genera el sprite pixel-art profesional para el conducto de ventilación mural
en Pura Pura (Despacho y Galpón), con estilo industrial de los años 80:
marco de hierro fundido, pernos de anclaje, lamas metálicas biseladas,
cavidad oscura con profundidad y textura metálica desgastada.
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROPS_DIR = os.path.join(ROOT, "assets/sprites/props/purapura")

# Paleta industrial de acero y hierro fundido
OUTLINE = (22, 24, 30, 255)
STEEL_HL = (180, 190, 202, 255)
STEEL_BASE = (130, 138, 150, 255)
STEEL_SHADOW = (92, 98, 108, 255)
STEEL_DARK = (60, 65, 74, 255)
VOID_DARK = (16, 18, 22, 255)
VOID_DEEP = (8, 10, 14, 255)
BOLT_HL = (210, 220, 230, 255)
RUST_ACCENT = (112, 72, 54, 255)


def build_vent_wall_sprite():
    W, H = 32, 44
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 1. Sombra de contacto / reborde en muro
    draw.rectangle([1, 1, W - 2, H - 1], fill=OUTLINE)

    # 2. Marco exterior de hierro fundido (30x42)
    draw.rectangle([2, 2, W - 3, H - 2], fill=STEEL_BASE)

    # Bisel de luz superior e izquierdo del marco
    draw.line([(2, 2), (W - 3, 2)], fill=STEEL_HL)
    draw.line([(2, 3), (W - 3, 3)], fill=STEEL_HL)
    draw.line([(2, 2), (2, H - 2)], fill=STEEL_HL)
    draw.line([(3, 3), (3, H - 3)], fill=STEEL_HL)

    # Bisel de sombra inferior y derecho del marco
    draw.line([(2, H - 2), (W - 3, H - 2)], fill=STEEL_DARK)
    draw.line([(W - 3, 2), (W - 3, H - 2)], fill=STEEL_DARK)
    draw.line([(W - 4, 3), (W - 4, H - 3)], fill=STEEL_SHADOW)

    # 3. Cavidad oscura interior (profundidad del conducto)
    draw.rectangle([6, 6, W - 7, H - 7], fill=VOID_DARK)
    # Fondo más profundo
    draw.rectangle([7, 7, W - 8, H - 8], fill=VOID_DEEP)

    # 4. Lamas de ventilación metálicas horizontales (persiana industrial)
    louver_y_starts = [8, 13, 18, 23, 28, 33]
    for ly in louver_y_starts:
        # Sombra proyectada detrás de la lama
        draw.line([(7, ly), (W - 8, ly)], fill=VOID_DEEP)
        # Borde superior iluminado de la chapa
        draw.line([(7, ly + 1), (W - 8, ly + 1)], fill=STEEL_HL)
        # Cara frontal de la lama
        draw.line([(7, ly + 2), (W - 8, ly + 2)], fill=STEEL_BASE)
        # Borde inferior en sombra de la lama
        draw.line([(7, ly + 3), (W - 8, ly + 3)], fill=STEEL_SHADOW)
        draw.line([(7, ly + 4), (W - 8, ly + 4)], fill=OUTLINE)

    # 5. Placas esquineras de anclaje con remaches/pernos de acero
    corners = [
        (3, 3),           # Top-left
        (W - 6, 3),       # Top-right
        (3, H - 6),       # Bottom-left
        (W - 6, H - 6),   # Bottom-right
    ]
    for cx, cy in corners:
        # Placa de anclaje
        draw.rectangle([cx, cy, cx + 2, cy + 2], fill=STEEL_DARK)
        # Perno con brillo
        draw.point((cx + 1, cy + 1), fill=BOLT_HL)
        draw.point((cx + 2, cy + 2), fill=OUTLINE)

    # 6. Pátina y marcas sutiles de grasa/óxido en esquinas inferiores
    draw.point((6, H - 7), fill=RUST_ACCENT)
    draw.point((W - 7, H - 7), fill=RUST_ACCENT)
    draw.point((7, H - 7), fill=STEEL_DARK)
    draw.point((W - 8, H - 7), fill=STEEL_DARK)

    # Placa técnica central diminuta con remache
    draw.rectangle([13, H - 5, 18, H - 4], fill=STEEL_DARK)
    draw.point((14, H - 5), fill=BOLT_HL)
    draw.point((17, H - 5), fill=BOLT_HL)

    return img


def main():
    os.makedirs(PROPS_DIR, exist_ok=True)
    img = build_vent_wall_sprite()
    out_path = os.path.join(PROPS_DIR, "conducto_ventilacion_mural.png")
    img.save(out_path)
    print(f"Saved: {out_path} ({img.size[0]}x{img.size[1]})")

    # Preview x4
    prev = Image.new("RGBA", img.size, (43, 52, 72, 255))
    prev.alpha_composite(img)
    prev = prev.resize((img.width * 4, img.height * 4), Image.NEAREST)
    prev.save(os.path.join(PROPS_DIR, "conducto_ventilacion_mural_preview.png"))
    print("Saved preview x4")


if __name__ == "__main__":
    main()
