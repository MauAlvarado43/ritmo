# where.py key -> the bones that jump, frame by frame
import sys
from shot import *
JS='''k=>{const D=load(k),F=Math.round(D*30),B=K.body,p=[],q=[];for(let f=0;f<=F;f++){draw(f/30);p.push(B.p.map(x=>x.clone()));q.push(B.q.map(x=>x.clone()))}const o=[];for(let f=1;f<F;f++)B.bones.forEach((b,i)=>{const a=p[f+1][i].clone().sub(p[f][i]).sub(p[f][i].clone().sub(p[f-1][i])).length(),w=Math.abs(q[f+1][i].angleTo(q[f][i])-q[f][i].angleTo(q[f-1][i]))*57.3;if(a>.012||w>6)o.push([f,b.name,+a.toFixed(3),+w.toFixed(1)])});o.sort((x,y)=>y[2]*100+y[3]-x[2]*100-x[3]);return o.slice(0,4)}'''
with sync_playwright() as p:
    b,pg=open_kit(p)
    for k in sys.argv[1:]:
        print(k)
        for r in pg.evaluate(JS,k): print(' ',r)
    b.close()
