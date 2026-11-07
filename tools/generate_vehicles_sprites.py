import os
from PIL import Image

def create_minibus(color_body, stripe_color1, stripe_color2, sign_text, out_name):
    # 2 frames horizontales de 128x64 cada uno (total 256x64)
    w, h = 128, 64
    sheet = Image.new('RGBA', (w * 2, h), (0, 0, 0, 0))
    
    WINDOW_COLOR = (40, 50, 70, 255)
    WINDOW_SHINE = (80, 110, 150, 255)
    CHROME = (200, 205, 215, 255)
    TIRE = (30, 30, 35, 255)
    RIM_DARK = (100, 105, 115, 255)
    RIM_LIGHT = (180, 185, 195, 255)
    HEADLIGHT = (255, 245, 180, 255)
    TAILLIGHT = (220, 40, 40, 255)
    SIGN_BG = (240, 200, 40, 255)
    SIGN_TXT = (20, 20, 20, 255)
    
    def draw_frame(frame_idx):
        im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        # Carrocería principal (Toyota Hiace boxy silhouette)
        # Techo y laterales: x de 12 a 116, y de 16 a 48
        for y in range(16, 48):
            for x in range(12, 116):
                im.putpixel((x, y), color_body)
                
        # Curva frontal aerodinámica (trompa a la derecha x=116..122)
        for y in range(26, 48):
            for x in range(116, 122):
                im.putpixel((x, y), color_body)
        for y in range(32, 48):
            im.putpixel((122, y), color_body)
            
        # Ventanas laterales y parabrisas
        # Parabrisas frontal: x=106..120, y=20..31
        for y in range(21, 31):
            for x in range(106, 116):
                im.putpixel((x, y), WINDOW_COLOR)
        im.putpixel((116, 25), WINDOW_SHINE); im.putpixel((117, 26), WINDOW_SHINE)
        
        # Ventanillas laterales de pasajeros
        # Ventana conductor: x=88..102, y=21..31
        for y in range(21, 31):
            for x in range(88, 102):
                im.putpixel((x, y), WINDOW_COLOR)
        # Ventana 2: x=64..84, y=21..31
        for y in range(21, 31):
            for x in range(64, 84):
                im.putpixel((x, y), WINDOW_COLOR)
        # Ventana 3: x=40..60, y=21..31
        for y in range(21, 31):
            for x in range(40, 60):
                im.putpixel((x, y), WINDOW_COLOR)
        # Ventana trasera: x=16..36, y=21..31
        for y in range(21, 31):
            for x in range(16, 36):
                im.putpixel((x, y), WINDOW_COLOR)
                
        # Franjas decorativas típicas de sindicato paceño
        for x in range(12, 122):
            im.putpixel((x, 34), stripe_color1)
            im.putpixel((x, 35), stripe_color1)
            im.putpixel((x, 36), stripe_color2)
            
        # Letrero de ruta en el parabrisas
        for x in range(92, 114):
            im.putpixel((x, 19), SIGN_BG)
            im.putpixel((x, 20), SIGN_BG)
        # Letras pixeladas
        for x in range(94, 112, 2):
            im.putpixel((x, 19), SIGN_TXT)
            
        # Parachoques delantero y trasero
        for y in range(44, 48):
            for x in range(122, 125):
                im.putpixel((x, y), CHROME)
            for x in range(9, 12):
                im.putpixel((x, y), CHROME)
                
        # Faroles
        im.putpixel((122, 38), HEADLIGHT); im.putpixel((122, 39), HEADLIGHT)
        im.putpixel((10, 36), TAILLIGHT); im.putpixel((10, 37), TAILLIGHT)
        
        # Ruedas (Delantera centro x=102, y=50; Trasera centro x=36, y=50)
        def draw_wheel(cx, cy):
            # Neumático radio 8
            for dy in range(-7, 8):
                for dx in range(-7, 8):
                    if dx*dx + dy*dy <= 49:
                        im.putpixel((cx + dx, cy + dy), TIRE)
            # Rin radio 4 con animación de rotación
            for dy in range(-4, 5):
                for dx in range(-4, 5):
                    if dx*dx + dy*dy <= 16:
                        im.putpixel((cx + dx, cy + dy), RIM_DARK)
            # Rayos del rin rotando según frame_idx
            if frame_idx == 0:
                for d in range(-3, 4):
                    im.putpixel((cx + d, cy), RIM_LIGHT)
                    im.putpixel((cx, cy + d), RIM_LIGHT)
            else:
                for d in range(-3, 4):
                    im.putpixel((cx + d, cy + d), RIM_LIGHT)
                    im.putpixel((cx + d, cy - d), RIM_LIGHT)
                    
        draw_wheel(36, 50)
        draw_wheel(102, 50)
        return im
        
    sheet.paste(draw_frame(0), (0, 0))
    sheet.paste(draw_frame(1), (w, 0))
    out_path = f'assets/sprites/vehicles/{out_name}.png'
    sheet.save(out_path)
    print(f'Saved: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save(f'assets/sprites/vehicles/{out_name}_preview.png')

def create_micro():
    # Colectivo clásico multicolor 160x68 px (2 frames = 320x68)
    w, h = 160, 68
    sheet = Image.new('RGBA', (w * 2, h), (0, 0, 0, 0))
    
    RED_ROOF = (210, 45, 45, 255)
    YELLOW_MID = (245, 195, 35, 255)
    BLUE_LOWER = (35, 95, 185, 255)
    CHROME = (220, 225, 230, 255)
    WINDOW = (35, 45, 60, 255)
    TIRE = (28, 28, 32, 255)
    RIM = (230, 200, 50, 255) # rines amarillos clásicos
    
    def draw_frame(frame_idx):
        im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        # Techo rojo curvado
        for y in range(12, 22):
            for x in range(14, 138):
                im.putpixel((x, y), RED_ROOF)
        # Chimenea de escape en el techo
        for y in range(6, 14):
            im.putpixel((18, y), CHROME); im.putpixel((19, y), CHROME)
        # Letrero de línea en techo: "LÍNEA 2 - CHASQUIPAMPA"
        for y in range(9, 14):
            for x in range(60, 120):
                im.putpixel((x, y), (255, 255, 255, 255))
        for x in range(64, 116, 3):
            im.putpixel((x, 11), (200, 30, 30, 255))
            
        # Zona media amarilla con ventanillas
        for y in range(22, 36):
            for x in range(12, 146):
                im.putpixel((x, y), YELLOW_MID)
        # Ventanillas
        for vx in range(20, 125, 22):
            for y in range(23, 33):
                for x in range(vx, vx + 16):
                    im.putpixel((x, y), WINDOW)
        # Parabrisas delantero curvo
        for y in range(23, 33):
            for x in range(126, 146):
                im.putpixel((x, y), WINDOW)
                
        # Trompa curva redonda (Mercedes 1114)
        for y in range(30, 52):
            for x in range(140, 154):
                im.putpixel((x, y), YELLOW_MID)
        for y in range(36, 52):
            for x in range(150, 156):
                im.putpixel((x, y), CHROME) # Parrilla delantera redonda
                
        # Parte inferior azul
        for y in range(36, 52):
            for x in range(10, 148):
                im.putpixel((x, y), BLUE_LOWER)
                
        # Ruedas pesadas (delantera x=130, y=54; doble trasera x=42, y=54)
        def draw_wheel(cx, cy):
            for dy in range(-8, 9):
                for dx in range(-8, 9):
                    if dx*dx + dy*dy <= 64:
                        im.putpixel((cx + dx, cy + dy), TIRE)
            for dy in range(-4, 5):
                for dx in range(-4, 5):
                    if dx*dx + dy*dy <= 16:
                        im.putpixel((cx + dx, cy + dy), RIM)
            if frame_idx == 0:
                for d in range(-3, 4):
                    im.putpixel((cx + d, cy), (40, 40, 40, 255))
            else:
                for d in range(-3, 4):
                    im.putpixel((cx, cy + d), (40, 40, 40, 255))
                    
        draw_wheel(42, 54)
        draw_wheel(130, 54)
        return im
        
    sheet.paste(draw_frame(0), (0, 0))
    sheet.paste(draw_frame(1), (w, 0))
    out_path = 'assets/sprites/vehicles/micro_1.png'
    sheet.save(out_path)
    print(f'Saved: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save('assets/sprites/vehicles/micro_1_preview.png')

def create_taxi(is_radiotaxi, out_name):
    # Sedán blanco 96x48 px (2 frames = 192x48)
    w, h = 96, 48
    sheet = Image.new('RGBA', (w * 2, h), (0, 0, 0, 0))
    
    WHITE_BODY = (245, 246, 248, 255)
    WHITE_SHADE = (210, 215, 222, 255)
    WINDOW = (45, 55, 75, 255)
    BUMPER = (40, 42, 48, 255)
    TAXI_SIGN = (255, 225, 40, 255)
    CHECKER = (30, 30, 30, 255)
    TIRE = (30, 30, 35, 255)
    RIM = (200, 205, 215, 255)
    
    def draw_frame(frame_idx):
        im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        # Carrocería sedán
        # Techo: x=30..66, y=14..22
        for y in range(14, 22):
            for x in range(30, 66):
                im.putpixel((x, y), WHITE_BODY)
        # Casquete de taxi arriba del techo
        for y in range(10, 14):
            for x in range(44, 54):
                im.putpixel((x, y), TAXI_SIGN)
        im.putpixel((48, 12), (20, 20, 20, 255)); im.putpixel((49, 12), (20, 20, 20, 255))
        
        # Ventanillas delantera y trasera con postes
        for y in range(18, 25):
            for x in range(32, 46):
                im.putpixel((x, y), WINDOW)
            for x in range(48, 64):
                im.putpixel((x, y), WINDOW)
        # Parabrisas curvos
        for y in range(19, 26):
            im.putpixel((65, y), WINDOW); im.putpixel((66, y), WINDOW)
            im.putpixel((29, y), WINDOW); im.putpixel((30, y), WINDOW)
            
        # Parte baja carrocería sedán: x=8..88, y=25..38
        for y in range(25, 38):
            for x in range(8, 88):
                im.putpixel((x, y), WHITE_BODY)
                
        # Trompa inclinada (capó): x=66..88, y=25..30
        for y in range(25, 30):
            for x in range(66, 88):
                im.putpixel((x, y), WHITE_BODY)
        # Maletera: x=8..28, y=25..30
        for y in range(25, 30):
            for x in range(8, 28):
                im.putpixel((x, y), WHITE_BODY)
                
        # Franjas a cuadros en puertas si es radiotaxi
        if is_radiotaxi:
            for x in range(30, 64, 4):
                im.putpixel((x, 30), CHECKER); im.putpixel((x+1, 30), CHECKER)
                im.putpixel((x+2, 31), CHECKER); im.putpixel((x+3, 31), CHECKER)
                
        # Parachoques
        for y in range(34, 38):
            im.putpixel((6, y), BUMPER); im.putpixel((7, y), BUMPER)
            im.putpixel((88, y), BUMPER); im.putpixel((89, y), BUMPER)
            
        # Ruedas (x=24, y=39; x=74, y=39)
        def draw_wheel(cx, cy):
            for dy in range(-6, 7):
                for dx in range(-6, 7):
                    if dx*dx + dy*dy <= 36:
                        im.putpixel((cx + dx, cy + dy), TIRE)
            for dy in range(-3, 4):
                for dx in range(-3, 4):
                    if dx*dx + dy*dy <= 9:
                        im.putpixel((cx + dx, cy + dy), RIM)
            if frame_idx == 1:
                im.putpixel((cx, cy), (40, 40, 40, 255))
                
        draw_wheel(24, 39)
        draw_wheel(74, 39)
        return im
        
    sheet.paste(draw_frame(0), (0, 0))
    sheet.paste(draw_frame(1), (w, 0))
    out_path = f'assets/sprites/vehicles/{out_name}.png'
    sheet.save(out_path)
    print(f'Saved: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save(f'assets/sprites/vehicles/{out_name}_preview.png')

def create_pumakatari():
    # Gran autobús municipal PumaKatari 192x64 px (2 frames = 384x64)
    w, h = 192, 64
    sheet = Image.new('RGBA', (w * 2, h), (0, 0, 0, 0))
    
    GREY_BODY = (175, 180, 190, 255)
    GREY_SHADE = (140, 145, 155, 255)
    PUMA_YELLOW = (255, 210, 30, 255)
    PUMA_RED = (225, 45, 45, 255)
    WINDOW = (35, 45, 65, 255)
    DOOR_GLASS = (60, 85, 115, 255)
    TIRE = (28, 28, 32, 255)
    RIM = (195, 200, 210, 255)
    LED_SIGN = (255, 140, 20, 255)
    
    def draw_frame(frame_idx):
        im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        # Carrocería moderna rectangular larga
        # x=14..180, y=14..48
        for y in range(14, 48):
            for x in range(14, 180):
                im.putpixel((x, y), GREY_BODY)
                
        # Letrero LED superior
        for y in range(16, 20):
            for x in range(125, 175):
                im.putpixel((x, y), (20, 20, 20, 255))
        for x in range(128, 172, 2):
            im.putpixel((x, 18), LED_SIGN)
            
        # Ventanales panorámicos de pasajeros
        for y in range(21, 33):
            for x in range(18, 115):
                im.putpixel((x, y), WINDOW)
        # Parabrisas frontal enorme
        for y in range(21, 40):
            for x in range(155, 178):
                im.putpixel((x, y), WINDOW)
                
        # Puertas dobles de subida y bajada
        for y in range(21, 46):
            for x in range(120, 134): # puerta delantera
                im.putpixel((x, y), DOOR_GLASS)
            for x in range(50, 64):   # puerta trasera
                im.putpixel((x, y), DOOR_GLASS)
                
        # Gráfica lateral oficial del Puma Andino (patrón geométrico amarillo y rojo)
        for x in range(68, 115):
            for y in range(35, 40):
                im.putpixel((x, y), PUMA_YELLOW)
        for x in range(74, 110):
            for y in range(37, 43):
                im.putpixel((x, y), PUMA_RED)
                
        # Ruedas (trasera x=36, delantera x=142)
        def draw_wheel(cx, cy):
            for dy in range(-7, 8):
                for dx in range(-7, 8):
                    if dx*dx + dy*dy <= 49:
                        im.putpixel((cx + dx, cy + dy), TIRE)
            for dy in range(-4, 5):
                for dx in range(-4, 5):
                    if dx*dx + dy*dy <= 16:
                        im.putpixel((cx + dx, cy + dy), RIM)
            if frame_idx == 1:
                im.putpixel((cx, cy), (40, 40, 40, 255))
                
        draw_wheel(36, 50)
        draw_wheel(142, 50)
        return im
        
    sheet.paste(draw_frame(0), (0, 0))
    sheet.paste(draw_frame(1), (w, 0))
    out_path = 'assets/sprites/vehicles/pumakatari.png'
    sheet.save(out_path)
    print(f'Saved: {out_path} ({sheet.size})')
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save('assets/sprites/vehicles/pumakatari_preview.png')

if __name__ == '__main__':
    os.makedirs('assets/sprites/vehicles', exist_ok=True)
    # 9. Minibús 1 (Blanco con celeste y rojo)
    create_minibus((245, 245, 250, 255), (45, 140, 235, 255), (225, 45, 45, 255), "SAN PEDRO", "minibus_1")
    # 10. Minibús 2 (Beige con café y naranja)
    create_minibus((235, 225, 195, 255), (140, 85, 45, 255), (225, 120, 30, 255), "VILLA FATIMA", "minibus_2")
    # 11. Micro Colectivo clásico
    create_micro()
    # 12. Taxi clásico (sedán blanco con casquete)
    create_taxi(False, "taxi_1")
    # 13. Taxi radiotaxi (sedán blanco con cuadros)
    create_taxi(True, "taxi_2")
    # 14. PumaKatari
    create_pumakatari()
