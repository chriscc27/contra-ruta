"""Generador de Sprite Sheet del Duende (16-bit pixel art para Contra-Ruta).

Afinación perfecta: sin huecos transparentes internos, proporciones 100% sólidas
y detalles idénticos a la ilustración de referencia del usuario:
- Gorro verde bosque cónico doblado hacia atrás con banda roja carmesí.
- Orejas largas y puntiagudas horizontales de duende.
- Gran nariz bulbosa verde manzana con brillos.
- Mirada pícara / traviesa con colmillito blanco asomando.
- Túnica vino con cinto de cuero y hebilla dorada.
- Botines marrones de duende con puntas curvadas.
"""

import os
from PIL import Image

W, H = 32, 48
SHEET_W, SHEET_H = W * 4, H * 8

C_TRANSPARENT = (0, 0, 0, 0)
OUTLINE = (18, 14, 20, 255)
OUTLINE_GREEN = (22, 44, 18, 255)

# Piel verde duende
SKIN_HL = (156, 218, 72, 255)
SKIN_LIGHT = (122, 188, 48, 255)
SKIN_MID = (84, 148, 36, 255)
SKIN_SHADOW = (52, 98, 26, 255)
SKIN_DARK = (30, 60, 18, 255)

# Gorro verde bosque
HAT_HL = (88, 126, 78, 255)
HAT_BASE = (54, 86, 50, 255)
HAT_SHADOW = (34, 58, 32, 255)
HAT_DARK = (20, 38, 20, 255)

# Franja roja carmesí del gorro
BAND_HL = (235, 78, 68, 255)
BAND_BASE = (188, 44, 44, 255)
BAND_SHADOW = (124, 26, 30, 255)

# Ojos
EYE_WHITE = (242, 244, 212, 255)
EYE_PUPIL = (18, 22, 16, 255)

# Ropa vino / borgoña
TUNIC_HL = (176, 62, 70, 255)
TUNIC_BASE = (134, 40, 48, 255)
TUNIC_SHADOW = (88, 24, 30, 255)
TUNIC_DARK = (52, 14, 18, 255)

# Cinto y hebilla
BELT_LEATHER = (46, 30, 22, 255)
BUCKLE_GOLD = (235, 190, 54, 255)
BUCKLE_SHADOW = (164, 122, 30, 255)

# Pantalón y Botas
PANTS_BASE = (42, 50, 38, 255)
PANTS_SHADOW = (26, 32, 24, 255)
BOOT_BASE = (64, 46, 36, 255)
BOOT_SHADOW = (38, 26, 20, 255)
BOOT_TIP = (82, 60, 48, 255)


def put(img: Image.Image, x: int, y: int, color):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), color)


def hline(img: Image.Image, x1: int, x2: int, y: int, color):
    for x in range(min(x1, x2), max(x1, x2) + 1):
        put(img, x, y, color)


def vline(img: Image.Image, x: int, y1: int, y2: int, color):
    for y in range(min(y1, y2), max(y1, y2) + 1):
        put(img, x, y, color)


def fill_rect(img: Image.Image, x1: int, y1: int, x2: int, y2: int, color):
    for y in range(min(y1, y2), max(y1, y2) + 1):
        for x in range(min(x1, x2), max(x1, x2) + 1):
            put(img, x, y, color)


