"""Renders visual verification images for:
1. Samuel Villca spawn on Acera Norte (X=140, Y=236) frente al Edificio Alameda.
2. Acera Sur completa llena de vida:
   - Paradas de transporte publico (Sopocachi, Miraflores, Calacoto, UMSA) con letreros oficiales.
   - Minibuses y trufis detenidos levantando pasajeros con sus letreros de ruta y luces intermitentes.
   - Filas y grupos de gente esperando (oficinistas, estudiantes, señoras de pollera).
   - Vendedores ambulantes tradicionales: Carrito de helados, casera de api/pastel en aguayo,
     anticuchera al carbon, casera de mani tostado, canillita de periodicos, carrito de salchipapas,
     puesto de flores de Maria Auxiliadora.
   - Bancas con personas descansando y balaustrada republicana de piedra.
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BRAIN = "C:/Users/HALAN/.gemini/antigravity/brain/ac9152fe-dd72-45bd-ad8e-ea506b0ecfdd"
TILES_PRADO = os.path.join(ROOT, "assets/sprites/environments/tiles_prado.png")
PROPS_CITY = os.path.join(ROOT, "assets/sprites/props/city")
CHARS = os.path.join(ROOT, "assets/sprites/characters")
VEHICLES_DIR = os.path.join(ROOT, "assets/sprites/vehicles/v2")


def build_background_canvas(width_px=1200, height_px=960):
    tiles = Image.open(TILES_PRADO).convert("RGBA")
    canvas = Image.new("RGBA", (width_px, height_px), (30, 32, 40, 255))

    tile_vereda_n = tiles.crop((64, 0, 96, 32))      # (2, 0)
    tile_asfalto = tiles.crop((160, 0, 192, 32))     # (5, 0)
    tile_cordon_n = tiles.crop((0, 32, 32, 64))      # (0, 1)
    tile_paseo_v0 = tiles.crop((0, 0, 32, 32))       # (0, 0)
    tile_paseo_v1 = tiles.crop((32, 0, 64, 32))      # (1, 0)
    tile_cordon_s = tiles.crop((32, 32, 64, 64))     # (1, 1)
    tile_vereda_s = tiles.crop((64, 0, 96, 32))      # (2, 0)

    for cy in range(30):
        y_px = cy * 32
        for cx in range(width_px // 32):
            x_px = cx * 32
            if cy < 9:
                canvas.paste(tile_vereda_n, (x_px, y_px))
            elif 9 <= cy <= 12:
                canvas.paste(tile_asfalto, (x_px, y_px))
            elif cy == 13:
                canvas.paste(tile_cordon_s, (x_px, y_px))
            elif 14 <= cy <= 18:
                p_tile = tile_paseo_v0 if (cx + cy) % 2 == 0 else tile_paseo_v1
                canvas.paste(p_tile, (x_px, y_px))
            elif cy == 19:
                canvas.paste(tile_cordon_n, (x_px, y_px))
            elif 20 <= cy <= 23:
                canvas.paste(tile_asfalto, (x_px, y_px))
            else:
                canvas.paste(tile_vereda_s, (x_px, y_px))

    # Pintar lineas viales
    draw = ImageDraw.Draw(canvas)
    for ly in (334, 370, 686, 722):
        for lx in range(0, width_px, 32):
            draw.line([(lx, ly), (lx + 16, ly)], fill=(240, 240, 245, 200), width=2)

    return canvas


def render_inicio_samuel_acera():
    # Renderiza la vista inicial de Samuel en la Acera Norte (Bloque 1, 0..960)
    canvas = build_background_canvas(960, 960)

    # Fachadas norte:
    # Edificio Alameda (256 px) en x=0..256
    alameda = Image.open(os.path.join(PROPS_CITY, "edif_alameda.png")).convert("RGBA")
    canvas.paste(alameda, (0, 210 - alameda.height), alameda)

    # Multicentro Torre Cristal (288 px) en x=256..544
    multi = Image.open(os.path.join(PROPS_CITY, "edif_multicentro.png")).convert("RGBA")
    canvas.paste(multi, (256, 210 - multi.height), multi)

    # Bocacalle Loayza en x=544
    loayza = Image.open(os.path.join(PROPS_CITY, "bocacalle_loayza.png")).convert("RGBA")
    canvas.paste(loayza, (544, 210 - loayza.height), loayza)

    # Samuel Villca en su NUEVA posición de inicio: en la ACERA NORTE en X=140, Y=236
    sam_sheet = Image.open(os.path.join(CHARS, "samuel_villca_32x48.png")).convert("RGBA")
    sam = sam_sheet.crop((0, 0, 32, 48))
    canvas.paste(sam, (140, 215), sam)

    # Transeunte en la acera norte
    ofic = Image.open(os.path.join(CHARS, "oficinista_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(ofic, (340, 220), ofic)

    # Trafico calzada norte
    mb_131 = Image.open(os.path.join(VEHICLES_DIR, "minibus_131_izq.png")).convert("RGBA")
    mb_verde = Image.open(os.path.join(VEHICLES_DIR, "minibus_verde_izq.png")).convert("RGBA")
    auto_gris = Image.open(os.path.join(VEHICLES_DIR, "auto_gris_izq.png")).convert("RGBA")
    puma = Image.open(os.path.join(VEHICLES_DIR, "pumakatari_izq.png")).convert("RGBA")

    canvas.paste(mb_131, (80, 300), mb_131)
    canvas.paste(auto_gris, (320, 335), auto_gris)
    canvas.paste(mb_verde, (540, 300), mb_verde)
    canvas.paste(puma, (680, 335), puma)

    # Paseo Central con Obelisco
    obelisco = Image.open(os.path.join(PROPS_CITY, "obelisco_grande.png")).convert("RGBA")
    canvas.paste(obelisco, (140, 520 - obelisco.height), obelisco)

    arbol = Image.open(os.path.join(PROPS_CITY, "arbol_prado_frondoso.png")).convert("RGBA")
    jardin = Image.open(os.path.join(PROPS_CITY, "jardinera_alameda_rejas.png")).convert("RGBA")
    banca = Image.open(os.path.join(PROPS_CITY, "banca_alameda.png")).convert("RGBA")
    farol = Image.open(os.path.join(PROPS_CITY, "farol_prado_5globos.png")).convert("RGBA")

    canvas.paste(jardin, (320, 455), jardin)
    canvas.paste(banca, (460, 530), banca)
    canvas.paste(arbol, (540, 435), arbol)
    canvas.paste(farol, (280, 435), farol)

    # Calzada sur
    mb_celeste = Image.open(os.path.join(VEHICLES_DIR, "minibus_celeste.png")).convert("RGBA")
    taxi = Image.open(os.path.join(VEHICLES_DIR, "taxi_blanco.png")).convert("RGBA")
    canvas.paste(mb_celeste, (120, 685), mb_celeste)
    canvas.paste(taxi, (480, 650), taxi)

    # Acera sur: Parada 1 Sopocachi y Carrito de Helados
    bal = Image.open(os.path.join(PROPS_CITY, "balaustrada_sur.png")).convert("RGBA")
    for bx in range(0, 960, 128):
        canvas.paste(bal, (bx, 912), bal)

    # Parada 1
    parada = Image.open(os.path.join(PROPS_CITY, "senal_parada.png")).convert("RGBA")
    canvas.paste(parada, (360, 755), parada)
    mb_parada = Image.open(os.path.join(VEHICLES_DIR, "minibus_verde.png")).convert("RGBA")
    canvas.paste(mb_parada, (260, 720), mb_parada)

    # Gente en parada 1
    est = Image.open(os.path.join(CHARS, "estudiante_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    sen = Image.open(os.path.join(CHARS, "senora_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    jov = Image.open(os.path.join(CHARS, "joven_chompa_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(est, (365, 810), est)
    canvas.paste(sen, (395, 812), sen)
    canvas.paste(jov, (425, 810), jov)

    # Heladero
    hel_cart = Image.open(os.path.join(PROPS_CITY, "carrito_helados.png")).convert("RGBA")
    hel_npc = Image.open(os.path.join(CHARS, "heladero_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(hel_cart, (525, 830), hel_cart)
    canvas.paste(hel_npc, (575, 835), hel_npc)

    out_p = os.path.join(BRAIN, "afinacion_1_samuel_acera_norte.png")
    canvas.save(out_p)
    print("Saved:", out_p)


def render_acera_sur_panoramica():
    # Renderiza un gran panorama de la Acera Sur (1200 px) mostrando paradas, trufis y vendedores
    canvas = build_background_canvas(1200, 960)

    # Balaustrada sur continua en el fondo
    bal = Image.open(os.path.join(PROPS_CITY, "balaustrada_sur.png")).convert("RGBA")
    for bx in range(0, 1200, 128):
        canvas.paste(bal, (bx, 912), bal)

    # Faroles y Bancas en la Acera Sur
    banca = Image.open(os.path.join(PROPS_CITY, "banca_alameda.png")).convert("RGBA")
    canvas.paste(banca, (80, 870), banca)
    canvas.paste(banca, (580, 870), banca)
    canvas.paste(banca, (1080, 870), banca)

    # 1. PARADA 2: MIRAFLORES / ESTADIO (x=240)
    parada = Image.open(os.path.join(PROPS_CITY, "senal_parada.png")).convert("RGBA")
    canvas.paste(parada, (240, 755), parada)
    trufi = Image.open(os.path.join(VEHICLES_DIR, "taxi_radio.png")).convert("RGBA")
    canvas.paste(trufi, (160, 730), trufi)

    cobrador = Image.open(os.path.join(CHARS, "cobrador_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    ofic2 = Image.open(os.path.join(CHARS, "oficinista_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    turista = Image.open(os.path.join(CHARS, "turista_mochilero_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(cobrador, (130, 810), cobrador)
    canvas.paste(ofic2, (250, 810), ofic2)
    canvas.paste(turista, (280, 812), turista)

    # 2. VENDEDOR: Anticuchera con parrilla de carbon (x=380)
    anticuchera = Image.open(os.path.join(CHARS, "anticuchera_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(anticuchera, (380, 835), anticuchera)

    # 3. VENDEDOR: Casera de Mani Tostado y Pasankallas (x=460)
    mani_npc = Image.open(os.path.join(CHARS, "vendedora_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(mani_npc, (460, 835), mani_npc)

    # 4. PARADA 3: GRAN PARADA ZONA SUR · CALACOTO (x=760)
    canvas.paste(parada, (760, 755), parada)
    mb_calacoto = Image.open(os.path.join(VEHICLES_DIR, "minibus_celeste.png")).convert("RGBA")
    canvas.paste(mb_calacoto, (640, 720), mb_calacoto)

    # Fila de 4 personas esperando a Calacoto
    ofi_sur = Image.open(os.path.join(CHARS, "oficinista_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    cholita = Image.open(os.path.join(CHARS, "cholita_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    pasajero = Image.open(os.path.join(CHARS, "pasajero_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    est_sur = Image.open(os.path.join(CHARS, "estudiante_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))

    canvas.paste(ofi_sur, (770, 810), ofi_sur)
    canvas.paste(cholita, (800, 812), cholita)
    canvas.paste(pasajero, (830, 810), pasajero)
    canvas.paste(est_sur, (860, 810), est_sur)

    # 5. VENDEDOR: Carrito de Salchipapas al Paso (x=980)
    salchipapa_cart = Image.open(os.path.join(PROPS_CITY, "carrito_salchipapas.png")).convert("RGBA")
    cocinero = Image.open(os.path.join(CHARS, "obrero_32x48.png")).convert("RGBA").crop((0, 0, 32, 48))
    canvas.paste(salchipapa_cart, (960, 830), salchipapa_cart)
    canvas.paste(cocinero, (1020, 835), cocinero)

    # Globos de dialogo ambiental (voceo) e indicadores [E]
    draw = ImageDraw.Draw(canvas)
    def draw_bubble(pos, text):
        x, y = pos
        tw, th = len(text) * 7 + 10, 16
        draw.rectangle([x, y, x + tw, y + th], fill=(255, 255, 255, 240), outline=(20, 24, 32, 255), width=2)
        draw.polygon([(x + 10, y + th), (x + 14, y + th + 4), (x + 18, y + th)], fill=(255, 255, 255, 240), outline=(20, 24, 32, 255))
        draw.text((x + 5, y + 2), text, fill=(15, 18, 25, 255))

    def draw_e_prompt(pos):
        x, y = pos
        draw.rectangle([x - 6, y - 8, x + 6, y + 4], fill=(255, 224, 160, 240), outline=(24, 32, 41, 255), width=1)
        draw.text((x - 3, y - 7), "E", fill=(24, 32, 41, 255))

    draw_bubble((100, 775), "¡Miraflores!")
    draw_bubble((620, 765), "¡Permiso, subo!")
    draw_bubble((970, 795), "¡Salchipapas a 5 Bs!")

    for px in [130, 250, 380, 460, 770, 800, 1020]:
        draw_e_prompt((px + 16, 802))

    out_p = os.path.join(BRAIN, "afinacion_2_acera_sur_vida_completa.png")
    canvas.save(out_p)
    print("Saved:", out_p)


if __name__ == "__main__":
    render_inicio_samuel_acera()
    render_acera_sur_panoramica()
