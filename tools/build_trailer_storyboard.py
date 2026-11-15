"""Generador de Storyboard y Keyframes Cinemáticos para el Trailer de Contra-Ruta.
Genera 19 fotogramas de alta resolución (1280x720, pixel art 16:9 escalado 2x nearest-neighbor)
cubriendo cada intervalo de 5 segundos de los 5 Actos del Trailer.
"""

import os
import math
import random
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "trailer", "frames")
os.makedirs(OUT_DIR, exist_ok=True)

FONT_PIXEL = os.path.join(ROOT, "assets", "fonts", "pixelify_sans", "pixelify_sans.ttf")
FONT_M5X7 = os.path.join(ROOT, "assets", "fonts", "m5x7", "m5x7.ttf")

def get_font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()

font_title = get_font(FONT_PIXEL, 24)
font_big = get_font(FONT_PIXEL, 18)
font_mid = get_font(FONT_M5X7, 24)
font_small = get_font(FONT_M5X7, 16)
font_tiny = get_font(FONT_M5X7, 12)

def save_frame(canvas, name):
    # canvas is 640x360
    # upscale 2x nearest neighbor to 1280x720
    hd = canvas.resize((1280, 720), Image.NEAREST)
    out_path = os.path.join(OUT_DIR, name)
    hd.save(out_path, format="PNG")
    print(f"Generado: {name} (1280x720)")

def get_sprite(rel_path):
    p = os.path.join(ROOT, rel_path)
    if os.path.exists(p):
        return Image.open(p).convert("RGBA")
    return None

def crop_frame(sheet, col, row, fw=32, fh=48):
    if sheet is None:
        return Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    x = col * fw
    y = row * fh
    return sheet.crop((x, y, x + fw, y + fh))

def apply_vignette(img, color=(0, 0, 0), strength=0.5):
    w, h = img.size
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    max_dist = math.sqrt((w/2)**2 + (h/2)**2)
    cx, cy = w / 2, h / 2
    r_start = min(w, h) * 0.35
    for r in range(int(r_start), int(max_dist), 4):
        ratio = max(0.0, (r - r_start) / (max_dist - r_start))
        alpha = int(255 * strength * (ratio ** 1.5))
        alpha = max(0, min(255, alpha))
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(color[0], color[1], color[2], alpha), width=5)
    return Image.alpha_composite(img, overlay)

# ==============================================================================
# ACTO 1: LA HERIDA Y EL ULTIMÁTUM (0:00 - 0:15)
# ==============================================================================

def build_shot_01():
    # 00:00 - 00:05 | Shot 01: El Aviso de Embargo en la Oscuridad
    # Close-up sobre la mesa de madera con té humeante y documento de embargo con sello rojo
    canvas = Image.new("RGBA", (640, 360), (18, 14, 20, 255))
    d = ImageDraw.Draw(canvas)
    
    # Textura de madera de la mesa
    for y in range(40, 360):
        shade = 38 + int(8 * math.sin(y * 0.15))
        d.line([(0, y), (640, y)], fill=(shade + 10, shade, shade - 8, 255))
    
    # Grano y vetas
    rng = random.Random(42)
    for _ in range(800):
        vx = rng.randint(0, 639)
        vy = rng.randint(50, 359)
        d.point((vx, vy), fill=(30, 22, 16, 180))

    # Luz cálida lateral de vela / lámpara de kerosene desde la izquierda
    lamp_overlay = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    dl = ImageDraw.Draw(lamp_overlay)
    for r in range(260, 20, -10):
        a = int(70 * (1.0 - r / 260.0))
        dl.ellipse([-100 - r, 180 - r, -100 + r, 180 + r], fill=(255, 190, 90, a))
    canvas = Image.alpha_composite(canvas, lamp_overlay)
    d = ImageDraw.Draw(canvas)

    # Documento de Embargo en el centro
    doc_x, doc_y = 170, 70
    doc_w, doc_h = 300, 220
    # Sombra del documento
    d.rectangle([doc_x + 6, doc_y + 8, doc_x + doc_w + 6, doc_y + doc_h + 8], fill=(12, 8, 10, 200))
    # Papel envejecido
    d.rectangle([doc_x, doc_y, doc_x + doc_w, doc_y + doc_h], fill=(235, 228, 210, 255))
    d.rectangle([doc_x + 4, doc_y + 4, doc_x + doc_w - 4, doc_y + doc_h - 4], outline=(200, 190, 170, 255), width=1)
    
    # Membrete
    d.text((doc_x + 25, doc_y + 16), "JUZGADO DE PARTIDO EN LO CIVIL - LA PAZ", fill=(40, 30, 25, 255), font=font_small)
    d.line([(doc_x + 20, doc_y + 36), (doc_x + doc_w - 20, doc_y + 36)], fill=(160, 140, 120, 255), width=1)
    
    # Título dramático en rojo
    d.text((doc_x + 28, doc_y + 45), "AVISO DE EMBARGO Y REMATE JUDICIAL", fill=(180, 20, 20, 255), font=font_mid)
    
    # Contenido
    d.text((doc_x + 20, doc_y + 80), "EJECUTANTE: INVERSIONES VALDIVIA S.A.", fill=(50, 40, 35, 255), font=font_small)
    d.text((doc_x + 20, doc_y + 102), "EJECUTADO: SINDICATO MIXTO DE TRANSPORTES 131", fill=(50, 40, 35, 255), font=font_small)
    d.text((doc_x + 20, doc_y + 124), "BIEN A EMBARGAR: VEHICULO MINIBUS TOYOTA HIACE", fill=(50, 40, 35, 255), font=font_small)
    
    # Sello rojo oficial en ángulo
    stamp_x, stamp_y = doc_x + 150, doc_y + 140
    d.rectangle([stamp_x, stamp_y, stamp_x + 130, stamp_y + 55], outline=(210, 30, 30, 220), width=2)
    d.text((stamp_x + 8, stamp_y + 6), "PLAZO PERENTORIO", fill=(210, 30, 30, 230), font=font_small)
    d.text((stamp_x + 10, stamp_y + 26), "DOMINGO 07:00 AM", fill=(220, 10, 10, 255), font=font_mid)

    # Taza de té humeante a la izquierda
    mug_x, mug_y = 75, 170
    d.ellipse([mug_x + 4, mug_y + 65, mug_x + 50, mug_y + 80], fill=(10, 8, 12, 160)) # sombra
    d.rectangle([mug_x + 8, mug_y + 15, mug_x + 46, mug_y + 70], fill=(210, 215, 220, 255)) # cuerpo
    d.ellipse([mug_x + 8, mug_y + 8, mug_x + 46, mug_y + 22], fill=(80, 50, 30, 255)) # té
    d.arc([mug_x + 36, mug_y + 25, mug_x + 58, mug_y + 55], 270, 90, fill=(180, 185, 190, 255), width=4) # asa
    # Humo suave
    for i in range(12):
        sy = mug_y - 5 - i * 5
        sx = mug_x + 25 + int(6 * math.sin(i * 0.8))
        d.ellipse([sx - 3, sy - 3, sx + 3, sy + 3], fill=(255, 255, 255, max(0, 120 - i * 10)))

    # Monedas de bolivianos sueltas
    d.ellipse([510, 230, 532, 246], fill=(215, 175, 55, 255), outline=(160, 120, 30, 255))
    d.ellipse([524, 238, 546, 254], fill=(225, 190, 70, 255), outline=(170, 130, 35, 255))

    # Viñeta oscura cinematográfica
    canvas = apply_vignette(canvas, strength=0.6)
    save_frame(canvas, "shot_01_aviso_embargo.png")

