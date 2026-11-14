"""Generador de pixel art de alta fidelidad para calaminas y chatarra ruidosa (Pura Pura).
Estilo: Pixel art 2D top-down auténtico. Luz cenital-izquierda. Sombra de contacto orgánica.
"""
import os
import math
import random
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets/sprites/props/purapura")
os.makedirs(OUT_DIR, exist_ok=True)

# Paleta industrial paceña
# Zinc galvanizado envejecido
ZINC_HL = (204, 212, 220, 255)      # Brillo de cresta
ZINC_BASE = (156, 166, 176, 255)    # Chapa galvanizada base
ZINC_MID = (120, 130, 140, 255)     # Pendiente de acanalado
ZINC_DARK = (82, 90, 98, 255)       # Canal oscuro

# Herrumbre y óxido ferroso
RUST_HOT = (196, 84, 42, 255)       # Óxido vivo / naranja herrumbre
RUST_BASE = (154, 68, 34, 255)      # Óxido principal
RUST_MID = (112, 48, 24, 255)       # Sombra de óxido
RUST_DARK = (68, 28, 16, 255)       # Óxido profundo en grietas
RUST_DEEP = (40, 16, 10, 255)       # Agujeros de clavos viejos

# Fierros de construcción y alambre
IRON_HL = (136, 96, 74, 255)
IRON_BASE = (94, 66, 52, 255)
IRON_DARK = (54, 36, 28, 255)
WIRE_GRAY = (110, 116, 124, 255)

# Latas
TIN_HL = (228, 234, 240, 255)
TIN_BASE = (170, 178, 188, 255)
TIN_MID = (132, 140, 150, 255)
TIN_DARK = (92, 100, 110, 255)

CAN_RED = (200, 40, 40, 255)        # Lata Paceña
CAN_RED_DARK = (130, 22, 22, 255)
CAN_GOLD = (218, 164, 48, 255)      # Lata Huari / aceite
CAN_GOLD_DARK = (144, 102, 26, 255)

SHADOW_COL = (12, 16, 24, 90)       # Sombra de contacto en tierra/grava


def create_sheet(w, h, angle_deg, pitch=4, rust_ratio=0.5, seed=42):
    """Crea una plancha de calamina acanalada rotada con roturas orgánicas."""
    rng = random.Random(seed)
    diag = int(math.hypot(w, h)) + 8
    canvas = Image.new("RGBA", (diag, diag), (0, 0, 0, 0))

    cx, cy = diag // 2, diag // 2
    x0, y0 = cx - w // 2, cy - h // 2
    x1, y1 = x0 + w, y0 + h

    for y in range(y0, y1):
        rel_y = y - y0
        phase = (rel_y % pitch) / float(pitch)
        is_crest = phase < 0.4
        is_slope = phase >= 0.4 and phase < 0.7

        for x in range(x0, x1):
            # Esquinas mordidas y roturas en los bordes
            dist_x = min(x - x0, x1 - 1 - x)
            dist_y = min(y - y0, y1 - 1 - y)
            if dist_x == 0 and dist_y < 3 and rng.random() < 0.6:
                continue
            if dist_y == 0 and dist_x < 3 and rng.random() < 0.6:
                continue
            if dist_x <= 1 and rng.random() < 0.2:
                continue

            # Determinación de óxido
            edge_dist = min(dist_x, dist_y)
            rusty = rng.random() < (rust_ratio + (0.35 if edge_dist <= 2 else 0.0))

            if rusty:
                if is_crest:
                    col = RUST_HOT if rng.random() < 0.3 else RUST_BASE
                elif is_slope:
                    col = RUST_MID
                else:
                    col = RUST_DARK
            else:
                if is_crest:
                    col = ZINC_HL if (dist_y > 1 and rng.random() < 0.35) else ZINC_BASE
                elif is_slope:
                    col = ZINC_MID
                else:
                    col = ZINC_DARK

            canvas.putpixel((x, y), col)

    # Agujeros de clavos o remaches oxidados
    for _ in range(rng.randint(2, 4)):
        hx = rng.randint(x0 + 3, x1 - 4)
        hy = rng.randint(y0 + 2, y1 - 3)
        if canvas.getpixel((hx, hy))[3] > 0:
            canvas.putpixel((hx, hy), RUST_DEEP)
            canvas.putpixel((hx + 1, hy), RUST_MID)

    # Rotar con centro exacto
    rot = canvas.rotate(angle_deg, resample=Image.NEAREST, center=(cx, cy))
    return rot


