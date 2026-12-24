import pymupdf
d=pymupdf.open('../MAC1_Portal_MasterPortal_Trainee_Guide_v2.pdf')
for i,p in enumerate(d):
    y=max([b[3] for b in p.get_text('blocks') if b[3]<790]+[q['bbox'][3] for q in p.get_image_info() if q['bbox'][3]<800]+[0])
    if y<400: print('short',i+1,round(y/842*100),'%',p.get_text()[:60].replace('\n',' '))