def build_shot_02():
    # 00:05 - 00:10 | Shot 02: Don Torrico y Samuel en el cuarto de San Pedro
    # Base: cuarto_samuel_ortografico.png con Torrico sentado y Samuel de pie
    bg = get_sprite("assets/sprites/cutscenes/cuarto_samuel_ortografico.png")
    if bg is None:
        bg = Image.new("RGBA", (640, 360), (40, 35, 30, 255))
    canvas = bg.copy()
    
    # Samuel de pie junto a la mesa
    sam_sheet = get_sprite("assets/sprites/characters/samuel_villca_32x48.png")
    sam_sprite = crop_frame(sam_sheet, 0, 0, 32, 48) # Frente serio
    # Escalar sutilmente a 48x72 para resaltar dramatismo en plano medio
    sam_large = sam_sprite.resize((48, 72), Image.NEAREST)
    
    # Don Torrico sentado
    tor_sheet = get_sprite("assets/sprites/characters/torrico_32x48.png")
    tor_sprite = crop_frame(tor_sheet, 0, 0, 32, 48)
    tor_large = tor_sprite.resize((48, 72), Image.NEAREST)
    
    # Colocar a Don Torrico sentado en la banqueta/silla
    canvas.paste(tor_large, (260, 155), tor_large)
    
    # Colocar a Samuel de pie al lado, puño firme
    canvas.paste(sam_large, (330, 140), sam_large)
    
    # Iluminación de atmósfera dramática
    overlay = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    # Luz desde la lámpara de la mesa
    od.ellipse([200, 100, 420, 280], fill=(255, 210, 120, 45))
    canvas = Image.alpha_composite(canvas, overlay)
    
    # Viñeta
    canvas = apply_vignette(canvas, strength=0.55)
    save_frame(canvas, "shot_02_torrico_desesperacion.png")

def build_shot_03():
    # 00:10 - 00:15 | Shot 03: Samuel descolgando la chamarra frente al Illimani
    # Base: cuarto_samuel_pov.png
    bg = get_sprite("assets/sprites/cutscenes/cuarto_samuel_pov.png")
    if bg is None:
        bg = Image.new("RGBA", (640, 360), (25, 20, 35, 255))
    canvas = bg.copy()
    
    # Silueta de Samuel en primer plano lateral descolgando la chamarra
    d = ImageDraw.Draw(canvas)
    # Destello crepuscular entrando por la ventana
    sun_glow = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sun_glow)
    sd.ellipse([220, 60, 480, 240], fill=(255, 140, 70, 60))
    canvas = Image.alpha_composite(canvas, sun_glow)

    # Detalle de la chamarra colgada
    cham = get_sprite("assets/sprites/props/chamarra_cuarto.png")
    if cham:
        cw, ch = cham.size
        canvas.paste(cham, (140, 110), cham)

    canvas = apply_vignette(canvas, strength=0.5)
    save_frame(canvas, "shot_03_decision_chamarra.png")

# ==============================================================================
# ACTO 2: LA CONSPIRACIÓN EN LAS CALLES DE LA PAZ (0:15 - 0:40)
# ==============================================================================

def build_shot_04():
    # 00:15 - 00:20 | Shot 04: Obelisco, anticuchera con humo y palomas
    canvas = Image.new("RGBA", (640, 360), (145, 160, 175, 255))
    d = ImageDraw.Draw(canvas)

    # Cielo paceño al atardecer
    for y in range(0, 140):
        t = y / 140.0
        r = int(220 * (1 - t) + 160 * t)
        g = int(140 * (1 - t) + 175 * t)
        b = int(120 * (1 - t) + 195 * t)
        d.line([(0, y), (640, y)], fill=(r, g, b, 255))

    # Silueta del Obelisco al fondo
    ob_x = 300
    d.polygon([(ob_x + 16, 30), (ob_x + 24, 30), (ob_x + 32, 190), (ob_x + 8, 190)], fill=(195, 190, 180, 255))
    d.polygon([(ob_x + 20, 15), (ob_x + 16, 30), (ob_x + 24, 30)], fill=(220, 215, 200, 255)) # punta piramidal

    # Acera y calzada de la plaza
    d.rectangle([0, 190, 640, 270], fill=(185, 180, 170, 255)) # acera amplia
    d.rectangle([0, 270, 640, 360], fill=(70, 72, 78, 255))    # calzada asfalto
    for x in range(0, 640, 60):
        d.rectangle([x, 310, x + 35, 316], fill=(225, 225, 215, 255)) # líneas de carril

    # Anticuchera con su puesto y brasero
    ant_sheet = get_sprite("assets/sprites/characters/anticuchera_32x48.png")
    if ant_sheet:
        ant = crop_frame(ant_sheet, 0, 0, 32, 48)
        canvas.paste(ant, (120, 195), ant)
    
    # Brasero con carbón encendido
    d.rectangle([155, 220, 185, 242], fill=(50, 45, 45, 255))
    d.rectangle([157, 220, 183, 225], fill=(240, 90, 20, 255)) # brasas
    # Humo denso subiendo
    rng = random.Random(131)
    for i in range(25):
        hy = 215 - i * 6
        hx = 170 + int(12 * math.sin(i * 0.6)) + rng.randint(-4, 4)
        hr = 5 + int(i * 0.9)
        d.ellipse([hx - hr, hy - hr, hx + hr, hy + hr], fill=(240, 240, 245, max(0, 130 - i * 5)))

    # Palomas levantando vuelo
    paloma = get_sprite("assets/sprites/characters/paloma_prado.png")
    if paloma:
        for px, py in [(220, 180), (245, 160), (275, 145), (290, 170), (210, 205)]:
            canvas.paste(paloma, (px, py), paloma)

    # Dos prestamistas vigilando en la esquina derecha
    ofi_sheet = get_sprite("assets/sprites/characters/oficinista_32x48.png")
    if ofi_sheet:
        guard1 = crop_frame(ofi_sheet, 0, 2, 32, 48) # perfil
        canvas.paste(guard1, (480, 190), guard1)
        guard2 = crop_frame(ofi_sheet, 1, 2, 32, 48)
        canvas.paste(guard2, (515, 192), guard2)

    canvas = apply_vignette(canvas, strength=0.45)
    save_frame(canvas, "shot_04_obelisco_anticuchera.png")

