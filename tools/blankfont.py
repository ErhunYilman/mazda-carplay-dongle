import sys,struct
b=bytearray(open(sys.argv[1],'rb').read()); n=struct.unpack_from('>H',b,4)[0]; T={bytes(b[12+16*i:16+16*i]):(12+16*i,)+struct.unpack_from('>III',b,16+16*i) for i in range(n)}
def csum(o,l): d=bytes(b[o:o+l])+b'\0'*(-l%4); return sum(struct.unpack('>%dI'%(len(d)//4),d))&0xffffffff
r,_,o,l=T[b'loca']; b[o:o+l]=bytes(l); struct.pack_into('>I',b,r+4,csum(o,l))   # every glyph -> zero length, like "space"
gr,_,go,gl=T[b'glyf']; b[go:go+gl]=bytes(gl); struct.pack_into('>I',b,gr+4,0)
hr,_,ho,hl=T[b'head']; struct.pack_into('>I',b,ho+8,0); struct.pack_into('>I',b,ho+8,(0xB1B0AFBA-csum(0,len(b)))&0xffffffff)
open(sys.argv[2],'wb').write(b); print('font blanked, size',len(b))
