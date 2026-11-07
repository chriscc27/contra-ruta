import os
import numpy as np
from PIL import Image

def create_abuelito_sheet():
    fw, fh = 32, 48
    sheet = Image.new('RGBA', (fw * 4, fh * 4), (0, 0, 0, 0))
    
    # Colores paceños auténticos
    HAT_DARK = (62, 39, 35, 255)
    HAT_MID = (93, 64, 55, 255)
    HAT_BAND = (30, 20, 15, 255)
    
    SKIN_LIGHT = (215, 161, 124, 255)
    SKIN_SHADOW = (188, 130, 91, 255)
    HAIR_WHITE = (225, 225, 230, 255)
    
    SUIT_DARK = (44, 45, 51, 255)
    SUIT_MID = (61, 62, 71, 255)
    SUIT_LIGHT = (80, 82, 93, 255)
    
    SCARF = (192, 57, 43, 255)
    SCARF_SEC = (211, 84, 0, 255)
    
    PANTS_DARK = (38, 40, 46, 255)
    SHOES = (25, 25, 28, 255)
    
    BAG = (200, 157, 102, 255)
    CRUMB = (245, 230, 190, 255)
    BENCH = (110, 70, 45, 255)
    BENCH_LEG = (40, 40, 45, 255)
    
    PIGEON_BODY = (120, 130, 140, 255)
    PIGEON_WING = (80, 90, 100, 255)
    PIGEON_BEAK = (230, 120, 34, 255)

    def draw_seated_feeding(frame_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        # Banca
        for x in range(4, 28):
            for y in range(32, 35):
                im.putpixel((x, y), BENCH)
        for y in range(35, 45):
            im.putpixel((6, y), BENCH_LEG)
            im.putpixel((25, y), BENCH_LEG)
            
        # Cuerpo sentado (centro x=14)
        for y in range(19, 33):
            for x in range(10, 19):
                im.putpixel((x, y), SUIT_DARK)
        for y in range(21, 31):
            im.putpixel((14, y), SUIT_MID)
            
        # Chalina
        for x in range(12, 17):
            im.putpixel((x, 18), SCARF)
            im.putpixel((x, 19), SCARF_SEC)
            
        # Piernas sentadas
        for x in range(12, 20):
            for y in range(33, 36):
                im.putpixel((x, y), PANTS_DARK)
        for y in range(36, 45):
            im.putpixel((18, y), PANTS_DARK)
            im.putpixel((19, y), PANTS_DARK)
            im.putpixel((21, y), PANTS_DARK)
        im.putpixel((18, 44), SHOES); im.putpixel((19, 44), SHOES); im.putpixel((20, 44), SHOES)
        im.putpixel((21, 44), SHOES); im.putpixel((22, 44), SHOES); im.putpixel((23, 44), SHOES)

        # Cabeza
        for y in range(12, 18):
            for x in range(12, 17):
                im.putpixel((x, y), SKIN_LIGHT)
        im.putpixel((13, 16), HAIR_WHITE); im.putpixel((14, 16), HAIR_WHITE) # bigote
        im.putpixel((11, 14), HAIR_WHITE); im.putpixel((17, 14), HAIR_WHITE) # sienes
        
        # Sombrero borsalino
        for x in range(10, 19):
            im.putpixel((x, 11), HAT_DARK) # ala
        for y in range(7, 11):
            for x in range(11, 18):
                im.putpixel((x, y), HAT_MID)
        for x in range(11, 18):
            im.putpixel((x, 10), HAT_BAND)
            
        # Brazo y bolsa de migas con animación
        arm_y = 24 + (frame_idx % 2)
        im.putpixel((9, 23), SUIT_MID)
        im.putpixel((9, 24), SUIT_MID)
        im.putpixel((9, 25), BAG); im.putpixel((8, 25), BAG); im.putpixel((8, 26), BAG) # bolsita
        
        # Mano lanzando migajas
        toss_x = 18 + frame_idx * 2
        toss_y = 26 + frame_idx
        im.putpixel((18, 25), SKIN_LIGHT)
        im.putpixel((toss_x, toss_y), CRUMB)
        im.putpixel((toss_x + 1, toss_y + 1), CRUMB)
        
        # Palomita en el suelo picoteando
        px = 24 - (frame_idx % 2)
        py = 43
        im.putpixel((px, py), PIGEON_BODY)
        im.putpixel((px + 1, py), PIGEON_WING)
        im.putpixel((px - 1, py + (1 if frame_idx % 2 == 1 else 0)), PIGEON_BEAK)
        return im

    def draw_seated_watching(frame_idx):
        im = draw_seated_feeding(0)
        # Ajusta el sombrero en frames 2 y 3
        if frame_idx >= 2:
            im.putpixel((17, 10), SKIN_LIGHT)
            im.putpixel((18, 10), SKIN_LIGHT)
        return im

    def draw_walk_front(frame_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        leg_offset = (frame_idx % 2) * 2 - 1
        
        # Pies / Zapatos
        im.putpixel((12 - leg_offset, 44), SHOES)
        im.putpixel((13 - leg_offset, 44), SHOES)
        im.putpixel((18 + leg_offset, 44), SHOES)
        im.putpixel((19 + leg_offset, 44), SHOES)
        
        # Piernas / Pantalón
        for y in range(32, 44):
            im.putpixel((13 - leg_offset, y), PANTS_DARK)
            im.putpixel((14 - leg_offset, y), PANTS_DARK)
            im.putpixel((17 + leg_offset, y), PANTS_DARK)
            im.putpixel((18 + leg_offset, y), PANTS_DARK)
            
        # Torso / Saco
        for y in range(18, 33):
            for x in range(11, 21):
                im.putpixel((x, y), SUIT_DARK)
        for y in range(20, 31):
            im.putpixel((15, y), SUIT_MID)
            im.putpixel((16, y), SUIT_LIGHT)
            
        # Chalina
        for x in range(13, 19):
            im.putpixel((x, 17), SCARF)
            im.putpixel((x, 18), SCARF_SEC)
            
        # Cabeza
        for y in range(11, 17):
            for x in range(13, 19):
                im.putpixel((x, y), SKIN_LIGHT)
        im.putpixel((15, 15), HAIR_WHITE); im.putpixel((16, 15), HAIR_WHITE) # bigote
        im.putpixel((12, 14), HAIR_WHITE); im.putpixel((19, 14), HAIR_WHITE)
        
        # Sombrero borsalino
        for x in range(11, 21):
            im.putpixel((x, 10), HAT_DARK)
        for y in range(6, 10):
            for x in range(12, 20):
                im.putpixel((x, y), HAT_MID)
        for x in range(12, 20):
            im.putpixel((x, 9), HAT_BAND)
            
        # Brazos balanceándose
        im.putpixel((10, 24 + leg_offset), SUIT_MID)
        im.putpixel((21, 24 - leg_offset), SUIT_MID)
        im.putpixel((22, 26 - leg_offset), BAG) # lleva su bolsita
        return im

    def draw_walk_side(frame_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        stride = [ -2, 0, 2, 0 ][frame_idx]
        
        # Piernas perfil
        for y in range(33, 44):
            im.putpixel((15 + stride, y), PANTS_DARK)
            im.putpixel((16 - stride, y), PANTS_DARK)
        im.putpixel((15 + stride, 44), SHOES); im.putpixel((16 + stride, 44), SHOES)
        im.putpixel((16 - stride, 44), SHOES); im.putpixel((17 - stride, 44), SHOES)
        
        # Torso ligeramente encorvado de abuelito
        for y in range(19, 34):
            for x in range(12, 19):
                im.putpixel((x, y), SUIT_DARK)
        for y in range(21, 31):
            im.putpixel((17, y), SUIT_MID)
            
        # Chalina
        im.putpixel((17, 18), SCARF); im.putpixel((18, 19), SCARF_SEC)
        
        # Cabeza
        for y in range(12, 18):
            for x in range(14, 19):
                im.putpixel((x, y), SKIN_LIGHT)
        im.putpixel((19, 15), SKIN_LIGHT) # nariz perfil
        im.putpixel((18, 16), HAIR_WHITE) # bigote
        im.putpixel((13, 14), HAIR_WHITE) # nuca canosa
        
        # Borsalino de perfil
        for x in range(12, 21):
            im.putpixel((x, 11), HAT_DARK)
        for y in range(7, 11):
            for x in range(13, 20):
                im.putpixel((x, y), HAT_MID)
        for x in range(13, 20):
            im.putpixel((x, 10), HAT_BAND)
            
        # Manos atrás sosteniendo la bolsa
        im.putpixel((11, 26), SUIT_MID)
        im.putpixel((10, 28), BAG); im.putpixel((10, 29), BAG)
        return im

    # Llenar la hoja 4x4
    for c in range(4):
        sheet.paste(draw_seated_feeding(c), (c * fw, 0 * fh))
        sheet.paste(draw_seated_watching(c), (c * fw, 1 * fh))
        sheet.paste(draw_walk_front(c), (c * fw, 2 * fh))
        sheet.paste(draw_walk_side(c), (c * fw, 3 * fh))

    out_path = 'assets/sprites/characters/abuelito_palomas_32x48.png'
    sheet.save(out_path)
    print(f'Successfully generated: {out_path} ({sheet.size})')
    
    # Preview
    preview = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    preview.save('assets/sprites/characters/abuelito_palomas_32x48_preview.png')

if __name__ == '__main__':
    create_abuelito_sheet()
