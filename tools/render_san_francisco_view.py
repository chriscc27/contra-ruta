import os
import re
import base64
import struct
from PIL import Image, ImageDraw, ImageFont

def render_level():
    tiles_img = Image.open('assets/sprites/environments/tiles_base.png').convert('RGBA')
    
    with open('scenes/levels/EjemploPerspectiva.tscn', 'r', encoding='utf-8') as f:
        scene_text = f.read()
        
    m = re.search(r'tile_map_data = PackedByteArray\("([^"]+)"\)', scene_text)
    if not m:
        print("Could not find tile_map_data")
        return
        
    raw_data = base64.b64decode(m.group(1))[2:] # Skip 2-byte header
    
    map_w, map_h = 30, 18
    canvas = Image.new('RGBA', (map_w * 32, map_h * 32), (0, 0, 0, 255))
    
    for i in range(0, len(raw_data) - 11, 12):
        cell_x, cell_y, source_id, atlas_x, atlas_y, alt_id = struct.unpack('<hhhhhh', raw_data[i:i+12])
        if 0 <= cell_x < map_w and 0 <= cell_y < map_h:
            src_x = atlas_x * 32
            src_y = atlas_y * 32
            tile = tiles_img.crop((src_x, src_y, src_x + 32, src_y + 32))
            canvas.paste(tile, (cell_x * 32, cell_y * 32), tile)
            
    render_queue = []
    
    def add_prop(texture_path, origin_x, origin_y):
        if not os.path.exists(texture_path):
            return
        tex = Image.open(texture_path).convert('RGBA')
        w, h = tex.size
        draw_x = int(origin_x - w // 2)
        draw_y = int(origin_y - h)
        render_queue.append((origin_y, tex, (draw_x, draw_y)))

    # Buildings along top street wall (Y=192)
    # 1. Puestos de la Pérez Velasco (X: 0 to 256)
    add_prop('assets/sprites/props/base/puestos_perez.png', 128, 192)
    # 2. Basílica Menor de San Francisco (X: 256 to 576, 320px wide)
    add_prop('assets/sprites/props/base/basilica_san_francisco.png', 416, 192)
    # 3. Casona Sagárnaga (X: 576 to 832, 256px wide)
    add_prop('assets/sprites/props/base/casona_sagarnaga.png', 704, 192)
    # Churchyard tree at right edge
    add_prop('assets/sprites/props/base/arbol.png', 880, 160)
    # Extra street stall on the right
    add_prop('assets/sprites/props/base/puesto_api.png', 850, 224)
    
    # Street furniture
    add_prop('assets/sprites/props/base/poste.png', 112, 224)
    add_prop('assets/sprites/props/base/poste.png', 432, 224)
    add_prop('assets/sprites/props/base/poste.png', 784, 224)
    add_prop('assets/sprites/props/base/basurero.png', 528, 224)
    
    # Minibus 131 at (352, 336)
    add_prop('assets/sprites/props/base/minibus_131.png', 352, 336)
    
    # Torrico and Player
    add_prop('assets/sprites/characters/torrico_idle.png', 432, 364)
    add_prop('assets/sprites/characters/choco_idle.png', 400, 380)
    
    # Cebras viales directing pedestrians at crossing
    add_prop('assets/sprites/characters/cebra_idle.png', 584, 280)
    add_prop('assets/sprites/characters/cebra_idle.png', 632, 330)
    
    # 4 Suspects in caps ("El Choco" candidates)
    for n in range(4):
        add_prop('assets/sprites/characters/choco_idle.png', 530 + n * 88, 404)
        
    # Yatiri in Plaza San Francisco
    add_prop('assets/sprites/characters/yatiri_32x48.png', 210, 510)
    
    # Lower plaza area
    add_prop('assets/sprites/props/base/puesto_api.png', 128, 480)
    add_prop('assets/sprites/characters/vendedora_idle.png', 172, 500)
    add_prop('assets/sprites/props/base/banco.png', 448, 480)
    add_prop('assets/sprites/props/base/banco.png', 544, 480)
    add_prop('assets/sprites/props/base/basurero.png', 592, 480)
    
    for i in range(8):
        add_prop('assets/sprites/props/base/reja.png', 656 + i * 32, 448)
        
    add_prop('assets/sprites/props/base/jardinera.png', 704, 512)
    add_prop('assets/sprites/props/base/jardinera.png', 800, 512)
    add_prop('assets/sprites/props/base/arbol.png', 880, 544)
    add_prop('assets/sprites/props/base/arbol.png', 48, 544)
    
    # Y-sort
    render_queue.sort(key=lambda item: item[0])
    
    for y_orig, spr, (dx, dy) in render_queue:
        canvas.paste(spr, (dx, dy), spr)
        
    artifact_dir = r'C:\Users\CHRIS\.gemini\antigravity\brain\f2f96b16-f257-450a-a803-7b9a56f874ba'
    full_map_path = os.path.join(artifact_dir, 'san_francisco_full_map.png')
    canvas.save(full_map_path)
    print(f"Full map saved: {full_map_path}")
    
    # 4. Camera View 640x360 centered around the crossing / San Francisco (camera X=250, Y=136)
    cam_x = 220
    cam_y = 136
    cam_view = canvas.crop((cam_x, cam_y, cam_x + 640, cam_y + 360))
    
    hud_draw = ImageDraw.Draw(cam_view)
    font_large = ImageFont.truetype('assets/fonts/m5x7/m5x7.ttf', 16)
    font_small = ImageFont.truetype('assets/fonts/m5x7/m5x7.ttf', 12)
    
    # Top HUD
    hud_draw.rectangle([0, 0, 640, 57], fill=(10, 15, 20, 237))
    hud_draw.text((12, 4), "ACTO 1  /  PÉREZ VELASCO · SAN FRANCISCO", fill=(223, 186, 120, 255), font=font_large)
    hud_draw.text((12, 27), "Identifica a El Choco entre los sospechosos de la plaza.", fill=(238, 228, 209, 255), font=font_large)
    
    hud_draw.text((460, 8), "SOSPECHA", fill=(223, 186, 120, 255), font=font_large)
    hud_draw.rectangle([530, 10, 628, 22], fill=(20, 24, 28, 255), outline=(50, 56, 64, 255))
    
    hud_draw.rectangle([8, 62, 328, 99], fill=(15, 23, 31, 220))
    hud_draw.text((16, 66), "EL CHOCO · Diente de oro · Taza de café", fill=(238, 228, 209, 255), font=font_large)
    hud_draw.text((16, 82), "Esc / P · abrir libreta", fill=(180, 175, 165, 255), font=font_large)
    
    # Bottom HUD
    hud_draw.rectangle([0, 315, 640, 360], fill=(10, 15, 20, 237))
    t_prompt = "E · Observar sospechoso"
    tb = hud_draw.textbbox((0, 0), t_prompt, font=font_large)
    hud_draw.text(((640 - (tb[2]-tb[0]))//2, 322), t_prompt, fill=(238, 228, 209, 255), font=font_large)
    hud_draw.text((12, 342), "E / Z · interactuar    Paso seguro con Cebras    Esc · libreta    72 s", fill=(180, 175, 165, 255), font=font_small)
    
    view_path = os.path.join(artifact_dir, 'san_francisco_ingame_view.png')
    cam_view.save(view_path)
    print(f"Ingame view saved: {view_path}")

if __name__ == '__main__':
    render_level()