def draw_can(target, x, y, can_type="red"):
    """Dibuja una lata de conserva o cerveza paceña aplastada con volumen."""
    w, h = 6, 4
    for cy in range(h):
        for cx in range(w):
            px, py = x + cx, y + cy
            if not (0 <= px < target.width and 0 <= py < target.height):
                continue
            # Borde / pestaña de la lata
            if cx == 0 or cy == 0:
                target.putpixel((px, py), TIN_HL)
            elif cx == w - 1 or cy == h - 1:
                target.putpixel((px, py), TIN_DARK)
            else:
                if can_type == "red":
                    # Paceña: cuerpo rojo con brillo central blanco
                    if cx == 2 and cy == 1:
                        target.putpixel((px, py), TIN_HL)
                    elif cx <= 3:
                        target.putpixel((px, py), CAN_RED)
                    else:
                        target.putpixel((px, py), CAN_RED_DARK)
                elif can_type == "gold":
                    target.putpixel((px, py), CAN_GOLD if cx <= 3 else CAN_GOLD_DARK)
                else:
                    target.putpixel((px, py), TIN_BASE if cx % 2 == 0 else TIN_MID)


def draw_rebar(target, x0, y0, x1, y1):
    """Dibuja una varilla de construcción doblada."""
    dx, dy = x1 - x0, y1 - y0
    steps = max(abs(dx), abs(dy))
    if steps == 0:
        return
    for s in range(steps + 1):
        t = s / float(steps)
        # Sutil curvatura en la varilla
        bend = int(math.sin(t * math.pi) * 1.5)
        px = int(x0 + dx * t)
        py = int(y0 + dy * t + bend)
        if 0 <= px < target.width and 0 <= py < target.height:
            target.putpixel((px, py), IRON_HL if s % 3 == 0 else IRON_BASE)


def draw_wire(target, points):
    """Dibuja un trozo de alambre de fardo retorcido."""
    for i in range(len(points) - 1):
        x0, y0 = points[i]
        x1, y1 = points[i + 1]
        dx, dy = x1 - x0, y1 - y0
        steps = max(abs(dx), abs(dy))
        if steps == 0:
            continue
        for s in range(steps + 1):
            t = s / float(steps)
            px = int(x0 + dx * t)
            py = int(y0 + dy * t)
            if 0 <= px < target.width and 0 <= py < target.height:
                target.putpixel((px, py), WIRE_GRAY if (px + py) % 2 == 0 else IRON_DARK)


def apply_contact_shadow(foreground):
    """Genera una sombra de contacto suave que calza exactamente con la silueta."""
    w, h = foreground.width, foreground.height
    result = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    # Crear máscara de sombra desplazada (1 px derecha, 2 px abajo)
    for y in range(h):
        for x in range(w):
            alpha = foreground.getpixel((x, y))[3]
            if alpha > 40:
                for dy in [1, 2]:
                    for dx in [0, 1]:
                        sx, sy = x + dx, y + dy
                        if 0 <= sx < w and 0 <= sy < h:
                            if foreground.getpixel((sx, sy))[3] == 0:
                                current_shadow = result.getpixel((sx, sy))
                                if current_shadow[3] == 0:
                                    s_alpha = 95 if dy == 1 else 60
                                    result.putpixel((sx, sy), (12, 16, 24, s_alpha))

    # Superponer el frente
    result.alpha_composite(foreground)
    return result


def build_pile_a():
    """Montículo A (48x30): cúmulo natural con calaminas solapadas, latas y varilla."""
    W, H = 48, 30
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    # Plancha base inclinada a 14°
    s1 = create_sheet(30, 13, 14, pitch=4, rust_ratio=0.55, seed=11)
    fg.alpha_composite(s1, (3, 4))

    # Plancha superior doblada a -18°
    s2 = create_sheet(20, 10, -18, pitch=3, rust_ratio=0.35, seed=22)
    fg.alpha_composite(s2, (18, 5))

    # Varilla de hierro que sobresale
    draw_rebar(fg, 8, 18, 28, 9)

    # Latas aplastadas
    draw_can(fg, 30, 15, can_type="red")     # Paceña
    draw_can(fg, 12, 17, can_type="tin")     # Conserva
    draw_can(fg, 22, 18, can_type="gold")    # Aceite/Huari

    # Alambre de fardo retorcido
    draw_wire(fg, [(36, 12), (39, 9), (42, 11), (40, 14), (37, 13)])

    # Balasto y cascote
    for pt in [(7, 21), (17, 22), (38, 20), (27, 23)]:
        fg.putpixel(pt, RUST_DARK)

    return apply_contact_shadow(fg)