def draw_duende_down(frame: Image.Image, step: int, is_idle: bool = False):
    bob = 0
    leg_l = 0
    leg_r = 0
    ear_w = 0

    if not is_idle:
        if step == 0:
            leg_l = -2
            leg_r = 1
            bob = 1
        elif step == 1:
            bob = 0
        elif step == 2:
            leg_l = 1
            leg_r = -2
            bob = 1
        elif step == 3:
            bob = 0
    else:
        bob = 1 if step in (1, 2) else 0
        ear_w = 1 if step == 2 else 0

    by = 16 + bob

    # 1. Gorro verde y cono superior
    # Punta caída hacia la derecha
    put(frame, 22, by - 3, OUTLINE)
    put(frame, 23, by - 2, OUTLINE)
    put(frame, 23, by - 1, OUTLINE)
    put(frame, 22, by - 2, HAT_DARK)
    put(frame, 22, by - 1, HAT_SHADOW)

    hline(frame, 15, 18, by - 3, OUTLINE)
    fill_rect(frame, 13, by - 2, 19, by - 1, HAT_BASE)
    hline(frame, 15, 17, by - 2, HAT_HL)
    hline(frame, 13, 18, by - 1, HAT_HL)
    fill_rect(frame, 12, by, 22, by + 2, HAT_BASE)
    hline(frame, 13, 17, by, HAT_HL)
    hline(frame, 18, 21, by + 1, HAT_SHADOW)

    put(frame, 13, by - 2, OUTLINE)
    put(frame, 12, by - 1, OUTLINE)
    vline(frame, 11, by, by + 2, OUTLINE)
    vline(frame, 23, by, by + 2, OUTLINE)

    # 2. Banda roja del gorro
    fill_rect(frame, 11, by + 3, 23, by + 4, BAND_BASE)
    hline(frame, 13, 18, by + 3, BAND_HL)
    hline(frame, 19, 23, by + 4, BAND_SHADOW)
    put(frame, 10, by + 3, OUTLINE)
    put(frame, 10, by + 4, OUTLINE)
    put(frame, 24, by + 3, OUTLINE)
    put(frame, 24, by + 4, OUTLINE)

    # 3. Orejas puntiagudas (horizontales, sin huecos)
    ey = by + 5 + ear_w
    hline(frame, 5, 9, ey - 1, OUTLINE)
    put(frame, 4, ey, OUTLINE)
    put(frame, 4, ey + 1, OUTLINE)
    hline(frame, 5, 9, ey + 2, OUTLINE)
    fill_rect(frame, 5, ey, 10, ey + 1, SKIN_MID)
    put(frame, 5, ey, SKIN_LIGHT)
    put(frame, 6, ey, SKIN_HL)
    put(frame, 7, ey + 1, SKIN_SHADOW)

    hline(frame, 23, 27, ey - 1, OUTLINE)
    put(frame, 28, ey, OUTLINE)
    put(frame, 28, ey + 1, OUTLINE)
    hline(frame, 23, 27, ey + 2, OUTLINE)
    fill_rect(frame, 22, ey, 27, ey + 1, SKIN_MID)
    put(frame, 27, ey, SKIN_LIGHT)
    put(frame, 26, ey, SKIN_HL)
    put(frame, 25, ey + 1, SKIN_SHADOW)

    # 4. Rostro completo sólido (by+5 a by+12)
    fill_rect(frame, 11, by + 5, 23, by + 12, SKIN_MID)
    hline(frame, 12, 14, by + 5, SKIN_LIGHT)
    hline(frame, 20, 22, by + 5, SKIN_LIGHT)

    # Ojos pícaros
    if is_idle and step == 3:
        hline(frame, 12, 14, by + 6, OUTLINE)
        hline(frame, 19, 21, by + 6, OUTLINE)
    else:
        put(frame, 12, by + 6, EYE_WHITE)
        put(frame, 13, by + 6, EYE_WHITE)
        put(frame, 13, by + 7, EYE_PUPIL)
        put(frame, 12, by + 7, EYE_WHITE)
        put(frame, 14, by + 6, OUTLINE)
        put(frame, 19, by + 6, OUTLINE)
        put(frame, 20, by + 6, EYE_WHITE)
        put(frame, 21, by + 6, EYE_WHITE)
        put(frame, 20, by + 7, EYE_PUPIL)
        put(frame, 21, by + 7, EYE_WHITE)

    # Nariz ancha bulbosa
    fill_rect(frame, 14, by + 7, 19, by + 9, SKIN_LIGHT)
    put(frame, 16, by + 7, SKIN_HL)
    put(frame, 17, by + 7, SKIN_HL)
    put(frame, 15, by + 7, SKIN_LIGHT)
    put(frame, 18, by + 7, SKIN_LIGHT)
    hline(frame, 15, 18, by + 10, SKIN_DARK)
    put(frame, 14, by + 8, OUTLINE_GREEN)
    put(frame, 19, by + 8, OUTLINE_GREEN)

    # Sonrisa traviesa con colmillo asomando
    put(frame, 13, by + 11, OUTLINE)
    hline(frame, 14, 18, by + 12, OUTLINE)
    put(frame, 19, by + 11, OUTLINE)
    put(frame, 15, by + 11, (244, 244, 235, 255))  # colmillito
    put(frame, 18, by + 11, SKIN_HL)

    # Contorno mandíbula y mentón
    vline(frame, 10, by + 5, by + 11, OUTLINE)
    vline(frame, 24, by + 5, by + 11, OUTLINE)
    put(frame, 11, by + 12, OUTLINE)
    put(frame, 23, by + 12, OUTLINE)
    hline(frame, 12, 22, by + 13, OUTLINE)

    # 5. Túnica vino sólida (by+14 a by+19)
    fill_rect(frame, 11, by + 14, 22, by + 19, TUNIC_BASE)
    hline(frame, 13, 19, by + 14, TUNIC_HL)
    vline(frame, 12, by + 15, by + 18, TUNIC_HL)
    vline(frame, 21, by + 15, by + 18, TUNIC_SHADOW)
    vline(frame, 10, by + 14, by + 20, OUTLINE)
    vline(frame, 23, by + 14, by + 20, OUTLINE)

    # Manitas verdes a los costados
    put(frame, 10, by + 17, SKIN_MID)
    put(frame, 10, by + 18, SKIN_LIGHT)
    put(frame, 9, by + 18, OUTLINE)
    put(frame, 23, by + 17, SKIN_MID)
    put(frame, 23, by + 18, SKIN_LIGHT)
    put(frame, 24, by + 18, OUTLINE)

    # Cinto con hebilla dorada
    fill_rect(frame, 11, by + 19, 22, by + 20, BELT_LEATHER)
    fill_rect(frame, 15, by + 19, 18, by + 20, BUCKLE_GOLD)
    put(frame, 16, by + 20, BUCKLE_SHADOW)
    put(frame, 17, by + 20, BUCKLE_SHADOW)

    # 6. Pantalón y Botas
    fill_rect(frame, 12, by + 21, 21, by + 22, PANTS_BASE)
    hline(frame, 11, 22, by + 22, OUTLINE)

    # Bota izquierda
    bl = by + 23 + leg_l
    fill_rect(frame, 11, bl, 15, bl + 2, BOOT_BASE)
    put(frame, 10, bl + 2, BOOT_TIP)
    put(frame, 10, bl + 1, OUTLINE)
    hline(frame, 10, 15, bl + 3, OUTLINE)
    vline(frame, 16, bl, bl + 2, OUTLINE)
    vline(frame, 11, bl, bl + 1, OUTLINE)

    # Bota derecha
    br = by + 23 + leg_r
    fill_rect(frame, 18, br, 22, br + 2, BOOT_BASE)
    put(frame, 23, br + 2, BOOT_TIP)
    put(frame, 23, br + 1, OUTLINE)
    hline(frame, 18, 23, br + 3, OUTLINE)
    vline(frame, 17, br, br + 2, OUTLINE)
    vline(frame, 22, br, br + 1, OUTLINE)


