"""Create an editable first trailer cut from existing Contra-Ruta media."""

from __future__ import annotations

import math
import subprocess
import tempfile
import wave
from pathlib import Path

import imageio_ffmpeg
import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFont


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "export" / "trailer_borrador_v1.mp4"
FPS = 24
W, H = 640, 360
SECONDS = 40
FONT_PATH = Path("C:/Windows/Fonts/consolab.ttf")
FONT_BOLD_PATH = Path("C:/Windows/Fonts/consolab.ttf")
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()

SHOTS = [
    (0, 4, "intro", "LA PAZ · BOLIVIA", ""),
    (4, 7, "export/inicio_prologo.png", "EL DOMINGO", "LES QUITARÁN TODO"),
    (7, 10, "export/inicio_san_pedro.png", "SOLO QUEDA", "UNA SEMANA"),
    (10, 13, "export/inicio_obelisco.png", "UNA RUTA", "LLENA DE PISTAS"),
    (13, 16, "export/inicio_perez.png", "ENCUENTRA", "AL CERRAJERO"),
    (16, 19, "export/inicio_deduccion.png", "CONSIGUE", "LA LLAVE"),
    (19, 22, "export/inicio_libreta.png", "PREPARA", "EL GOLPE"),
    (22, 25, "export/SabadoPatio.png", "ENTRA", "SIN SER VISTO"),
    (25, 28, "export/SabadoGalpon.png", "ESQUIVA", "LOS REFLECTORES"),
    (28, 31, "export/SabadoDespacho.png", "RECUPERA", "LAS PRUEBAS"),
    (31, 35, "export/domingo_porton_choice.png", "Y DECIDE", "DE QUÉ LADO ESTÁS"),
    (35, 40, "end", "", ""),
]


def make_music(path: Path) -> None:
    """A short original temp cue: dark synth pulse, drums, and a rising ending."""
    sr = 44100
    total = sr * SECONDS
    audio = np.zeros(total, dtype=np.float32)
    beat = 60 / 112
    progression = [73.42, 58.27, 65.41, 55.0]  # D, B-flat, C, A
    for bar in range(math.ceil(SECONDS / (beat * 4))):
        start_s = bar * beat * 4
        base = progression[bar % len(progression)]
        start = int(start_s * sr)
        n = min(int(beat * 4 * sr), total - start)
        if n <= 0:
            break
        t = np.arange(n, dtype=np.float32) / sr
        envelope = np.minimum(1, t * 8) * np.minimum(1, (n / sr - t) * 4)
        drone = 0.075 * np.sin(2 * np.pi * base * t)
        drone += 0.025 * np.sin(2 * np.pi * base * 1.5 * t)
        audio[start : start + n] += (drone * envelope).astype(np.float32)
        for pulse in range(8):
            ps = start + int(pulse * beat / 2 * sr)
            length = min(int(0.18 * sr), total - ps)
            if length <= 0:
                continue
            q = np.arange(length, dtype=np.float32) / sr
            tone = np.sin(2 * np.pi * base * 2 * q) * np.exp(-q * 20)
            audio[ps : ps + length] += 0.10 * tone
    rng = np.random.default_rng(131)
    for b in range(int(SECONDS / beat)):
        pos = int(b * beat * sr)
        n = min(int(0.24 * sr), total - pos)
        if n <= 0:
            continue
        t = np.arange(n, dtype=np.float32) / sr
        kick = np.sin(2 * np.pi * (80 - 55 * t) * t) * np.exp(-t * 19)
        audio[pos : pos + n] += 0.18 * kick
        if b % 2:
            snare = rng.standard_normal(n).astype(np.float32) * np.exp(-t * 35)
            audio[pos : pos + n] += 0.035 * snare
    for b in range(int(SECONDS / (beat / 2))):
        pos = int(b * beat / 2 * sr)
        n = min(int(0.05 * sr), total - pos)
        if n <= 0:
            continue
        t = np.arange(n, dtype=np.float32) / sr
        audio[pos : pos + n] += 0.018 * rng.standard_normal(n) * np.exp(-t * 95)
    for moment in (4, 10, 16, 22, 28, 31, 35):
        pos = moment * sr
        n = min(int(0.45 * sr), total - pos)
        t = np.arange(n, dtype=np.float32) / sr
        impact = np.sin(2 * np.pi * 48 * t) * np.exp(-t * 12)
        audio[pos : pos + n] += 0.23 * impact
    fade = np.ones(total, dtype=np.float32)
    fade[: sr] = np.linspace(0, 1, sr)
    fade[-2 * sr :] = np.linspace(1, 0, 2 * sr)
    audio = np.tanh(audio * fade * 2.4) * 0.78
    pcm = (audio * 32767).astype("<i2")
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(sr)
        out.writeframes(pcm.tobytes())


def fit_frame(source: Image.Image, progress: float, direction: int) -> Image.Image:
    """Pixel-preserving crop and subtle drift for still gameplay captures."""
    source = source.convert("RGB")
    cover = max(W / source.width, H / source.height)
    zoom = cover * (1.03 + 0.07 * progress)
    sw = math.ceil(source.width * zoom)
    sh = math.ceil(source.height * zoom)
    scaled = source.resize((sw, sh), Image.Resampling.NEAREST)
    dx = max(0, sw - W)
    dy = max(0, sh - H)
    x = int(dx * (0.2 + 0.6 * (progress if direction > 0 else 1 - progress)))
    y = int(dy * 0.55)
    return scaled.crop((x, y, x + W, y + H))


