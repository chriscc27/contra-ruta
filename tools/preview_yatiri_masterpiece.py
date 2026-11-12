from PIL import Image

yat = Image.open("assets/sprites/characters/yatiri_32x48.png").convert("RGBA")
# Escalar 4x para que se aprecie con toda nitidez
W, H = 32, 48
scale = 4

# Mostrar:
# 1. Sentado leyendo coca (Fila 7, Col 0 y 2)
# 2. Ch'alla frontal (Fila 3, Col 0 y 2)
# 3. Perfil andino rediseñado (Fila 2, Col 0)
# 4. Frente de pie (Fila 0, Col 0)

preview = Image.new("RGBA", (W * 4 * scale, H * scale), (24, 28, 36, 255))

frames = [
    (yat.crop((0, 7 * H, W, 8 * H)), "Coca 1"),
    (yat.crop((2 * W, 7 * H, 3 * W, 8 * H)), "Coca 2"),
    (yat.crop((0, 3 * H, W, 4 * H)), "Ch'alla 1"),
    (yat.crop((0, 2 * H, W, 3 * H)), "Perfil"),
]

for i, (fr, label) in enumerate(frames):
    scaled = fr.resize((W * scale, H * scale), Image.Resampling.NEAREST)
    preview.paste(scaled, (i * W * scale, 0), scaled)

out_path = r"C:\Users\CHRIS\Documents\KEVIN\Proyectos\GameJam\assets\sprites\characters\yatiri_32x48_preview.png"
preview.save(out_path)
out_artifact = r"C:\Users\CHRIS\.gemini\antigravity\brain\3a67414b-56b3-4455-82d3-2d55e7176524\yatiri_redisenado_final.png"
preview.save(out_artifact)
print("Saved preview to:", out_artifact)
