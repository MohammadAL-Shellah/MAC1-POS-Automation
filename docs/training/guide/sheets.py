"""Review sheets of all pages, 8 a sheet. Usage: python sheets.py <pdf> <output prefix>"""
import sys,pymupdf
from PIL import Image
d=pymupdf.open(sys.argv[1])
for k,i in enumerate(range(0,len(d),8)):
    ims=[]
    for n in range(i,min(i+8,len(d))):
        x=d[n].get_pixmap(dpi=72);ims.append(Image.frombytes('RGB',(x.width,x.height),x.samples))
    w,h=ims[0].size;s=Image.new('RGB',(4*w+18,2*h+6),'#444')
    for j,m in enumerate(ims):s.paste(m,(j%4*(w+6),j//4*(h+6)))
    s.save(f'{sys.argv[2]}{k}.png')
