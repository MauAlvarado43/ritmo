# strip.py OUT key n [az]  n moments of an exercise side by side
import sys
from shot import *
o,k,n=sys.argv[1],sys.argv[2],int(sys.argv[3])
with sync_playwright() as p:
    b,pg=open_kit(p);D=pg.evaluate('k=>load(k)',k);W=Image.new('RGB',(380*n,380))
    for j in range(n):
        pg.evaluate('t=>draw(t)',D*j/n);raw=base64.b64decode(pg.evaluate("document.querySelector('canvas').toDataURL('image/png')").split(',')[1]);W.paste(Image.open(io.BytesIO(raw)).convert('RGB').resize((380,380)),(380*j,0))
    W.save(o);b.close()
