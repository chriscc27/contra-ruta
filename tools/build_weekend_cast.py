"""Elenco, vehículo e ítems nuevos del Sábado ("El Golpe en Pura Pura") y del Domingo.

Todo parte de la plantilla de Samuel (32x48, hoja 4x8) y de las librerías compartidas para que
el elenco nuevo camine, respire y se ilumine igual que el existente.

Hojas de personaje (128x384, celdas 32x48, pies en la fila 45):
  NPC   : filas 0-2 caminar (abajo, arriba, lado→derecha) · 3 DETALLE · 4-6 quieto · 7 CHARLA
  Jugador: filas 0-3 caminar (abajo, arriba, lado, lado) · 4-7 quieto (abajo, arriba, lado, lado)

  guardia_privado   Seguridad PRIVADA de Inversiones Valdivia: uniforme carbón, gorra con emblema rojo,
                    parche rojo en la manga, radio al hombro y linterna (sin armas).
                    DETALLE = barre el suelo con la linterna · CHARLA = habla por la radio del hombro.
  samuel_noche      Samuel con ropa de golpe nocturno: gorro de lana, chompa con capucha baja,
                    pantalón cargo oscuro y morral cruzado. Layout de JUGADOR.
  escolta           Escolta de Valdivia: traje negro, lentes oscuros, auricular con cable.
                    DETALLE = se acomoda el auricular · CHARLA = señala.
  policia_patrulla  Policía boliviano de patrulla: verde olivo, chaleco con «POLICÍA», gorra de plato.
                    DETALLE = levanta la mano en alto · CHARLA = habla con calma.
  locutor_radio     Vecino locutor de radio comunitaria: chaleco con bolsillos, audífonos al cuello.
                    DETALLE = revisa el guion · CHARLA = habla al micrófono.

Perro guardián (128x160, celdas 32x32): filas 0-3 igual que perro_32x32 + fila 4 COMIENDO.
Vehículo v2: patrulla_policia (2 frames con luces rojo/azul alternadas) + _izq con letrero legible.
Ítems 16x16 (como libreta.png).

Uso:  python tools/build_weekend_cast.py
"""
from __future__ import annotations

import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from npc_pixel_lib import (  # noqa: E402
    W, H, SHEET_W, SHEET_H, OUTLINE, Ramp, EYE_WHITE, EYE_PUPIL,
    SKIN_DEFAULT, SKIN_WARM, RAMP_HAIR_BLACK, RAMP_HAIR_DARK_BROWN,
    RAMP_OLIVE_UNIFORM, RAMP_BURGUNDY, RAMP_SLATE_DENIM, RAMP_SHOES_DARK, RAMP_SHOES_BROWN,
    RAMP_OCHRE_TRIM, RAMP_REFLECTIVE,
    load_samuel_sheet, get_frame_bob, recolor_from_samuel, enforce_outline,
    put_px, hline, vline, rect, draw_baseball_cap, draw_peaked_police_cap,
)
from unify_all_npcs import iter_cells, save_character, apply_elder_face  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

CHAR_DIR = "assets/sprites/characters"
SIDE = (2, 3, 6, 7)
UP = (1, 5)
CLEAR = (0, 0, 0, 0)

# ----------------------------------------------------------------------------- paleta común
VALDIVIA_RED = Ramp((222, 70, 72, 255), (186, 44, 50, 255), (130, 28, 34, 255), (82, 18, 22, 255))
MOUTH_DARK = (92, 40, 40, 255)
LENS = (255, 240, 176, 255)
LENS_HOT = (255, 252, 228, 255)


def beam(a: int):
    """Luz cálida semitransparente de linterna."""
    return (255, 236, 160, a)


def is_skin_like(c) -> bool:
    r, g, b, a = c
    return a > 20 and r > 130 and g > 70 and r > b + 20


def front_idle(sam: Image.Image, c: int):
    src = sam.crop((c * W, 4 * H, (c + 1) * W, 5 * H))
    return src, get_frame_bob(src)


def skin_bbox(f: Image.Image, x0: int, x1: int, y0: int, y1: int):
    """Caja de los píxeles de piel dentro de la región (para enganchar objetos a la mano)."""
    xs, ys = [], []
    for y in range(max(0, y0), min(H, y1 + 1)):
        for x in range(max(0, x0), min(W, x1 + 1)):
            if is_skin_like(f.getpixel((x, y))):
                xs.append(x)
                ys.append(y)
    if not xs:
        return None
    return min(xs), min(ys), max(xs), max(ys)


def clear_arm(f: Image.Image, x0: int, y0: int, x1: int, y1: int) -> None:
    rect(f, x0, y0, x1, y1, CLEAR)


def mouth(f: Image.Image, bob: int, open_: bool) -> None:
    """Boca de frente (y=14): cerrada = 2 px, abierta = 3 px con labio inferior."""
    y = 14 + bob
    if open_:
        hline(f, 15, 17, y, MOUTH_DARK)
        put_px(f, 16, y + 1, (150, 96, 80, 255))
    else:
        hline(f, 15, 16, y, (130, 80, 66, 255))


def fix_shoes(f: Image.Image, shoes: Ramp) -> None:
    """Las suelas claras de las zapatillas de Samuel caen en el rango de piel al recolorear:
    aquí pasan al cuero del zapato para que el personaje no parezca descalzo."""
    px = f.load()
    for y in range(41, H):
        for x in range(W):
            p = px[x, y]
            if is_skin_like(p):
                px[x, y] = shoes.hl if _lum(p) > 150 else shoes.base


def build_npc(sam, *, skin, hair, torso, pants, shoes, decorate):
    """Hoja NPC; las filas 3 y 7 parten del quieto de frente (como el resto del elenco)."""
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), CLEAR)
    for r, c, src, bob in iter_cells(sam):
        dr = r
        if r in (3, 7):
            src, bob = front_idle(sam, c)
            dr = 4
        f = recolor_from_samuel(src, dr, c, skin_ramp=skin, hair_ramp=hair, torso_ramp=torso,
                                pants_ramp=pants, shoe_ramp=shoes)
        fix_shoes(f, shoes)
        post = decorate(f, r, dr, c, bob)
        enforce_outline(f)
        if post:
            post(f)  # efectos de luz (sin contorno)
        sheet.paste(f, (c * W, r * H))
    return sheet


# ============================================================================= GUARDIA PRIVADO
RAMP_SEC = Ramp((88, 90, 102, 255), (62, 64, 74, 255), (44, 45, 54, 255), (28, 28, 34, 255))
RAMP_SEC_PANTS = Ramp((74, 76, 86, 255), (52, 54, 62, 255), (38, 39, 46, 255), (24, 24, 30, 255))
RAMP_SEC_CAP = Ramp((70, 72, 82, 255), (46, 47, 56, 255), (32, 33, 40, 255), (20, 20, 26, 255))
RADIO_BODY = (30, 31, 38, 255)
RADIO_HL = (84, 86, 98, 255)
TORCH_BODY = (36, 37, 44, 255)
TORCH_HL = (96, 100, 112, 255)
TORCH_HEAD = (150, 154, 166, 255)
BELT = (24, 24, 30, 255)
BUCKLE = (196, 200, 210, 255)
SEG_GRAY = (176, 180, 190, 255)


def _torch_down(f, x, y, lit=True):
    """Linterna colgando de la mano, apuntando al suelo; (x, y) = esquina superior del mango."""
    vline(f, x, y, y + 4, TORCH_HL)
    vline(f, x + 1, y, y + 4, TORCH_BODY)
    hline(f, x - 1, x + 2, y + 5, TORCH_HEAD)
    put_px(f, x + 2, y + 5, TORCH_HL)
    if lit:
        hline(f, x, x + 1, y + 6, LENS)


def _torch_side(f, x, y):
    """Linterna horizontal apuntando hacia adelante (derecha); (x, y) = punto de agarre."""
    hline(f, x, x + 4, y, TORCH_BODY)
    hline(f, x, x + 4, y - 1, TORCH_HL)
    vline(f, x + 5, y - 2, y + 1, TORCH_HEAD)
    vline(f, x + 6, y - 1, y, LENS)


