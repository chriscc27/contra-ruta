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
    """Losetas bicolores republicanas de La Alameda: granito crema y piedra rosada paceña."""
    granite_base = rgb("d4cfc7")
    granite_hl = rgb("e8e4dc")
    granite_sh = rgb("b8b2a8")
    rose_base = rgb("c89890")
    rose_hl = rgb("dcaba4")
    rose_sh = rgb("b08078")
    grout = rgb("6e665e")
    for variant, ox in ((0, 0), (1, 32)):
        oy = 0
        for ty in range(0, 32, 16):
            for tx in range(0, 32, 16):
                bx, by = ox + tx, oy + ty
                is_rose = ((tx // 16) + (ty // 16) + variant) % 2 == 1
                base = rose_base if is_rose else granite_base
                hl = rose_hl if is_rose else granite_hl
                sh = rose_sh if is_rose else granite_sh

                rect(img, bx, by, bx + 15, by + 15, base)
                # Bisel superior e izquierdo
                hline(img, bx + 1, bx + 14, by + 1, hl)
                vline(img, bx + 1, by + 1, by + 14, hl)
                # Sombra inferior y derecha interior
                hline(img, bx + 2, bx + 14, by + 14, sh)
                vline(img, bx + 14, by + 2, by + 14, sh)
                # Grano de piedra
                px(img, bx + 4, by + 5, sh)
                px(img, bx + 11, by + 9, sh)
                px(img, bx + 7, by + 12, hl)
                # Junta de mortero
                hline(img, bx, bx + 15, by + 15, grout)
                vline(img, bx + 15, by, by + 15, grout)


def draw_sidewalk(img, cx, cy, worn=False):
    """Baldosas de acera urbana paceña con bisel 3D y juntas nítidas."""
    ox, oy = cell_origin(cx, cy)
    rng = random.Random(100 + cx * 7 + cy)
    base = rgb("aba49c")
    hl = rgb("c4beba")
    sh = rgb("8c847c")
    grout = rgb("504a44")
    rect(img, ox, oy, ox + 31, oy + 31, base)
    for gy in (0, 16):
        for gx in (0, 16):
            rect(img, ox + gx, oy + gy, ox + gx + 15, oy + gy + 15, base)
            # Bisel de cada loseta
            hline(img, ox + gx + 1, ox + gx + 14, oy + gy + 1, hl)
            vline(img, ox + gx + 1, oy + gy + 1, oy + gy + 14, hl)
            hline(img, ox + gx + 2, ox + gx + 14, oy + gy + 14, sh)
            vline(img, ox + gx + 14, oy + gy + 2, oy + gy + 14, sh)
            # Junta oscura
            hline(img, ox + gx, ox + gx + 15, oy + gy + 15, grout)
            vline(img, ox + gx + 15, oy + gy, oy + gy + 15, grout)

    for _ in range(16 if not worn else 26):
        px(img, ox + rng.randint(2, 29), oy + rng.randint(2, 29), sh)
    if worn:
        # Grieta urbana sutil
        hline(img, ox + 5, ox + 11, oy + 8, grout)
        px(img, ox + 11, oy + 9, grout)
        px(img, ox + 12, oy + 10, grout)


def draw_cobble(img, cx, cy):
    ox, oy = cell_origin(cx, cy)
    rng = random.Random(211)
    rect(img, ox, oy, ox + 31, oy + 31, rgb("3a3c44"))
    for y in range(0, 32, 8):
        off = 4 if (y // 8) % 2 else 0
        for x in range(-off, 32, 8):
            c = rgb("464852") if rng.random() < 0.6 else rgb("525460")
            rect(img, max(ox, ox + x), oy + y, min(ox + 31, ox + x + 6), oy + y + 6, c)
            hline(img, max(ox, ox + x), min(ox + 31, ox + x + 7), oy + y + 7, rgb("26282e"))
            if 0 <= x + 7 < 32:
                vline(img, ox + x + 7, oy + y, oy + y + 6, rgb("26282e"))


def draw_asphalt(img, cx, cy, manhole=False, darker_box=False):
    """Asfalto urbano denso y oscuro con grano mineral y desgaste de tráfico."""
    ox, oy = cell_origin(cx, cy)
    rng = random.Random(300 + cx * 13 + cy)
    base = rgb("2a2d36") if darker_box else rgb("323640")
    speck1 = rgb("3e424e")
    speck2 = rgb("22242a")
    speck3 = rgb("484d5a")
    rect(img, ox, oy, ox + 31, oy + 31, base)
    for _ in range(55):
        r = rng.random()
        col = speck1 if r < 0.5 else (speck2 if r < 0.85 else speck3)
        px(img, ox + rng.randint(0, 31), oy + rng.randint(0, 31), col)
    if manhole:
        # Tapa de alcantarilla redonda de hierro fundido
        rect(img, ox + 9, oy + 9, ox + 22, oy + 22, rgb("1c1e22"))
        rect(img, ox + 11, oy + 11, ox + 20, oy + 20, rgb("484c56"))
        for y in range(oy + 12, oy + 20, 2):
            hline(img, ox + 12, ox + 19, y, rgb("222428"))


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
    """Cordones de acera 3D con piedra labrada, bisel claro y sombra proyectada (drop shadow)."""
    # cx = 0: Cordón Norte (Vereda arriba Y=0..12, Cordón Y=13..18, Sombra + Asfalto Y=19..31)
    ox0, oy0 = cell_origin(0, 1)
    # Vereda superior
    rect(img, ox0, oy0, ox0 + 31, oy0 + 11, rgb("aba49c"))
    hline(img, ox0, ox0 + 31, oy0 + 11, rgb("8c847c"))
    # Piedra del cordón con bisel
    rect(img, ox0, oy0 + 12, ox0 + 31, oy0 + 14, rgb("ece8e2"))  # Resalte blanco piedra
    rect(img, ox0, oy0 + 15, ox0 + 31, oy0 + 17, rgb("b8b2a8"))  # Cara frontal
    hline(img, ox0, ox0 + 31, oy0 + 18, rgb("58524a"))            # Filo inferior
    # Asfalto con sombra proyectada profunda
    rect(img, ox0, oy0 + 19, ox0 + 31, oy0 + 22, rgb("12141a"))  # Sombra negra profunda de la vereda
    rect(img, ox0, oy0 + 23, ox0 + 31, oy0 + 26, rgb("1c1e26"))  # Penumbra difusa
    rect(img, ox0, oy0 + 27, ox0 + 31, oy0 + 31, rgb("323640"))  # Asfalto calzada
    for x in range(ox0 + 2, ox0 + 30, 4):
        px(img, x, oy0 + 29, rgb("424652"))

    # cx = 1: Cordón Sur (Asfalto arriba Y=0..13, Cuneta Y=14..16, Cordón Y=17..22, Vereda Y=23..31)
    ox1, oy1 = cell_origin(1, 1)
    rect(img, ox1, oy1, ox1 + 31, oy1 + 13, rgb("323640"))        # Asfalto calzada
    rect(img, ox1, oy1 + 14, ox1 + 31, oy1 + 16, rgb("181a22"))  # Cuneta profunda
    # Cordón visto desde la calzada
    rect(img, ox1, oy1 + 17, ox1 + 31, oy1 + 19, rgb("8c847c"))  # Cara vertical
    rect(img, ox1, oy1 + 20, ox1 + 31, oy1 + 22, rgb("ece8e2"))  # Bisel superior piedra
    hline(img, ox1, ox1 + 31, oy1 + 22, rgb("6e665e"))
    # Vereda o paseo inferior
    rect(img, ox1, oy1 + 23, ox1 + 31, oy1 + 31, rgb("aba49c"))
    hline(img, ox1, ox1 + 31, oy1 + 27, rgb("8c847c"))
    for x in range(ox1 + 3, ox1 + 30, 5):
        px(img, x, oy1 + 29, rgb("c4beba"))

    # cx = 2: Cordón Oeste (Vertical)
    ox2, oy2 = cell_origin(2, 1)
    rect(img, ox2, oy2, ox2 + 11, oy2 + 31, rgb("aba49c"))
    vline(img, ox2 + 12, oy2, oy2 + 31, rgb("ece8e2"))
    rect(img, ox2 + 13, oy2, ox2 + 15, oy2 + 31, rgb("b8b2a8"))
    vline(img, ox2 + 16, oy2, oy2 + 31, rgb("58524a"))
    rect(img, ox2 + 17, oy2, ox2 + 20, oy2 + 31, rgb("14161c"))
    rect(img, ox2 + 21, oy2, ox2 + 31, oy2 + 31, rgb("323640"))

    # cx = 3: Cordón Este (Vertical)
    ox3, oy3 = cell_origin(3, 1)
    rect(img, ox3, oy3, ox3 + 10, oy3 + 31, rgb("323640"))
    rect(img, ox3 + 11, oy3, ox3 + 13, oy3 + 31, rgb("14161c"))
    vline(img, ox3 + 14, oy3, oy3 + 31, rgb("58524a"))
    rect(img, ox3 + 15, oy3, ox3 + 17, oy3 + 31, rgb("b8b2a8"))
    vline(img, ox3 + 18, oy3, oy3 + 31, rgb("ece8e2"))
    rect(img, ox3 + 19, oy3, ox3 + 31, oy3 + 31, rgb("aba49c"))

    # Tiles decorativos de plaza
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
