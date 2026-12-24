import sys
from PIL import Image
# sheet3.py out names...  three across, smaller
o=sys.argv[1];ims=[Image.open(f'/tmp/t_{n}.png').convert('RGB').resize((640,360)) for n in sys.argv[2:]]
s=Image.new('RGB',(1920,360*((len(ims)+2)//3)))
for i,a in enumerate(ims):s.paste(a,(i%3*640,i//3*360))
s.save(o,quality=85)