def deco_guardia(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    post = None
    # Cinturón negro con hebilla
    if not side:
        hline(f, 10, 21, 31 + bob, BELT)
        if not up:
            hline(f, 15, 16, 31 + bob, BUCKLE)
    else:
        hline(f, 11, 20, 30 + bob, BELT)
    if not side and not up:
        # Cuello de camisa gris, botones y placa roja de Valdivia en el pecho
        put_px(f, 14, 17 + bob, SEG_GRAY)
        put_px(f, 17, 17 + bob, SEG_GRAY)
        put_px(f, 15, 22 + bob, RAMP_SEC.dark)
        put_px(f, 15, 25 + bob, RAMP_SEC.dark)
        put_px(f, 15, 28 + bob, RAMP_SEC.dark)
        rect(f, 11, 21 + bob, 12, 22 + bob, VALDIVIA_RED.base)
        put_px(f, 11, 21 + bob, VALDIVIA_RED.hl)
        # Parche rojo en la manga izquierda (lado derecho de la pantalla)
        rect(f, 24, 22 + bob, 25, 23 + bob, VALDIVIA_RED.base)
        # Radio enganchada al hombro, con antena corta
        rect(f, 21, 18 + bob, 22, 20 + bob, RADIO_BODY)
        put_px(f, 21, 18 + bob, RADIO_HL)
        put_px(f, 22, 17 + bob, OUTLINE)
    elif up:
        # Banda gris «SEGURIDAD» en la espalda (letras sugeridas)
        hline(f, 11, 20, 22 + bob, SEG_GRAY)
        hline(f, 11, 20, 23 + bob, SEG_GRAY)
        for x in range(12, 20, 2):
            put_px(f, x, 22 + bob, RAMP_SEC.shadow)
        put_px(f, 7, 22 + bob, VALDIVIA_RED.base)
        put_px(f, 7, 23 + bob, VALDIVIA_RED.base)
    else:
        # Lado: parche en la manga visible y radio en el hombro delantero
        rect(f, 14, 21 + bob, 15, 22 + bob, VALDIVIA_RED.base)
        rect(f, 16, 18 + bob, 17, 20 + bob, RADIO_BODY)
        put_px(f, 16, 18 + bob, RADIO_HL)
    apply_elder_face(f, dr, bob, RAMP_HAIR_BLACK, SKIN_DEFAULT, mustache=False, brows=True)
    draw_baseball_cap(f, dr, bob, crown_ramp=RAMP_SEC_CAP, front_ramp=RAMP_SEC_CAP,
                      visor_col=OUTLINE, emblem_col=VALDIVIA_RED.hl)

    if r == 3:
        # DETALLE: barre el suelo con la linterna en la mano derecha (izq · frente · der · frente)
        clear_arm(f, 1, 21 + bob, 9, 34 + bob)
        mode = ("left", "front", "right", "front")[c]
        sleeve_top = (6, 20 + bob)
        if mode == "left":
            hand = (2, 29 + bob)
        elif mode == "right":
            hand = (20, 28 + bob)
        else:
            hand = (12, 25 + bob)
        _thick_arm(f, sleeve_top, hand, RAMP_SEC)
        hx, hy = hand
        rect(f, hx, hy, hx + 2, hy + 2, SKIN_DEFAULT[1])
        put_px(f, hx + 2, hy + 2, SKIN_DEFAULT[3])
        if mode in ("left", "right"):
            _torch_down(f, hx + 1, hy + 3, lit=True)
            lx, ly = hx + 1, hy + 9
            side_sign = -1 if mode == "left" else 1

            def post(img, lx=lx, ly=ly, s=side_sign):
                # Cono de luz que cae al piso hacia el lado del barrido
                for i in range(H - ly):
                    half = 1 + i // 2
                    cx = lx + s * ((i * 3) // 4)
                    for x in range(cx - half, cx + half + 2):
                        y = ly + i
                        if 0 <= x < W and img.getpixel((x, y))[3] == 0:
                            core = abs(x - cx) <= half - 1
                            put_px(img, x, y, beam((150 if core else 80) - i * 8))
        else:
            # Al frente: el cabezal apunta a la cámara (destello)
            rect(f, 14, 24 + bob, 17, 27 + bob, TORCH_HEAD)
            rect(f, 15, 25 + bob, 16, 26 + bob, LENS_HOT)

            def post(img, b=bob):
                for x, y, a in ((15, 22, 110), (16, 22, 110), (12, 25, 90), (19, 25, 90), (12, 26, 90),
                                (19, 26, 90), (15, 29, 110), (16, 29, 110), (13, 23, 60), (18, 23, 60),
                                (13, 28, 60), (18, 28, 60)):
                    p = img.getpixel((x, y + b))
                    put_px(img, x, y + b, beam(a) if p[3] == 0 else _mix(p, (255, 240, 170, 255), a / 255))
        hline(f, 10, 21, 31 + bob, BELT)
        hline(f, 15, 16, 31 + bob, BUCKLE)
        mouth(f, bob, False)
        return post

    if r == 7:
        # CHARLA: aprieta la radio del hombro y habla
        clear_arm(f, 22, 21 + bob, 29, 34 + bob)
        rect(f, 22, 20 + bob, 25, 25 + bob, RAMP_SEC.base)
        vline(f, 25, 20 + bob, 25 + bob, RAMP_SEC.shadow)
        hline(f, 22, 25, 25 + bob, RAMP_SEC.shadow)
        put_px(f, 24, 22 + bob, VALDIVIA_RED.base)
        put_px(f, 25, 22 + bob, VALDIVIA_RED.base)
        rect(f, 20, 18 + bob, 22, 20 + bob, SKIN_DEFAULT[1])
        put_px(f, 22, 20 + bob, SKIN_DEFAULT[3])
        put_px(f, 21, 17 + bob, RADIO_BODY)
        put_px(f, 22, 17 + bob, RADIO_BODY)
        put_px(f, 22, 16 + bob, OUTLINE)
        put_px(f, 21, 17 + bob, (110, 220, 120, 255) if c in (1, 2) else (60, 120, 70, 255))
        mouth(f, bob, c in (1, 2))
        # Linterna en la otra mano
        hb = skin_bbox(f, 2, 10, 27 + bob, 34 + bob)
        if hb:
            _torch_down(f, hb[0] + 1, hb[3] + 1, lit=True)
        return None

    # Linterna en la mano para caminar/quieto
    if dr in (0, 4):
        hb = skin_bbox(f, 2, 10, 27 + bob, 34 + bob)
        if hb:
            _torch_down(f, hb[0] + 1, hb[3] + 1, lit=True)

            def post(img, b=hb):
                put_px(img, b[0] + 1, b[3] + 8, beam(110))
                put_px(img, b[0] + 2, b[3] + 8, beam(110))
            return post
    elif up:
        hb = skin_bbox(f, 21, 30, 27 + bob, 34 + bob)
        if hb:
            _torch_down(f, hb[0] + 1, hb[3] + 1, lit=False)
    elif side:
        hb = skin_bbox(f, 9, 22, 26 + bob, 35 + bob)
        if hb:
            gy = (hb[1] + hb[3]) // 2
            _torch_side(f, hb[2] + 1, gy)

            def post(img, x=hb[2] + 8, y=gy):
                for dx, rows in enumerate(((-1, 0), (-1, 0, 1), (-2, -1, 0, 1), (-2, -1, 0, 1, 2))):
                    for dy in rows:
                        if 0 <= x + dx < W and img.getpixel((x + dx, y + dy))[3] == 0:
                            put_px(img, x + dx, y + dy, beam(120 - dx * 25))
            return post
    return None


def _mix(a, b, t):
    return tuple(int(a[i] * (1 - t) + b[i] * t) for i in range(3)) + (255,)


def _thick_arm(f, a, b, ramp: Ramp) -> None:
    """Manga de 3 px desde el hombro a hasta la mano b (luz arriba, sombra abajo)."""
    (x0, y0), (x1, y1) = a, b
    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(steps + 1):
        x = round(x0 + (x1 - x0) * i / steps)
        y = round(y0 + (y1 - y0) * i / steps)
        rect(f, x, y, x + 2, y + 2, ramp.base)
        put_px(f, x, y, ramp.hl)
        put_px(f, x + 2, y + 2, ramp.shadow)


# ============================================================================= ESCOLTA
RAMP_SUIT_BLACK = Ramp((66, 66, 78, 255), (42, 42, 52, 255), (30, 30, 38, 255), (18, 18, 24, 255))
SHIRT = (236, 238, 242, 255)
SHIRT_S = (184, 188, 198, 255)
TIE_BLACK = (22, 22, 28, 255)
SHADES = (20, 22, 30, 255)
SHADES_HL = (110, 124, 150, 255)
EARPIECE = (198, 204, 214, 255)
WIRE = (150, 158, 172, 255)


def escolta_face(f, dr, bob):
    if dr in UP:
        # Cable del auricular bajando por la nuca
        vline(f, 9, 12 + bob, 16 + bob, WIRE)
        return
    if dr in SIDE:
        hline(f, 18, 22, 9 + bob, SHADES)
        hline(f, 18, 21, 10 + bob, SHADES)
        put_px(f, 20, 9 + bob, SHADES_HL)
        put_px(f, 17, 9 + bob, OUTLINE)
        put_px(f, 13, 11 + bob, EARPIECE)
        put_px(f, 13, 12 + bob, WIRE)
        put_px(f, 13, 13 + bob, WIRE)
        put_px(f, 12, 14 + bob, WIRE)
        put_px(f, 12, 15 + bob, WIRE)
        return
    # Frente: lentes oscuros envolventes con brillo, auricular en la oreja derecha (izq. de pantalla)
    hline(f, 10, 14, 11 + bob, SHADES)
    hline(f, 18, 22, 11 + bob, SHADES)
    hline(f, 11, 13, 12 + bob, SHADES)
    hline(f, 19, 21, 12 + bob, SHADES)
    hline(f, 15, 17, 11 + bob, OUTLINE)
    put_px(f, 11, 11 + bob, SHADES_HL)
    put_px(f, 19, 11 + bob, SHADES_HL)
    put_px(f, 8, 12 + bob, EARPIECE)
    put_px(f, 8, 13 + bob, WIRE)
    put_px(f, 9, 14 + bob, WIRE)
    put_px(f, 9, 15 + bob, WIRE)
    put_px(f, 10, 16 + bob, WIRE)


def deco_escolta(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    if not side and not up:
        # Camisa blanca, solapas marcadas, corbata negra y pin rojo de Valdivia
        vline(f, 14, 17 + bob, 20 + bob, SHIRT)
        vline(f, 17, 17 + bob, 20 + bob, SHIRT_S)
        vline(f, 15, 17 + bob, 21 + bob, TIE_BLACK)
        vline(f, 16, 17 + bob, 25 + bob, TIE_BLACK)
        put_px(f, 15, 17 + bob, SHIRT)
        put_px(f, 13, 20 + bob, RAMP_SUIT_BLACK.hl)
        put_px(f, 18, 20 + bob, RAMP_SUIT_BLACK.hl)
        put_px(f, 12, 21 + bob, RAMP_SUIT_BLACK.hl)
        put_px(f, 19, 21 + bob, RAMP_SUIT_BLACK.hl)
        put_px(f, 19, 22 + bob, VALDIVIA_RED.hl)
    elif side:
        put_px(f, 19, 17 + bob, SHIRT)
        put_px(f, 19, 18 + bob, TIE_BLACK)
        put_px(f, 20, 17 + bob, SHIRT_S)
        put_px(f, 18, 21 + bob, VALDIVIA_RED.hl)
    apply_elder_face(f, dr, bob, RAMP_HAIR_BLACK, SKIN_DEFAULT, mustache=False, brows=True)
    escolta_face(f, dr, bob)
    if r == 3:
        # DETALLE: se lleva dos dedos al auricular (lado izquierdo de pantalla)
        clear_arm(f, 2, 22 + bob, 9, 34 + bob)
        press = c in (1, 2)
        rect(f, 5, 18 + bob, 8, 23 + bob, RAMP_SUIT_BLACK.base)
        vline(f, 5, 18 + bob, 23 + bob, RAMP_SUIT_BLACK.hl)
        rect(f, 6, 14 + bob, 8, 17 + bob, RAMP_SUIT_BLACK.base)
        put_px(f, 6, 14 + bob, SHIRT)
        rect(f, 7, 11 + bob - press, 9, 13 + bob - press, SKIN_DEFAULT[1])
        put_px(f, 9, 13 + bob - press, SKIN_DEFAULT[3])
        put_px(f, 10, 12 + bob, SHADES)
    if r == 7:
        # CHARLA: señala con el brazo extendido hacia la derecha de la pantalla
        clear_arm(f, 22, 22 + bob, 29, 34 + bob)
        dy = (0, -1, 0, 1)[c]
        rect(f, 22, 20 + bob + dy, 28, 22 + bob + dy, RAMP_SUIT_BLACK.base)
        hline(f, 22, 28, 20 + bob + dy, RAMP_SUIT_BLACK.hl)
        put_px(f, 28, 21 + bob + dy, SHIRT)
        rect(f, 29, 20 + bob + dy, 30, 22 + bob + dy, SKIN_DEFAULT[1])
        put_px(f, 31, 20 + bob + dy, SKIN_DEFAULT[1])
        put_px(f, 30, 22 + bob + dy, SKIN_DEFAULT[3])
        mouth(f, bob, c in (1, 2))
    return None


# ============================================================================= POLICÍA DE PATRULLA
RAMP_VEST_POL = Ramp((64, 84, 56, 255), (46, 62, 40, 255), (34, 46, 30, 255), (22, 30, 20, 255))
MUSTACHE_POL = (58, 40, 36, 255)
POL_YELLOW = (236, 204, 74, 255)
POL_YELLOW_S = (176, 148, 46, 255)
GOLD = (232, 196, 92, 255)


def deco_policia(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    px = f.load()
    # Chaleco táctico verde oscuro sobre el uniforme verde olivo
    for y in range(18 + bob, 31 + bob):
        for x in range(W):
            p = px[x, y]
            if p[3] <= 20 or p == OUTLINE or is_skin_like(p):
                continue
            inside = (10 <= x <= 21) if not side else (10 <= x <= 20)
            if side and 12 <= x <= 16 and 21 + bob <= y <= 29 + bob:
                inside = False
            if not inside:
                continue
            if p in (RAMP_OLIVE_UNIFORM.hl,):
                px[x, y] = RAMP_VEST_POL.hl
            elif p in (RAMP_OLIVE_UNIFORM.base,):
                px[x, y] = RAMP_VEST_POL.base
            elif p in (RAMP_OLIVE_UNIFORM.shadow,):
                px[x, y] = RAMP_VEST_POL.shadow
            else:
                px[x, y] = RAMP_VEST_POL.dark
    if not side and not up:
        # Placa dorada, rótulo amarillo y bolsillos del chaleco
        put_px(f, 12, 21 + bob, GOLD)
        put_px(f, 12, 22 + bob, POL_YELLOW_S)
        hline(f, 17, 20, 21 + bob, POL_YELLOW)
        hline(f, 11, 14, 26 + bob, RAMP_VEST_POL.dark)
        hline(f, 17, 20, 26 + bob, RAMP_VEST_POL.dark)
        vline(f, 15, 18 + bob, 30 + bob, RAMP_VEST_POL.dark)
        # Hombreras (charreteras) del uniforme
        put_px(f, 8, 19 + bob, RAMP_OLIVE_UNIFORM.hl)
        put_px(f, 23, 19 + bob, RAMP_OLIVE_UNIFORM.hl)
    elif up:
        # Franja amarilla «POLICÍA» en la espalda
        rect(f, 11, 21 + bob, 20, 23 + bob, POL_YELLOW)
        for x in range(12, 20, 2):
            put_px(f, x, 22 + bob, RAMP_VEST_POL.dark)
        hline(f, 11, 20, 23 + bob, POL_YELLOW_S)
    else:
        rect(f, 17, 21 + bob, 19, 22 + bob, POL_YELLOW)
    # Cinturón negro con radio
    if not side:
        hline(f, 10, 21, 31 + bob, BELT)
        if not up:
            put_px(f, 15, 31 + bob, BUCKLE)
            rect(f, 20, 30 + bob, 21, 32 + bob, RADIO_BODY)
    else:
        hline(f, 11, 20, 30 + bob, BELT)
        rect(f, 10, 29 + bob, 11, 31 + bob, RADIO_BODY)
    apply_elder_face(f, dr, bob, RAMP_HAIR_BLACK, SKIN_DEFAULT, mustache=False, brows=True)
    # Bigote corto y cuidado
    if dr in (0, 4):
        hline(f, 14, 17, 13 + bob, MUSTACHE_POL)
    elif side:
        hline(f, 20, 21, 12 + bob, MUSTACHE_POL)
    draw_peaked_police_cap(f, dr, bob, RAMP_OLIVE_UNIFORM, band_col=RAMP_VEST_POL.dark, badge_col=GOLD)
    if r == 3:
        # DETALLE: levanta la mano en alto con la palma abierta («¡Alto!»), sereno
        clear_arm(f, 22, 22 + bob, 29, 34 + bob)
        lift = (0, 1, 1, 0)[c]
        rect(f, 22, 15 - lift + bob, 25, 23 + bob, RAMP_OLIVE_UNIFORM.base)
        vline(f, 25, 15 - lift + bob, 23 + bob, RAMP_OLIVE_UNIFORM.shadow)
        hline(f, 22, 25, 15 - lift + bob, RAMP_OLIVE_UNIFORM.hl)
        rect(f, 22, 10 - lift + bob, 25, 14 - lift + bob, SKIN_DEFAULT[1])
        vline(f, 25, 11 - lift + bob, 14 - lift + bob, SKIN_DEFAULT[2])
        put_px(f, 26, 12 - lift + bob, SKIN_DEFAULT[2])  # pulgar
        for x in (23, 24):
            put_px(f, x, 10 - lift + bob, SKIN_DEFAULT[2])
        mouth(f, bob, c in (1, 2))
    if r == 7:
        # CHARLA: gesto tranquilo con la palma a la altura del pecho
        clear_arm(f, 2, 22 + bob, 9, 34 + bob)
        gy = (0, 0, 1, 1)[c]
        rect(f, 5, 20 + bob, 8, 25 + bob, RAMP_OLIVE_UNIFORM.base)
        vline(f, 5, 20 + bob, 25 + bob, RAMP_OLIVE_UNIFORM.hl)
        hline(f, 9, 10, 25 + bob + gy, RAMP_OLIVE_UNIFORM.base)
        rect(f, 10, 23 + bob + gy, 12, 26 + bob + gy, SKIN_DEFAULT[1])
        put_px(f, 12, 26 + bob + gy, SKIN_DEFAULT[3])
        mouth(f, bob, c in (1, 3))
    return None


# ============================================================================= LOCUTOR DE RADIO
RAMP_KHAKI_VEST = Ramp((200, 178, 128, 255), (170, 146, 98, 255), (132, 110, 72, 255), (90, 74, 48, 255))
RAMP_SHIRT_WINE = Ramp((150, 74, 82, 255), (118, 52, 62, 255), (86, 36, 44, 255), (54, 22, 28, 255))
PHONES = (46, 48, 58, 255)
PHONES_HL = (128, 132, 146, 255)
PHONES_RED = (204, 58, 56, 255)
MIC = (40, 40, 48, 255)
MIC_GRILLE = (186, 190, 200, 255)
PAPER = (240, 236, 222, 255)
PAPER_S = (196, 190, 172, 255)
GLASSES = (58, 40, 34, 255)


def locutor_sleeves(f, dr, bob):
    """Mangas de camisa vino bajo el chaleco caqui (de frente/espalda las mangas son x<=8 / x>=23)."""
    px = f.load()
    vest = RAMP_KHAKI_VEST
    table = {vest.hl: RAMP_SHIRT_WINE.hl, vest.base: RAMP_SHIRT_WINE.base,
             vest.shadow: RAMP_SHIRT_WINE.shadow, vest.dark: RAMP_SHIRT_WINE.dark}
    for y in range(16, 34):
        for x in range(W):
            p = px[x, y]
            if p not in table:
                continue
            if dr in SIDE:
                arm = 12 <= x <= 16 and 21 + bob <= y <= 30 + bob
            else:
                arm = x <= 8 or x >= 23
            if arm:
                px[x, y] = table[p]


def deco_locutor(f, r, dr, c, bob):
    side = dr in SIDE
    up = dr in UP
    locutor_sleeves(f, dr, bob)
    if not side and not up:
        # Cuello de camisa, botones y bolsillos del chaleco
        put_px(f, 14, 17 + bob, RAMP_SHIRT_WINE.hl)
        put_px(f, 17, 17 + bob, RAMP_SHIRT_WINE.hl)
        vline(f, 15, 18 + bob, 30 + bob, RAMP_SHIRT_WINE.base)
        vline(f, 16, 18 + bob, 30 + bob, RAMP_SHIRT_WINE.shadow)
        for bx in (11, 18):
            rect(f, bx, 25 + bob, bx + 2, 27 + bob, RAMP_KHAKI_VEST.shadow)
            hline(f, bx, bx + 2, 25 + bob, RAMP_KHAKI_VEST.dark)
        rect(f, 11, 20 + bob, 12, 21 + bob, RAMP_KHAKI_VEST.shadow)
        put_px(f, 12, 19 + bob, (60, 120, 200, 255))  # bolígrafo en el bolsillo
        # Audífonos al cuello: diadema bajo el mentón y orejeras grandes sobre las clavículas
        hline(f, 11, 20, 18 + bob, PHONES)
        put_px(f, 10, 17 + bob, PHONES)
        put_px(f, 21, 17 + bob, PHONES)
        for cx in (7, 21):
            rect(f, cx, 17 + bob, cx + 3, 20 + bob, PHONES)
            rect(f, cx + 1, 18 + bob, cx + 2, 19 + bob, PHONES_RED)
            hline(f, cx, cx + 3, 17 + bob, PHONES_HL)
    elif up:
        hline(f, 10, 21, 16 + bob, PHONES)
        for cx in (6, 22):
            rect(f, cx, 16 + bob, cx + 3, 19 + bob, PHONES)
            hline(f, cx, cx + 3, 16 + bob, PHONES_HL)
    else:
        hline(f, 11, 15, 17 + bob, PHONES)
        rect(f, 15, 16 + bob, 18, 19 + bob, PHONES)
        rect(f, 16, 17 + bob, 17, 18 + bob, PHONES_RED)
        hline(f, 15, 18, 16 + bob, PHONES_HL)
        rect(f, 17, 22 + bob, 19, 23 + bob, RAMP_KHAKI_VEST.shadow)
    apply_elder_face(f, dr, bob, RAMP_HAIR_DARK_BROWN, SKIN_WARM, mustache=False, brows=True)
    # Lentes de marco grueso
    if not up:
        y = 12 + bob
        if not side:
            for ex in (11, 19):
                hline(f, ex - 1, ex + 3, y - 2, GLASSES)
                hline(f, ex - 1, ex + 3, y + 1, GLASSES)
                vline(f, ex - 1, y - 1, y, GLASSES)
                vline(f, ex + 3, y - 1, y, GLASSES)
            hline(f, 15, 17, y - 1, GLASSES)
        else:
            hline(f, 18, 22, y - 3, GLASSES)
            hline(f, 18, 22, y, GLASSES)
            vline(f, 22, y - 2, y - 1, GLASSES)
            hline(f, 14, 17, y - 2, GLASSES)
    if r == 3:
        # DETALLE: revisa el guion (hoja en las manos, la da vuelta)
        clear_arm(f, 2, 22 + bob, 9, 34 + bob)
        clear_arm(f, 22, 22 + bob, 29, 34 + bob)
        rect(f, 5, 20 + bob, 8, 25 + bob, RAMP_SHIRT_WINE.base)
        vline(f, 5, 20 + bob, 25 + bob, RAMP_SHIRT_WINE.hl)
        rect(f, 23, 20 + bob, 26, 25 + bob, RAMP_SHIRT_WINE.base)
        vline(f, 26, 20 + bob, 25 + bob, RAMP_SHIRT_WINE.shadow)
        lift = (0, 0, 1, 0)[c]
        rect(f, 10, 22 + bob - lift, 21, 29 + bob - lift, PAPER)
        vline(f, 21, 22 + bob - lift, 29 + bob - lift, PAPER_S)
        for y in range(24, 29, 2):
            hline(f, 12, 19 if y != 28 else 16, y + bob - lift, (120, 116, 110, 255))
        if c == 2:
            rect(f, 17, 21 + bob - lift, 21, 24 + bob - lift, PAPER_S)  # esquina que se voltea
        rect(f, 8, 25 + bob, 10, 27 + bob, SKIN_WARM[1])
        rect(f, 21, 25 + bob, 23, 27 + bob, SKIN_WARM[2])
        mouth(f, bob, False)
    if r == 7:
        # CHARLA: habla al micrófono de mano, con el otro brazo gesticulando
        clear_arm(f, 22, 22 + bob, 29, 34 + bob)
        rect(f, 22, 19 + bob, 25, 23 + bob, RAMP_SHIRT_WINE.base)
        vline(f, 25, 19 + bob, 23 + bob, RAMP_SHIRT_WINE.shadow)
        rect(f, 19, 17 + bob, 22, 19 + bob, SKIN_WARM[1])
        put_px(f, 22, 19 + bob, SKIN_WARM[3])
        vline(f, 18, 15 + bob, 19 + bob, MIC)
        vline(f, 19, 16 + bob, 17 + bob, MIC)
        rect(f, 17, 14 + bob, 18, 15 + bob, MIC_GRILLE)
        put_px(f, 17, 14 + bob, (230, 232, 238, 255))
        hline(f, 15, 16, 14 + bob, MOUTH_DARK if c in (1, 3) else (130, 80, 66, 255))
        if c in (2, 3):
            clear_arm(f, 2, 22 + bob, 9, 34 + bob)
            rect(f, 4, 19 + bob, 7, 24 + bob, RAMP_SHIRT_WINE.base)
            vline(f, 4, 19 + bob, 24 + bob, RAMP_SHIRT_WINE.hl)
            rect(f, 4, 16 + bob, 6, 18 + bob, SKIN_WARM[1])
    return None


# ============================================================================= SAMUEL DE NOCHE
JACKET_ONLY = {(35, 36, 54), (36, 40, 61), (39, 40, 61), (40, 42, 65), (41, 43, 66), (40, 44, 67), (42, 44, 66)}
JEANS_ONLY = {(34, 47, 75), (41, 63, 100), (51, 81, 124), (69, 85, 107)}
SHARED_DARK = {(27, 32, 49), (16, 16, 22), (28, 23, 29)}
SHOE_COLS = {(118, 118, 124): (54, 56, 66), (160, 160, 162): (74, 76, 88), (200, 200, 200): (100, 102, 114),
             (240, 240, 240): (124, 126, 138), (206, 185, 170): (98, 94, 98)}
# Chompa: gris pizarra azulado (no negro puro: bajo el CanvasModulate azul la silueta debe leerse)
CHOMPA = ((16, (22, 22, 30)), (25, (34, 35, 46)), (32, (46, 49, 62)), (37, (56, 60, 76)),
          (42, (66, 71, 88)), (46, (80, 86, 104)))
CARGO = ((16, (22, 22, 28)), (25, (32, 32, 38)), (32, (40, 41, 48)), (46, (50, 52, 60)),
         (65, (62, 64, 72)), (85, (78, 80, 90)))
BEANIE = Ramp((84, 90, 112, 255), (62, 67, 86, 255), (46, 50, 66, 255), (30, 32, 44, 255))
MORRAL = Ramp((128, 118, 84, 255), (102, 94, 64, 255), (76, 70, 46, 255), (48, 44, 30, 255))
HOOD_HL = (92, 98, 118, 255)
CORD = (170, 174, 186, 255)


def _lum(c):
    return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]


def _ramp_lookup(table, lum):
    best = table[0][1]
    for threshold, col in table:
        if lum >= threshold - 2:
            best = col
    return best + (255,)


def _neighbor_vote(src, x, y):
    """Decide si un oscuro compartido pertenece a la chompa o al jean según sus vecinos."""
    jac = jean = 0
    for dy in range(-2, 3):
        for dx in range(-2, 3):
            nx, ny = x + dx, y + dy
            if 0 <= nx < W and 0 <= ny < H:
                p = src.getpixel((nx, ny))[:3]
                jac += p in JACKET_ONLY
                jean += p in JEANS_ONLY
    if jac == jean:
        return "jacket" if y < 33 else "jeans"
    return "jacket" if jac > jean else "jeans"


def samuel_night_cell(src: Image.Image, row: int, col: int) -> Image.Image:
    """Recolorea SOLO la ropa de Samuel: cara, pelo, piel y contorno quedan intactos."""
    out = src.copy()
    px = out.load()
    for y in range(16, H):
        for x in range(W):
            p = src.getpixel((x, y))
            if p[3] == 0:
                continue
            rgb = p[:3]
            if y >= 34 and rgb in SHOE_COLS:
                px[x, y] = SHOE_COLS[rgb] + (255,)
            elif rgb in JACKET_ONLY:
                px[x, y] = _ramp_lookup(CHOMPA, _lum(rgb))
            elif rgb in JEANS_ONLY:
                px[x, y] = _ramp_lookup(CARGO, _lum(rgb))
            elif rgb in SHARED_DARK:
                kind = _neighbor_vote(src, x, y)
                px[x, y] = _ramp_lookup(CHOMPA if kind == "jacket" else CARGO, _lum(rgb))
    return out


def _top_y(img: Image.Image) -> int:
    for y in range(H):
        for x in range(W):
            if img.getpixel((x, y))[3] > 20:
                return y
    return 2


def draw_beanie(f: Image.Image, src: Image.Image, row: int) -> None:
    """Gorro de lana ceñido sobre el pelo: cuerpo acanalado + doblez (vuelta) más claro."""
    top = _top_y(src)
    side = row in SIDE
    up = row in UP
    body_end = top + 3
    cuff0, cuff1 = top + 4, top + 5
    px = f.load()
    for y in range(top, cuff1 + 1):
        for x in range(W):
            p = src.getpixel((x, y))
            if p[3] <= 20:
                continue
            # Contorno exterior intacto
            edge = any(
                not (0 <= x + dx < W and 0 <= y + dy < H) or src.getpixel((x + dx, y + dy))[3] <= 20
                for dx, dy in ((-1, 0), (1, 0), (0, -1))
            )
            if edge:
                px[x, y] = OUTLINE
                continue
            if side and not up and y >= cuff0 and x >= 21:
                continue  # no tapar la frente/nariz de perfil
            if y <= body_end:
                rib = (x % 2 == 0)
                if y == top + 1 and x < 16:
                    c = BEANIE.hl
                elif x >= 19 and not side:
                    c = BEANIE.shadow if rib else BEANIE.dark
                else:
                    c = BEANIE.base if rib else BEANIE.shadow
                px[x, y] = c
            else:
                px[x, y] = BEANIE.hl if y == cuff0 else BEANIE.base
    # Línea bajo el doblez para separarlo de la frente / el pelo
    for x in range(W):
        if px[x, cuff1][3] > 20 and px[x, cuff1] != OUTLINE and src.getpixel((x, cuff1 + 1))[3] > 20:
            p = px[x, cuff1 + 1]
            if not is_skin_like(p):
                px[x, cuff1 + 1] = BEANIE.dark


def draw_hood_and_morral(f: Image.Image, row: int, bob: int) -> None:
    side = row in SIDE
    up = row in UP
    if not side and not up:
        # Capucha baja: rollo de tela alrededor del cuello + cordones
        hline(f, 10, 12, 17 + bob, HOOD_HL)
        hline(f, 19, 21, 17 + bob, HOOD_HL)
        hline(f, 9, 12, 18 + bob, CHOMPA[4][1] + (255,))
        hline(f, 19, 22, 18 + bob, CHOMPA[4][1] + (255,))
        put_px(f, 13, 18 + bob, CHOMPA[2][1] + (255,))
        put_px(f, 18, 18 + bob, CHOMPA[2][1] + (255,))
        vline(f, 14, 19 + bob, 21 + bob, CORD)
        vline(f, 17, 19 + bob, 20 + bob, CORD)
        # Correa del morral cruzando el pecho (hombro izq. → cadera der. de pantalla)
        for step in range(11):
            x, y = 21 - step, 18 + bob + step
            put_px(f, x, y, MORRAL.base)
            put_px(f, x - 1, y, MORRAL.dark)
        bx, by = 9, 28 + bob
        rect(f, bx, by, bx + 5, by + 5, MORRAL.base)
        hline(f, bx, bx + 5, by, MORRAL.hl)
        hline(f, bx, bx + 5, by + 2, MORRAL.shadow)   # solapa
        vline(f, bx, by + 1, by + 5, MORRAL.hl)
        put_px(f, bx + 3, by + 3, (176, 168, 140, 255))  # hebilla
        hline(f, bx, bx + 5, by + 5, MORRAL.shadow)
        vline(f, bx - 1, by, by + 5, OUTLINE)
        vline(f, bx + 6, by, by + 5, OUTLINE)
        hline(f, bx, bx + 5, by + 6, OUTLINE)
    elif up:
        # Capucha caída sobre la espalda
        hline(f, 11, 20, 17 + bob, HOOD_HL)
        rect(f, 11, 18 + bob, 20, 20 + bob, CHOMPA[4][1] + (255,))
        rect(f, 12, 21 + bob, 19, 21 + bob, CHOMPA[3][1] + (255,))
        hline(f, 13, 18, 22 + bob, CHOMPA[1][1] + (255,))
        hline(f, 13, 18, 19 + bob, CHOMPA[2][1] + (255,))
        for step in range(10):
            x, y = 10 + step, 18 + bob + step
            if y > 22 + bob:
                put_px(f, x, y, MORRAL.base)
                put_px(f, x + 1, y, MORRAL.dark)
        bx, by = 19, 27 + bob
        rect(f, bx, by, bx + 5, by + 5, MORRAL.shadow)
        hline(f, bx, bx + 5, by, MORRAL.base)
    else:
        # Lado: capucha detrás de la nuca, correa en el pecho y morral en la cadera
        rect(f, 9, 16 + bob, 11, 18 + bob, CHOMPA[4][1] + (255,))
        put_px(f, 9, 16 + bob, HOOD_HL)
        put_px(f, 10, 16 + bob, HOOD_HL)
        for step in range(4):
            put_px(f, 19 - step, 17 + bob + step, MORRAL.base)
        bx, by = 7, 26 + bob
        rect(f, bx, by, bx + 4, by + 5, MORRAL.base)
        hline(f, bx, bx + 4, by, MORRAL.hl)
        hline(f, bx, bx + 4, by + 2, MORRAL.shadow)
        put_px(f, bx + 2, by + 3, (176, 168, 140, 255))


def build_samuel_noche(sam: Image.Image) -> Image.Image:
    sheet = Image.new("RGBA", (SHEET_W, SHEET_H), CLEAR)
    for r in range(8):
        for c in range(4):
            src = sam.crop((c * W, r * H, (c + 1) * W, (r + 1) * H))
            bob = get_frame_bob(src)
            f = samuel_night_cell(src, r, c)
            draw_beanie(f, src, r)
            draw_hood_and_morral(f, r, bob)
            enforce_outline(f)
            sheet.paste(f, (c * W, r * H))
    return sheet


# ============================================================================= PERRO GUARDIÁN
DOG_MAP = {
    (55, 51, 48): (44, 42, 52),   # manto negro
    (58, 40, 29): (34, 32, 40),
    (82, 51, 32): (52, 48, 58),
    (96, 66, 43): (66, 62, 74),   # brillo del manto
    (86, 58, 38): (46, 42, 52),
    (124, 70, 34): (40, 37, 46),  # el canela oscuro pasa al negro (más manto, más imponente)
    (137, 83, 38): (58, 52, 60),
    (157, 98, 42): (96, 54, 34),   # fuego caoba (rottweiler), más oscuro en los medios tonos
    (183, 112, 44): (124, 66, 36),
    (198, 122, 45): (146, 80, 40),
    (210, 130, 49): (172, 98, 50),
}
COLLAR = (196, 40, 46, 255)
COLLAR_HL = (236, 86, 80, 255)
TAG = (220, 200, 120, 255)
MEAT = Ramp((236, 128, 128, 255), (196, 70, 74, 255), (148, 44, 50, 255), (96, 28, 34, 255))
FAT = (246, 226, 210, 255)


def recolor_dog(img: Image.Image) -> Image.Image:
    out = img.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            p = px[x, y]
            if p[3] == 0:
                continue
            m = DOG_MAP.get(p[:3])
            if m:
                px[x, y] = m + (255,)
    return out


def _vcol(x, y0, y1):
    return [(x, y) for y in range(y0, y1 + 1)]


# Collar por frame (fila, col) de perro_32x32: píxeles del cuello + placa. Medido sobre la hoja
# original (cuello = unión cabeza/cuerpo). Las poses enrolladas lo esconden bajo la cabeza.
DOG_COLLARS: dict[tuple[int, int], tuple[list[tuple[int, int]], tuple[int, int]]] = {
    (0, 0): (_vcol(23, 13, 16), (24, 16)),
    (0, 1): (_vcol(23, 13, 16), (24, 16)),
    (0, 2): (_vcol(23, 13, 16), (24, 16)),
    (0, 3): (_vcol(23, 13, 16), (24, 16)),
    (1, 0): (_vcol(24, 15, 18), (25, 17)),
    (1, 1): (_vcol(23, 16, 19), (24, 18)),
    (1, 2): (_vcol(23, 17, 20), (24, 20)),
    (1, 3): (_vcol(23, 16, 19), (24, 19)),
    (2, 0): ([(x, 13) for x in range(20, 25)], (22, 14)),
    (2, 1): ([(x, 12) for x in range(20, 24)], (21, 13)),
    (2, 2): ([(x, 13) for x in range(16, 21)], (18, 14)),
    (2, 3): ([(22, 20), (22, 21), (22, 22), (21, 23)], (23, 21)),
    (3, 0): ([(20, 15), (21, 16), (21, 17), (21, 18)], (22, 17)),
}


def draw_collar(cell: Image.Image, spec) -> None:
    if not spec:
        return
    pts, tag = spec
    for i, (x, y) in enumerate(pts):
        p = cell.getpixel((x, y))
        if p[3] > 20 and p[:3] != OUTLINE[:3]:
            cell.putpixel((x, y), COLLAR_HL if i == 0 else COLLAR)
    p = cell.getpixel(tag)
    if p[3] > 20 and p[:3] != OUTLINE[:3]:
        cell.putpixel(tag, TAG)


def build_guard_dog() -> Image.Image:
    src = Image.open(os.path.join(CHAR_DIR, "perro_32x32.png")).convert("RGBA")
    dark = recolor_dog(src)
    sheet = Image.new("RGBA", (128, 160), CLEAR)
    for r in range(4):
        for c in range(4):
            cell = dark.crop((c * 32, r * 32, (c + 1) * 32, (r + 1) * 32))
            draw_collar(cell, DOG_COLLARS.get((r, c)))
            sheet.paste(cell, (c * 32, r * 32))
    # Fila 4: COMIENDO — parte del frame "olfateando" (cabeza abajo, a la derecha)
    base = sheet.crop((3 * 32, 2 * 32, 4 * 32, 3 * 32))
    for c in range(4):
        f = Image.new("RGBA", (32, 32), CLEAR)
        body = base.crop((0, 0, 21, 32))
        head = base.crop((21, 0, 32, 32))
        f.paste(body, (0, 0), body)
        dy = (0, 1, 0, 1)[c]
        f.paste(head, (21, dy), head)
        # Trozo de carne sobre su papel, en el suelo bajo el hocico (se achica al morder)
        hline(f, 22, 31, 29, (206, 180, 136, 255))       # papel de carnicería
        put_px(f, 22, 28, (232, 210, 170, 255))
        put_px(f, 31, 28, (168, 142, 102, 255))
        w = (6, 6, 5, 5)[c]
        mx = 31 - w
        my = 27 + (0 if c < 2 else 1)
        rect(f, mx, my, mx + w - 1, 28, MEAT.base)
        hline(f, mx + 1, mx + w - 2, my, MEAT.hl)
        put_px(f, mx + 1, 28, FAT)
        put_px(f, mx + 3, my, FAT)
        put_px(f, mx + w - 1, 28, MEAT.shadow)
        enforce_outline(f)
        if c in (1, 3):
            put_px(f, 21, 26 + (c // 2), MEAT.hl)  # migaja que salta
        else:
            put_px(f, 24, 25, (220, 220, 230, 160))  # baba/brillo
        sheet.paste(f, (c * 32, 4 * 32))
    return sheet


# ============================================================================= PATRULLA
def build_patrol_vehicle() -> None:
    import build_city_vehicles as bcv
    from city_art_lib import (OUT, ramp, rgb, new, px, rect as crect, hline as chline, vline as cvline,
                              outline, wheel, save, SILVER, IRON, WHITE_PAINT)

    white = ramp("fbfbf6", "e8e8e2", "c4c4bc", "88887e")
    green = ramp("5aa46a", "3c8450", "2c643c", "1c4228")
    glass = bcv.GLASS_V

    def patrol(wheel_frame=0):
        Wd, Hd = 122, 52
        img = new(Wd, Hd)
        wheels = [(27, 42), (95, 42)]
        lit_red = wheel_frame % 2 == 0
        # Interior de la tolva visto desde arriba (3/4)
        bcv.poly(img, [(4, 18), (44, 18), (44, 22), (3, 22)], rgb("3a3c42"))
        chline(img, 5, 43, 19, rgb("4e5058"))
        # Techo de la cabina en 3/4
        bcv.poly(img, [(48, 8), (84, 8), (88, 11), (45, 11)], white.hl)
        # Carrocería: tolva + cabina doble + capó
        shape = [(3, 22), (45, 22), (45, 11), (86, 11), (98, 23), (116, 25), (119, 30), (119, 41), (3, 41)]
        bcv.poly(img, shape, white.base)
        bcv.body_shading(img, white, 11, 41, white.base)
        # Faldón verde con filete amarillo
        crect(img, 3, 33, 119, 41, green.base)
        chline(img, 3, 119, 33, green.hl)
        chline(img, 3, 119, 32, rgb("e8c84a"))
        chline(img, 3, 119, 40, green.shadow)
        # Borde superior de la tolva
        chline(img, 3, 44, 22, white.hl)
        cvline(img, 45, 12, 40, white.dark)
        # Ventanas (puerta trasera y delantera)
        bcv.window_pane(img, 49, 14, 64, 22, glass)
        bcv.poly(img, [(68, 14), (85, 14), (93, 22), (68, 22)], glass.base)
        bcv.poly(img, [(68, 19), (90, 19), (93, 22), (68, 22)], glass.shadow)
        for i in range(8):
            px(img, 86 + i, 14 + i, OUT)
        chline(img, 67, 86, 13, OUT)
        cvline(img, 67, 13, 23, OUT)
        chline(img, 67, 94, 23, OUT)
        for i in range(0, 4, 2):
            px(img, 71 + i, 15 + i // 2, glass.hl)
        # Puertas y manijas
        cvline(img, 66, 12, 39, white.dark)
        cvline(img, 96, 22, 39, white.dark)
        chline(img, 60, 63, 25, OUT)
        chline(img, 90, 93, 25, OUT)
        # Barra de luces: rojo / azul alternando entre frames
        crect(img, 53, 3, 79, 7, rgb("2a2c34"))
        red_on, red_off = rgb("ff4a3a"), rgb("6e2424")
        blue_on, blue_off = rgb("4a8cff"), rgb("1e2e56")
        crect(img, 54, 4, 64, 6, red_on if lit_red else red_off)
        crect(img, 68, 4, 78, 6, blue_off if lit_red else blue_on)
        crect(img, 65, 4, 67, 6, SILVER.base)
        if lit_red:
            chline(img, 55, 63, 4, rgb("ffc8bc"))
            crect(img, 58, 5, 60, 5, rgb("fff0e8"))
        else:
            chline(img, 69, 77, 4, rgb("c8e4ff"))
            crect(img, 72, 5, 74, 5, rgb("f0f8ff"))
        cvline(img, 56, 8, 8, IRON.base)
        cvline(img, 76, 8, 8, IRON.base)
        # Escudo en la puerta delantera y número de radio patrulla
        crect(img, 70, 25, 74, 30, green.base)
        chline(img, 70, 74, 25, rgb("e8c84a"))
        px(img, 72, 27, rgb("e8c84a"))
        bcv.text(img, 8, 25, "110", green.shadow)
        # La Í de m5x7 sale baja y se lee «íA»: se escribe POLICIA y la tilde se pinta aparte
        # (el rótulo está centrado entre ruedas, así que la tilde cae igual en la versión _izq).
        bcv.text(img, 40, 34, "POLICIA", WHITE_PAINT.hl)
        # Ruedas y arcos
        bcv.arches(img, wheels, 8, 41)
        for cx, cy in wheels:
            wheel(img, cx, cy, 8, wheel_frame)
        # Parachoques, luces, espejo
        crect(img, 1, 35, 6, 39, SILVER.base)
        crect(img, 114, 35, 120, 39, SILVER.base)
        chline(img, 114, 120, 35, SILVER.hl)
        crect(img, 3, 24, 4, 29, bcv.TAIL)
        crect(img, 115, 27, 118, 29, bcv.HEAD)
        crect(img, 95, 18, 97, 21, rgb("2a2c34"))
        # Antena de radio
        cvline(img, 50, 2, 10, IRON.base)
        outline(img)
        # Resplandor de la luz encendida (sin contorno)
        glow = (255, 80, 64) if lit_red else (80, 150, 255)
        gx0, gx1 = (53, 65) if lit_red else (67, 79)
        for x in range(gx0 - 1, gx1 + 2):
            for y, a in ((0, 50), (1, 90)):
                if img.getpixel((x, y))[3] == 0:
                    px(img, x, y, glow + (a,))
        for y in (2, 3, 4, 5, 6):
            for x, a in ((gx0 - 1, 110), (gx0 - 2, 55), (gx1 + 1, 110), (gx1 + 2, 55)):
                if 0 <= x < img.width and img.getpixel((x, y))[3] == 0:
                    px(img, x, y, glow + (a,))
        return img

    def patrol_sheet(left: bool) -> Image.Image:
        frames = []
        for wf in range(2):
            bcv._TEXTS.clear()
            img = bcv.finish(patrol(wheel_frame=wf), left)
            # Tilde de la Í (glifo 6 de «POLICIA», x = 40 + 30..34): trazo agudo de 2 px
            px(img, 73, 34, WHITE_PAINT.hl)
            px(img, 74, 33, WHITE_PAINT.hl)
            frames.append(img)
        out = new(frames[0].width * 2, frames[0].height)
        out.alpha_composite(frames[0], (0, 0))
        out.alpha_composite(frames[1], (frames[0].width, 0))
        return out

    d = "assets/sprites/vehicles/v2/"
    save(patrol_sheet(False), d + "patrulla_policia.png", 3)
    save(patrol_sheet(True), d + "patrulla_policia_izq.png", 0)


# ============================================================================= ÍTEMS 16x16
INK = (40, 34, 40, 255)


def _icon() -> Image.Image:
    return Image.new("RGBA", (16, 16), CLEAR)


def _save_icon(img: Image.Image, name: str, outline: bool = True) -> None:
    if outline:
        enforce_outline(img)
    path = f"assets/sprites/items/{name}.png"
    img.save(path)
    print("Generated", path, img.size)


def item_carpeta_roja():
    img = _icon()
    red = VALDIVIA_RED
    rect(img, 2, 3, 13, 13, red.base)          # tapa
    hline(img, 2, 13, 3, red.hl)
    vline(img, 2, 3, 13, red.hl)
    hline(img, 3, 13, 13, red.shadow)
    vline(img, 13, 4, 13, red.shadow)
    rect(img, 2, 2, 6, 2, red.base)            # pestaña
    hline(img, 7, 12, 2, (236, 230, 210, 255))  # hojas asomando
    put_px(img, 12, 3, (210, 202, 180, 255))
    rect(img, 4, 5, 9, 7, (238, 232, 214, 255))  # etiqueta
    hline(img, 5, 8, 6, (150, 140, 128, 255))
    vline(img, 11, 3, 13, (40, 30, 34, 255))   # elástico
    # Sello dorado redondo
    rect(img, 6, 9, 9, 12, (214, 172, 66, 255))
    hline(img, 7, 8, 8, (214, 172, 66, 255))
    put_px(img, 7, 9, (250, 220, 130, 255))
    put_px(img, 8, 11, (150, 108, 34, 255))
    put_px(img, 7, 10, (150, 108, 34, 255))
    _save_icon(img, "carpeta_roja")


def item_caja_escrituras():
    img = _icon()
    steel = Ramp((176, 186, 200, 255), (122, 132, 148, 255), (88, 96, 112, 255), (56, 62, 76, 255))
    # Tapa abierta hacia atrás (se ve su cara interior oscura)
    rect(img, 2, 1, 13, 3, steel.shadow)
    hline(img, 2, 13, 1, steel.base)
    hline(img, 3, 12, 3, steel.dark)
    # Legajos parados dentro: carpetas manila con pestañas y escrituras atadas con cinta roja
    rect(img, 3, 4, 5, 7, (226, 196, 128, 255))
    put_px(img, 3, 3, (226, 196, 128, 255))
    rect(img, 6, 4, 9, 7, (242, 238, 224, 255))
    hline(img, 6, 9, 5, (196, 56, 56, 255))
    put_px(img, 8, 4, (196, 56, 56, 255))
    rect(img, 10, 4, 12, 7, (206, 176, 112, 255))
    put_px(img, 12, 3, (206, 176, 112, 255))
    vline(img, 6, 4, 7, (190, 182, 160, 255))
    # Caja metálica con asa
    rect(img, 1, 7, 14, 14, steel.base)
    hline(img, 1, 14, 7, steel.hl)
    hline(img, 2, 13, 8, steel.dark)
    vline(img, 1, 8, 14, steel.hl)
    vline(img, 14, 8, 14, steel.shadow)
    hline(img, 2, 14, 14, steel.shadow)
    hline(img, 6, 9, 13, steel.dark)  # asa frontal
    # Cerradura de bronce y remaches
    rect(img, 7, 9, 8, 11, (226, 190, 80, 255))
    put_px(img, 7, 10, INK)
    put_px(img, 8, 9, (255, 236, 150, 255))
    for x, y in ((3, 10), (12, 10), (3, 12), (12, 12)):
        put_px(img, x, y, steel.hl if y == 10 else steel.dark)
    _save_icon(img, "caja_escrituras")


def item_llave_maestra():
    img = _icon()
    g = Ramp((255, 236, 150, 255), (232, 190, 70, 255), (186, 140, 40, 255), (120, 86, 24, 255))
    # Ojo (aro) arriba a la izquierda
    rect(img, 1, 2, 6, 7, g.base)
    hline(img, 2, 5, 1, g.base)
    hline(img, 2, 5, 8, g.shadow)
    vline(img, 0, 3, 6, g.base)
    vline(img, 7, 3, 6, g.shadow)
    rect(img, 3, 3, 4, 5, CLEAR)
    hline(img, 1, 3, 2, g.hl)
    put_px(img, 1, 3, g.hl)
    # Caña diagonal
    for i in range(7):
        put_px(img, 6 + i, 7 + i, g.base)
        put_px(img, 7 + i, 7 + i, g.hl if i < 5 else g.base)
        put_px(img, 6 + i, 8 + i, g.shadow)
    # Paletón (dientes)
    rect(img, 10, 12, 11, 14, g.base)
    put_px(img, 9, 13, g.shadow)
    rect(img, 12, 9, 14, 10, g.base)
    put_px(img, 14, 11, g.shadow)
    put_px(img, 12, 8, g.hl)
    _save_icon(img, "llave_maestra")


def item_ganzuas():
    img = _icon()
    lea = Ramp((152, 100, 64, 255), (122, 76, 46, 255), (92, 56, 34, 255), (60, 36, 22, 255))
    metal = (220, 226, 236, 255)
    metal_s = (132, 140, 154, 255)
    # Estuche de cuero enrollado y abierto, con la solapa caída
    rect(img, 1, 8, 14, 13, lea.base)
    hline(img, 1, 14, 8, lea.hl)
    hline(img, 1, 14, 13, lea.shadow)
    vline(img, 14, 9, 13, lea.shadow)
    hline(img, 2, 13, 11, lea.shadow)           # costura de los bolsillos
    put_px(img, 0, 10, lea.dark)                 # rollo
    put_px(img, 0, 11, lea.shadow)
    rect(img, 6, 14, 9, 14, lea.shadow)          # cordón de cierre
    put_px(img, 10, 14, (220, 196, 120, 255))
    # Cinco ganzúas finas (1 px) de distinta punta, con mangos negros en sus bolsillos
    picks = ((3, 3, "hook"), (5, 2, "rake"), (7, 3, "diamond"), (9, 1, "half"), (11, 2, "ball"))
    for x, top, kind in picks:
        vline(img, x, top + 1, 8, metal)
        put_px(img, x, 9, (40, 40, 48, 255))
        put_px(img, x, 10, (40, 40, 48, 255))
        if kind == "hook":
            put_px(img, x + 1, top, metal)
            put_px(img, x + 1, top + 1, metal_s)
        elif kind == "rake":
            put_px(img, x, top, metal)
            put_px(img, x + 1, top + 2, metal_s)
        elif kind == "diamond":
            put_px(img, x, top, metal)
            put_px(img, x + 1, top + 1, metal_s)
        elif kind == "half":
            put_px(img, x, top, metal)
            put_px(img, x - 1, top + 1, metal_s)
        else:
            rect(img, x, top, x + 1, top + 1, metal)
    # Llave de tensión en L tumbada delante
    hline(img, 2, 9, 12, metal_s)
    put_px(img, 2, 11, metal)
    _save_icon(img, "ganzuas")


def item_linterna():
    img = _icon()
    body = (44, 46, 54, 255)
    body_hl = (100, 104, 116, 255)
    # Linterna táctica en diagonal (mango abajo-izq., cabezal arriba-der.)
    for i in range(8):
        x, y = 2 + i, 13 - i
        put_px(img, x, y, body)
        put_px(img, x + 1, y, body)
        put_px(img, x, y - 1, body_hl)
        if i % 2 == 0 and i < 6:
            put_px(img, x + 1, y, (28, 28, 34, 255))  # moleteado
    put_px(img, 1, 14, (28, 28, 34, 255))  # tapa trasera
    # Cabezal ancho
    rect(img, 9, 4, 12, 7, (150, 154, 166, 255))
    put_px(img, 9, 4, (200, 204, 214, 255))
    put_px(img, 12, 7, (96, 100, 112, 255))
    # Lente encendido
    rect(img, 11, 3, 13, 5, LENS)
    put_px(img, 12, 4, LENS_HOT)
    put_px(img, 10, 7, (226, 70, 60, 255))  # botón
    enforce_outline(img)
    # Haz de luz (después del contorno)
    for x, y, a in ((14, 1, 120), (15, 1, 80), (14, 2, 140), (15, 0, 60), (13, 0, 70), (15, 2, 90)):
        if img.getpixel((x, y))[3] == 0:
            put_px(img, x, y, beam(a))
    _save_icon(img, "linterna", outline=False)


def item_alicate():
    img = _icon()
    steel = Ramp((214, 220, 230, 255), (164, 170, 182, 255), (116, 122, 134, 255), (70, 74, 86, 255))
    red = Ramp((240, 96, 86, 255), (206, 56, 52, 255), (154, 36, 36, 255), (98, 22, 24, 255))
    # Mordazas (arriba) cerrándose en punta
    vline(img, 6, 1, 5, steel.hl)
    vline(img, 7, 1, 6, steel.base)
    vline(img, 8, 1, 6, steel.shadow)
    vline(img, 9, 2, 5, steel.dark)
    put_px(img, 7, 3, steel.dark)   # filo de corte
    put_px(img, 8, 3, steel.dark)
    # Eje
    rect(img, 6, 6, 9, 7, steel.base)
    put_px(img, 7, 6, (60, 64, 76, 255))
    # Mangos aislados rojos abiertos en V
    for i in range(7):
        y = 8 + i
        put_px(img, 6 - i // 2, y, red.hl)
        put_px(img, 5 - i // 2, y, red.base)
        put_px(img, 9 + i // 2, y, red.base)
        put_px(img, 10 + i // 2, y, red.shadow)
    put_px(img, 3, 14, red.shadow)
    put_px(img, 12, 14, red.dark)
    _save_icon(img, "alicate")


def item_senuelo():
    img = _icon()
    brass = Ramp((250, 216, 110, 255), (218, 172, 62, 255), (168, 124, 40, 255), (110, 80, 26, 255))
    body = Ramp((236, 92, 80, 255), (196, 56, 50, 255), (146, 36, 36, 255), (92, 22, 24, 255))
    # Campanas
    rect(img, 1, 2, 4, 4, brass.base)
    hline(img, 2, 3, 1, brass.hl)
    put_px(img, 1, 2, brass.hl)
    rect(img, 11, 2, 14, 4, brass.base)
    hline(img, 12, 13, 1, brass.hl)
    put_px(img, 14, 4, brass.shadow)
    # Martillo entre campanas
    vline(img, 7, 1, 4, brass.shadow)
    put_px(img, 8, 1, brass.base)
    # Cuerpo redondo
    rect(img, 3, 5, 12, 13, body.base)
    hline(img, 4, 11, 4, body.base)
    hline(img, 4, 11, 14, body.shadow)
    vline(img, 3, 5, 12, body.hl)
    vline(img, 12, 6, 13, body.shadow)
    # Esfera
    rect(img, 5, 6, 10, 11, (244, 240, 226, 255))
    hline(img, 6, 9, 5, (244, 240, 226, 255))
    hline(img, 6, 9, 12, (206, 200, 186, 255))
    vline(img, 7, 7, 9, INK)          # aguja de horas
    hline(img, 8, 9, 9, INK)          # aguja de minutos
    put_px(img, 5, 9, (170, 164, 150, 255))
    put_px(img, 10, 8, (170, 164, 150, 255))
    # Patitas
    put_px(img, 4, 15, brass.shadow)
    put_px(img, 11, 15, brass.shadow)
    _save_icon(img, "senuelo")


def item_carne():
    img = _icon()
    paper = Ramp((232, 210, 170, 255), (206, 180, 136, 255), (168, 142, 102, 255), (120, 98, 68, 255))
    # Paquete de papel de carnicería
    rect(img, 1, 6, 14, 13, paper.base)
    hline(img, 2, 13, 5, paper.hl)
    hline(img, 1, 14, 13, paper.shadow)
    vline(img, 14, 6, 13, paper.shadow)
    # Pliegue abierto mostrando un bife con borde de grasa y vetas
    rect(img, 4, 3, 11, 8, MEAT.base)
    hline(img, 5, 10, 2, FAT)
    put_px(img, 4, 3, FAT)
    put_px(img, 11, 3, FAT)
    hline(img, 5, 9, 3, MEAT.hl)
    put_px(img, 6, 5, FAT)
    put_px(img, 7, 6, FAT)
    put_px(img, 9, 5, FAT)
    put_px(img, 10, 6, MEAT.shadow)
    put_px(img, 5, 7, MEAT.shadow)
    hline(img, 4, 11, 8, MEAT.shadow)
    # Solapas del papel
    for i in range(3):
        put_px(img, 2 + i, 6 + i, paper.hl)
        put_px(img, 13 - i, 6 + i, paper.shadow)
    # Pita
    vline(img, 8, 9, 13, (150, 110, 70, 255))
    hline(img, 1, 14, 11, (150, 110, 70, 255))
    put_px(img, 8, 11, (110, 76, 46, 255))
    _save_icon(img, "carne")


def item_nota_clave():
    img = _icon()
    y1 = Ramp((255, 240, 140, 255), (248, 222, 96, 255), (214, 184, 66, 255), (160, 132, 40, 255))
    rect(img, 2, 2, 13, 13, y1.base)
    hline(img, 2, 13, 2, y1.hl)
    hline(img, 2, 13, 3, y1.shadow)  # franja adhesiva
    vline(img, 2, 4, 13, y1.hl)
    # Esquina doblada abajo a la derecha
    put_px(img, 13, 13, CLEAR)
    put_px(img, 12, 13, y1.dark)
    put_px(img, 13, 12, y1.dark)
    put_px(img, 12, 12, y1.shadow)
    # Cuatro garabatos de dígitos (sugeridos, ilegibles)
    ink = (52, 60, 120, 255)
    ink_l = (110, 118, 170, 255)
    for i, x in enumerate((3, 6, 8, 11)):
        y = 6 + (i % 2)
        put_px(img, x, y, ink)
        put_px(img, x + 1, y, ink_l)
        put_px(img, x, y + 1, ink_l)
        put_px(img, x + 1, y + 2, ink)
        put_px(img, x, y + 3, ink)
    hline(img, 4, 10, 12, ink_l)  # subrayado
    _save_icon(img, "nota_clave")


def build_items() -> None:
    item_carpeta_roja()
    item_caja_escrituras()
    item_llave_maestra()
    item_ganzuas()
    item_linterna()
    item_alicate()
    item_senuelo()
    item_carne()
    item_nota_clave()


# ============================================================================= COMPARATIVA
def build_comparison(names_player, names_npc) -> None:
    """export/purapura/elenco_comparado.png: quieto de frente, caminata lateral y fila 3/7, ×4."""
    os.makedirs("export/purapura", exist_ok=True)
    entries = [(n, True) for n in names_player] + [(n, False) for n in names_npc]
    cols = 4 + 4 + 2  # idle frente, walk lado (4), lado quieto, espalda, fila3, fila7 → 10
    cw, ch = W * 4, H * 4
    out = Image.new("RGBA", (cols * cw, len(entries) * ch), (56, 62, 78, 255))
    for i, (name, is_player) in enumerate(entries):
        sheet = Image.open(os.path.join(CHAR_DIR, f"{name}_32x48.png")).convert("RGBA")
        cells = [(4, 0)] + [(2, c) for c in range(4)] + [(6, 0), (5, 0), (0, 1), (3, 0), (7, 1)]
        for j, (r, c) in enumerate(cells):
            f = sheet.crop((c * W, r * H, (c + 1) * W, (r + 1) * H)).resize((cw, ch), Image.NEAREST)
            out.alpha_composite(f, (j * cw, i * ch))
        # Línea de pies (y=45) como guía
        for x in range(0, out.width, 2):
            out.putpixel((x, i * ch + 46 * 4 - 1), (255, 120, 80, 255))
    out.save("export/purapura/elenco_comparado.png")
    print("Generated export/purapura/elenco_comparado.png", out.size)


def main() -> None:
    sam = load_samuel_sheet()
    save_character("guardia_privado", build_npc(
        sam, skin=SKIN_DEFAULT, hair=RAMP_HAIR_BLACK, torso=RAMP_SEC, pants=RAMP_SEC_PANTS,
        shoes=RAMP_SHOES_DARK, decorate=deco_guardia))
    save_character("samuel_noche", build_samuel_noche(sam))
    save_character("escolta", build_npc(
        sam, skin=SKIN_DEFAULT, hair=RAMP_HAIR_BLACK, torso=RAMP_SUIT_BLACK, pants=RAMP_SUIT_BLACK,
        shoes=RAMP_SHOES_DARK, decorate=deco_escolta))
    save_character("policia_patrulla", build_npc(
        sam, skin=SKIN_DEFAULT, hair=RAMP_HAIR_BLACK, torso=RAMP_OLIVE_UNIFORM, pants=RAMP_OLIVE_UNIFORM,
        shoes=RAMP_SHOES_DARK, decorate=deco_policia))
    save_character("locutor_radio", build_npc(
        sam, skin=SKIN_WARM, hair=RAMP_HAIR_DARK_BROWN, torso=RAMP_KHAKI_VEST, pants=RAMP_SLATE_DENIM,
        shoes=RAMP_SHOES_BROWN, decorate=deco_locutor))
    dog = build_guard_dog()
    dog.save(os.path.join(CHAR_DIR, "perro_guardian_32x32.png"))
    dog.resize((dog.width * 4, dog.height * 4), Image.NEAREST).save(
        os.path.join(CHAR_DIR, "perro_guardian_32x32_preview.png"))
    print("Generated", os.path.join(CHAR_DIR, "perro_guardian_32x32.png"), dog.size)
    build_patrol_vehicle()
    build_items()
    build_comparison(["samuel_villca", "samuel_noche"],
                     ["cobrador", "policia_transito", "guardia_municipal", "guardia_privado", "escolta",
                      "policia_patrulla", "locutor_radio"])


if __name__ == "__main__":
    main()