def build_shot_05():
    # 00:20 - 00:25 | Shot 05: El Prado con la Cebra Vial y el Minibús 131
    canvas = Image.new("RGBA", (640, 360), (160, 175, 190, 255))
    d = ImageDraw.Draw(canvas)

    # Fachadas de El Prado en la acera norte (Cine Monje y Brosso)
    cine = get_sprite("assets/sprites/props/city/cine_monje.png")
    brosso = get_sprite("assets/sprites/props/city/heladeria_brosso.png")
    disco = get_sprite("assets/sprites/props/city/edif_16julio_discolandia.png")

    if disco:
        canvas.paste(disco, (0, 160 - disco.height), disco)
    if brosso:
        canvas.paste(brosso, (216, 160 - brosso.height), brosso)
    if cine:
        canvas.paste(cine, (360, 160 - cine.height), cine)

    # Acera y calzada
    d.rectangle([0, 160, 640, 210], fill=(210, 206, 196, 255)) # acera ancha
    d.rectangle([0, 210, 640, 360], fill=(62, 64, 70, 255))    # 6 carriles de asfalto

    # Paso de cebra blanco
    cross_x = 240
    for y in range(215, 355, 18):
        d.rectangle([cross_x, y, cross_x + 90, y + 10], fill=(240, 240, 245, 255))

    # Cebra Vial paceña en medio del paso con paleta PARE
    cebra_sheet = get_sprite("assets/sprites/characters/cebra_vial_32x48.png")
    if cebra_sheet:
        cebra = crop_frame(cebra_sheet, 0, 0, 32, 48)
        canvas.paste(cebra, (cross_x + 30, 240), cebra)
        # Paleta octogonal roja de PARE
        d.polygon([(cross_x + 65, 242), (cross_x + 75, 242), (cross_x + 80, 247), (cross_x + 80, 257),
                   (cross_x + 75, 262), (cross_x + 65, 262), (cross_x + 60, 257), (cross_x + 60, 247)], fill=(210, 25, 25, 255))
        d.line([(cross_x + 70, 262), (cross_x + 70, 280)], fill=(120, 120, 120, 255), width=2)
        d.text((cross_x + 63, 248), "PARE", fill=(255, 255, 255, 255), font=font_tiny)

    # Minibús 131 (blanco y celeste) detenido ante la cebra
    mini = get_sprite("assets/sprites/vehicles/minibus_1.png")
    if mini:
        canvas.paste(mini, (80, 230), mini)

    # Taxi trufi y PumaKatari
    taxi = get_sprite("assets/sprites/vehicles/taxi_1.png")
    if taxi:
        canvas.paste(taxi, (380, 250), taxi)
    puma = get_sprite("assets/sprites/vehicles/pumakatari.png")
    if puma:
        canvas.paste(puma, (460, 215), puma)

    canvas = apply_vignette(canvas, strength=0.35)
    save_frame(canvas, "shot_05_prado_cebra_trafico.png")

def build_shot_06():
    # 00:25 - 00:30 | Shot 06: Cafetería Doña Julia - rutina de Samuel
    bg = get_sprite("assets/sprites/environments/tienda_julia_interior.png")
    if bg is None:
        bg = Image.new("RGBA", (640, 360), (45, 35, 30, 255))
    canvas = bg.copy()

    # Mostrador y vitrina
    mostrador = get_sprite("assets/sprites/props/city/tienda_mostrador.png")
    vitrina = get_sprite("assets/sprites/props/city/tienda_vitrina.png")
    cafetera = get_sprite("assets/sprites/props/city/tienda_cafetera.png")
    mesa = get_sprite("assets/sprites/props/city/tienda_mesa.png")

    if vitrina:
        canvas.paste(vitrina, (80, 120), vitrina)
    if mostrador:
        canvas.paste(mostrador, (160, 120), mostrador)
    if cafetera:
        canvas.paste(cafetera, (180, 95), cafetera)
    if mesa:
        canvas.paste(mesa, (380, 190), mesa)
        canvas.paste(mesa, (500, 190), mesa)

    # Doña Julia tras el mostrador
    jul_sheet = get_sprite("assets/sprites/characters/julia_32x48.png")
    if jul_sheet:
        julia = crop_frame(jul_sheet, 0, 0, 32, 48)
        canvas.paste(julia, (200, 95), julia)

    # Samuel con bandeja en mano caminando hacia las mesas
    sam_sheet = get_sprite("assets/sprites/characters/samuel_villca_32x48.png")
    if sam_sheet:
        sam = crop_frame(sam_sheet, 0, 3, 32, 48) # caminando a la derecha
        canvas.paste(sam, (300, 185), sam)
        # Bandeja con tazas
        d = ImageDraw.Draw(canvas)
        d.ellipse([325, 202, 345, 208], fill=(190, 190, 200, 255), outline=(100, 100, 110, 255))
        d.rectangle([330, 196, 335, 203], fill=(230, 230, 230, 255))
        d.rectangle([337, 196, 342, 203], fill=(230, 230, 230, 255))

    # Cliente oficinista sentado tomando café
    ofi_sheet = get_sprite("assets/sprites/characters/oficinista_32x48.png")
    if ofi_sheet:
        ofi = crop_frame(ofi_sheet, 0, 2, 32, 48)
        canvas.paste(ofi, (400, 175), ofi)

    canvas = apply_vignette(canvas, strength=0.4)
    save_frame(canvas, "shot_06_cafeteria_julia_rutina.png")

def build_shot_07():
    # 00:30 - 00:35 | Shot 07: Contador Méndez - descuido del saco y llavero dorado
    canvas = Image.new("RGBA", (640, 360), (35, 28, 26, 255))
    d = ImageDraw.Draw(canvas)

    # Mostrador de mármol en primer plano
    d.rectangle([0, 180, 640, 360], fill=(195, 190, 180, 255))
    # Veteado de mármol
    for i in range(12):
        d.line([(i * 55, 180), (i * 55 + 80, 360)], fill=(175, 170, 160, 180), width=2)
    d.line([(0, 180), (640, 180)], fill=(225, 220, 210, 255), width=3)

    # Perchero de madera en primer plano a la izquierda con el saco de alpaca
    saco = get_sprite("assets/sprites/items/saco_mostrador.png")
    if saco:
        # Escalar a plano medio de detalle
        sw, sh = saco.size
        saco_mid = saco.resize((sw * 3, sh * 3), Image.NEAREST)
        canvas.paste(saco_mid, (120, 70), saco_mid)
    else:
        # Perchero procedural si no existe
        d.rectangle([170, 50, 180, 320], fill=(70, 45, 30, 255))
        d.polygon([(110, 100), (240, 100), (220, 240), (130, 240)], fill=(90, 65, 45, 255)) # saco café

    # Llavero dorado asomando del bolsillo del saco con resplandor
    llave = get_sprite("assets/sprites/items/llavero_dorado.png")
    if llave:
        lw, lh = llave.size
        llave_big = llave.resize((lw * 3, lh * 3), Image.NEAREST)
        canvas.paste(llave_big, (190, 150), llave_big)
    
    # Destello de brillo sobre el llavero
    glint = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glint)
    gx, gy = 215, 175
    gd.line([(gx - 16, gy), (gx + 16, gy)], fill=(255, 245, 180, 240), width=2)
    gd.line([(gx, gy - 16), (gx, gy + 16)], fill=(255, 245, 180, 240), width=2)
    gd.ellipse([gx - 6, gy - 6, gx + 6, gy + 6], fill=(255, 255, 220, 255))
    canvas = Image.alpha_composite(canvas, glint)

    # Contador Méndez al fondo limpiándose la manga de café en el espejo / mostrador
    mendez_sheet = get_sprite("assets/sprites/characters/contador_sin_saco_32x48.png")
    if mendez_sheet:
        mendez = crop_frame(mendez_sheet, 0, 0, 32, 48)
        mendez_sc = mendez.resize((64, 96), Image.NEAREST)
        canvas.paste(mendez_sc, (380, 85), mendez_sc)
        # Mancha oscura de café en su manga
        d = ImageDraw.Draw(canvas)
        d.ellipse([420, 125, 432, 138], fill=(60, 35, 20, 230))

    canvas = apply_vignette(canvas, strength=0.5)
    save_frame(canvas, "shot_07_mendez_accidente_saco.png")

