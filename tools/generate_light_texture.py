"""Genera texturas de luz radial para PointLight2D en Godot."""
import math
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIGHTS_DIR = os.path.join(ROOT, "assets", "sprites", "lights")
os.makedirs(LIGHTS_DIR, exist_ok=True)


def make_radial_light(size: int, radius: float = None):
    radius = radius or (size / 2.0)
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cx, cy = size / 2.0, size / 2.0
    for y in range(size):
        for x in range(size):
            dist = math.hypot(x - cx, y - cy)
            if dist <= radius:
                # Falloff suave cúbico / coseno
                factor = (1.0 + math.cos(dist / radius * math.pi)) * 0.5
                alpha = int(255 * (factor ** 1.5))
                img.putpixel((x, y), (255, 255, 255, alpha))
    return img


def main():
    img64 = make_radial_light(64)
    img64.save(os.path.join(LIGHTS_DIR, "light_radial_64.png"))
    
    img128 = make_radial_light(128)
    img128.save(os.path.join(LIGHTS_DIR, "light_radial_128.png"))
    print("Light textures generated successfully.")


if __name__ == "__main__":
    main()
