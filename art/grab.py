"""python -I art/grab.py <download name> <slot> <W> <H>   : move a ChatGPT download into art/raw and write art/<slot>.jpg (center-cropped to W:H)"""
import sys,os,shutil
from PIL import Image
H=os.path.dirname(os.path.abspath(__file__));n,slot,W,Hh=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
src=os.path.join(os.path.expanduser('~'),'Downloads',n);raw=os.path.join(H,'raw',slot+'.png')
if os.path.exists(src): shutil.move(src,raw)
i=Image.open(raw).convert('RGB');w,h=i.size;r=W/Hh
if w/h>r: nw=int(h*r);i=i.crop(((w-nw)//2,0,(w-nw)//2+nw,h))
else: nh=int(w/r);i=i.crop((0,(h-nh)//2,w,(h-nh)//2+nh))
i.resize((W,Hh),Image.LANCZOS).save(os.path.join(H,slot+'.jpg'),quality=84);print(slot,i.size)
