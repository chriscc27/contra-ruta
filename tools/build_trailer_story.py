"""Trailer narrativo: ilustraciones IA + capturas fijas del juego actual."""
from pathlib import Path
import subprocess
import tempfile
import wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import build_trailer_preview as audio_lib

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'export/trailer_v3/contra_ruta_trailer_narrativo.mp4'
FPS, W, H = 24, 1280, 720
FONT = 'C:/Windows/Fonts/consolab.ttf'
SHOTS = [
    ('art','export/trailer_v3/ilustraciones/01_la_paz.png',5,'LA PAZ · ANTES DEL AMANECER'),
    ('art','export/trailer_v3/ilustraciones/02_embargo.png',6,'EL DOMINGO REMATARÁN LO QUE EL BARRIO CONSTRUYÓ'),
    ('card','',3,'SOLO QUEDA UNA SEMANA'),
    ('game','export/semana/03_voceo.png',4,'RECORRE LAS CALLES DE LA PAZ'),
    ('game','export/semana/04_obelisco_escucha.png',4,'SIGUE A LOS COBRADORES'),
    ('game','export/semana/08_cebra_pare.png',4,'CRUZA EN EL MOMENTO JUSTO'),
    ('game','export/jueves/04_interior_cafeteria.png',4,'GÁNATE SU CONFIANZA'),
    ('art','export/trailer_v3/ilustraciones/03_llave.png',5,'UNA LLAVE. UN SOLO DESCUIDO.'),
    ('game','export/trailer_v2/llave_actual.png',4,'FOTOGRAFÍA AMBOS LADOS ANTES DE QUE VUELVA'),
    ('game','export/trailer_v2/frames/CalleLinaresNoche_045.png',4,'ENCUENTRA A EL CHOCO'),
    ('card','',3,'AL CAER LA NOCHE, COMIENZA EL GOLPE'),
    ('game','export/fin_semana/01_patio.png',4,'ESQUIVA LOS REFLECTORES'),
    ('game','export/fin_semana/03_galpon.png',4,'MANTÉN EL SILENCIO'),
    ('game','export/fin_semana/02_despacho.png',4,'RECUPERA LAS PRUEBAS'),
    ('art','export/trailer_v3/ilustraciones/04_valdivia.png',6,'¿QUÉ HARÁS CUANDO YA NO HAYA SALIDA?'),
    ('game','export/trailer_v2/frames/DomingoFuga_045.png',3,'UNA ÚLTIMA RUTA'),
    ('end','',6,'AL OTRO LADO DE LA LEY'),
]

def label(draw, text, y, size, color):
    font = ImageFont.truetype(FONT,size)
    while draw.textbbox((0,0),text,font=font)[2] > W-96:
        size -= 1; font = ImageFont.truetype(FONT,size)
    width = draw.textbbox((0,0),text,font=font)[2]
    draw.text(((W-width)//2,y),text,font=font,fill=color,stroke_width=1,stroke_fill=(0,0,0))

def frame_for(image, kind, progress):
    src = image.convert('RGB')
    # Still art receives a gentle optical push; gameplay stays completely still.
    cover = max(W/src.width,H/src.height)
    zoom = cover * (1.0 + (0.035*progress if kind=='art' else 0.0))
    sw,sh = int(src.width*zoom+0.5),int(src.height*zoom+0.5)
    method = Image.Resampling.BICUBIC if kind=='art' else Image.Resampling.NEAREST
    src=src.resize((sw,sh),method)
    x,y=(sw-W)//2,(sh-H)//2
    return src.crop((x,y,x+W,y+H))

def main():
    OUT.parent.mkdir(parents=True,exist_ok=True)
    total=sum(x[2] for x in SHOTS)
    with tempfile.TemporaryDirectory() as tmp:
        cue=Path(tmp)/'cue.wav'
        audio_lib.SECONDS=total
        audio_lib.make_music(cue)
        with wave.open(str(cue),'rb') as f:
            sr=f.getframerate(); a=np.frombuffer(f.readframes(f.getnframes()),dtype='<i2').astype(np.float32)
        t=np.arange(len(a))/sr
        gain=np.where(t<14,.37,np.where(t<43,.65,1.0))
        gain[(t>55)&(t<58)]=.12
        a=(a*gain).astype('<i2')
        with wave.open(str(cue),'wb') as f:
            f.setnchannels(1);f.setsampwidth(2);f.setframerate(sr);f.writeframes(a.tobytes())
        ff=audio_lib.FFMPEG
        cmd=[ff,'-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','pipe:0','-i',str(cue),'-c:v','libx264','-preset','veryfast','-crf','19','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',str(OUT)]
        proc=subprocess.Popen(cmd,stdin=subprocess.PIPE)
        cache={p:Image.open(ROOT/p).convert('RGB') for k,p,_,_ in SHOTS if k in ('art','game')}
        logo=Image.open(ROOT/'assets/images/Contraruta.png').convert('RGBA')
        logo.thumbnail((1080,190))
        for kind,path,seconds,text in SHOTS:
            for i in range(seconds*FPS):
                pos=i/(seconds*FPS)
                if kind in ('art','game'):
                    frame=frame_for(cache[path],kind,pos)
                else:
                    frame=Image.new('RGB',(W,H),(8,12,20))
                d=ImageDraw.Draw(frame)
                d.rectangle((0,0,W,89),fill=(0,0,0))
                d.rectangle((0,630,W,H),fill=(0,0,0))
                if kind=='card':
                    d.line((540,303,740,303),fill=(168,74,56),width=3)
                    label(d,text,352,40,(247,232,208))
                elif kind=='end':
                    frame.paste(logo,((W-logo.width)//2,280),logo)
                    label(d,text,510,28,(225,174,101))
                else:
                    label(d,text,654,26,(241,223,190))
                # Dissolve into black; every new shot gets a clean, dramatic cut.
                fade=min(1.0,i/(FPS*.28),(seconds*FPS-i)/(FPS*.28))
                if fade<1: frame=Image.blend(Image.new('RGB',(W,H)),frame,max(0.0,fade))
                proc.stdin.write(frame.tobytes())
            print(f'{kind}: {text}',flush=True)
        proc.stdin.close()
        if proc.wait():raise RuntimeError('No se pudo codificar el vídeo')
    print(OUT)

if __name__=='__main__':main()