def build_pile_b():
    """Montículo B (40x26): chatarra compacta con chapa doblada y tuerca ferroviaria."""
    W, H = 40, 26
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    s1 = create_sheet(24, 11, -10, pitch=4, rust_ratio=0.6, seed=33)
    fg.alpha_composite(s1, (4, 4))

    s2 = create_sheet(18, 9, 20, pitch=3, rust_ratio=0.3, seed=44)
    fg.alpha_composite(s2, (14, 3))

    # Tuerca pesada
    tx, ty = 8, 12
    draw = ImageDraw.Draw(fg)
    draw.ellipse([tx, ty, tx + 5, ty + 4], fill=IRON_DARK)
    fg.putpixel((tx + 2, ty + 2), (20, 24, 32, 255))
    fg.putpixel((tx + 1, ty + 1), TIN_HL)

    draw_can(fg, 24, 13, can_type="red")
    draw_can(fg, 16, 15, can_type="tin")

    draw_rebar(fg, 12, 17, 32, 11)

    return apply_contact_shadow(fg)


def build_strip_h():
    """Franja horizontal (64x28): calaminas desparramadas orgánicamente."""
    W, H = 64, 28
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    s1 = create_sheet(24, 11, -12, pitch=4, rust_ratio=0.5, seed=51)
    fg.alpha_composite(s1, (3, 5))

    s2 = create_sheet(26, 12, 8, pitch=3, rust_ratio=0.4, seed=52)
    fg.alpha_composite(s2, (20, 4))

    s3 = create_sheet(22, 10, -16, pitch=4, rust_ratio=0.65, seed=53)
    fg.alpha_composite(s3, (38, 6))

    draw_rebar(fg, 14, 16, 48, 11)

    draw_can(fg, 9, 15, can_type="tin")
    draw_can(fg, 28, 15, can_type="red")
    draw_can(fg, 47, 16, can_type="gold")

    draw_wire(fg, [(48, 10), (52, 8), (54, 11), (51, 13)])

    return apply_contact_shadow(fg)


def build_strip_v():
    """Franja vertical (28x64): calaminas en callejón vertical con silueta rota."""
    W, H = 28, 64
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    s1 = create_sheet(18, 12, 22, pitch=3, rust_ratio=0.5, seed=61)
    fg.alpha_composite(s1, (3, 4))

    s2 = create_sheet(19, 13, -18, pitch=4, rust_ratio=0.45, seed=62)
    fg.alpha_composite(s2, (2, 22))

    s3 = create_sheet(18, 11, 16, pitch=3, rust_ratio=0.6, seed=63)
    fg.alpha_composite(s3, (4, 40))

    draw_rebar(fg, 10, 10, 15, 48)

    draw_can(fg, 14, 17, can_type="red")
    draw_can(fg, 7, 34, can_type="gold")
    draw_can(fg, 13, 50, can_type="tin")

    draw_wire(fg, [(6, 12), (9, 9), (12, 12), (10, 15)])

    return apply_contact_shadow(fg)


def save_sprite(img, name):
    path = os.path.join(OUT_DIR, name + ".png")
    img.save(path)
    # Preview x4 sobre fondo nocturno de Pura Pura (#2b3448)
    preview = Image.new("RGBA", img.size, (43, 52, 72, 255))
    preview.alpha_composite(img)
    preview = preview.resize((img.width * 4, img.height * 4), Image.NEAREST)
    prev_path = os.path.join(OUT_DIR, name + "_preview.png")
    preview.save(prev_path)
    print(f"Generado {name}.png ({img.width}x{img.height})")


if __name__ == "__main__":
    save_sprite(build_pile_a(), "chatarra_pile_a")
    save_sprite(build_pile_b(), "chatarra_pile_b")
    save_sprite(build_strip_h(), "chatarra_strip_h")
    save_sprite(build_strip_v(), "chatarra_strip_v")
    print("Todas las sprites de chatarra y calaminas generadas con éxito.")
