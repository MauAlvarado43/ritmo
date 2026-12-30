# twins.py DIR CATALOG.json  -> pairs of videos that look the same, and sheets of posters all_*.png
import sys,os,subprocess,json
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from PIL import Image,ImageDraw
D=sys.argv[1];n=sorted(f[:-4] for f in os.listdir(D) if f.endswith('.mp4'))
nm={e['slug']:e['name'] for e in json.load(open(sys.argv[2]))}
def fr(k):
    r=subprocess.run(['ffmpeg','-loglevel','error','-i',f'{D}/{k}.mp4','-vf','scale=90:90,format=gray,fps=5','-f','rawvideo','-'],capture_output=True).stdout
    a=np.frombuffer(r,np.uint8).reshape(-1,90,90).astype(np.float32);return a[np.linspace(0,len(a)-1,10).round().astype(int)]
with ThreadPoolExecutor(6) as ex:V=np.stack(list(ex.map(fr,n))).reshape(len(n),-1)
bg=np.median(V);W=np.abs(V-bg)>12;out=[]
for i in range(len(n)):
    d=np.abs(V[i+1:]-V[i]).sum(1)/np.maximum(1,(W[i+1:]|W[i]).sum(1));out+=[(float(x),i,i+1+j) for j,x in enumerate(d) if x<9]
for x,i,j in sorted(out)[:60]:print(f'{x:.1f}',nm[n[i]],'|',nm[n[j]])
c=14
for s in range(0,len(n),c*9):
    g=n[s:s+c*9];im=Image.new('RGB',(c*136,((len(g)+c-1)//c)*150),'white');dr=ImageDraw.Draw(im)
    for q,k in enumerate(g):
        x,y=q%c*136,q//c*150;im.paste(Image.open(f'{D}/{k}.webp').convert('RGB').resize((134,134)),(x,y+14));dr.text((x+1,y+1),nm[k][:24],fill='black')
    im.save(f'all_{s//(c*9)}.png')
