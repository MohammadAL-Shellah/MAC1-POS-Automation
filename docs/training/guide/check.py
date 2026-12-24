"""Finds pages that are nearly empty. Usage: python check.py <pdf>"""
import pymupdf,sys
sys.stdout.reconfigure(encoding='utf-8')
d=pymupdf.open(sys.argv[1])
for i,p in enumerate(d):
    y=max([b[3] for b in p.get_text('blocks') if b[3]<790]+[q['bbox'][3] for q in p.get_image_info() if q['bbox'][3]<800]+[0])
    if y<400: print('short',i+1,round(y/842*100),'%',p.get_text()[:60].replace('\n',' '))
