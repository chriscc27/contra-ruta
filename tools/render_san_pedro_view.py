import os
import re
import base64
import struct
from PIL import Image, ImageDraw, ImageFont

def render_level():
    # 1. Load tileset image
    tiles_img = Image.open('assets/sprites/environments/tiles_base.png').convert('RGBA')
    
    # 2. Parse tile map data from EjemploPerspectiva.tscn
    with open('scenes/levels/EjemploPerspectiva.tscn', 'r', encoding='utf-8') as f:
        scene_text = f.read()
        
    m = re.search(r'tile_map_data = PackedByteArray\("([^"]+)"\)', scene_text)
    if not m:
        print("Could not find tile_map_data")
        return
        
    raw_data = base64.b64decode(m.group(1))[2:] # Skip 2-byte header
    
    # Map is 30 tiles wide (960px) by 18 tiles high (576px)
    map_w, map_h = 30, 18
    canvas = Image.new('RGBA', (map_w * 32, map_h * 32), (0, 0, 0, 255))
    
    # In Godot 4 TileMapLayer, format is 12 bytes per tile:
    # int16 cell_x, int16 cell_y, int16 source_id, int16 atlas_x, int16 atlas_y, int16 alt_id
    for i in range(0, len(raw_data) - 11, 12):
        cell_x, cell_y, source_id, atlas_x, atlas_y, alt_id = struct.unpack('<hhhhhh', raw_data[i:i+12])
        if 0 <= cell_x < map_w and 0 <= cell_y < map_h:
            # Crop tile from tiles_img
            src_x = atlas_x * 32
            src_y = atlas_y * 32
            tile = tiles_img.crop((src_x, src_y, src_x + 32, src_y + 32))
            canvas.paste(tile, (cell_x * 32, cell_y * 32), tile)
            
    print("Base tilemap rendered successfully!")
    
    # 3. Y-Sorted Entities & Props
    # List of (y_origin, sprite, (draw_x, draw_y))
    render_queue = []
    
    def add_prop(texture_path, origin_x, origin_y):
        if not os.path.exists(texture_path):
            return
        tex = Image.open(texture_path).convert('RGBA')
        w, h = tex.size
        # Prop.gd places sprite at Vector2(-floor(size.x * 0.5), -size.y) relative to origin
        draw_x = int(origin_x - w // 2)
        draw_y = int(origin_y - h)
        render_queue.append((origin_y, tex, (draw_x, draw_y)))

    # Add San Pedro buildings at Y=192
    add_prop('assets/sprites/props/base/penal_san_pedro.png', 128, 192)
    add_prop('assets/sprites/props/base/comercio_colonial.png', 384, 192)
    add_prop('assets/sprites/props/base/iglesia_san_pedro.png', 672, 192)
    add_prop('assets/sprites/props/base/arbol.png', 880, 160)
    
    # Street items
    add_prop('assets/sprites/props/base/poste.png', 112, 224)
    add_prop('assets/sprites/props/base/poste.png', 432, 224)
    add_prop('assets/sprites/props/base/poste.png', 784, 224)
    add_prop('assets/sprites/props/base/basurero.png', 528, 224)
    
    # Minibus 131 at (352, 336)
    add_prop('assets/sprites/props/base/minibus_131.png', 352, 336)
    
    # NPCs and Player
    # Don Torrico at (432, 364)
    add_prop('assets/sprites/characters/torrico_idle.png', 432, 364)
    # Player at (400, 380)
    add_prop('assets/sprites/characters/choco_idle.png', 400, 380)
    
    # Passersby
    add_prop('assets/sprites/characters/pasajero_idle.png', 490, 248)
    add_prop('assets/sprites/characters/vendedora_idle.png', 560, 240)
    add_prop('assets/sprites/characters/cholita_32x48.png', 832, 240)
    
    # Lower Plaza area
    add_prop('assets/sprites/props/base/puesto_api.png', 128, 480)
    add_prop('assets/sprites/characters/vendedora_idle.png', 172, 500)
    add_prop('assets/sprites/props/base/caja.png', 240, 480)
    add_prop('assets/sprites/props/base/caja.png', 272, 480)
    add_prop('assets/sprites/props/base/banco.png', 448, 480)
    add_prop('assets/sprites/props/base/banco.png', 544, 480)
    add_prop('assets/sprites/props/base/basurero.png', 592, 480)
    
    # Rejas along park
    for i in range(8):
        add_prop('assets/sprites/props/base/reja.png', 656 + i * 32, 448)
        
    add_prop('assets/sprites/props/base/jardinera.png', 704, 512)
    add_prop('assets/sprites/props/base/jardinera.png', 800, 512)
    add_prop('assets/sprites/props/base/arbol.png', 880, 544)
    add_prop('assets/sprites/props/base/arbol.png', 48, 544)
    
    # Abuelito palomas
    if os.path.exists('assets/sprites/characters/abuelito_palomas_32x48.png'):
        ab_sheet = Image.open('assets/sprites/characters/abuelito_palomas_32x48.png').convert('RGBA')
        # Frame 0 is 32x48
        ab_sprite = ab_sheet.crop((0, 0, 32, 48))
        render_queue.append((470, ab_sprite, (448 - 16, 470 - 48)))
    
    # Sort by Y origin (ascending)
    render_queue.sort(key=lambda item: item[0])
    
    # Composite onto canvas
    for y_orig, spr, (dx, dy) in render_queue:
        canvas.paste(spr, (dx, dy), spr)
        
    # Save full map
    artifact_dir = r'C:\Users\CHRIS\.gemini\antigravity\brain\f2f96b16-f257-450a-a803-7b9a56f874ba'
    full_map_path = os.path.join(artifact_dir, 'san_pedro_full_map.png')
    canvas.save(full_map_path)
    print(f"Full map saved: {full_map_path}")
    
    # 4. Now render the Camera View (640x360) centered on Player (400, 380 - 64 = 316)
    # Camera limits: left=0, right=960, top=0, bottom=576
    cam_center_x = 400
    cam_center_y = 380 - 64 # 316
    cam_x = max(0, min(960 - 640, cam_center_x - 320)) # 80
    cam_y = max(0, min(576 - 360, cam_center_y - 180)) # 136
    
    cam_view = canvas.crop((cam_x, cam_y, cam_x + 640, cam_y + 360))
    
    # Draw HUD overlay
    hud_draw = ImageDraw.Draw(cam_view)
    font_large = ImageFont.truetype('assets/fonts/m5x7/m5x7.ttf', 16)
    font_small = ImageFont.truetype('assets/fonts/m5x7/m5x7.ttf', 12)
    
    # Top bar
    hud_draw.rectangle([0, 0, 640, 57], fill=(10, 15, 20, 237))
    hud_draw.text((12, 4), "ACTO 1  /  SAN PEDRO", fill=(223, 186, 120, 255), font=font_large)
    hud_draw.text((12, 27), "Habla con Torrico, junto a la puerta de la 131.", fill=(238, 228, 209, 255), font=font_large)
    
    # Suspicion bar
    hud_draw.text((460, 8), "SOSPECHA", fill=(223, 186, 120, 255), font=font_large)
    hud_draw.rectangle([530, 10, 628, 22], fill=(20, 24, 28, 255), outline=(50, 56, 64, 255))
    
    # Notebook reminder box
    hud_draw.rectangle([8, 62, 328, 99], fill=(15, 23, 31, 220))
    hud_draw.text((16, 66), "EL CHOCO · 2 rasgos anotados", fill=(238, 228, 209, 255), font=font_large)
    hud_draw.text((16, 82), "Esc / P · abrir libreta", fill=(180, 175, 165, 255), font=font_large)
    
    # Interaction prompt at bottom
    hud_draw.rectangle([0, 315, 640, 360], fill=(10, 15, 20, 237))
    t_prompt = "E · Hablar con Don Torrico"
    tb = hud_draw.textbbox((0, 0), t_prompt, font=font_large)
    hud_draw.text(((640 - (tb[2]-tb[0]))//2, 322), t_prompt, fill=(238, 228, 209, 255), font=font_large)
    hud_draw.text((12, 342), "E / Z · hablar    X · vocear    Esc · libreta    85 s    TAPADERA INACTIVA", fill=(180, 175, 165, 255), font=font_small)
    
    view_path = os.path.join(artifact_dir, 'san_pedro_ingame_view.png')
    cam_view.save(view_path)
    print(f"Ingame view saved: {view_path}")

if __name__ == '__main__':
    render_level()
