from PIL import Image

yat = Image.open("assets/sprites/characters/yatiri_32x48.png").convert("RGBA")
W, H = 32, 48
scale = 4

# Mostrar poses clave del Yatiri restaurado y mejorado:
# 1. Sentado leyendo coca en aguayo con sahumador (Fila 7, Col 0)
# 2. Sentado consultando hojas con humo aromático (Fila 7, Col 2)
# 3. Ritual de Ch'alla con sahumador (Fila 3, Col 0)
# 4. De pie con bastón tallado (Fila 0, Col 0)
# 5. Caminata de perfil con bastón (Fila 2, Col 0)
# 6. Paso adelante con bastón (Fila 2, Col 1)

frames = [
    yat.crop((0, 7 * H, W, 8 * H)),
    yat.crop((2 * W, 7 * H, 3 * W, 8 * H)),
    yat.crop((0, 3 * H, W, 4 * H)),
    yat.crop((0, 0, W, H)),
    yat.crop((0, 2 * H, W, 3 * H)),
    yat.crop((W, 2 * H, 2 * W, 3 * H)),
]

preview = Image.new("RGBA", (len(frames) * W * scale + (len(frames) + 1) * 8, H * scale + 16), (24, 26, 32, 255))

for i, fr in enumerate(frames):
    scaled = fr.resize((W * scale, H * scale), Image.Resampling.NEAREST)
    x = 8 + i * (W * scale + 8)
    y = 8
    preview.paste(scaled, (x, y), scaled)

out_path = r"assets/sprites/characters/yatiri_32x48_preview.png"
preview.save(out_path)
out_artifact = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524\yatiri_redisenado_final.png"
preview.save(out_artifact)
print("Saved preview to:", out_path, "and", out_artifact)
