import os
import numpy as np
from PIL import Image
from collections import deque

def isolate_background(im, threshold=235):
    im_rgba = im.convert('RGBA')
    arr = np.array(im_rgba)
    h, w = arr.shape[:2]
    
    bg_mask = np.zeros((h, w), dtype=bool)
    visited = np.zeros((h, w), dtype=bool)
    
    q = deque()
    for x in range(w):
        q.append((0, x)); q.append((h-1, x))
    for y in range(h):
        q.append((y, 0)); q.append((y, w-1))
        
    while q:
        y, x = q.popleft()
        if visited[y, x]: continue
        visited[y, x] = True
        r, g, b, _ = arr[y, x]
        if r >= threshold and g >= threshold and b >= threshold:
            bg_mask[y, x] = True
            for dy, dx in [(-1,0), (1,0), (0,-1), (0,1)]:
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx]:
                    q.append((ny, nx))
                    
    arr[bg_mask, 3] = 0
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
            
            # Crouched poses in row 3 might be shorter and wider
            max_w = 28.0
            max_h = 42.0 if r < 3 else 32.0
            
            scale = min(max_w / cw, max_h / ch)
            new_w = max(1, int(round(cw * scale)))
            new_h = max(1, int(round(ch * scale)))
            
            resized = char_crop.resize((new_w, new_h), Image.LANCZOS)
            arr = np.array(resized)
            arr[arr[..., 3] < 110, 3] = 0
            arr[arr[..., 3] >= 110, 3] = 255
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