def draw_duende_up(frame: Image.Image, step: int, is_idle: bool = False):
    bob = 0
    leg_l = 0
    leg_r = 0

    if not is_idle:
        if step == 0:
            leg_l = -2
            leg_r = 1
            bob = 1
        elif step == 1:
            bob = 0
        elif step == 2:
            leg_l = 1
            leg_r = -2
            bob = 1
        elif step == 3:
            bob = 0
    else:
        bob = 1 if step in (1, 2) else 0

    by = 16 + bob

    # 1. Gorro y cola colgando
    hline(frame, 15, 18, by - 3, OUTLINE)
    fill_rect(frame, 14, by - 2, 19, by - 1, HAT_BASE)
    hline(frame, 15, 18, by - 2, HAT_HL)
    fill_rect(frame, 12, by, 22, by + 3, HAT_BASE)
    vline(frame, 11, by, by + 3, OUTLINE)
    vline(frame, 23, by, by + 3, OUTLINE)

    # Cola del gorro
    fill_rect(frame, 16, by + 4, 21, by + 9, HAT_SHADOW)
    fill_rect(frame, 18, by + 9, 22, by + 12, HAT_DARK)
    put(frame, 23, by + 12, OUTLINE)
    vline(frame, 15, by + 4, by + 9, OUTLINE)
    vline(frame, 22, by + 4, by + 11, OUTLINE)

    # Banda roja
    fill_rect(frame, 11, by + 3, 15, by + 4, BAND_BASE)
    fill_rect(frame, 19, by + 3, 23, by + 4, BAND_BASE)
    put(frame, 10, by + 3, OUTLINE)
    put(frame, 10, by + 4, OUTLINE)
    put(frame, 24, by + 3, OUTLINE)
    put(frame, 24, by + 4, OUTLINE)

    # 2. Orejas de espaldas
    ey = by + 5
    hline(frame, 5, 9, ey - 1, OUTLINE)
    put(frame, 4, ey, OUTLINE)
    put(frame, 4, ey + 1, OUTLINE)
    hline(frame, 5, 9, ey + 2, OUTLINE)
    fill_rect(frame, 5, ey, 10, ey + 1, SKIN_MID)

    hline(frame, 23, 27, ey - 1, OUTLINE)
    put(frame, 28, ey, OUTLINE)
    put(frame, 28, ey + 1, OUTLINE)
    hline(frame, 23, 27, ey + 2, OUTLINE)
    fill_rect(frame, 22, ey, 27, ey + 1, SKIN_MID)

    # Nuca sólida
    fill_rect(frame, 11, by + 5, 15, by + 7, SKIN_SHADOW)
    fill_rect(frame, 19, by + 5, 23, by + 7, SKIN_SHADOW)
    vline(frame, 10, by + 5, by + 7, OUTLINE)
    vline(frame, 24, by + 5, by + 7, OUTLINE)

    # 3. Túnica de espaldas (sin huecos)
    fill_rect(frame, 11, by + 8, 22, by + 18, TUNIC_BASE)
    vline(frame, 10, by + 8, by + 18, OUTLINE)
    vline(frame, 23, by + 8, by + 18, OUTLINE)

    # Cinto
    fill_rect(frame, 11, by + 19, 22, by + 20, BELT_LEATHER)

    # 4. Pantalón y Botas
    fill_rect(frame, 12, by + 21, 21, by + 22, PANTS_BASE)
    hline(frame, 11, 22, by + 22, OUTLINE)

    bl = by + 23 + leg_l
    fill_rect(frame, 12, bl, 15, bl + 2, BOOT_BASE)
    hline(frame, 12, 15, bl + 3, OUTLINE)
    vline(frame, 11, bl, bl + 2, OUTLINE)
    vline(frame, 16, bl, bl + 2, OUTLINE)

    br = by + 23 + leg_r
    fill_rect(frame, 18, br, 21, br + 2, BOOT_BASE)
    hline(frame, 18, 21, br + 3, OUTLINE)
    vline(frame, 17, br, br + 2, OUTLINE)
    vline(frame, 22, br, br + 2, OUTLINE)