def build_shot_08():
    # 00:35 - 00:40 | Shot 08: Macro de la Llave Maestra sobre Papel Milimetrado
    canvas = Image.new("RGBA", (640, 360), (20, 25, 30, 255))
    d = ImageDraw.Draw(canvas)

    # Hoja de papel milimetrado en el centro
    pw, ph = 460, 280
    px, py = 90, 40
    d.rectangle([px, py, px + pw, py + ph], fill=(235, 242, 248, 255))
    
    # Cuadrícula milimétrica azul cian
    for gx in range(px, px + pw, 8):
        col = (140, 190, 225, 255) if (gx - px) % 40 == 0 else (195, 220, 240, 255)
        w = 2 if (gx - px) % 40 == 0 else 1
        d.line([(gx, py), (gx, py + ph)], fill=col, width=w)
    for gy in range(py, py + ph, 8):
        col = (140, 190, 225, 255) if (gy - py) % 40 == 0 else (195, 220, 240, 255)
        w = 2 if (gy - py) % 40 == 0 else 1
        d.line([(px, gy), (px + pw, gy)], fill=col, width=w)

    # La llave maestra dorada en macro 6x
    llave = get_sprite("assets/sprites/items/llave_maestra.png")
    if llave:
        lw, lh = llave.size
        llave_macro = llave.resize((lw * 8, lh * 8), Image.NEAREST)
        # Sombra de la llave
        canvas.paste(Image.new("RGBA", llave_macro.size, (15, 25, 40, 120)), (262, 126), llave_macro)
        canvas.paste(llave_macro, (256, 120), llave_macro)

    # Cotas de medición técnica en rojo
    d.line([(256, 100), (384, 100)], fill=(210, 30, 30, 255), width=2)
    d.line([(256, 94), (256, 106)], fill=(210, 30, 30, 255), width=2)
    d.line([(384, 94), (384, 106)], fill=(210, 30, 30, 255), width=2)
    d.text((290, 80), "42.5 mm", fill=(210, 30, 30, 255), font=font_small)

    d.line([(400, 120), (400, 248)], fill=(210, 30, 30, 255), width=2)
    d.line([(394, 120), (406, 120)], fill=(210, 30, 30, 255), width=2)
    d.line([(394, 248), (406, 248)], fill=(210, 30, 30, 255), width=2)
    d.text((412, 175), "CHUBB 6P", fill=(210, 30, 30, 255), font=font_small)

    # Superposición de interfaz de visor de cámara fotográfica espía (HUD)
    # Retícula de enfoque central
    cx, cy = 320, 180
    d.line([(cx - 30, cy), (cx - 10, cy)], fill=(255, 255, 255, 220), width=2)
    d.line([(cx + 10, cy), (cx + 30, cy)], fill=(255, 255, 255, 220), width=2)
    d.line([(cx, cy - 30), (cx, cy - 10)], fill=(255, 255, 255, 220), width=2)
    d.line([(cx, cy + 10), (cx, cy + 30)], fill=(255, 255, 255, 220), width=2)
    # Esquinas del visor
    for ex, ey, sx, sy in [(30, 30, 1, 1), (610, 30, -1, 1), (30, 330, 1, -1), (610, 330, -1, -1)]:
        d.line([(ex, ey), (ex + 30 * sx, ey)], fill=(255, 255, 255, 200), width=3)
        d.line([(ex, ey), (ex, ey + 30 * sy)], fill=(255, 255, 255, 200), width=3)
    
    # Datos de captura
    d.text((50, 40), "[REC] MACRO 1:1", fill=(230, 40, 40, 255), font=font_small)
    d.text((500, 40), "ISO 400  1/250s", fill=(240, 240, 240, 220), font=font_small)
    d.text((50, 310), "16:42:15 - JUEVES", fill=(240, 240, 240, 220), font=font_small)

    canvas = apply_vignette(canvas, strength=0.6)
    save_frame(canvas, "shot_08_foto_llave_milimetrada.png")

# ==============================================================================
# ACTO 3: EL BARRIO COLONIAL Y EL PACTO CLANDESTINO (0:40 - 0:55)
# ==============================================================================

