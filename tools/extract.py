import sys; sys.path.insert(0,sys.argv[1]); from swutool import *
b=open(sys.argv[2],'rb').read(); e=parse_img(b)
for x in e: print(x['name'],len(x['data'])); x['name']!=b'TRAILER!!!' and open(sys.argv[3]+'/'+x['name'].decode(),'wb').write(x['data'])
print('round-trip identical:',build_img(e)==b)
