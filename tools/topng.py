import sys,zlib,struct,glob,os,re,collections
def ch(t,d): return struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
cur=[0 if v<8 else (v-8)*2 if v<16 else v for v in range(256)]   # crush webp noise in the black
# 48 grey levels, finer steps in the dark ring
L=sorted({round(255*(i/47)**1.35) for i in range(48)}); Q=[min(L,key=lambda x:abs(x-v)) for v in range(256)]
for f in glob.glob(sys.argv[1]+'/*.gray'):
    w,h=map(int,re.search(r'(\d+)x(\d+)',f).groups()); d=open(f,'rb').read()
    if w==1024: print('dark histogram',sorted(collections.Counter(d).items())[:18])
    d=d.translate(bytes(cur)).translate(bytes(Q)); raw=b''.join(b'\0'+d[y*w:(y+1)*w] for y in range(h))
    pal=b''.join(bytes([v]*3) for v in range(256))
    open(f[:-5]+'.png','wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,3,0,0,0))+ch(b'PLTE',pal)+ch(b'IDAT',zlib.compress(raw,9))+ch(b'IEND',b''))
