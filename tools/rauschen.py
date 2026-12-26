# Backt das weiche Rauschen für die wilden Inseln: 256x256, kachelbar, drei Lagen -> assets/welt/rauschen.bin
import numpy as np,os
r=np.random.RandomState(2612); o=np.zeros((256,256)); a=1.0
def lage(n):
    g=r.rand(n,n); t=np.arange(256)*n/256; i=t.astype(int); f=t-i; f=f*f*f*(f*(f*6-15)+10); j=(i+1)%n
    x=lambda k:g[k][:,i]*(1-f)+g[k][:,j]*f
    return x(i)*(1-f)[:,None]+x(j)*f[:,None]
for n in (16,32,64): o+=lage(n)*a; a*=.45
o-=o.mean(); o/=np.abs(o).max(); p=os.path.dirname(os.path.abspath(__file__))+'/../assets/welt/rauschen.bin'
open(p,'wb').write(np.clip(np.round(o*127+128),0,255).astype(np.uint8).tobytes()); print(o.std())
