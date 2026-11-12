"""Tileset dedicado para El Prado paceño (Av. 16 de Julio).

Cuadrícula de 8x4 tiles de 32x32 px (256x128):
- Losetas bicolores (terracota rosado y crema) del Paseo Peatonal Central
- Veredas grises de acera norte y sur
- Asfalto urbano de 3+3 carriles con separadores discontinuos y líneas de detención
- Pasos de cebra reales: bandas horizontales anchas, nítidas y sólidas (start, mid, end)
- Calles transversales de adoquín y asfalto
- Césped, setos recortados y flores de las jardineras centrales

Uso: python tools/build_prado_tileset.py
"""
import os
import random
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_art_lib import OUT, rgb, new, px, rect, hline, vline  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TILE = 32
COLS = 8
ROWS = 4


def cell_origin(cx: int, cy: int):
    return cx * TILE, cy * TILE


def draw_paseo_tiles(img):
    granite_a = rgb("c2beb6")
    granite_b = rgb("b2ada4")
    rose_a = rgb("caa29a")
    rose_b = rgb("b88e86")
    grout = rgb("827c76")
    for variant, ox in ((0, 0), (1, 32)):
        oy = 0
        for ty in range(0, 32, 16):
            for tx in range(0, 32, 16):
                bx, by = ox + tx, oy + ty
                is_rose = ((tx // 16) + (ty // 16) + variant) % 2 == 1
                base = rose_a if is_rose else granite_a
                alt = rose_b if is_rose else granite_b
                rect(img, bx, by, bx + 15, by + 15, base)
                px(img, bx + 3, by + 4, alt)
                px(img, bx + 10, by + 8, alt)
                px(img, bx + 6, by + 12, alt)
                hline(img, bx, bx + 15, by + 15, grout)
                vline(img, bx + 15, by, by + 15, grout)


def draw_sidewalk(img, cx, cy, worn=False):
    ox, oy = cell_origin(cx, cy)
    rng = random.Random(100 + cx * 7 + cy)
    base = rgb("9e9892")
    hl = rgb("b2aca6")
    sh = rgb("86807a")
    grout = rgb("5c5854")
    rect(img, ox, oy, ox + 31, oy + 31, base)
    for gy in (0, 16):
        for gx in (0, 16):
            rect(img, ox + gx + 1, oy + gy + 1, ox + gx + 14, oy + gy + 14, base if (gx + gy) % 32 == 0 else hl)
            hline(img, ox + gx, ox + gx + 15, oy + gy + 15, grout)
            vline(img, ox + gx + 15, oy + gy, oy + gy + 15, grout)
    for _ in range(18 if not worn else 28):
        px(img, ox + rng.randint(1, 30), oy + rng.randint(1, 30), sh)
    if worn:
        hline(img, ox + 6, ox + 12, oy + 9, grout)
        px(img, ox + 12, oy + 10, grout)


def draw_cobble(img, cx, cy):
    ox, oy = cell_origin(cx, cy)
    rng = random.Random(211)
    rect(img, ox, oy, ox + 31, oy + 31, rgb("42444c"))
    for y in range(0, 32, 8):
        off = 4 if (y // 8) % 2 else 0
        for x in range(-off, 32, 8):
            c = rgb("4e505a") if rng.random() < 0.6 else rgb("5a5c66")
            rect(img, max(ox, ox + x), oy + y, min(ox + 31, ox + x + 6), oy + y + 6, c)
            hline(img, max(ox, ox + x), min(ox + 31, ox + x + 7), oy + y + 7, rgb("32343a"))
            if 0 <= x + 7 < 32:
                vline(img, ox + x + 7, oy + y, oy + y + 6, rgb("32343a"))


def draw_asphalt(img, cx, cy, manhole=False, darker_box=False):
    ox, oy = cell_origin(cx, cy)
    rng = random.Random(300 + cx * 13 + cy)
    base = rgb("363942") if darker_box else rgb("40444e")
    speck1 = rgb("4c505c")
    speck2 = rgb("2e3138")
    rect(img, ox, oy, ox + 31, oy + 31, base)
    for _ in range(44):
        px(img, ox + rng.randint(0, 31), oy + rng.randint(0, 31), speck1 if rng.random() < 0.5 else speck2)
    if manhole:
        rect(img, ox + 10, oy + 10, ox + 21, oy + 21, rgb("2b2e34"))
        rect(img, ox + 12, oy + 12, ox + 19, oy + 19, rgb("525660"))
        for y in range(oy + 13, oy + 20, 2):
            hline(img, ox + 13, ox + 18, y, rgb("2b2e34"))


def draw_lane_dash_h(img, cx, cy):
    draw_asphalt(img, cx, cy)
    ox, oy = cell_origin(cx, cy)
    rect(img, ox + 3, oy + 15, ox + 12, oy + 16, rgb("e8eaee"))
    rect(img, ox + 19, oy + 15, ox + 28, oy + 16, rgb("e8eaee"))


def draw_lane_dash_v(img, cx, cy):
    draw_asphalt(img, cx, cy)
    ox, oy = cell_origin(cx, cy)
    rect(img, ox + 15, oy + 3, ox + 16, oy + 12, rgb("e8eaee"))
    rect(img, ox + 15, oy + 19, ox + 16, oy + 28, rgb("e8eaee"))


# --- PASOS DE CEBRA REALES (BANDAS HORIZONTALES ANCHAS Y SÓLIDAS) ---

def draw_cebra_mid(img, cx, cy):
    """Paso de cebra central: 2 franjas horizontales anchas de pintura vial blanca."""
    draw_asphalt(img, cx, cy)
    ox, oy = cell_origin(cx, cy)
    white = rgb("f4f6fa")
    white_hl = rgb("ffffff")
    white_sh = rgb("c8ccd6")
    scuff = rgb("d8dce4")

    # Franja 1 (y = 3..13, 11 px de alto)
    rect(img, ox, oy + 3, ox + 31, oy + 13, white)
    hline(img, ox, ox + 31, oy + 3, white_hl)
    hline(img, ox, ox + 31, oy + 13, white_sh)
    # Marcas suaves de rodamiento
    for sx in (6, 14, 22):
        px(img, ox + sx, oy + 7, scuff)
        px(img, ox + sx + 1, oy + 8, scuff)

    # Franja 2 (y = 19..29, 11 px de alto)
    rect(img, ox, oy + 19, ox + 31, oy + 29, white)
    hline(img, ox, ox + 31, oy + 19, white_hl)
    hline(img, ox, ox + 31, oy + 29, white_sh)
    for sx in (8, 18, 26):
        px(img, ox + sx, oy + 23, scuff)
        px(img, ox + sx + 1, oy + 24, scuff)


def draw_cebra_start(img, cx, cy):
    """Borde izquierdo del paso de cebra: margen de asfalto y cabezas redondeadas."""
    draw_asphalt(img, cx, cy)
    ox, oy = cell_origin(cx, cy)
    white = rgb("f4f6fa")
    white_hl = rgb("ffffff")
    white_sh = rgb("c8ccd6")

    # Margen de 6 px de asfalto a la izquierda, luego pintura
    # Franja 1
    rect(img, ox + 6, oy + 3, ox + 31, oy + 13, white)
    hline(img, ox + 7, ox + 31, oy + 3, white_hl)
    hline(img, ox + 7, ox + 31, oy + 13, white_sh)
    vline(img, ox + 6, oy + 4, oy + 12, white_hl)

    # Franja 2
    rect(img, ox + 6, oy + 19, ox + 31, oy + 29, white)
    hline(img, ox + 7, ox + 31, oy + 19, white_hl)
    hline(img, ox + 7, ox + 31, oy + 29, white_sh)
    vline(img, ox + 6, oy + 20, oy + 28, white_hl)


def draw_cebra_end(img, cx, cy):
    """Borde derecho del paso de cebra: pintura que termina en curva y margen de asfalto."""
    draw_asphalt(img, cx, cy)
    ox, oy = cell_origin(cx, cy)
    white = rgb("f4f6fa")
    white_hl = rgb("ffffff")
    white_sh = rgb("c8ccd6")

    # Franja 1 termina en x = 25, dejando 6 px de asfalto
    rect(img, ox, oy + 3, ox + 25, oy + 13, white)
    hline(img, ox, ox + 24, oy + 3, white_hl)
    hline(img, ox, ox + 24, oy + 13, white_sh)
    vline(img, ox + 25, oy + 4, oy + 12, white_sh)

    # Franja 2
    rect(img, ox, oy + 19, ox + 25, oy + 29, white)
    hline(img, ox, ox + 24, oy + 19, white_hl)
    hline(img, ox, ox + 24, oy + 29, white_sh)
    vline(img, ox + 25, oy + 20, oy + 28, white_sh)


def draw_stop_bar(img, cx, cy, right_side=True):
    draw_asphalt(img, cx, cy)
    ox, oy = cell_origin(cx, cy)
    x0 = ox + 26 if right_side else ox + 2
    rect(img, x0, oy, x0 + 4, oy + 31, rgb("f4f6fa"))
    vline(img, x0, oy, oy + 31, rgb("ffffff"))
    vline(img, x0 + 4, oy, oy + 31, rgb("c8ccd4"))


def draw_yellow_line(img, cx, cy):
    draw_asphalt(img, cx, cy)
    ox, oy = cell_origin(cx, cy)
    rect(img, ox, oy + 28, ox + 31, oy + 30, rgb("e4b83a"))


def draw_grass(img, cx, cy, flowers=False, hedge=False):
    ox, oy = cell_origin(cx, cy)
    rng = random.Random(500 + cx * 17 + cy)
    rect(img, ox, oy, ox + 31, oy + 31, rgb("4c7a38"))
    for _ in range(75):
        px(img, ox + rng.randint(0, 31), oy + rng.randint(0, 31), rgb("5c8e42") if rng.random() < 0.6 else rgb("3a622a"))
    if hedge:
        rect(img, ox + 2, oy + 2, ox + 29, oy + 29, rgb("78a63c"))
        rect(img, ox + 5, oy + 5, ox + 26, oy + 26, rgb("4c7a38"))
        for _ in range(40):
            x = ox + rng.randint(2, 29)
            y = oy + rng.randint(2, 29)
            if x < ox + 6 or x > ox + 25 or y < oy + 6 or y > oy + 25:
                px(img, x, y, rgb("98c448") if rng.random() < 0.5 else rgb("58822a"))
    if flowers:
        cols = [rgb("e84a54"), rgb("f6d43a"), rgb("f49442"), rgb("e868a8")]
        for _ in range(18):
            fx, fy = ox + rng.randint(3, 28), oy + rng.randint(3, 28)
            c = rng.choice(cols)
            px(img, fx, fy, c)
            px(img, fx + 1, fy, c)


def draw_curbs(img):
    for cx in range(4):
        ox, oy = cell_origin(cx, 1)
        rect(img, ox, oy, ox + 31, oy + 31, rgb("9e9892"))
        if cx == 0:
            rect(img, ox, oy, ox + 31, oy + 2, OUT)
            rect(img, ox, oy + 3, ox + 31, oy + 7, rgb("d2ccc2"))
            hline(img, ox, ox + 31, oy + 8, rgb("7a746c"))
        elif cx == 1:
            rect(img, ox, oy + 22, ox + 31, oy + 26, rgb("d2ccc2"))
            rect(img, ox, oy + 27, ox + 31, oy + 30, rgb("66605a"))
            hline(img, ox, ox + 31, oy + 31, OUT)
        elif cx == 2:
            rect(img, ox, oy, ox + 2, oy + 31, OUT)
            rect(img, ox + 3, oy, ox + 7, oy + 31, rgb("d2ccc2"))
            vline(img, ox + 8, oy, oy + 31, rgb("7a746c"))
        else:
            rect(img, ox + 24, oy, ox + 28, oy + 31, rgb("d2ccc2"))
            vline(img, ox + 29, oy, oy + 31, rgb("66605a"))
            rect(img, ox + 30, oy, ox + 31, oy + 31, OUT)

    ox, oy = cell_origin(1, 2)
    rect(img, ox, oy, ox + 31, oy + 31, rgb("d8d0be"))
    for d in range(32):
        px(img, ox + d, oy + d, rgb("ba6f62"))
        px(img, ox + 31 - d, oy + d, rgb("ba6f62"))
    rect(img, ox + 12, oy + 12, ox + 19, oy + 19, rgb("c8a468"))

    ox, oy = cell_origin(6, 2)
    rect(img, ox, oy, ox + 31, oy + 31, rgb("d8d0be"))
    rect(img, ox + 2, oy + 2, ox + 29, oy + 29, rgb("c4bca8"))
    hline(img, ox, ox + 31, oy + 31, rgb("787066"))
    vline(img, ox + 31, oy, oy + 31, rgb("787066"))


def write_tres():
    tres = """[gd_resource type="TileSet" format=3]

[ext_resource type="Texture2D" path="res://assets/sprites/environments/tiles_prado.png" id="1_prado"]

[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_prado"]
texture = ExtResource("1_prado")
texture_region_size = Vector2i(32, 32)
"""
    for y in range(ROWS):
        for x in range(COLS):
            tres += f"{x}:{y}/0 = 0\n"
    tres += """
[resource]
tile_size = Vector2i(32, 32)
sources/0 = SubResource("TileSetAtlasSource_prado")
"""
    out_tres = os.path.join(ROOT, "assets/tilesets/prado.tres")
    with open(out_tres, "w", encoding="utf-8", newline="\n") as f:
        f.write(tres)
    print(f"wrote {out_tres}")


def main():
    img = new(COLS * TILE, ROWS * TILE)
    draw_paseo_tiles(img)
    draw_sidewalk(img, 2, 0, worn=False)
    draw_sidewalk(img, 3, 0, worn=True)
    draw_cobble(img, 4, 0)
    draw_asphalt(img, 5, 0, manhole=False)
    draw_asphalt(img, 6, 0, manhole=True)
    draw_grass(img, 7, 0)

    draw_curbs(img)
    draw_lane_dash_h(img, 4, 1)
    draw_cebra_mid(img, 5, 1)        # (5, 1): Paso de cebra franjas horizontales continuas
    draw_cebra_start(img, 6, 1)      # (6, 1): Inicio izquierdo del paso de cebra
    draw_grass(img, 7, 1, hedge=True)

    draw_grass(img, 0, 2, flowers=True)
    draw_yellow_line(img, 2, 2)
    draw_lane_dash_v(img, 3, 2)
    draw_stop_bar(img, 4, 2, right_side=False) # (4, 2): Línea de parada lado izquierdo (tráfico hacia oeste)
    draw_stop_bar(img, 5, 2, right_side=True)  # (5, 2): Línea de parada lado derecho (tráfico hacia este)
    draw_cebra_end(img, 7, 2)        # (7, 2): Fin derecho del paso de cebra

    out_png = os.path.join(ROOT, "assets/sprites/environments/tiles_prado.png")
    img.save(out_png)
    print(f"wrote {out_png} ({img.size})")
    write_tres()


if __name__ == "__main__":
    main()
