import numpy as np
from PIL import Image

def assemble():
    src_path = 'assets/sprites/characters/perro_isolated_1024.png'
    src = Image.open(src_path).convert('RGBA')
    
    cell_w, cell_h = 256, 256
    target_w, target_h = 32, 32
    
    sheet = Image.new('RGBA', (target_w * 4, target_h * 4), (0, 0, 0, 0))
    
    # Ground reference row in 32x32 cell
    GROUND_Y = 29
    
    for r in range(4):
        for c in range(4):
            box = (c * cell_w, r * cell_h, (c + 1) * cell_w, (r + 1) * cell_h)
            cell = src.crop(box)
            bbox = cell.getbbox()
            if not bbox:
                continue
                
            dog = cell.crop(bbox)
            dw, dh = dog.size
            
            # Target dimensions: fit dog nicely inside 28x22 for walk/run, or 28x25 for sit/stretch
            max_w = 28.0
            max_h = 24.0
            
            # For sleeping poses, dog is flatter and longer
            if r == 3:
                max_w = 28.0
                max_h = 20.0
            elif r == 2 and c == 1: # Sitting is taller
                max_w = 22.0
                max_h = 25.0
                
            scale = min(max_w / dw, max_h / dh)
            new_w = max(1, int(round(dw * scale)))
            new_h = max(1, int(round(dh * scale)))
            
            dog_resized = dog.resize((new_w, new_h), Image.LANCZOS)
            arr = np.array(dog_resized)
            
            # Clean alpha threshold to maintain crisp pixel art edges
            arr[arr[..., 3] < 110, 3] = 0
            arr[arr[..., 3] >= 110, 3] = 255
            clean_dog = Image.fromarray(arr)
            
            # Place in 32x32 frame
            f32 = Image.new('RGBA', (target_w, target_h), (0, 0, 0, 0))
            paste_x = (target_w - new_w) // 2
            paste_y = GROUND_Y - new_h
            f32.paste(clean_dog, (paste_x, paste_y), clean_dog)
            
            sheet.paste(f32, (c * target_w, r * target_h))
            
    out_path = 'assets/sprites/characters/perro_32x32.png'
    sheet.save(out_path)
    print(f'Saved {out_path} ({sheet.size})')
    
    # 4x preview
    preview = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    preview_path = 'assets/sprites/characters/perro_32x32_preview.png'
    preview.save(preview_path)
    print(f'Saved {preview_path} ({preview.size})')

if __name__ == '__main__':
    assemble()
