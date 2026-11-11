import os
from PIL import Image, ImageDraw, ImageFont
import numpy as np
from collections import deque

def isolate_and_crop(src_path, target_w, target_h):
    im = Image.open(src_path).convert('RGB')
    arr = np.array(im)
    h, w, _ = arr.shape
    
    # Magenta mask: high R, low G, high B
    is_magenta = (arr[:, :, 0] > 180) & (arr[:, :, 1] < 70) & (arr[:, :, 2] > 180)
    
    # Exterior flood fill from borders
    visited = np.zeros((h, w), dtype=bool)
    bg_mask = np.zeros((h, w), dtype=bool)
    q = deque()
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
        if is_magenta[y, x]:
            bg_mask[y, x] = True
            for dy, dx in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx]:
                    q.append((ny, nx))
                    
    fg_mask = ~bg_mask
    y_idx, x_idx = np.where(fg_mask)
    if len(y_idx) == 0:
        print(f"Error: No foreground in {src_path}")
        return None
        
    min_y, max_y = y_idx.min(), y_idx.max()
    min_x, max_x = x_idx.min(), x_idx.max()
    
    print(f"Cropping {src_path}: X [{min_x}, {max_x}], Y [{min_y}, {max_y}]")
    
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[:, :, :3] = arr
    rgba[:, :, 3] = np.where(fg_mask, 255, 0)
    
    cropped = Image.fromarray(rgba[min_y:max_y+1, min_x:max_x+1], mode='RGBA')
    resized = cropped.resize((target_w, target_h), Image.Resampling.LANCZOS)
    res_arr = np.array(resized)
    
    # Clean alpha threshold
    res_arr[res_arr[:, :, 3] < 128, 3] = 0
    res_arr[res_arr[:, :, 3] >= 128, 3] = 255
    
    # Clean magenta fringe
    pink_fringe = (res_arr[:, :, 0] > 170) & (res_arr[:, :, 1] < 90) & (res_arr[:, :, 2] > 170)
    res_arr[pink_fringe, 3] = 0
    
    return Image.fromarray(res_arr, mode='RGBA')

def process_all():
    artifact_dir = r'C:\Users\CHRIS\.gemini\antigravity\brain\f2f96b16-f257-450a-a803-7b9a56f874ba'
    
    basilica_src = os.path.join(artifact_dir, 'basilica_san_francisco_1794271072683.jpg')
    casona_src = os.path.join(artifact_dir, 'casona_sagarnaga_1794271069915.jpg')
    puestos_src = os.path.join(artifact_dir, 'puestos_perez_1794271135983.jpg')
    
    if os.path.exists(basilica_src):
        basilica = isolate_and_crop(basilica_src, 320, 224)
        basilica.save('assets/sprites/props/base/basilica_san_francisco.png')
        print("Saved basilica_san_francisco.png (320x224)")
        
    if os.path.exists(casona_src):
        casona = isolate_and_crop(casona_src, 256, 192)
        draw = ImageDraw.Draw(casona)
        font = ImageFont.truetype('assets/fonts/m5x7/m5x7.ttf', 13)
        draw.rectangle([20, 94, 126, 109], fill=(135, 52, 40, 255), outline=(38, 20, 18, 255))
        draw.rectangle([21, 95, 125, 108], outline=(178, 80, 64, 255))
        t = "ARTESANÍAS · SAGÁRNAGA"
        tb = draw.textbbox((0, 0), t, font=font)
        draw.text((20 + (106 - (tb[2]-tb[0]))//2, 94 + (15 - (tb[3]-tb[1]))//2), t, fill=(245, 235, 215, 255), font=font)
        casona.save('assets/sprites/props/base/casona_sagarnaga.png')
        print("Saved casona_sagarnaga.png (256x192)")

    if os.path.exists(puestos_src):
        puestos = isolate_and_crop(puestos_src, 256, 192)
        draw = ImageDraw.Draw(puestos)
        font = ImageFont.truetype('assets/fonts/m5x7/m5x7.ttf', 13)
        # Add sign for Comercial Pérez Velasco / San Francisco
        draw.rectangle([68, 54, 188, 69], fill=(42, 65, 82, 255), outline=(22, 34, 44, 255))
        draw.rectangle([69, 55, 187, 68], outline=(68, 102, 128, 255))
        t_com = "COMERCIAL SAN FRANCISCO"
        tb = draw.textbbox((0, 0), t_com, font=font)
        draw.text((68 + (120 - (tb[2]-tb[0]))//2, 54 + (15 - (tb[3]-tb[1]))//2), t_com, fill=(245, 240, 230, 255), font=font)
        puestos.save('assets/sprites/props/base/puestos_perez.png')
        print("Saved puestos_perez.png (256x192)")

if __name__ == '__main__':
    process_all()