def build_shot_09():
    # 00:40 - 00:45 | Shot 09: Calle Linares nocturna bajo las sombrillas de colores
    canvas = Image.new("RGBA", (640, 360), (16, 20, 32, 255))
    d = ImageDraw.Draw(canvas)

    # Cielo nocturno paceño con azul profundo
    for y in range(0, 180):
        t = y / 180.0
        d.line([(0, y), (640, y)], fill=(int(12 + 10*t), int(16 + 14*t), int(28 + 20*t), 255))

    # Casonas coloniales con balcones tallados a ambos lados
    casona = get_sprite("assets/sprites/props/linares/casona_balcon_tallado.png")
    typica = get_sprite("assets/sprites/props/linares/cafe_typica_mundo.png")
    ferret = get_sprite("assets/sprites/props/linares/ferreteria_tuerca_oro.png")

    if casona:
        canvas.paste(casona, (0, 190 - casona.height), casona)
    if ferret:
        canvas.paste(ferret, (190, 190 - ferret.height), ferret)
    if typica:
        canvas.paste(typica, (410, 190 - typica.height), typica)

    # Pavimento de adoquines coloniales mojados reflejando las luces
    d.rectangle([0, 190, 640, 360], fill=(42, 45, 52, 255))
    for y in range(195, 360, 10):
        for x in range(0, 640, 18):
            off = 9 if (y // 10) % 2 == 0 else 0
            d.rectangle([x + off, y, x + off + 16, y + 8], outline=(30, 32, 38, 255), width=1)
            # Reflejo especular húmedo
            if (x + y) % 35 == 0:
                d.line([(x + off + 3, y + 2), (x + off + 13, y + 2)], fill=(120, 110, 130, 180))

    # Techo flotante de sombrillas de colores iluminadas desde arriba
    canopy = get_sprite("assets/sprites/props/linares/aguayo_canopy.png")
    if canopy:
        canvas.paste(canopy, (60, 20), canopy)
        canvas.paste(canopy, (360, 20), canopy)

    # Sombrillas suspendidas en perspectiva
    colors = [(235, 60, 80), (245, 190, 40), (40, 170, 220), (160, 80, 200), (50, 200, 120)]
    for row, y in enumerate([50, 75, 100]):
        for col, x in enumerate(range(70, 580, 75)):
            c = colors[(col + row) % len(colors)]
            d.arc([x, y, x + 50, y + 40], 180, 360, fill=c, width=8)
            d.line([(x + 25, y + 20), (x + 25, y + 35)], fill=(80, 70, 60, 255), width=2)

    # Faroles coloniales emitiendo conos de luz dorada
    light_layer = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    ld = ImageDraw.Draw(light_layer)
    for fx in [140, 340, 540]:
        ld.ellipse([fx - 80, 160, fx + 80, 300], fill=(255, 200, 90, 45))
        d.rectangle([fx - 4, 150, fx + 4, 165], fill=(255, 220, 100, 255)) # foco
    canvas = Image.alpha_composite(canvas, light_layer)

    canvas = apply_vignette(canvas, strength=0.55)
    save_frame(canvas, "shot_09_calle_linares_sombrillas.png")

def build_shot_10():
    # 00:45 - 00:50 | Shot 10: La Mirilla de Hierro de El Choco y las Chispas del Torno
    canvas = Image.new("RGBA", (640, 360), (22, 18, 16, 255))
    d = ImageDraw.Draw(canvas)

    # Portón colonial de madera oscura y remaches de hierro
    for x in range(0, 640, 64):
        d.rectangle([x, 0, x + 60, 360], fill=(45, 32, 24, 255))
        d.line([(x + 60, 0), (x + 60, 360)], fill=(20, 14, 10, 255), width=4)
        for y in range(40, 360, 60):
            d.ellipse([x + 30 - 4, y - 4, x + 30 + 4, y + 4], fill=(80, 75, 70, 255)) # clavo de hierro

    # Marco de la mirilla de hierro en el centro
    mx, my = 180, 90
    mw, mh = 280, 180
    d.rectangle([mx - 12, my - 12, mx + mw + 12, my + mh + 12], fill=(60, 58, 55, 255)) # marco hierro
    d.rectangle([mx, my, mx + mw, my + mh], fill=(10, 8, 8, 255)) # interior oscuro

    # Rejas verticales de la mirilla
    for rx in range(mx + 35, mx + mw, 40):
        d.line([(rx, my), (rx, my + mh)], fill=(90, 88, 85, 255), width=6)

    # Detrás de las rejas: El Choco con gafas protectoras y torno
    choco_sheet = get_sprite("assets/sprites/characters/choco_32x48.png")
    if choco_sheet:
        choco = crop_frame(choco_sheet, 0, 2, 32, 48) # perfil
        choco_large = choco.resize((80, 120), Image.NEAREST)
        canvas.paste(choco_large, (mx + 40, my + 30), choco_large)

    # Lluvia de chispas anaranjadas y amarillas saliendo del torno
    sparks = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sparks)
    # Resplandor central de la muela abrasiva
    sd.ellipse([mx + 150, my + 80, mx + 210, my + 140], fill=(255, 240, 180, 160))
    rng = random.Random(777)
    for _ in range(120):
        sx = mx + 180
        sy = my + 110
        angle = rng.uniform(-0.8, 1.2)
        dist = rng.uniform(20, 120)
        ex = sx + int(dist * math.cos(angle))
        ey = sy + int(dist * math.sin(angle))
        col = (255, rng.randint(180, 255), rng.randint(40, 90), 255)
        sd.line([(sx, sy), (ex, ey)], fill=col, width=rng.choice([1, 2]))
    canvas = Image.alpha_composite(canvas, sparks)

    canvas = apply_vignette(canvas, strength=0.6)
    save_frame(canvas, "shot_10_mirilla_choco_chispas.png")

def build_shot_11():
    # 00:50 - 00:55 | Shot 11: Entrega de la Llave Maestra y Equipamiento
    canvas = Image.new("RGBA", (640, 360), (28, 22, 18, 255))
    d = ImageDraw.Draw(canvas)

    # Mesa de trabajo rústica con marcas de herramientas
    for y in range(0, 360, 4):
        d.line([(0, y), (640, y)], fill=(40 + (y % 8), 30 + (y % 6), 22, 255))

    # Plano desplegado de Pura Pura (croquis)
    croquis = get_sprite("assets/sprites/props/croquis_cuarto_ampliado.png")
    if croquis:
        cw, ch = croquis.size
        croquis_sc = croquis.resize((cw * 2, ch * 2), Image.NEAREST)
        canvas.paste(croquis_sc, (60, 40), croquis_sc)
    else:
        # Plano azul técnico procedural
        d.rectangle([60, 40, 360, 310], fill=(25, 60, 110, 255), outline=(180, 210, 245, 255), width=2)
        d.text((80, 60), "GALPON FERROVIARIO PURA PURA - 03:00 AM", fill=(220, 235, 255, 255), font=font_small)

    # Alicate aislado de corte
    alicate = get_sprite("assets/sprites/items/alicate.png")
    if alicate:
        aw, ah = alicate.size
        alicate_sc = alicate.resize((aw * 3, ah * 3), Image.NEAREST)
        canvas.paste(alicate_sc, (380, 60), alicate_sc)

    # Linterna táctica regulada
    linterna = get_sprite("assets/sprites/items/linterna.png")
    if linterna:
        lw, lh = linterna.size
        linterna_sc = linterna.resize((lw * 3, lh * 3), Image.NEAREST)
        canvas.paste(linterna_sc, (420, 150), linterna_sc)

    # Llave maestra de bronce recién forjada en el centro sobre el plano
    llave = get_sprite("assets/sprites/items/llave_maestra.png")
    if llave:
        lw, lh = llave.size
        llave_sc = llave.resize((lw * 6, lh * 6), Image.NEAREST)
        # Sombra
        canvas.paste(Image.new("RGBA", llave_sc.size, (10, 15, 25, 160)), (285, 175), llave_sc)
        canvas.paste(llave_sc, (280, 170), llave_sc)

    # Resplandor de bronce sobre la llave
    d.text((260, 275), "COPIA EXACTA TEMPLADA", fill=(255, 225, 120, 255), font=font_mid)

    canvas = apply_vignette(canvas, strength=0.55)
    save_frame(canvas, "shot_11_entrega_llave_equipamiento.png")

# ==============================================================================
# ACTO 4: LA INFILTRACIÓN NOCTURNA EN PURA PURA (0:55 - 1:15)
# ==============================================================================

