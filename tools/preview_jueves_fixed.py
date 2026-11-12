"""Genera renders visuales de alta resolución de las correcciones de Jueves:
1. El Prado: Acera norte, calzada de asfalto con marcas viales, Paseo Central y tráfico.
2. Interior de la Confitería de Doña Julia: Parquet, zócalo, mostrador de mármol, vitrina, cafetera, Doña Julia, Samuel y cliente con comanda.
"""
import os
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BRAIN = "C:/Users/HALAN/.gemini/antigravity/brain/ac9152fe-dd72-45bd-ad8e-ea506b0ecfdd"


def render_interior_fixed():
    # Cargar fondo
    fondo = Image.open(os.path.join(ROOT, "assets/sprites/environments/tienda_julia_interior.png")).convert("RGBA")
    w, h = fondo.size

    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 255))
    canvas.paste(fondo, (0, 0), fondo)

    # Cargar props
    mostrador = Image.open(os.path.join(ROOT, "assets/sprites/props/city/tienda_mostrador.png")).convert("RGBA")
    vitrina = Image.open(os.path.join(ROOT, "assets/sprites/props/city/tienda_vitrina.png")).convert("RGBA")
    cafetera = Image.open(os.path.join(ROOT, "assets/sprites/props/city/tienda_cafetera.png")).convert("RGBA")
    diarios = Image.open(os.path.join(ROOT, "assets/sprites/props/city/tienda_diarios.png")).convert("RGBA")
    mesa = Image.open(os.path.join(ROOT, "assets/sprites/props/city/tienda_mesa.png")).convert("RGBA")

    # Personajes
    # Samuel: frame mirando abajo
    sam_sheet = Image.open(os.path.join(ROOT, "assets/sprites/characters/samuel_villca_32x48.png")).convert("RGBA")
    sam_idle = sam_sheet.crop((0, 0, 32, 48))

    # Doña Julia: frame mirando abajo
    julia_sheet = Image.open(os.path.join(ROOT, "assets/sprites/characters/julia_32x48.png")).convert("RGBA")
    julia_idle = julia_sheet.crop((0, 0, 32, 48))

    # Cliente (Don Gonzalo - oficinista): frame mirando arriba
    ofic_sheet = Image.open(os.path.join(ROOT, "assets/sprites/characters/oficinista_32x48.png")).convert("RGBA")
    # Fila de espaldas (mirando arriba)
    ofic_up = ofic_sheet.crop((0, 48, 32, 96))

    # Bocadillo de pedido
    bubble_base = Image.open(os.path.join(ROOT, "assets/sprites/ui/order_bubble_base.png")).convert("RGBA")
    icon_saltena = Image.open(os.path.join(ROOT, "assets/sprites/ui/icon_saltena_carne.png")).convert("RGBA")
    icon_cafe = Image.open(os.path.join(ROOT, "assets/sprites/ui/icon_cafe_negro.png")).convert("RGBA")

    bubble = Image.new("RGBA", bubble_base.size, (0, 0, 0, 0))
    bubble.paste(bubble_base, (0, 0), bubble_base)
    bubble.paste(icon_saltena, (10, 6), icon_saltena)
    bubble.paste(icon_cafe, (30, 6), icon_cafe)

    # Renderizar en orden de profundidad (Y-Sort):
    # 1. Mesas salón clientes (x=70, y=180; x=130, y=230)
    canvas.paste(mesa, (40, 150), mesa)
    canvas.paste(mesa, (100, 200), mesa)

    # 2. Estaciones en la pared trasera (y = 80..130)
    canvas.paste(vitrina, (220, 85), vitrina)
    canvas.paste(cafetera, (300, 80), cafetera)
    canvas.paste(diarios, (370, 85), diarios)

    # 3. Doña Julia detrás del mostrador (x=415, y=105)
    canvas.paste(julia_idle, (415, 105), julia_idle)

    # 4. Samuel trabajando detrás del mostrador (x=260, y=115)
    canvas.paste(sam_idle, (260, 115), sam_idle)

    # 5. Mostrador principal (x=200, y=145)
    canvas.paste(mostrador, (200, 145), mostrador)

    # 6. Cliente Don Gonzalo en el mostrador (x=260, y=170)
    canvas.paste(ofic_up, (260, 170), ofic_up)

    # 7. Bocadillo flotante sobre el cliente (x=248, y=125)
    canvas.paste(bubble, (248, 125), bubble)

    out_interior = os.path.join(BRAIN, "interior_tienda_julia_renovado.png")
    canvas.save(out_interior)
    print("Interior guardado en:", out_interior)

    # Guardar versión x2
    canvas_x2 = canvas.resize((w * 2, h * 2), Image.NEAREST)
    out_x2 = os.path.join(BRAIN, "interior_tienda_julia_renovado_x2.png")
    canvas_x2.save(out_x2)
    print("Interior x2 guardado en:", out_x2)


