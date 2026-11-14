"""Masterpiece Yatiri generator wrapper for Contra-Ruta."""
from __future__ import annotations
from PIL import Image
from craft_yatiri_complete import build_yatiri_sheet

def render_masterpiece_sheet(sam: Image.Image | None = None) -> Image.Image:
    if sam is None:
        from npc_pixel_lib import load_samuel_sheet
        sam = load_samuel_sheet()
    return build_yatiri_sheet(sam)

if __name__ == "__main__":
    from npc_pixel_lib import load_samuel_sheet
    from unify_all_npcs import save_character
    sam = load_samuel_sheet()
    save_character("yatiri", render_masterpiece_sheet(sam), export_idle=False)
