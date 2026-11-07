import os
import numpy as np
from PIL import Image
from collections import deque

def isolate_background(im):
    im_rgba = im.convert('RGBA')
    arr = np.array(im_rgba)
    h, w = arr.shape[:2]
    
    # Muestrear el color de fondo de las 4 esquinas
    corners = [
        arr[0, 0, :3].astype(float),
        arr[0, w-1, :3].astype(float),
        arr[h-1, 0, :3].astype(float),
        arr[h-1, w-1, :3].astype(float)
    ]
    bg_color = np.median(corners, axis=0)
    print(f"Detected BG Color: {bg_color}")
    
    # Determinar si es croma verde o blanco u otro
    is_green_screen = (bg_color[1] > 160 and bg_color[1] > bg_color[0] * 1.3 and bg_color[1] > bg_color[2] * 1.3)
    is_white_screen = (bg_color[0] > 210 and bg_color[1] > 210 and bg_color[2] > 210)
    
    bg_mask = np.zeros((h, w), dtype=bool)
    visited = np.zeros((h, w), dtype=bool)
    
    q = deque()
    # Iniciar flood fill desde los bordes exteriores
    for x in range(w):
        q.append((0, x))
        q.append((h - 1, x))
    for y in range(h):
        q.append((y, 0))
        q.append((y, w - 1))
        
    while q:
        y, x = q.popleft()
        if visited[y, x]:
            continue
        visited[y, x] = True
        
        r, g, b = arr[y, x, :3].astype(float)
        
        is_bg = False
        if is_green_screen:
            # Verde predominante
            if g > 130 and g > r * 1.15 and g > b * 1.15:
                is_bg = True
            elif np.linalg.norm(np.array([r, g, b]) - bg_color) < 70.0:
                is_bg = True
        elif is_white_screen:
            if r >= 220 and g >= 220 and b >= 220:
                is_bg = True
        else:
            if np.linalg.norm(np.array([r, g, b]) - bg_color) < 45.0:
                is_bg = True
                
        if is_bg:
            bg_mask[y, x] = True
            for dy, dx in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx]:
                    q.append((ny, nx))
                    
    arr[bg_mask, 3] = 0
    
    # Desaturar / limpiar halos verdes en bordes semi-transparentes
    if is_green_screen:
        # Cualquier píxel vecino a fondo verde que tenga exceso de verde
        edge_pixels = (~bg_mask) & (arr[..., 1] > arr[..., 0] * 1.4) & (arr[..., 1] > arr[..., 2] * 1.4) & (arr[..., 1] > 180)
        arr[edge_pixels, 3] = 0
        
    return Image.fromarray(arr)

def process_human_sheet(input_jpg_path, output_name, target_ground_y=45):
    raw = Image.open(input_jpg_path)
    isolated = isolate_background(raw)
    
    cell_w, cell_h = 256, 256
    frame_w, frame_h = 32, 48
    
    sheet = Image.new('RGBA', (frame_w * 4, frame_h * 4), (0, 0, 0, 0))
    
    for r in range(4):
        for c in range(4):
            box = (c * cell_w, r * cell_h, (c + 1) * cell_w, (r + 1) * cell_h)
            cell = isolated.crop(box)
            bbox = cell.getbbox()
            if not bbox:
                continue
                
            char_crop = cell.crop(bbox)
            cw, ch = char_crop.size
            
            # Limitar tamaño máximo para que no se desborde del 32x48
            max_w = 28.0
            max_h = 42.0 if r < 3 else 36.0
            
            scale = min(max_w / cw, max_h / ch)
            new_w = max(1, int(round(cw * scale)))
            new_h = max(1, int(round(ch * scale)))
            
            resized = char_crop.resize((new_w, new_h), Image.LANCZOS)
            arr = np.array(resized)
            arr[arr[..., 3] < 120, 3] = 0
            arr[arr[..., 3] >= 120, 3] = 255
            clean = Image.fromarray(arr)
            
            f_img = Image.new('RGBA', (frame_w, frame_h), (0, 0, 0, 0))
            paste_x = (frame_w - new_w) // 2
            paste_y = target_ground_y - new_h
            f_img.paste(clean, (paste_x, paste_y), clean)
            
            sheet.paste(f_img, (c * frame_w, r * frame_h))
            
    out_dir = 'assets/sprites/characters'
    os.makedirs(out_dir, exist_ok=True)
    out_sheet = os.path.join(out_dir, f'{output_name}_32x48.png')
    sheet.save(out_sheet)
    print(f'Saved: {out_sheet} ({sheet.size})')
    
    preview = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    out_preview = os.path.join(out_dir, f'{output_name}_32x48_preview.png')
    preview.save(out_preview)
    print(f'Saved preview: {out_preview} ({preview.size})')
    return out_sheet

if __name__ == '__main__':
    import sys
    if len(sys.argv) > 2:
        process_human_sheet(sys.argv[1], sys.argv[2])
    else:
        print('Usage: python process_sprite.py <input.jpg> <output_name>')