def build_shot_12():
    # 00:55 - 01:00 | Shot 12: Patio Ferroviario de Pura Pura con Niebla y Reflector
    canvas = Image.new("RGBA", (640, 360), (14, 18, 28, 255))
    d = ImageDraw.Draw(canvas)

    # Suelo de balasto y rieles de tren oxidados
    d.rectangle([0, 180, 640, 360], fill=(32, 34, 40, 255))
    # Rieles paralelos
    for ry in [210, 235, 280, 305]:
        d.line([(0, ry), (640, ry)], fill=(85, 75, 70, 255), width=3)
        d.line([(0, ry + 1), (640, ry + 1)], fill=(120, 110, 100, 255), width=1) # brillo superior
    for rx in range(0, 640, 24):
        for ry in [210, 280]:
            d.rectangle([rx, ry - 3, rx + 14, ry + 28], fill=(50, 42, 36, 255)) # durmientes

    # Silueta de vagón de carga oxidado en el fondo izquierdo
    d.rectangle([30, 90, 260, 205], fill=(42, 28, 24, 255))
    d.rectangle([40, 100, 250, 195], fill=(65, 38, 30, 255), outline=(25, 16, 12, 255), width=2)
    d.text((50, 110), "F.C.B. - VALDIVIA S.A.", fill=(110, 80, 65, 255), font=font_small)

    # Poste con Reflector de Vigilancia y cono de luz barriendo el terreno
    reflector_layer = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    rd = ImageDraw.Draw(reflector_layer)
    # Cono volumétrico de luz
    rd.polygon([(520, 40), (220, 360), (460, 360)], fill=(220, 240, 255, 60))
    rd.ellipse([200, 320, 480, 360], fill=(240, 250, 255, 90)) # mancha en el suelo
    canvas = Image.alpha_composite(canvas, reflector_layer)

    # Niebla andina baja
    fog_layer = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fog_layer)
    rng = random.Random(333)
    for _ in range(60):
        fx = rng.randint(0, 640)
        fy = rng.randint(220, 350)
        fr = rng.randint(25, 65)
        fd.ellipse([fx - fr, fy - int(fr*0.4), fx + fr, fy + int(fr*0.4)], fill=(180, 195, 215, 35))
    canvas = Image.alpha_composite(canvas, fog_layer)

    # Silueta de Samuel agazapado en la sombra del vagón
    sam_sheet = get_sprite("assets/sprites/characters/samuel_noche_32x48.png")
    if sam_sheet is None:
        sam_sheet = get_sprite("assets/sprites/characters/samuel_villca_32x48.png")
    if sam_sheet:
        sam = crop_frame(sam_sheet, 0, 3, 32, 48)
        canvas.paste(sam, (260, 175), sam)

    canvas = apply_vignette(canvas, strength=0.6)
    save_frame(canvas, "shot_12_purapura_niebla_patio.png")

def build_shot_13():
    # 01:00 - 01:05 | Shot 13: Sabotaje de la Caja de Fusibles con Chispazo
    canvas = Image.new("RGBA", (640, 360), (15, 18, 22, 255))
    d = ImageDraw.Draw(canvas)

    # Muro de ladrillo visto industrial
    for y in range(0, 360, 14):
        off = 16 if (y // 14) % 2 == 0 else 0
        for x in range(-20, 660, 32):
            d.rectangle([x + off, y, x + off + 30, y + 12], fill=(65, 45, 40, 255), outline=(25, 20, 20, 255), width=1)

    # Caja de fusibles industrial abierta en primer plano
    bx, by = 180, 60
    bw, bh = 280, 240
    d.rectangle([bx, by, bx + bw, by + bh], fill=(80, 85, 90, 255), outline=(40, 42, 45, 255), width=4)
    # Puerta abierta hacia la izquierda
    d.polygon([(bx, by), (bx - 70, by - 20), (bx - 70, by + bh - 20), (bx, by + bh)], fill=(65, 70, 75, 255))
    
    # Interior con cables gruesos y fusibles
    d.rectangle([bx + 16, by + 16, bx + bw - 16, by + bh - 16], fill=(30, 32, 35, 255))
    # Barras de contacto
    for fy in range(by + 40, by + bh - 40, 50):
        d.rectangle([bx + 40, fy, bx + bw - 40, fy + 30], fill=(180, 120, 40, 255)) # cobre
        d.rectangle([bx + 80, fy + 4, bx + 140, fy + 26], fill=(220, 220, 220, 255)) # cartuchos cerámica

    # Alicate cortando el cable principal
    alicate = get_sprite("assets/sprites/items/alicate.png")
    if alicate:
        aw, ah = alicate.size
        alicate_sc = alicate.resize((aw * 5, ah * 5), Image.NEAREST)
        canvas.paste(alicate_sc, (bx + 110, by + 75), alicate_sc)

    # Chispazo eléctrico azul y blanco violento (arco voltaico)
    sparks = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sparks)
    cx, cy = bx + 160, by + 120
    # Resplandor azul
    sd.ellipse([cx - 90, cy - 90, cx + 90, cy + 90], fill=(60, 140, 255, 120))
    sd.ellipse([cx - 40, cy - 40, cx + 40, cy + 40], fill=(220, 245, 255, 240))
    # Relámpagos ramificados
    rng = random.Random(999)
    for _ in range(40):
        angle = rng.uniform(0, 2 * math.pi)
        length = rng.uniform(40, 150)
        ex = cx + int(length * math.cos(angle))
        ey = cy + int(length * math.sin(angle))
        sd.line([(cx, cy), (ex, ey)], fill=(200, 230, 255, 255), width=rng.choice([1, 2, 3]))
    canvas = Image.alpha_composite(canvas, sparks)

    canvas = apply_vignette(canvas, strength=0.65)
    save_frame(canvas, "shot_13_sabotaje_caja_fusibles.png")

def build_shot_14():
    # 01:05 - 01:10 | Shot 14: Distracción del Perro Guardián con Carne y Señuelo
    canvas = Image.new("RGBA", (640, 360), (12, 16, 22, 255))
    d = ImageDraw.Draw(canvas)

    # Callejón entre dos contenedores industriales de carga
    # Contenedor izquierdo (rojo óxido)
    d.rectangle([0, 40, 180, 360], fill=(85, 35, 30, 255))
    for x in range(20, 180, 25):
        d.line([(x, 40), (x, 360)], fill=(55, 20, 16, 255), width=3)
    # Contenedor derecho (azul gastado)
    d.rectangle([460, 40, 640, 360], fill=(28, 48, 75, 255))
    for x in range(480, 640, 25):
        d.line([(x, 40), (x, 360)], fill=(16, 30, 50, 255), width=3)

    # Suelo de tierra y grava
    d.rectangle([180, 160, 460, 360], fill=(30, 28, 32, 255))

    # Perro guardián inclinado comiendo el filete de carne
    dog_sheet = get_sprite("assets/sprites/characters/perro_guardian_32x32.png")
    if dog_sheet is None:
        dog_sheet = get_sprite("assets/sprites/characters/perro_32x32.png")
    if dog_sheet:
        dog = crop_frame(dog_sheet, 0, 0, 32, 32)
        dog_sc = dog.resize((56, 56), Image.NEAREST)
        canvas.paste(dog_sc, (280, 220), dog_sc)

    # Trozo de carne en el suelo
    carne = get_sprite("assets/sprites/items/carne.png")
    if carne:
        cw, ch = carne.size
        carne_sc = carne.resize((cw * 2, ch * 2), Image.NEAREST)
        canvas.paste(carne_sc, (325, 248), carne_sc)

    # Señuelo sonoro (despertador mecánico) haciendo tic-tac junto al contenedor
    senuelo = get_sprite("assets/sprites/items/senuelo.png")
    if senuelo:
        sw, sh = senuelo.size
        senuelo_sc = senuelo.resize((sw * 2, sh * 2), Image.NEAREST)
        canvas.paste(senuelo_sc, (420, 250), senuelo_sc)
        # Ondas de sonido
        d.arc([410, 235, 450, 275], 300, 60, fill=(240, 220, 120, 180), width=2)
        d.arc([400, 225, 460, 285], 300, 60, fill=(240, 220, 120, 120), width=2)

    # Sombra sigilosa de Samuel deslizándose al fondo
    sam_sheet = get_sprite("assets/sprites/characters/samuel_noche_32x48.png")
    if sam_sheet is None:
        sam_sheet = get_sprite("assets/sprites/characters/samuel_villca_32x48.png")
    if sam_sheet:
        sam = crop_frame(sam_sheet, 0, 3, 32, 48)
        canvas.paste(sam, (210, 150), sam)

    canvas = apply_vignette(canvas, strength=0.6)
    save_frame(canvas, "shot_14_distraccion_perro_senuelo.png")