def add_caption(frame: Image.Image, top: str, bottom: str, opacity: float) -> None:
    if not top:
        return
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    for y in range(216, H):
        alpha = int(175 * (y - 216) / (H - 216) * opacity)
        draw.line((0, y, W, y), fill=(6, 12, 21, alpha))
    small = ImageFont.truetype(str(FONT_PATH), 17)
    big = ImageFont.truetype(str(FONT_BOLD_PATH), 31)
    draw.text((32, 257), top, font=small, fill=(255, 190, 88, int(255 * opacity)), stroke_width=1, stroke_fill=(0, 0, 0, int(255 * opacity)))
    if bottom:
        draw.text((32, 286), bottom, font=big, fill=(250, 245, 230, int(255 * opacity)), stroke_width=2, stroke_fill=(0, 0, 0, int(255 * opacity)))
    frame.paste(Image.alpha_composite(frame.convert("RGBA"), overlay).convert("RGB"))


def end_card(progress: float, logo: Image.Image) -> Image.Image:
    frame = Image.new("RGB", (W, H), (10, 16, 27))
    draw = ImageDraw.Draw(frame)
    for y in range(H):
        red = int(17 + 20 * y / H)
        draw.line((0, y, W, y), fill=(red, 14, 23))
    draw.rectangle((0, 0, W - 1, H - 1), outline=(111, 48, 49), width=3)
    lw = min(540, int(logo.width * 0.30))
    lh = int(logo.height * lw / logo.width)
    mark = logo.resize((lw, lh), Image.Resampling.NEAREST)
    frame.paste(mark, ((W - lw) // 2, 126), mark)
    font = ImageFont.truetype(str(FONT_PATH), 19)
    sub = "AL OTRO LADO DE LA LEY"
    box = draw.textbbox((0, 0), sub, font=font)
    draw.text(((W - (box[2] - box[0])) // 2, 231), sub, font=font, fill=(244, 193, 108))
    small = ImageFont.truetype(str(FONT_PATH), 12)
    footer = "UN JUEGO PIXEL ART AMBIENTADO EN LA PAZ"
    box = draw.textbbox((0, 0), footer, font=small)
    draw.text(((W - (box[2] - box[0])) // 2, 294), footer, font=small, fill=(175, 171, 169))
    if progress < 0.15:
        frame = Image.blend(Image.new("RGB", (W, H), (0, 0, 0)), frame, progress / 0.15)
    return frame


def main() -> None:
    OUTPUT.parent.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="contraruta_trailer_") as tmpdir:
        tmp = Path(tmpdir)
        intro_pattern = tmp / "intro_%04d.png"
        subprocess.run(
            [FFMPEG, "-y", "-loglevel", "error", "-i", str(ROOT / "assets/videos/video-inicio.mp4"),
             "-t", "4", "-vf", f"fps={FPS},scale={W}:{H}:flags=neighbor", str(intro_pattern)],
            check=True,
        )
        intro = sorted(tmp.glob("intro_*.png"))
        if not intro:
            raise RuntimeError("Could not extract the opening animation")
        music = tmp / "music.wav"
        make_music(music)
        sources = {name: Image.open(ROOT / name).convert("RGB") for _, _, name, _, _ in SHOTS if name not in ("intro", "end")}
        logo = Image.open(ROOT / "assets/images/Contraruta.png").convert("RGBA")
        cmd = [
            FFMPEG, "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
            "-r", str(FPS), "-i", "pipe:0", "-i", str(music), "-vf", "scale=1280:720:flags=neighbor",
            "-c:v", "libx264", "-preset", "veryfast", "-crf", "19", "-pix_fmt", "yuv420p",
            "-c:a", "aac", "-b:a", "192k", "-t", str(SECONDS), "-movflags", "+faststart", str(OUTPUT),
        ]
        proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
        try:
            for frame_num in range(SECONDS * FPS):
                sec = frame_num / FPS
                start, stop, name, top, bottom = next(shot for shot in SHOTS if shot[0] <= sec < shot[1])
                progress = (sec - start) / (stop - start)
                if name == "intro":
                    index = min(frame_num, len(intro) - 1)
                    frame = Image.open(intro[index]).convert("RGB")
                elif name == "end":
                    frame = end_card(progress, logo)
                else:
                    frame = fit_frame(sources[name], progress, 1 if start % 2 else -1)
                    frame = ImageEnhance.Contrast(frame).enhance(1.07)
                edge = min(1.0, (sec - start) / 0.18, (stop - sec) / 0.18)
                if name != "end":
                    add_caption(frame, top, bottom, max(0.0, edge))
                    if edge < 1:
                        frame = Image.blend(Image.new("RGB", (W, H), (0, 0, 0)), frame, max(0.0, edge))
                proc.stdin.write(frame.tobytes())
        finally:
            proc.stdin.close()
        if proc.wait() != 0:
            raise RuntimeError("FFmpeg failed to render the trailer")
    print(OUTPUT)


if __name__ == "__main__":
    main()
