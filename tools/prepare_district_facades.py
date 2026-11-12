"""Prepare generated facade sprites at native RPG scale, preserving alpha."""
from pathlib import Path
import argparse
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ASSETS = {
    "botica_san_pedro": "exec-c04d3090-2df5-485f-abf7-1977c3f334e7.png",
    "cine_obelisco": "exec-10f6a19a-cc9d-4fd8-80ed-aee43bc0a83d.png",
    "galeria_artesanal": "exec-dd6bf490-1e31-4b18-96bf-26034c94fc57.png",
}

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source_dir", type=Path)
    source = parser.parse_args().source_dir
    for name, filename in ASSETS.items():
        image = Image.open(source / filename).convert("RGBA")
        bounds = image.getchannel("A").point(lambda a: 255 if a > 32 else 0).getbbox()
        image = image.crop(bounds)
        height = round(image.height * 320 / image.width)
        image = image.resize((320, height), Image.Resampling.NEAREST)
        output = ROOT / "assets/sprites/props/base" / (name + ".png")
        image.save(output)
        print(f"{output.name}: {image.size}")