def draw_duende_side(frame: Image.Image, step: int, is_idle: bool = False, is_sprint: bool = False):
    bob = 0
    leg_f = 0
    leg_b = 0
    arm_f = 0
    lean = 0

    if is_sprint:
        lean = -3
        if step == 0:
            leg_f = -4
            leg_b = 3
            bob = 1
            arm_f = 3
        elif step == 1:
            leg_f = -1
            leg_b = 0
            bob = 0
        elif step == 2:
            leg_f = 3
            leg_b = -4
            bob = 1
            arm_f = -3
        elif step == 3:
            leg_f = 0
            leg_b = -1
            bob = 0
    elif not is_idle:
        if step == 0:
            leg_f = -2
            leg_b = 2
            bob = 1
            arm_f = 2
        elif step == 1:
            bob = 0
        elif step == 2:
            leg_f = 2
            leg_b = -2
            bob = 1
            arm_f = -2
        elif step == 3:
            bob = 0
    else:
        bob = 1 if step in (1, 2) else 0

    by = 16 + bob
    bx = 16 + lean

    # 1. Gorro lateral con cono alargado atrás
    tail_x = bx + 6
    tail_y = by + 1 if is_sprint else by + 3
    fill_rect(frame, tail_x, tail_y, tail_x + 5, tail_y + 2, HAT_SHADOW)
    put(frame, tail_x + 6, tail_y + 1, OUTLINE)
    put(frame, tail_x + 6, tail_y + 2, HAT_DARK)
    hline(frame, tail_x, tail_x + 5, tail_y - 1, OUTLINE)
    hline(frame, tail_x, tail_x + 5, tail_y + 3, OUTLINE)

    fill_rect(frame, bx - 3, by - 2, bx + 5, by + 2, HAT_BASE)
    hline(frame, bx - 2, bx + 2, by - 2, HAT_HL)
    hline(frame, bx - 3, bx + 4, by - 3, OUTLINE)
    vline(frame, bx - 4, by - 1, by + 2, OUTLINE)

    # Franja roja
    fill_rect(frame, bx - 4, by + 3, bx + 5, by + 4, BAND_BASE)
    hline(frame, bx - 3, bx + 2, by + 3, BAND_HL)
    put(frame, bx - 5, by + 3, OUTLINE)
    put(frame, bx - 5, by + 4, OUTLINE)
    put(frame, bx + 6, by + 3, OUTLINE)
    put(frame, bx + 6, by + 4, OUTLINE)

    # 2. Oreja puntiaguda hacia atrás
    fill_rect(frame, bx + 3, by + 5, bx + 9, by + 7, SKIN_MID)
    put(frame, bx + 9, by + 5, SKIN_LIGHT)
    put(frame, bx + 10, by + 5, OUTLINE)
    hline(frame, bx + 4, bx + 9, by + 4, OUTLINE)
    hline(frame, bx + 4, bx + 9, by + 8, OUTLINE)

    # 3. Rostro de perfil
    fill_rect(frame, bx - 5, by + 5, bx + 3, by + 12, SKIN_MID)
    vline(frame, bx + 4, by + 8, by + 12, OUTLINE)

    # Ojo lateral
    if is_idle and step == 3:
        hline(frame, bx - 3, bx - 1, by + 6, OUTLINE)
    else:
        put(frame, bx - 4, by + 6, OUTLINE)
        put(frame, bx - 3, by + 6, EYE_WHITE)
        put(frame, bx - 2, by + 6, EYE_WHITE)
        put(frame, bx - 3, by + 7, EYE_PUPIL)
        put(frame, bx - 2, by + 7, EYE_WHITE)

    # Narizota redonda bulbosa
    fill_rect(frame, bx - 8, by + 7, bx - 5, by + 9, SKIN_LIGHT)
    put(frame, bx - 7, by + 7, SKIN_HL)
    put(frame, bx - 8, by + 6, OUTLINE)
    vline(frame, bx - 9, by + 7, by + 9, OUTLINE)
    hline(frame, bx - 8, bx - 5, by + 10, SKIN_DARK)
    put(frame, bx - 8, by + 10, OUTLINE)

    # Sonrisa traviesa con colmillo
    put(frame, bx - 4, by + 11, OUTLINE)
    put(frame, bx - 3, by + 12, OUTLINE)
    put(frame, bx - 2, by + 11, OUTLINE)
    put(frame, bx - 3, by + 11, (244, 244, 235, 255))
    hline(frame, bx - 3, bx + 1, by + 13, OUTLINE)

    # 4. Túnica y Brazos
    fill_rect(frame, bx - 3, by + 14, bx + 3, by + 18, TUNIC_BASE)
    vline(frame, bx - 4, by + 14, by + 18, OUTLINE)
    vline(frame, bx + 4, by + 14, by + 18, OUTLINE)

    # Manito verde
    hx = bx - 4 + arm_f
    hy = by + 16 + abs(arm_f) // 2
    put(frame, hx, hy, SKIN_LIGHT)
    put(frame, hx - 1, hy, OUTLINE)

    # Cinto
    fill_rect(frame, bx - 3, by + 19, bx + 3, by + 20, BELT_LEATHER)
    put(frame, bx - 2, by + 19, BUCKLE_GOLD)
    put(frame, bx - 2, by + 20, BUCKLE_SHADOW)

    # 5. Pantalón y Botines (sólidos)
    fill_rect(frame, bx - 2, by + 21, bx + 2, by + 22, PANTS_BASE)
    hline(frame, bx - 3, bx + 3, by + 22, OUTLINE)

    # Pierna delantera
    fx = bx - 3 + (leg_f * 2 if is_sprint else leg_f)
    fy = by + 23 + leg_f
    fill_rect(frame, fx, fy, fx + 3, fy + 2, BOOT_BASE)
    put(frame, fx - 1, fy + 2, BOOT_TIP)
    put(frame, fx - 1, fy + 1, OUTLINE)
    hline(frame, fx - 1, fx + 3, fy + 3, OUTLINE)
    vline(frame, fx + 4, fy, fy + 2, OUTLINE)

    # Pierna trasera
    rx = bx + 1 - (leg_b * 2 if is_sprint else leg_b)
    ry = by + 23 + leg_b
    fill_rect(frame, rx, ry, rx + 3, ry + 2, BOOT_SHADOW)
    put(frame, rx - 1, ry + 2, BOOT_BASE)
    hline(frame, rx - 1, rx + 3, ry + 3, OUTLINE)


