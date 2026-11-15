"""Cinematic cut from fresh Godot captures. Run TrailerCapture.gd first."""
from pathlib import Path
import subprocess
import tempfile
import wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageEnhance
import build_trailer_preview as base

ROOT = base.ROOT
OUT = ROOT / 'export/trailer_v2'
FPS = 24
W, H = 1280, 720
# type, source, seconds, subtitle. Editorial order is explicit and editable.
EDIT = [
 ('card','EL DOMINGO, A LAS 07:00.',4,''),
 ('clip','MartesSanPedro',5,'Un barrio está a punto de perderlo todo.'),
 ('card','LA JUSTICIA PUEDE ESPERAR AÑOS.',4,'ELLOS NO.'),
 ('clip','MartesObelisco',5,'Escucha. Observa. Sigue la pista.'),
 ('clip','MiercolesPerez',4,'Encuentra al hombre que puede abrirte la puerta.'),
 ('clip','JuevesPrado',4,'Una ciudad entera. Una oportunidad.'),
 ('card','DE DÍA, UNA COARTADA.',3,''),
 ('clip','ViernesPrado',4,'Gana su confianza.'),
 ('still','export/jueves/04_interior_cafeteria.png',4,'Atiende el café. Mantén la coartada.'),
 ('still','export/trailer_v2/llave_actual.png',3,'Fotografía la llave. Devuélvela antes de que vuelva.'),
 ('clip','CalleLinaresNoche',6,'Al caer la noche, prepara el golpe.'),
 ('card','NO BUSCAS DINERO.',3,'BUSCAS RECUPERAR LO QUE LES ROBARON.'),
 ('clip','SabadoPatio',5,'Cada paso puede delatarte.'),
 ('clip','SabadoGalpon',4,''),
 ('clip','SabadoDespacho',3,'Las pruebas están dentro.'),
 ('card','EL TIEMPO SE ACABA.',2,''),
 ('clip','SabadoPatio',2,''),
 ('clip','SabadoGalpon',2,''),
 ('clip','DomingoFuga',5,'¿Hasta dónde llegarías por los tuyos?'),
 ('end','',6,''),
]

def text_center(d,text,y,size,color=(239,229,208)):
    font=ImageFont.truetype('C:/Windows/Fonts/consolab.ttf',size)
    while d.textbbox((0,0),text,font=font)[2] > W-130:
        size-=1; font=ImageFont.truetype('C:/Windows/Fonts/consolab.ttf',size)
    width=d.textbbox((0,0),text,font=font)[2]
    d.text(((W-width)/2,y),text,font=font,fill=color,stroke_width=1,stroke_fill=(0,0,0))

def main():
    OUT.mkdir(exist_ok=True)
    shots={name:sorted((OUT/'frames').glob(name+'_*.png')) for kind,name,_,_ in EDIT if kind=='clip'}
    for name,frames in shots.items():
        if len(frames)!=96: raise RuntimeError(f'Incomplete current capture: {name}: {len(frames)}')
    duration=sum(x[2] for x in EDIT)
    with tempfile.TemporaryDirectory() as tmp:
        music=Path(tmp)/'music.wav'
        base.SECONDS=duration; base.make_music(music)
        # Reshape the temporary cue into three acts and a silent dramatic break.
        with wave.open(str(music),'rb') as f: sr=f.getframerate(); a=np.frombuffer(f.readframes(f.getnframes()),dtype='<i2').astype(np.float32)
        t=np.arange(len(a))/sr
        gain=np.where(t<17,0.28,np.where(t<42,0.55,0.95))
        gain[(t>40)&(t<42)]=0.04
        a=(a*gain).astype('<i2')
        with wave.open(str(music),'wb') as f: f.setnchannels(1);f.setsampwidth(2);f.setframerate(sr);f.writeframes(a.tobytes())
        target=OUT/'contra_ruta_trailer_v2.mp4'
        cmd=[base.FFMPEG,'-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r',str(FPS),'-i','pipe:0','-i',str(music),'-c:v','libx264','-preset','veryfast','-crf','18','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',str(target)]
        p=subprocess.Popen(cmd,stdin=subprocess.PIPE)
        logo=Image.open(ROOT/'assets/images/Contraruta.png').convert('RGBA')
        logo.thumbnail((1080,220))
        for kind,name,seconds,caption in EDIT:
            print(kind,name,flush=True)
            for i in range(seconds*FPS):
                local=i/FPS
                fade=min(1,local/.35,(seconds-local)/.3)
                if kind=='still':
                    frame=Image.open(ROOT/name).convert('RGB').resize((W,H),Image.Resampling.NEAREST)
                elif kind=='clip':
                    frames=shots[name]; idx=min(95,int(local/seconds*95))
                    frame=Image.open(frames[idx]).convert('RGB').resize((W,H),Image.Resampling.NEAREST)
                    frame=ImageEnhance.Contrast(frame).enhance(1.08)
                else:
                    frame=Image.new('RGB',(W,H),(9,12,17))
                d=ImageDraw.Draw(frame)
                # 2.39:1 cinematic matte, titles stay inside safe margins.
                d.rectangle((0,0,W,91),fill='black');d.rectangle((0,629,W,H),fill='black')
                if kind=='card':
                    d.line((W//2-70,275,W//2+70,275),fill=(166,90,60),width=2)
                    text_center(d,name,323,43)
                    if caption: text_center(d,caption,400,25,(212,158,91))
                elif kind=='end':
                    frame.paste(logo,((W-logo.width)//2,255),logo)
                    text_center(d,'AL OTRO LADO DE LA LEY',455,30,(224,175,98))
                    text_center(d,'UNA HISTORIA DE LA PAZ',548,21)
                elif caption:
                    text_center(d,caption,656,26)
                if fade<1:frame=Image.blend(Image.new('RGB',(W,H)),frame,max(0,fade))
                p.stdin.write(frame.tobytes())
        p.stdin.close()
        if p.wait(): raise RuntimeError('Encoding failed')
    print(target)

if __name__=='__main__':main()
