# render_app.py LIST  -> app/<slug>.mp4 (540 px) and app/<slug>.webp (400 px, middle of the repetition), what the app carries
import os,sys,subprocess
os.environ.setdefault('W','720')
from shot import *
os.makedirs('app',exist_ok=True);FPS=30
JS="t=>{const i=draw(t);return[i.p==null?1:i.p,document.querySelector('canvas').toDataURL('image/jpeg',.96)]}"
with sync_playwright() as p:
    b,pg=open_kit(p)
    for k in open(sys.argv[1]).read().split():
        if os.path.exists(f'app/{k}.webp'):continue
        F=round(pg.evaluate('k=>load(k)',k)*FPS);best=-1;pic=None;alt=None
        ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','image2pipe','-framerate',str(FPS),'-c:v','mjpeg','-i','-','-vf','scale=540:-2:flags=lanczos,format=yuv420p','-c:v','libx264','-preset','slow','-crf','26','-threads','2','-movflags','+faststart','-an',f'app/{k}.mp4'],stdin=subprocess.PIPE)
        for f in range(F):
            q,u=pg.evaluate(JS,f/FPS);raw=base64.b64decode(u.split(',')[1]);ff.stdin.write(raw)
            if best<q<=.6:best=q;pic=raw
            if f==F//3:alt=raw
        ff.stdin.close();assert ff.wait()==0,k
        Image.open(io.BytesIO(pic if best>.2 else alt)).convert('RGB').resize((400,400),Image.LANCZOS).save(f'app/{k}.webp',quality=80,method=6)
        print(k,F,os.path.getsize(f'app/{k}.mp4')//1024,os.path.getsize(f'app/{k}.webp')//1024,flush=True)
    b.close()
