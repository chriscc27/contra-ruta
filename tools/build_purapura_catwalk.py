"""Genera el sprite pixel-art profesional para la Pasarela de Extracción de Pura Pura
(SabadoGalpon -> DomingoPorton):
Escalera industrial de acero con franjas amarillas de seguridad, plataforma elevada
con barandillas tubulares y pasamanos, soporte de vigas I-beam, y puerta pesada de
salida exterior con marco de acero y cartel de emergencia 'SALIDA'.
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROPS_DIR = os.path.join(ROOT, "assets/sprites/props/purapura")

# Paleta industrial de acero y seguridad
OUTLINE = (20, 22, 28, 255)
STEEL_WHITE = (225, 232, 240, 255)
STEEL_HL = (175, 185, 198, 255)
STEEL_BASE = (118, 128, 140, 255)
STEEL_SHADOW = (78, 86, 96, 255)
STEEL_DARK = (48, 54, 62, 255)
DEEP_VOID = (14, 16, 20, 255)

# Amarillo de advertencia industrial (seguridad minera/ferroviaria)
WARN_HL = (255, 225, 80, 255)
WARN_BASE = (220, 175, 40, 255)
WARN_SHADOW = (150, 110, 25, 255)

# Verde de salida de emergencia / señalización
GREEN_HL = (140, 255, 180, 255)
GREEN_BASE = (50, 190, 110, 255)
GREEN_DARK = (20, 90, 50, 255)

# Óxido / suciedad de maestranza
RUST = (105, 68, 50, 255)


def build_catwalk_sprite():
    # Ancho 96 px, Alto 72 px
    # Plataforma elevada a Y=42 (30 px sobre el suelo en Y=72)
    # Escaleras a la izquierda (X: 0..40), Plataforma (X: 38..94), Puerta mural a la derecha (X: 68..94)
    W, H = 96, 72
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    floor_y = 68  # Nivel del suelo del galpón
    plat_y = 38   # Nivel del piso de la plataforma elevada

    # --- 1. Sombra arrojada en el piso ---
    draw.polygon([(4, floor_y + 2), (W - 2, floor_y + 2), (W - 2, floor_y + 4), (10, floor_y + 4)], fill=(12, 14, 18, 180))

    # --- 2. Pilar y vigas de soporte estructural (I-Beam) ---
    # Pilar vertical en X=54 (desde plat_y hasta floor_y)
    draw.rectangle([52, plat_y + 5, 58, floor_y], fill=STEEL_DARK)
    draw.line([(52, plat_y + 5), (52, floor_y)], fill=STEEL_SHADOW)
    draw.line([(55, plat_y + 5), (55, floor_y)], fill=STEEL_HL)  # Nervadura I-beam
    draw.line([(58, plat_y + 5), (58, floor_y)], fill=STEEL_DARK)
    # Base del pilar con pernos al piso
    draw.rectangle([50, floor_y - 2, 60, floor_y + 1], fill=STEEL_SHADOW)
    draw.point((51, floor_y - 1), STEEL_HL)
    draw.point((59, floor_y - 1), STEEL_HL)

    # Viga longitudinal bajo la plataforma (I-beam horizontal X: 38 a 92)
    draw.rectangle([38, plat_y + 2, 92, plat_y + 6], fill=STEEL_DARK)
    draw.line([(38, plat_y + 2), (92, plat_y + 2)], fill=STEEL_SHADOW)
    draw.line([(38, plat_y + 6), (92, plat_y + 6)], fill=OUTLINE)

    # --- 3. Escaleras metálicas (X: 4 a 40, sube de floor_y a plat_y) ---
    # 4 peldaños metálicos con franja amarilla de seguridad
    steps = [
        # (x_start, x_end, y_step)
        (6, 16, floor_y - 6),
        (14, 24, floor_y - 14),
        (22, 32, floor_y - 21),
        (30, 40, floor_y - 28),
    ]

    # Zancas laterales (vigas inclinadas que sostienen los escalones)
    draw.line([(4, floor_y), (36, plat_y + 4)], fill=STEEL_DARK, width=3)
    draw.line([(4, floor_y - 1), (36, plat_y + 3)], fill=STEEL_SHADOW, width=1)
    draw.line([(8, floor_y + 2), (40, plat_y + 6)], fill=OUTLINE, width=2)

    for (x0, x1, sy) in steps:
        # Huella de peldaño
        draw.rectangle([x0, sy, x1, sy + 3], fill=STEEL_BASE)
        # Trama antideslizante diamond-plate
        for tx in range(x0 + 1, x1, 2):
            draw.point((tx, sy + 1), STEEL_HL)
        # Borde frontal con franja amarilla de advertencia
        draw.line([(x0, sy + 2), (x1, sy + 2)], fill=WARN_BASE)
        draw.line([(x0, sy + 3), (x1, sy + 3)], fill=WARN_SHADOW)
        # Sombra bajo el peldaño
        draw.line([(x0 + 1, sy + 4), (x1, sy + 4)], fill=DEEP_VOID)

    # Barandilla inclinada de la escalera
    # Postes verticales de escalera
    for px, py_top in [(6, floor_y - 24), (20, floor_y - 32), (36, plat_y - 18)]:
        draw.line([(px, py_top), (px, py_top + 18)], fill=STEEL_BASE, width=2)
        draw.line([(px, py_top), (px, py_top + 18)], fill=STEEL_HL, width=1)
    # Pasamanos superior inclinado
    draw.line([(4, floor_y - 22), (38, plat_y - 18)], fill=WARN_BASE, width=2)
    draw.line([(4, floor_y - 23), (38, plat_y - 19)], fill=WARN_HL, width=1)
    # Riel intermedio de seguridad
    draw.line([(5, floor_y - 12), (38, plat_y - 8)], fill=STEEL_SHADOW, width=1)

    # --- 4. Plataforma elevada (X: 38 a 92, Y: plat_y) ---
    # Piso de rejilla de acero (diamond plate / tramex)
    draw.rectangle([38, plat_y - 1, 92, plat_y + 2], fill=STEEL_BASE)
    for px in range(39, 92, 3):
        draw.line([(px, plat_y - 1), (px + 1, plat_y + 1)], fill=STEEL_HL)
        draw.point((px, plat_y), STEEL_DARK)
    # Rodapié / zócalo protector amarillo en el borde de la plataforma
    draw.rectangle([38, plat_y + 1, 92, plat_y + 3], fill=WARN_BASE)
    draw.line([(38, plat_y + 3), (92, plat_y + 3)], fill=WARN_SHADOW)

    # --- 5. Barandillas de la plataforma (frente) ---
    # Postes verticales en X=44, X=68
    for px in [44, 66]:
        draw.line([(px, plat_y - 18), (px, plat_y + 1)], fill=STEEL_BASE, width=2)
        draw.line([(px, plat_y - 18), (px, plat_y + 1)], fill=STEEL_HL, width=1)
    # Pasamanos superior amarillo
    draw.line([(38, plat_y - 18), (68, plat_y - 18)], fill=WARN_BASE, width=2)
    draw.line([(38, plat_y - 19), (68, plat_y - 19)], fill=WARN_HL, width=1)
    # Riel intermedio
    draw.line([(38, plat_y - 9), (68, plat_y - 9)], fill=STEEL_SHADOW, width=1)

    # --- 6. Marco y Puerta de salida al exterior / portón (X: 68 a 94) ---
    # Marco de hormigón/acero empotrado en el muro este
    door_w = 24
    door_x0 = 70
    door_y0 = plat_y - 32
    door_y1 = plat_y + 1

    # Hueco/vano del muro exterior
    draw.rectangle([door_x0 - 2, door_y0 - 2, door_x0 + door_w + 1, door_y1], fill=OUTLINE)
    draw.rectangle([door_x0 - 1, door_y0 - 1, door_x0 + door_w, door_y1 - 1], fill=STEEL_DARK)

    # Hoja de la puerta de acero reforzada
    draw.rectangle([door_x0 + 1, door_y0 + 1, door_x0 + door_w - 2, door_y1 - 1], fill=STEEL_SHADOW)
    # Molduras de refuerzo en X
    draw.line([(door_x0 + 3, door_y0 + 3), (door_x0 + door_w - 4, door_y1 - 3)], fill=STEEL_DARK)
    draw.line([(door_x0 + door_w - 4, door_y0 + 3), (door_x0 + 3, door_y1 - 3)], fill=STEEL_DARK)
    draw.line([(door_x0 + 3, door_y0 + 3), (door_x0 + door_w - 4, door_y1 - 3)], fill=STEEL_BASE)

    # Barra antipánico horizontal (roja/acero)
    bar_y = plat_y - 14
    draw.line([(door_x0 + 3, bar_y), (door_x0 + door_w - 4, bar_y)], fill=(190, 45, 40, 255), width=2)
    draw.line([(door_x0 + 4, bar_y - 1), (door_x0 + door_w - 5, bar_y - 1)], fill=(240, 90, 80, 255), width=1)

    # Luz de resquicio exterior (amanecer que se cuela por el burlete de la puerta)
    draw.line([(door_x0 + door_w - 2, door_y0 + 4), (door_x0 + door_w - 2, door_y1 - 2)], fill=(240, 220, 180, 140))

    # Cartel luminoso de SALIDA de emergencia sobre el dintel
    sign_y0 = door_y0 - 7
    draw.rectangle([door_x0 + 2, sign_y0, door_x0 + door_w - 4, sign_y0 + 5], fill=GREEN_DARK)
    draw.rectangle([door_x0 + 3, sign_y0 + 1, door_x0 + door_w - 5, sign_y0 + 4], fill=GREEN_BASE)
    # Letras simuladas 'SALIDA' en verde brillante
    for lx in range(door_x0 + 5, door_x0 + door_w - 6, 2):
        draw.point((lx, sign_y0 + 2), GREEN_HL)
        draw.point((lx, sign_y0 + 3), GREEN_HL)

    # Pátina y manchas de óxido en esquinas
    draw.point((53, floor_y - 1), RUST)
    draw.point((69, plat_y + 1), RUST)

    return img


def main():
    os.makedirs(PROPS_DIR, exist_ok=True)
    img = build_catwalk_sprite()
    out_path = os.path.join(PROPS_DIR, "pasarela_extraccion.png")
    img.save(out_path)
    print(f"Saved: {out_path} ({img.size[0]}x{img.size[1]})")

    # Preview x4
    prev = Image.new("RGBA", img.size, (30, 36, 48, 255))
    prev.alpha_composite(img)
    prev = prev.resize((img.width * 4, img.height * 4), Image.NEAREST)
    prev.save(os.path.join(PROPS_DIR, "pasarela_extraccion_preview.png"))
    print("Saved preview x4")


if __name__ == "__main__":
    main()
