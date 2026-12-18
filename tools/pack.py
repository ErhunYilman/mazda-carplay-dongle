import sys; sys.path.insert(0,sys.argv[1]); from swutool import *
MAX=4366336
e=parse_img(open(sys.argv[2],'rb').read()); c=open(sys.argv[3],'rb').read(); print('squashfs',len(c),'max',MAX); assert len(c)<=MAX
c+=b'\0'*(MAX-len(c))
for x in e:
    if x['name']==b'customer': x['data']=c
b=build_img(e); parse_img(b); open(sys.argv[4],'wb').write(b); print('image',len(b),'(original 6436909)')