def render_street_fixed():
    # Renderizar tramo de El Prado con el piso corregido (Bloque 3: Galería, Doña Julia, Valdivia, Bisa, Bits & Ice, Burger Queen)
    # Ancho 960 px, Alto 960 px (tamaño completo de altura de El Prado)
    cw, ch = 960, 960
    canvas = Image.new("RGBA", (cw, ch), (20, 20, 25, 255))

    # Cargar suelo corregido completo
    piso = Image.open(os.path.join(BRAIN, "preview_piso_corregido.png")).convert("RGBA")
    # Región X: 1600..2560 (960 px ancho), Y: 0..960 (toda la altura transversal)
    piso_crop = piso.crop((1600, 0, 2560, 960))
    canvas.paste(piso_crop, (0, 0), piso_crop)

    # 1. Fachadas de Bloque 3 en la Acera Norte (Y = 0..200)
    # Galería (128 px en X=1696..1824 -> local: 96..224)
    galeria = Image.open(os.path.join(ROOT, "assets/sprites/props/city/galeria_prado_128.png")).convert("RGBA")
    canvas.paste(galeria, (96, 200 - galeria.height), galeria)

    # Tienda Doña Julia (144 px en X=1824..1968 -> local: 224..368)
    tienda = Image.open(os.path.join(ROOT, "assets/sprites/props/city/tienda_julia_facade.png")).convert("RGBA")
    canvas.paste(tienda, (224, 200 - tienda.height), tienda)

    # Edificio Valdivia (208 px en X=1968..2176 -> local: 368..576)
    valdivia = Image.open(os.path.join(ROOT, "assets/sprites/props/city/edif_valdivia_208.png")).convert("RGBA")
    canvas.paste(valdivia, (368, 200 - valdivia.height), valdivia)

    # Banco BISA (128 px en X=2176..2304 -> local: 576..704)
    bisa = Image.open(os.path.join(ROOT, "assets/sprites/props/city/banco_bisa_128.png")).convert("RGBA")
    canvas.paste(bisa, (576, 200 - bisa.height), bisa)

    # Bits & Ice (96 px en X=2304..2400 -> local: 704..800)
    bits = Image.open(os.path.join(ROOT, "assets/sprites/props/city/heladeria_bits_and_ice_96.png")).convert("RGBA")
    canvas.paste(bits, (704, 200 - bits.height), bits)

    # Burger Queen (96 px en X=2400..2496 -> local: 800..896)
    bq = Image.open(os.path.join(ROOT, "assets/sprites/props/city/fastfood_burger_queen_96.png")).convert("RGBA")
    canvas.paste(bq, (800, 200 - bq.height), bq)

    # 2. Personajes en la Acera Norte (Y ≈ 210..240)
    sam_sheet = Image.open(os.path.join(ROOT, "assets/sprites/characters/samuel_villca_32x48.png")).convert("RGBA")
    sam = sam_sheet.crop((0, 0, 32, 48))
    canvas.paste(sam, (290, 205), sam)

    escolta_sheet = Image.open(os.path.join(ROOT, "assets/sprites/characters/escolta_32x48.png")).convert("RGBA")
    escolta = escolta_sheet.crop((0, 0, 32, 48))
    canvas.paste(escolta, (430, 205), escolta)

    # 3. Tráfico en la Calzada Norte (Y = 256..384, dir = oeste)
    taxi = Image.open(os.path.join(ROOT, "assets/sprites/vehicles/v2/taxi_blanco_izq.png")).convert("RGBA")
    minibus = Image.open(os.path.join(ROOT, "assets/sprites/vehicles/v2/minibus_celeste_izq.png")).convert("RGBA")
    puma = Image.open(os.path.join(ROOT, "assets/sprites/vehicles/v2/pumakatari_izq.png")).convert("RGBA")

    canvas.paste(taxi, (120, 270), taxi)
    canvas.paste(minibus, (340, 305), minibus)
    canvas.paste(puma, (620, 335), puma)

    # 4. Props en La Alameda (Paseo Central, Y = 416..576)
    arbol = Image.open(os.path.join(ROOT, "assets/sprites/props/city/arbol_prado_frondoso.png")).convert("RGBA")
    farol = Image.open(os.path.join(ROOT, "assets/sprites/props/city/farol_prado_5globos.png")).convert("RGBA")
    banca = Image.open(os.path.join(ROOT, "assets/sprites/props/city/banca_alameda.png")).convert("RGBA")
    jardin = Image.open(os.path.join(ROOT, "assets/sprites/props/city/jardinera_alameda_rejas.png")).convert("RGBA")

    for jx in (120, 420, 720):
        canvas.paste(jardin, (jx, 485), jardin)
    for ax in (260, 560):
        canvas.paste(arbol, (ax, 430), arbol)
    for bx in (200, 500, 800):
        canvas.paste(banca, (bx, 505), banca)
    for fx in (160, 460, 760):
        canvas.paste(farol, (fx, 410), farol)
        canvas.paste(farol, (fx, 550), farol)

    # 5. Tráfico en la Calzada Sur (Y = 608..736, dir = este)
    taxi_der = Image.open(os.path.join(ROOT, "assets/sprites/vehicles/v2/taxi_blanco.png")).convert("RGBA")
    auto_rojo = Image.open(os.path.join(ROOT, "assets/sprites/vehicles/v2/auto_rojo.png")).convert("RGBA")
    canvas.paste(taxi_der, (500, 620), taxi_der)
    canvas.paste(auto_rojo, (220, 660), auto_rojo)

    out_calle = os.path.join(BRAIN, "calle_prado_corregida_completa.png")
    canvas.save(out_calle)
    print("Calle corregida guardada en:", out_calle)

    canvas_x2 = canvas.resize((cw * 2, ch * 2), Image.NEAREST)
    out_calle_x2 = os.path.join(BRAIN, "calle_prado_corregida_completa_x2.png")
    canvas_x2.save(out_calle_x2)
    print("Calle x2 guardada en:", out_calle_x2)


if __name__ == "__main__":
    render_interior_fixed()
    render_street_fixed()
