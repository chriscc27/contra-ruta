import os
from PIL import Image

def create_policia_sheet():
    fw, fh = 32, 48
    sheet = Image.new('RGBA', (fw * 4, fh * 4), (0, 0, 0, 0))
    
    # Colores Policía Boliviana de Tránsito
    OLIVE_DARK = (45, 68, 40, 255)
    OLIVE_MID = (61, 92, 54, 255)
    OLIVE_LIGHT = (77, 115, 69, 255)
    
    CAP_VISOR = (20, 20, 22, 255)
    BADGE_GOLD = (230, 195, 80, 255)
    
    WHITE_GLOVE = (248, 248, 250, 255)
    WHITE_BELT = (245, 245, 248, 255)
    BELT_SHADOW = (190, 195, 200, 255)
    
    BOOTS_BLACK = (18, 18, 20, 255)
    SKIN_LIGHT = (215, 161, 124, 255)
    WHISTLE_SILVER = (220, 225, 230, 255)

    def draw_directing_go(frame_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        
        # Botas
        im.putpixel((13, 44), BOOTS_BLACK); im.putpixel((14, 44), BOOTS_BLACK)
        im.putpixel((17, 44), BOOTS_BLACK); im.putpixel((18, 44), BOOTS_BLACK)
        
        # Pantalón verde olivo
        for y in range(32, 44):
            im.putpixel((13, y), OLIVE_DARK); im.putpixel((14, y), OLIVE_MID)
            im.putpixel((17, y), OLIVE_MID); im.putpixel((18, y), OLIVE_DARK)
            
        # Torso guerrera verde olivo
        for y in range(19, 32):
            for x in range(12, 20):
                im.putpixel((x, y), OLIVE_MID)
        for y in range(19, 32):
            im.putpixel((12, y), OLIVE_DARK)
            im.putpixel((19, y), OLIVE_DARK)
            
        # Correaje blanco de tránsito (cruzado y cintura)
        for x in range(12, 20):
            im.putpixel((x, 30), WHITE_BELT)
        for d in range(9):
            im.putpixel((12 + d, 21 + d), WHITE_BELT)
            
        # Cabeza
        for y in range(12, 18):
            for x in range(13, 19):
                im.putpixel((x, y), SKIN_LIGHT)
                
        # Gorra de plato de tránsito
        for x in range(11, 21):
            im.putpixel((x, 11), CAP_VISOR)
        for y in range(7, 11):
            for x in range(11, 21):
                im.putpixel((x, y), OLIVE_MID)
        im.putpixel((15, 9), BADGE_GOLD); im.putpixel((16, 9), BADGE_GOLD)
        
        # Brazo derecho señalando paso con guante blanco (onda cíclica)
        wave_x = 21 + frame_idx
        wave_y = 22 + (frame_idx % 2)
        im.putpixel((20, 22), OLIVE_MID)
        im.putpixel((wave_x, wave_y), WHITE_GLOVE)
        im.putpixel((wave_x + 1, wave_y), WHITE_GLOVE)
        
        # Brazo izquierdo relajado
        im.putpixel((11, 23), OLIVE_MID)
        im.putpixel((10, 26), WHITE_GLOVE)
        return im

    def draw_directing_stop(frame_idx):
        im = draw_directing_go(0)
        # Brazo derecho alzado al frente con la palma blanca de "ALTO"
        im.putpixel((20, 18), OLIVE_MID)
        for y in range(15, 19):
            for x in range(21, 24):
                im.putpixel((x, y), WHITE_GLOVE)
        return im

    def draw_whistle(frame_idx):
        im = draw_directing_go(0)
        # Mano derecha con silbato a la boca
        im.putpixel((15, 17), WHISTLE_SILVER)
        im.putpixel((16, 17), WHISTLE_SILVER)
        im.putpixel((17, 18), WHITE_GLOVE)
        im.putpixel((18, 19), OLIVE_MID)
        return im

    def draw_idle_stand(frame_idx):
        im = draw_directing_go(0)
        # Ambas manos en el correaje blanco
        im.putpixel((12, 29), WHITE_GLOVE)
        im.putpixel((19, 29), WHITE_GLOVE)
        return im

    for c in range(4):
        sheet.paste(draw_directing_go(c), (c * fw, 0 * fh))
        sheet.paste(draw_directing_stop(c), (c * fw, 1 * fh))
        sheet.paste(draw_whistle(c), (c * fw, 2 * fh))
        sheet.paste(draw_idle_stand(c), (c * fw, 3 * fh))

    out_path = 'assets/sprites/characters/policia_transito_32x48.png'
    sheet.save(out_path)
    print(f'Successfully generated: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    preview.save('assets/sprites/characters/policia_transito_32x48_preview.png')

if __name__ == '__main__':
    create_policia_sheet()
