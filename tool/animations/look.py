# look.py out.png [-c cols] KEY...  two frames of each exercise, start and end, with its name; prints what fails
import os,sys; os.environ['W']='300'
from shot import *
from PIL import ImageDraw
import json
CH='''(k)=>{const D=load(k),F=Math.round(D*30),B=K.body,P=[],L=[];for(let f=0;f<=F;f++){L.push(draw(f/30));P.push(B.P.slice())}let am=0,af=0,lo=0;const n=P[0].length;for(let i=0;i<n;i+=3)lo=Math.max(lo,Math.hypot(P[F][i]-P[0][i],P[F][i+1]-P[0][i+1],P[F][i+2]-P[0][i+2]));for(let f=1;f<F;f++)for(let i=0;i<n;i+=30){const a=Math.hypot(P[f+1][i]-2*P[f][i]+P[f-1][i],P[f+1][i+1]-2*P[f][i+1]+P[f-1][i+1],P[f+1][i+2]-2*P[f][i+2]+P[f-1][i+2]);if(a>am){am=a;af=f}}
let sh=0,sk='',bad=0;for(const l of L)for(const q in l){if(/^(lg|ar)[LR]$/.test(q)&&l[q]>sh){sh=l[q];sk=q}if(typeof l[q]!='number'&&l[q]==null)bad=1}let m=0;const p0=P[0];let best=0;for(let f=0;f<=F;f+=2){let d=0;for(let i=0;i<n;i+=30)d+=Math.abs(P[f][i]-p0[i])+Math.abs(P[f][i+1]-p0[i+1])+Math.abs(P[f][i+2]-p0[i+2]);if(d>best){best=d;m=f}}return{sh:+sh.toFixed(3),sk,am:+am.toFixed(4),at:+(af/30).toFixed(2),lo:+lo.toFixed(4),minY:Math.min(...L.map(l=>l.minY)),nan:bad||L.some(l=>Number.isNaN(l.minY)||l.minY==null),pk:m/30}}'''
a=sys.argv[1:]; out=a.pop(0); C=5
S=int(os.environ.get('S','190'))
with sync_playwright() as p:
    b,pg=open_kit(p); known=[x['key'] for x in pg.evaluate('()=>list()')]; ks=[k for k in a if k in known]; print('no existen',[k for k in a if k not in known])
    im=Image.new('RGB',(C*(2*S+4),((len(ks)+C-1)//C)*(S+12)),'white'); d=ImageDraw.Draw(im)
    for n,k in enumerate(ks):
        x,y=n%C*(2*S+4),n//C*(S+12)
        try:
            r=pg.evaluate(CH,k)
            for j,t in enumerate((0,r['pk'])): pg.evaluate('t=>draw(t)',t); im.paste(grab(pg).resize((S,S),Image.LANCZOS),(x+j*S,y+11))
            w=[f"{q}" for q,c in dict(reach=r['sh']>.006,jump=r['am']>.02,loop=r['lo']>.005,floor=(r['minY'] or 0)<-.004,nan=r['nan']).items() if c]
            if w: print(k,w,{q:r[q] for q in ('sh','sk','am','at','lo','minY')})
        except Exception as e: print(k,'ERROR',' '.join(str(e).split('at Object')[0:2])[15:190].replace('\n',' '))
        d.text((x+2,y-1),k[:62],fill='black')
    im.save(out); b.close()
