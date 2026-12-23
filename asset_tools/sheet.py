import sys
import os
P=os.environ.get("P","/tmp/t_")
from PIL import Image
ims=[Image.open(f'{P}{n}.png').convert('RGB') for n in sys.argv[1:]]
w,h=ims[0].size;c=2;o=Image.new('RGB',(w*c,h*((len(ims)+1)//c)))
for i,a in enumerate(ims):o.paste(a,(i%c*w,i//c*h))
o.save('/tmp/m.jpg',quality=88)
