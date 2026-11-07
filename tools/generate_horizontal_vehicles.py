import os
from PIL import Image

def create_horizontal_minibus(out_name, body_color, body_shade, stripe1, stripe2, sign_txt_color):
    fw, fh = 76, 34
    sheet = Image.new('RGBA', (fw * 2, fh), (0, 0, 0, 0))
    
    TIRE = (28, 28, 30, 255)
    RIM_DARK = (90, 95, 105, 255)
    RIM_LIGHT = (210, 215, 225, 255)
    WINDOW = (45, 60, 80, 255)
    WINDOW_LIGHT = (90, 120, 155, 255)
    CHROME = (200, 205, 215, 255)
    BUMPER = (35, 38, 44, 255)
    HEADLIGHT = (255, 245, 170, 255)
    TAILLIGHT = (220, 40, 40, 255)
    
    def draw_frame(f_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        
        # 1. Carrocería principal (Hiace rectangular con trompa inclinada a la derecha)
        # Techo: x=8..68, y=6..10
        for y in range(6, 11):
            for x in range(8, 68):
                im.putpixel((x, y), body_color)
        # Letrero de ruta en el techo: x=34..58, y=2..6
        for y in range(2, 6):
            for x in range(34, 58):
                im.putpixel((x, y), (255, 255, 255, 255))
        for x in range(36, 56, 2):
            im.putpixel((x, 4), sign_txt_color)
            
        # Ventanillas laterales y parabrisas
        # Parabrisas frontal inclinado: x=63..71, y=9..18
        for y in range(9, 18):
            for x in range(63, 63 + (18 - y) // 2):
                im.putpixel((x, y), WINDOW)
        # Ventanillas laterales: x=10..62, y=9..17
        for y in range(10, 17):
            for x in range(10, 62):
                im.putpixel((x, y), WINDOW)
        # Postes de ventanillas
        for y in range(10, 17):
            im.putpixel((22, y), body_color); im.putpixel((36, y), body_color); im.putpixel((50, y), body_color)
            
        # Reflejo en vidrio
        im.putpixel((16, 12), WINDOW_LIGHT); im.putpixel((17, 12), WINDOW_LIGHT)
        im.putpixel((30, 12), WINDOW_LIGHT); im.putpixel((31, 12), WINDOW_LIGHT)
        im.putpixel((44, 12), WINDOW_LIGHT); im.putpixel((45, 12), WINDOW_LIGHT)
        
        # Trompa delantera: x=66..74, y=14..26
        for y in range(14, 26):
            for x in range(66, 73):
                im.putpixel((x, y), body_color)
        for y in range(18, 25):
            im.putpixel((73, y), body_color)
            
        # Costado medio e inferior: x=6..72, y=17..26
        for y in range(17, 26):
            for x in range(6, 72):
                im.putpixel((x, y), body_color)
                
        # Sombra inferior
        for x in range(6, 72):
            im.putpixel((x, 25), body_shade)
            
        # Franjas decorativas sindicales paceñas
        for x in range(6, 73):
            im.putpixel((x, 19), stripe1)
            im.putpixel((x, 20), stripe2)
            
        # Parachoques delantero y trasero
        for y in range(23, 26):
            im.putpixel((73, y), BUMPER); im.putpixel((74, y), BUMPER)
            im.putpixel((5, y), BUMPER); im.putpixel((4, y), BUMPER)
            
        # Faroles
        im.putpixel((73, 19), HEADLIGHT); im.putpixel((73, 20), HEADLIGHT)
        im.putpixel((5, 18), TAILLIGHT); im.putpixel((5, 19), TAILLIGHT)
        
        # Ruedas horizontales en el suelo (trasera x=17, delantera x=58, y=26)
        def draw_wheel(cx, cy):
            for dy in range(-4, 5):
                for dx in range(-4, 5):
                    if dx*dx + dy*dy <= 17:
                        im.putpixel((cx + dx, cy + dy), TIRE)
            for dy in range(-2, 3):
                for dx in range(-2, 3):
                    if dx*dx + dy*dy <= 4:
                        im.putpixel((cx + dx, cy + dy), RIM_DARK)
            if f_idx == 0:
                for d in range(-2, 3):
                    im.putpixel((cx + d, cy), RIM_LIGHT)
                    im.putpixel((cx, cy + d), RIM_LIGHT)
            else:
                for d in range(-2, 3):
                    im.putpixel((cx + d, cy + d), RIM_LIGHT)
                    im.putpixel((cx + d, cy - d), RIM_LIGHT)
                    
        draw_wheel(17, 26)
        draw_wheel(58, 26)
        return im
        
    sheet.paste(draw_frame(0), (0, 0))
    sheet.paste(draw_frame(1), (fw, 0))
    
    out_dir = 'assets/sprites/vehicles'
    out_path = os.path.join(out_dir, f'{out_name}.png')
    sheet.save(out_path)
    print(f'Saved: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save(os.path.join(out_dir, f'{out_name}_preview.png'))

def create_horizontal_micro():
    fw, fh = 96, 40
    sheet = Image.new('RGBA', (fw * 2, fh), (0, 0, 0, 0))
    
    RED_ROOF = (215, 35, 35, 255)
    RED_SHADE = (175, 25, 25, 255)
    YELLOW_MID = (250, 190, 25, 255)
    BLUE_LOWER = (25, 80, 180, 255)
    BLUE_SHADE = (15, 55, 130, 255)
    CHROME = (220, 225, 235, 255)
    WINDOW = (35, 50, 70, 255)
    TIRE = (26, 26, 28, 255)
    RIM = (240, 200, 30, 255) # Rines amarillos
    
    def draw_frame(f_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        
        # Techo rojo curvado: x=10..84, y=5..11
        for y in range(5, 12):
            for x in range(10, 84):
                im.putpixel((x, y), RED_ROOF)
        # Parrilla portaequipaje en techo
        for x in range(18, 70):
            im.putpixel((x, 4), CHROME)
        for x in range(20, 68, 6):
            im.putpixel((x, 3), CHROME)
        # Chimenea de escape en techo trasero
        im.putpixel((14, 2), CHROME); im.putpixel((14, 3), CHROME); im.putpixel((14, 4), CHROME)
        
        # Letrero de línea en techo frontal: x=72..86, y=3..7
        for y in range(3, 8):
            for x in range(70, 86):
                im.putpixel((x, y), (255, 255, 255, 255))
        for x in range(72, 84, 2):
            im.putpixel((x, 5), (200, 30, 30, 255))
            
        # Ventanillas con borde amarillo: x=10..82, y=12..21
        for y in range(12, 22):
            for x in range(10, 84):
                im.putpixel((x, y), YELLOW_MID)
        # Ventanas de pasajeros
        for vx in range(14, 76, 12):
            for y in range(13, 20):
                for x in range(vx, vx + 8):
                    im.putpixel((x, y), WINDOW)
        # Parabrisas frontal inclinado
        for y in range(13, 20):
            for x in range(78, 85):
                im.putpixel((x, y), WINDOW)
                
        # Trompa curva redonda Dodge/Mercedes: x=82..92, y=19..32
        for y in range(19, 32):
            for x in range(82, 92):
                im.putpixel((x, y), YELLOW_MID)
        for y in range(22, 31):
            im.putpixel((92, y), CHROME) # Parrilla delantera
            im.putpixel((93, y), CHROME)
            
        # Carrocería inferior azul: x=8..86, y=22..32
        for y in range(22, 32):
            for x in range(8, 86):
                im.putpixel((x, y), BLUE_LOWER)
        for x in range(8, 86):
            im.putpixel((x, 31), BLUE_SHADE)
            
        # Farol delantero
        im.putpixel((92, 24), (255, 245, 180, 255)); im.putpixel((92, 25), (255, 245, 180, 255))
        
        # Ruedas (doble trasera x=22, delantera x=76, y=32)
        def draw_wheel(cx, cy):
            for dy in range(-5, 6):
                for dx in range(-5, 6):
                    if dx*dx + dy*dy <= 26:
                        im.putpixel((cx + dx, cy + dy), TIRE)
            for dy in range(-2, 3):
                for dx in range(-2, 3):
                    if dx*dx + dy*dy <= 5:
                        im.putpixel((cx + dx, cy + dy), RIM)
            if f_idx == 0:
                for d in range(-2, 3):
                    im.putpixel((cx + d, cy), (40, 40, 40, 255))
            else:
                for d in range(-2, 3):
                    im.putpixel((cx, cy + d), (40, 40, 40, 255))
                    
        draw_wheel(22, 32)
        draw_wheel(76, 32)
        return im
        
    sheet.paste(draw_frame(0), (0, 0))
    sheet.paste(draw_frame(1), (fw, 0))
    
    out_dir = 'assets/sprites/vehicles'
    out_path = os.path.join(out_dir, 'micro_1.png')
    sheet.save(out_path)
    print(f'Saved: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save(os.path.join(out_dir, 'micro_1_preview.png'))

def create_horizontal_taxi(out_name, is_radiotaxi):
    fw, fh = 56, 26
    sheet = Image.new('RGBA', (fw * 2, fh), (0, 0, 0, 0))
    
    WHITE_BODY = (248, 250, 252, 255)
    WHITE_SHADE = (205, 210, 220, 255)
    WINDOW = (45, 60, 85, 255)
    BUMPER = (35, 38, 44, 255)
    TAXI_SIGN = (255, 215, 25, 255)
    CHECKER = (25, 25, 28, 255)
    TIRE = (26, 26, 28, 255)
    RIM = (210, 215, 225, 255)
    
    def draw_frame(f_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        
        # Techo sedán: x=16..38, y=6..10
        for y in range(6, 11):
            for x in range(16, 38):
                im.putpixel((x, y), WHITE_BODY)
                
        # Casquete de taxi en techo
        for y in range(2, 6):
            for x in range(23, 31):
                im.putpixel((x, y), TAXI_SIGN)
        im.putpixel((25, 4), (20, 20, 20, 255)); im.putpixel((27, 4), (20, 20, 20, 255))
        
        # Ventanas delantera y trasera
        for y in range(10, 15):
            for x in range(16, 25): # trasera
                im.putpixel((x, y), WINDOW)
            for x in range(27, 39): # delantera
                im.putpixel((x, y), WINDOW)
        # Parabrisas inclinados
        im.putpixel((15, 11), WINDOW); im.putpixel((14, 12), WINDOW); im.putpixel((13, 13), WINDOW)
        im.putpixel((40, 11), WINDOW); im.putpixel((41, 12), WINDOW); im.putpixel((42, 13), WINDOW)
        
        # Capó y maletera
        for y in range(13, 20):
            for x in range(40, 52): # capó delantero
                im.putpixel((x, y), WHITE_BODY)
            for x in range(6, 16):  # maletera trasera
                im.putpixel((x, y), WHITE_BODY)
                
        # Carrocería central
        for y in range(14, 21):
            for x in range(6, 52):
                im.putpixel((x, y), WHITE_BODY)
        for x in range(6, 52):
            im.putpixel((x, 20), WHITE_SHADE)
            
        # Cuadros de radio taxi
        if is_radiotaxi:
            for x in range(18, 38, 4):
                im.putpixel((x, 16), CHECKER); im.putpixel((x+1, 16), CHECKER)
                im.putpixel((x+2, 17), CHECKER); im.putpixel((x+3, 17), CHECKER)
                
        # Parachoques
        im.putpixel((52, 18), BUMPER); im.putpixel((53, 18), BUMPER)
        im.putpixel((5, 18), BUMPER); im.putpixel((4, 18), BUMPER)
        
        # Faroles
        im.putpixel((52, 15), (255, 245, 170, 255))
        im.putpixel((5, 15), (220, 40, 40, 255))
        
        # Ruedas (trasera x=13, delantera x=43, y=21)
        def draw_wheel(cx, cy):
            for dy in range(-3, 4):
                for dx in range(-3, 4):
                    if dx*dx + dy*dy <= 10:
                        im.putpixel((cx + dx, cy + dy), TIRE)
            for dy in range(-1, 2):
                for dx in range(-1, 2):
                    im.putpixel((cx + dx, cy + dy), RIM)
            if f_idx == 0:
                im.putpixel((cx, cy), (40, 40, 40, 255))
            else:
                im.putpixel((cx, cy), RIM)
                
        draw_wheel(13, 21)
        draw_wheel(43, 21)
        return im
        
    sheet.paste(draw_frame(0), (0, 0))
    sheet.paste(draw_frame(1), (fw, 0))
    
    out_dir = 'assets/sprites/vehicles'
    out_path = os.path.join(out_dir, f'{out_name}.png')
    sheet.save(out_path)
    print(f'Saved: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save(os.path.join(out_dir, f'{out_name}_preview.png'))

def create_horizontal_pumakatari():
    fw, fh = 140, 44
    sheet = Image.new('RGBA', (fw * 2, fh), (0, 0, 0, 0))
    
    GREY_BODY = (180, 185, 195, 255)
    GREY_SHADE = (135, 140, 150, 255)
    PUMA_YELLOW = (255, 215, 30, 255)
    PUMA_RED = (225, 45, 45, 255)
    WINDOW = (35, 48, 68, 255)
    DOOR = (55, 75, 105, 255)
    TIRE = (26, 26, 28, 255)
    RIM = (195, 200, 210, 255)
    LED = (255, 140, 25, 255)
    
    def draw_frame(f_idx):
        im = Image.new('RGBA', (fw, fh), (0, 0, 0, 0))
        
        # Carrocería moderna bus largo: x=10..132, y=6..34
        for y in range(6, 35):
            for x in range(10, 132):
                im.putpixel((x, y), GREY_BODY)
        for x in range(10, 132):
            im.putpixel((x, 34), GREY_SHADE)
            
        # Display LED frontal superior: x=112..130, y=7..11
        for y in range(7, 12):
            for x in range(112, 130):
                im.putpixel((x, y), (20, 20, 20, 255))
        for x in range(114, 128, 2):
            im.putpixel((x, 9), LED)
            
        # Ventanales panorámicos de pasajeros
        for y in range(12, 23):
            for x in range(16, 92):
                im.putpixel((x, y), WINDOW)
        # Parabrisas frontal enorme
        for y in range(12, 26):
            for x in range(112, 132):
                im.putpixel((x, y), WINDOW)
                
        # Puertas dobles acristaladas de pasajeros
        for y in range(12, 32):
            for x in range(96, 108): # delantera
                im.putpixel((x, y), DOOR)
            for x in range(40, 52):   # trasera
                im.putpixel((x, y), DOOR)
                
        # Gráfica del Puma Andino oficial en el lateral (amarillo y rojo)
        for x in range(56, 92):
            for y in range(25, 29):
                im.putpixel((x, y), PUMA_YELLOW)
        for x in range(60, 88):
            for y in range(27, 32):
                im.putpixel((x, y), PUMA_RED)
                
        # Ruedas dobles y eje delantero (trasera x=26, delantera x=104, y=34)
        def draw_wheel(cx, cy):
            for dy in range(-5, 6):
                for dx in range(-5, 6):
                    if dx*dx + dy*dy <= 25:
                        im.putpixel((cx + dx, cy + dy), TIRE)
            for dy in range(-2, 3):
                for dx in range(-2, 3):
                    if dx*dx + dy*dy <= 5:
                        im.putpixel((cx + dx, cy + dy), RIM)
            if f_idx == 0:
                for d in range(-2, 3):
                    im.putpixel((cx + d, cy), (40, 40, 40, 255))
            else:
                for d in range(-2, 3):
                    im.putpixel((cx, cy + d), (40, 40, 40, 255))
                    
        draw_wheel(26, 34)
        draw_wheel(104, 34)
        return im
        
    sheet.paste(draw_frame(0), (0, 0))
    sheet.paste(draw_frame(1), (fw, 0))
    
    out_dir = 'assets/sprites/vehicles'
    out_path = os.path.join(out_dir, 'pumakatari.png')
    sheet.save(out_path)
    print(f'Saved: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save(os.path.join(out_dir, 'pumakatari_preview.png'))

if __name__ == '__main__':
    os.makedirs('assets/sprites/vehicles', exist_ok=True)
    # Minibús 1 (Blanco, celeste y rojo)
    create_horizontal_minibus('minibus_1', (248, 250, 252, 255), (200, 205, 215, 255), (0, 180, 225, 255), (230, 45, 55, 255), (230, 45, 55, 255))
    # Minibús 2 (Beige, café y naranja)
    create_horizontal_minibus('minibus_2', (245, 235, 210, 255), (210, 200, 175, 255), (95, 60, 45, 255), (230, 110, 40, 255), (95, 60, 45, 255))
    # Micro clásico
    create_horizontal_micro()
    # Taxi clásico
    create_horizontal_taxi('taxi_1', False)
    # Taxi radiotaxi
    create_horizontal_taxi('taxi_2', True)
    # PumaKatari
    create_horizontal_pumakatari()