def draw_duende_crouch(frame: Image.Image, step: int):
    by = 24
    ear_w = 1 if step in (1, 2) else 0

    # Gorro aplastado
    fill_rect(frame, 12, by - 2, 22, by + 1, HAT_BASE)
    hline(frame, 13, 18, by - 2, HAT_HL)
    hline(frame, 13, 21, by - 3, OUTLINE)
    fill_rect(frame, 22, by, 25, by + 3, HAT_SHADOW)
    put(frame, 26, by + 3, OUTLINE)

    # Franja roja
    fill_rect(frame, 10, by + 2, 24, by + 3, BAND_BASE)
    hline(frame, 13, 18, by + 2, BAND_HL)
    put(frame, 9, by + 2, OUTLINE)
    put(frame, 25, by + 2, OUTLINE)

    # Orejas
    ey = by + 4 + ear_w
    hline(frame, 5, 9, ey - 1, OUTLINE)
    put(frame, 4, ey, OUTLINE)
    put(frame, 4, ey + 1, OUTLINE)
    hline(frame, 5, 9, ey + 2, OUTLINE)
    fill_rect(frame, 5, ey, 10, ey + 1, SKIN_MID)

    hline(frame, 23, 27, ey - 1, OUTLINE)
    put(frame, 28, ey, OUTLINE)
    put(frame, 28, ey + 1, OUTLINE)
    hline(frame, 23, 27, ey + 2, OUTLINE)
    fill_rect(frame, 22, ey, 27, ey + 1, SKIN_MID)

    # Cara sólida
    fill_rect(frame, 11, by + 4, 23, by + 10, SKIN_MID)
    if step == 3:
        hline(frame, 12, 15, by + 5, OUTLINE)
        hline(frame, 18, 21, by + 5, OUTLINE)
    else:
        fill_rect(frame, 12, by + 4, 15, by + 6, EYE_WHITE)
        put(frame, 13, by + 5, EYE_PUPIL)
        fill_rect(frame, 18, by + 4, 21, by + 6, EYE_WHITE)
        put(frame, 19, by + 5, EYE_PUPIL)

    # Narizota
    fill_rect(frame, 14, by + 6, 19, by + 8, SKIN_LIGHT)
    put(frame, 16, by + 6, SKIN_HL)
    put(frame, 17, by + 6, SKIN_HL)

    # Túnica vino en la base
    fill_rect(frame, 11, by + 11, 23, by + 13, TUNIC_BASE)
    vline(frame, 10, by + 4, by + 13, OUTLINE)
    vline(frame, 24, by + 4, by + 13, OUTLINE)

    # Manitas verdes apoyadas
    fill_rect(frame, 9, by + 11, 12, by + 13, SKIN_LIGHT)
    put(frame, 8, by + 12, OUTLINE)
    fill_rect(frame, 21, by + 11, 24, by + 13, SKIN_LIGHT)
    put(frame, 25, by + 12, OUTLINE)

    # Sombra del suelo
    hline(frame, 8, 25, by + 14, OUTLINE)


