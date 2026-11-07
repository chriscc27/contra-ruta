import os
import numpy as np
from PIL import Image
from collections import deque

def isolate_white_bg(im, threshold=230):
    im_rgba = im.convert('RGBA')
    arr = np.array(im_rgba)
    h, w = arr.shape[:2]
    
    bg_mask = np.zeros((h, w), dtype=bool)
    visited = np.zeros((h, w), dtype=bool)
    
    q = deque()
    for x in range(w):
        q.append((0, x)); q.append((h - 1, x))
    for y in range(h):
        q.append((y, 0)); q.append((y, w - 1))
        
    while q:
        y, x = q.popleft()
        if visited[y, x]:
            continue
        visited[y, x] = True
        
        r, g, b = arr[y, x, :3]
        if r >= threshold and g >= threshold and b >= threshold:
            bg_mask[y, x] = True
            for dy, dx in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx]:
                    q.append((ny, nx))
                    
    arr[bg_mask, 3] = 0
    return Image.fromarray(arr)

def process_vehicle(input_jpg_path, out_name, target_w=160, target_h=68, hframes=2):
    raw = Image.open(input_jpg_path)
    isolated = isolate_white_bg(raw)
    
    # Si la imagen tiene 2 frames lado a lado (mitad izquierda y mitad derecha)
    w, h = isolated.size
    mid_x = w // 2
    
    f1 = isolated.crop((0, 0, mid_x, h))
    f2 = isolated.crop((mid_x, 0, w, h))
    
    bbox1 = f1.getbbox()
    bbox2 = f2.getbbox()
    
    if not bbox1 and not bbox2:
        print("Error: No vehicle found in image!")
        return
        
    # Si solo hay un vehículo grande o dos frames
    if bbox1 and not bbox2:
        # Quizás el vehículo abarca toda la imagen
        bbox_full = isolated.getbbox()
        f1 = isolated.crop(bbox_full)
        f2 = f1.copy()
    else:
        f1 = f1.crop(bbox1) if bbox1 else f2.crop(bbox2)
        f2 = f2.crop(bbox2) if bbox2 else f1.copy()
        
    # Escalar ambos al tamaño objetivo
    scale = min((target_w - 4) / max(f1.width, f2.width), (target_h - 4) / max(f1.height, f2.height))
    nw1 = max(1, int(round(f1.width * scale)))
    nh1 = max(1, int(round(f1.height * scale)))
    nw2 = max(1, int(round(f2.width * scale)))
    nh2 = max(1, int(round(f2.height * scale)))
    
    res1 = f1.resize((nw1, nh1), Image.LANCZOS)
    res2 = f2.resize((nw2, nh2), Image.LANCZOS)
    
    # Threshold alpha for crisp pixel art
    def clean_alpha(im):
        a = np.array(im)
        a[a[..., 3] < 120, 3] = 0
        a[a[..., 3] >= 120, 3] = 255
        return Image.fromarray(a)
        
    res1 = clean_alpha(res1)
    res2 = clean_alpha(res2)
    
    sheet = Image.new('RGBA', (target_w * hframes, target_h), (0, 0, 0, 0))
    
    # Pegar alineados al fondo (ruedas abajo)
    p1 = Image.new('RGBA', (target_w, target_h), (0, 0, 0, 0))
    p1.paste(res1, ((target_w - nw1) // 2, target_h - nh1 - 2), res1)
    
    p2 = Image.new('RGBA', (target_w, target_h), (0, 0, 0, 0))
    p2.paste(res2, ((target_w - nw2) // 2, target_h - nh2 - 2), res2)
    
    sheet.paste(p1, (0, 0))
    sheet.paste(p2, (target_w, 0))
    
    out_dir = 'assets/sprites/vehicles'
    os.makedirs(out_dir, exist_ok=True)
    out_path = os.path.join(out_dir, f'{out_name}.png')
    sheet.save(out_path)
    print(f'Saved vehicle: {out_path} ({sheet.size})')
    
    preview = sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST)
    preview.save(os.path.join(out_dir, f'{out_name}_preview.png'))

if __name__ == '__main__':
    import sys
    # python process_vehicle_sheet.py <jpg> <name> <w> <h>
    jpg = sys.argv[1]
    name = sys.argv[2]
    tw = int(sys.argv[3]) if len(sys.argv) > 3 else 160
    th = int(sys.argv[4]) if len(sys.argv) > 4 else 68
    process_vehicle(jpg, name, tw, th)