def build_shot_15():
    # 01:10 - 01:15 | Shot 15: La Bóveda de Valdivia y la Carpeta Roja
    canvas = Image.new("RGBA", (640, 360), (14, 12, 16, 255))
    d = ImageDraw.Draw(canvas)

    # Paredes del despacho blindado en penumbra
    d.rectangle([0, 0, 640, 360], fill=(22, 18, 24, 255))

    # Caja fuerte pesada empotrada
    cf_x, cf_y = 170, 40
    cf_w, cf_h = 300, 280
    d.rectangle([cf_x, cf_y, cf_x + cf_w, cf_y + cf_h], fill=(45, 48, 52, 255), outline=(25, 26, 30, 255), width=6)
    
    # Puerta circular masiva abierta hacia la derecha
    d.polygon([(cf_x + cf_w, cf_y), (cf_x + cf_w + 90, cf_y + 30), (cf_x + cf_w + 90, cf_y + cf_h - 30), (cf_x + cf_w, cf_y + cf_h)], fill=(65, 70, 78, 255))
    # Dial cromado en la puerta
    d.ellipse([cf_x + cf_w + 30, cf_y + 110, cf_x + cf_w + 60, cf_y + 140], fill=(160, 165, 175, 255))

    # Interior reforzado de la caja fuerte
    d.rectangle([cf_x + 18, cf_y + 18, cf_x + cf_w - 18, cf_y + cf_h - 18], fill=(12, 14, 16, 255))
    # Estantes de acero
    d.line([(cf_x + 18, cf_y + 140), (cf_x + cf_w - 18, cf_y + 140)], fill=(70, 75, 80, 255), width=4)

    # Haz de luz concentrado de la linterna de Samuel sobre el estante central
    light_layer = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    ld = ImageDraw.Draw(light_layer)
    # Cono de linterna desde la esquina inferior izquierda
    ld.polygon([(0, 360), (cf_x + 60, cf_y + 80), (cf_x + 220, cf_y + 200)], fill=(245, 250, 255, 75))
    ld.ellipse([cf_x + 60, cf_y + 80, cf_x + 220, cf_y + 200], fill=(255, 255, 255, 110))
    canvas = Image.alpha_composite(canvas, light_layer)

    # Carpeta Roja de documentos en el estante
    carpeta = get_sprite("assets/sprites/items/carpeta_roja.png")
    if carpeta:
        cw, ch = carpeta.size
        carp_sc = carpeta.resize((cw * 3, ch * 3), Image.NEAREST)
        canvas.paste(carp_sc, (cf_x + 80, cf_y + 90), carp_sc)
    else:
        d = ImageDraw.Draw(canvas)
        d.rectangle([cf_x + 80, cf_y + 90, cf_x + 150, cf_y + 135], fill=(190, 25, 25, 255), outline=(240, 200, 60, 255), width=2)
        d.text((cf_x + 85, cf_y + 105), "LINEA 131", fill=(255, 255, 255, 255), font=font_tiny)

    # Llave maestra todavía insertada en la cerradura secundaria
    d.text((cf_x + 40, cf_y + 240), "CERRADURA BYPASSEADA CON EXITO", fill=(90, 220, 110, 255), font=font_small)

    canvas = apply_vignette(canvas, strength=0.6)
    save_frame(canvas, "shot_15_boveda_carpeta_roja.png")

# ==============================================================================
# ACTO 5: EL CLÍMAX, LA FUGA Y CONTRA-RUTA (1:15 - 1:35)
# ==============================================================================

def build_shot_16():
    # 01:15 - 01:20 | Shot 16: ¡Alarma! Salto desde la pasarela industrial hacia el minibús
    canvas = Image.new("RGBA", (640, 360), (25, 12, 14, 255))
    d = ImageDraw.Draw(canvas)

    # Luces rojas de alarma estroboscópica tiñendo el galpón
    alarm_layer = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    ad = ImageDraw.Draw(alarm_layer)
    ad.rectangle([0, 0, 640, 360], fill=(220, 20, 20, 50))
    # Destellos de balizas
    for bx in [120, 520]:
        ad.ellipse([bx - 140, 30, bx + 140, 210], fill=(255, 40, 40, 90))
    canvas = Image.alpha_composite(canvas, alarm_layer)
    d = ImageDraw.Draw(canvas)

    # Pasarela industrial superior (catwalk)
    d.rectangle([0, 90, 400, 105], fill=(55, 58, 62, 255))
    # Barandilla
    d.line([(0, 65), (380, 65)], fill=(120, 125, 130, 255), width=3)
    for px in range(0, 380, 40):
        d.line([(px, 65), (px, 90)], fill=(100, 105, 110, 255), width=2)

    # Samuel saltando en el aire desde la pasarela con la Carpeta Roja en mano
    sam_sheet = get_sprite("assets/sprites/characters/samuel_villca_32x48.png")
    if sam_sheet:
        sam = crop_frame(sam_sheet, 1, 3, 32, 48) # pose de salto
        sam_sc = sam.resize((56, 84), Image.NEAREST)
        canvas.paste(sam_sc, (360, 95), sam_sc)

    # Minibús 131 de Don Torrico abajo esperando en la rampa con luces encendidas
    mini = get_sprite("assets/sprites/vehicles/minibus_1.png")
    if mini:
        mw, mh = mini.size
        mini_sc = mini.resize((int(mw * 1.3), int(mh * 1.3)), Image.NEAREST)
        canvas.paste(mini_sc, (320, 220), mini_sc)
        # Luces delanteras proyectando hacia la salida
        headlights = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
        hd = ImageDraw.Draw(headlights)
        hd.polygon([(460, 260), (640, 220), (640, 330)], fill=(255, 250, 190, 80))
        canvas = Image.alpha_composite(canvas, headlights)

    # Guardias corriendo en el fondo alertados
    guard_sheet = get_sprite("assets/sprites/characters/guardia_privado_32x48.png")
    if guard_sheet:
        guard = crop_frame(guard_sheet, 0, 3, 32, 48)
        canvas.paste(guard, (60, 230), guard)
        canvas.paste(guard, (110, 235), guard)

    canvas = apply_vignette(canvas, strength=0.55)
    save_frame(canvas, "shot_16_alarma_salto_techo.png")