def generate_duende_sheet():
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), C_TRANSPARENT)

    # Fila 0: Walk DOWN
    for c in range(4):
        f = Image.new("RGBA", (W, H), C_TRANSPARENT)
        draw_duende_down(f, c, is_idle=False)
        sheet.paste(f, (c * W, 0 * H))

    # Fila 1: Walk UP
    for c in range(4):
        f = Image.new("RGBA", (W, H), C_TRANSPARENT)
        draw_duende_up(f, c, is_idle=False)
        sheet.paste(f, (c * W, 1 * H))

    # Fila 2: Walk SIDE
    for c in range(4):
        f = Image.new("RGBA", (W, H), C_TRANSPARENT)
        draw_duende_side(f, c, is_idle=False, is_sprint=False)
        sheet.paste(f, (c * W, 2 * H))

    # Fila 3: Sprint SIDE
    for c in range(4):
        f = Image.new("RGBA", (W, H), C_TRANSPARENT)
        draw_duende_side(f, c, is_idle=False, is_sprint=True)
        sheet.paste(f, (c * W, 3 * H))

    # Fila 4: Idle DOWN
    for c in range(4):
        f = Image.new("RGBA", (W, H), C_TRANSPARENT)
        draw_duende_down(f, c, is_idle=True)
        sheet.paste(f, (c * W, 4 * H))

    # Fila 5: Idle UP
    for c in range(4):
        f = Image.new("RGBA", (W, H), C_TRANSPARENT)
        draw_duende_up(f, c, is_idle=True)
        sheet.paste(f, (c * W, 5 * H))

    # Fila 6: Idle SIDE
    for c in range(4):
        f = Image.new("RGBA", (W, H), C_TRANSPARENT)
        draw_duende_side(f, c, is_idle=True, is_sprint=False)
        sheet.paste(f, (c * W, 6 * H))

    # Fila 7: Crouch / Under-bed
    for c in range(4):
        f = Image.new("RGBA", (W, H), C_TRANSPARENT)
        draw_duende_crouch(f, c)
        sheet.paste(f, (c * W, 7 * H))

    out_path = "assets/sprites/characters/duende_32x48.png"
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    sheet.save(out_path)

    prev_path = "assets/sprites/characters/duende_32x48_preview.png"
    prev = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    prev.save(prev_path)

    idle_path = "assets/sprites/characters/duende_idle.png"
    idle = sheet.crop((0, 4 * H, W, 5 * H))
    idle.save(idle_path)
    print("Sprites del duende generados con éxito.")


if __name__ == "__main__":
    generate_duende_sheet()
