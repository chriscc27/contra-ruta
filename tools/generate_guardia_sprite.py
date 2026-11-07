import os
from PIL import Image

def create_guardia_sheet():
    fw, fh = 32, 48
    sheet = Image.new('RGBA', (fw * 4, fh * 4), (0, 0, 0, 0))
    
    # Colores Guardia Municipal La Paz
    CAP_DARK = (24, 28, 36, 255)
    CAP_BAND = (0, 230, 118, 255) # verde neón
    
    SKIN_LIGHT = (215, 161, 124, 255)
    SKIN_SHADOW = (180, 125, 90, 255)
    
    VEST_NEON = (0, 230, 118, 255)    # verde neón GAMLP
    VEST_SHADE = (0, 190, 95, 255)
    STRIPE_REFLECT = (240, 255, 240, 255) # cinta reflectante
    
    JACKET_NAVY = (28, 36, 50, 255)
    PANTS_NAVY = (22, 28, 40, 255)
    BOOTS_BLACK = (15, 18, 22, 255)
    
    CLIPBOARD = (220, 220, 225, 255)
    CLIPBOARD_BOARD = (140, 95, 60, 255)
    PEN = (20, 20, 30, 255)
    WHISTLE_SILVER = (200, 210, 220, 255)

    def draw_walk_front(frame_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        leg = (frame_idx % 2) * 2 - 1
        
        # Botas
        im.putpixel((12 - leg, 44), BOOTS_BLACK); im.putpixel((13 - leg, 44), BOOTS_BLACK)
        im.putpixel((18 + leg, 44), BOOTS_BLACK); im.putpixel((19 + leg, 44), BOOTS_BLACK)
        
        # Pantalón
        for y in range(32, 44):
            im.putpixel((13 - leg, y), PANTS_NAVY); im.putpixel((14 - leg, y), PANTS_NAVY)
            im.putpixel((17 + leg, y), PANTS_NAVY); im.putpixel((18 + leg, y), PANTS_NAVY)
            
        # Chaleco verde neón reflectante
        for y in range(19, 32):
            for x in range(11, 21):
                im.putpixel((x, y), VEST_NEON)
        # Cinta reflectante en el pecho
        for x in range(12, 20):
            im.putpixel((x, 24), STRIPE_REFLECT)
            im.putpixel((x, 28), STRIPE_REFLECT)
        # Mangas azul marino
        im.putpixel((10, 21), JACKET_NAVY); im.putpixel((10, 22), JACKET_NAVY)
        im.putpixel((21, 21), JACKET_NAVY); im.putpixel((21, 22), JACKET_NAVY)
        
        # Silbato
        im.putpixel((15, 21), WHISTLE_SILVER); im.putpixel((16, 21), WHISTLE_SILVER)
        
        # Cabeza
        for y in range(12, 18):
            for x in range(13, 19):
                im.putpixel((x, y), SKIN_LIGHT)
        # Gorra
        for x in range(11, 21):
            im.putpixel((x, 11), CAP_DARK)
        for y in range(8, 11):
            for x in range(12, 20):
                im.putpixel((x, y), CAP_DARK)
        for x in range(12, 20):
            im.putpixel((x, 10), CAP_BAND)
            
        # Libreta en la mano izquierda
        im.putpixel((22, 25), CLIPBOARD_BOARD); im.putpixel((22, 26), CLIPBOARD)
        return im

    def draw_walk_side(frame_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        stride = [ -2, 0, 2, 0 ][frame_idx]
        
        for y in range(33, 44):
            im.putpixel((15 + stride, y), PANTS_NAVY); im.putpixel((16 - stride, y), PANTS_NAVY)
        im.putpixel((15 + stride, 44), BOOTS_BLACK); im.putpixel((16 + stride, 44), BOOTS_BLACK)
        im.putpixel((16 - stride, 44), BOOTS_BLACK); im.putpixel((17 - stride, 44), BOOTS_BLACK)
        
        # Torso lateral
        for y in range(19, 33):
            for x in range(12, 19):
                im.putpixel((x, y), VEST_NEON)
        im.putpixel((15, 24), STRIPE_REFLECT); im.putpixel((16, 24), STRIPE_REFLECT)
        im.putpixel((15, 28), STRIPE_REFLECT); im.putpixel((16, 28), STRIPE_REFLECT)
        
        # Cabeza
        for y in range(12, 18):
            for x in range(14, 19):
                im.putpixel((x, y), SKIN_LIGHT)
        im.putpixel((19, 14), SKIN_LIGHT) # nariz
        
        # Gorra visera
        for x in range(13, 22):
            im.putpixel((x, 11), CAP_DARK)
        for y in range(8, 11):
            for x in range(13, 20):
                im.putpixel((x, y), CAP_DARK)
        im.putpixel((15, 10), CAP_BAND); im.putpixel((16, 10), CAP_BAND)
        
        # Brazo con libreta
        im.putpixel((17, 24), JACKET_NAVY)
        im.putpixel((18, 25), CLIPBOARD_BOARD); im.putpixel((19, 25), CLIPBOARD)
        return im

    def draw_writing(frame_idx):
        im = draw_walk_front(0)
        # Ambas manos sostienen la libreta al frente
        for x in range(14, 18):
            for y in range(23, 28):
                im.putpixel((x, y), CLIPBOARD)
        # Lapicero anotando con movimiento
        py = 24 + (frame_idx % 2)
        im.putpixel((17, py), PEN)
        im.putpixel((18, py - 1), SKIN_LIGHT)
        return im

    def draw_whistle(frame_idx):
        im = draw_walk_front(0)
        # Mano derecha levantando el silbato a la boca
        im.putpixel((14, 16), WHISTLE_SILVER)
        im.putpixel((13, 17), SKIN_LIGHT)
        im.putpixel((12, 19), JACKET_NAVY)
        # Mano izquierda alzada en señal de ALTO
        im.putpixel((22, 14), SKIN_LIGHT); im.putpixel((22, 15), SKIN_LIGHT)
        im.putpixel((21, 17), JACKET_NAVY)
        return im

    for c in range(4):
        sheet.paste(draw_walk_front(c), (c * fw, 0 * fh))
        sheet.paste(draw_walk_side(c), (c * fw, 1 * fh))
        sheet.paste(draw_writing(c), (c * fw, 2 * fh))
        sheet.paste(draw_whistle(c), (c * fw, 3 * fh))

    out_path = 'assets/sprites/characters/guardia_municipal_32x48.png'
    sheet.save(out_path)
    print(f'Successfully generated: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    preview.save('assets/sprites/characters/guardia_municipal_32x48_preview.png')

if __name__ == '__main__':
    create_guardia_sheet()