def build_shot_17():
    # 01:20 - 01:25 | Shot 17: Persecución extrema a Contra-Ruta por la ladera
    canvas = Image.new("RGBA", (640, 360), (20, 24, 38, 255))
    d = ImageDraw.Draw(canvas)

    # Cielo crepuscular / noche de fuga
    cielo = get_sprite("assets/sprites/environments/fuga/fuga_cielo.png")
    if cielo:
        canvas.paste(cielo, (0, 0), cielo)
    
    # Ladera con casas y luces de La Paz
    ladera = get_sprite("assets/sprites/environments/fuga/fuga_ladera.png")
    if ladera:
        canvas.paste(ladera, (0, 70), ladera)

    # Carretera / Autopista de bajada
    calle = get_sprite("assets/sprites/environments/fuga/fuga_calle.png")
    if calle:
        canvas.paste(calle, (0, 360 - calle.height), calle)
    else:
        d.rectangle([0, 210, 640, 360], fill=(50, 52, 58, 255))

    # Minibús 131 derrapando en reversa (contra-ruta)
    mini = get_sprite("assets/sprites/vehicles/minibus_1.png")
    if mini:
        # Minibús inclinado por el derrape
        canvas.paste(mini, (220, 220), mini)

    # Humo y marcas de derrape de llantas
    d.line([(180, 275), (250, 275)], fill=(25, 25, 28, 220), width=4)
    d.line([(190, 285), (270, 285)], fill=(25, 25, 28, 220), width=4)
    for sx in [190, 210, 230]:
        d.ellipse([sx, 270, sx + 25, 288], fill=(220, 220, 225, 90))

    # Camioneta negra de Valdivia persiguiendo de frente
    camioneta = get_sprite("assets/sprites/vehicles/minibus_2.png")
    if camioneta:
        canvas.paste(camioneta, (440, 230), camioneta)
        # Faros encendidos contra el minibús
        lights = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
        ld = ImageDraw.Draw(lights)
        ld.polygon([(440, 250), (270, 230), (270, 285)], fill=(255, 255, 220, 70))
        canvas = Image.alpha_composite(canvas, lights)

    # Conos de tráfico y barrera de obra volando por el impacto
    cono = get_sprite("assets/sprites/environments/fuga/cono.png")
    if cono:
        canvas.paste(cono, (350, 260), cono)
        canvas.paste(cono, (160, 290), cono)

    canvas = apply_vignette(canvas, strength=0.45)
    save_frame(canvas, "shot_17_fuga_contra_ruta.png")

def build_shot_18():
    # 01:25 - 01:30 | Shot 18: Logo Principal - CONTRA-RUTA
    canvas = Image.new("RGBA", (640, 360), (12, 14, 20, 255))
    d = ImageDraw.Draw(canvas)

    # Fondo dinámico con líneas de velocidad horizontales (speedlines)
    rng = random.Random(555)
    for _ in range(80):
        ly = rng.randint(20, 340)
        lx = rng.randint(0, 400)
        lw = rng.randint(80, 300)
        alpha = rng.randint(40, 120)
        col = rng.choice([(60, 140, 240, alpha), (245, 180, 40, alpha), (230, 60, 60, alpha)])
        d.line([(lx, ly), (lx + lw, ly)], fill=col, width=rng.choice([1, 2]))

    # Título principal en tipografía pixel grande y metálica
    # Sombra extruida 3D
    tx, ty = 85, 120
    title_text = "CONTRA-RUTA"
    for off in range(8, 0, -1):
        d.text((tx + off, ty + off), title_text, fill=(20, 35, 60, 255), font=font_title)
    
    # Borde de neón azul
    for dx, dy in [(-2, 0), (2, 0), (0, -2), (0, 2), (-2, -2), (2, 2)]:
        d.text((tx + dx, ty + dy), title_text, fill=(40, 160, 255, 255), font=font_title)

    # Relleno cromado con gradiente
    d.text((tx, ty), title_text, fill=(255, 245, 220, 255), font=font_title)

    # Subtítulo enmarcado
    sub_text = "UN HEIST CRIOLLO EN LAS CALLES DE LA PAZ"
    d.rectangle([110, 195, 530, 230], fill=(20, 24, 32, 220), outline=(240, 180, 50, 255), width=2)
    d.text((125, 202), sub_text, fill=(255, 215, 80, 255), font=font_small)

    # Minibús 131 icono abajo en el centro
    mini = get_sprite("assets/sprites/props/minibus.png")
    if mini is None:
        mini = get_sprite("assets/sprites/vehicles/minibus_1.png")
    if mini:
        mw, mh = mini.size
        mini_sm = mini.resize((int(mw * 0.8), int(mh * 0.8)), Image.NEAREST)
        canvas.paste(mini_sm, (260, 255), mini_sm)

    canvas = apply_vignette(canvas, strength=0.5)
    save_frame(canvas, "shot_18_logo_contra_ruta.png")

def build_shot_19():
    # 01:30 - 01:35 | Shot 19: Amanecer en la Pisadera con el Illimani de Fondo
    # Base oficial: assets/sprites/cutscenes/final_b_pisadera.png
    pisadera = get_sprite("assets/sprites/cutscenes/final_b_pisadera.png")
    if pisadera is None:
        # Fallback si no está disponible
        canvas = Image.new("RGBA", (640, 360), (240, 160, 110, 255))
    else:
        canvas = pisadera.copy()

    # Suave luz cálida del amanecer
    dawn_glow = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dawn_glow)
    dd.ellipse([200, -50, 600, 300], fill=(255, 215, 120, 35))
    canvas = Image.alpha_composite(canvas, dawn_glow)

    canvas = apply_vignette(canvas, strength=0.35)
    save_frame(canvas, "shot_19_amanecer_pisadera_illimani.png")

def main():
    print("=== GENERANDO 19 KEYFRAMES CINEMATICOS PARA EL TRAILER ===")
    build_shot_01()
    build_shot_02()
    build_shot_03()
    build_shot_04()
    build_shot_05()
    build_shot_06()
    build_shot_07()
    build_shot_08()
    build_shot_09()
    build_shot_10()
    build_shot_11()
    build_shot_12()
    build_shot_13()
    build_shot_14()
    build_shot_15()
    build_shot_16()
    build_shot_17()
    build_shot_18()
    build_shot_19()
    print("=== TODOS LOS KEYFRAMES GENERADOS CON ÉXITO EN trailer/frames/ ===")

if __name__ == "__main__":
    main()
