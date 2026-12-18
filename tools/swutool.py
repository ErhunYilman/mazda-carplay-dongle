import hashlib
def parse_img(b):
    i=b.index(b'\n')+1; hdr,raw=b[:i],b[i:]
    assert hdr[:32].decode()==hashlib.md5(raw).hexdigest(),'md5'
    o=0; out=[]
    while True:
        assert raw[o:o+6]==b'070702',o
        f=[int(raw[o+6+8*k:o+14+8*k],16) for k in range(13)]
        n=raw[o+110:o+110+f[11]-1]; d=(o+110+f[11]+3)&~3; data=raw[d:d+f[6]]
        out.append(dict(f=f,name=n,data=data)); o=(d+f[6]+3)&~3
        if n==b'TRAILER!!!': return out
        assert sum(data)&0xffffffff==f[12],n
def build_img(ents):
    r=b''
    for e in ents:
        f=list(e['f']); f[6]=len(e['data']); f[12]=sum(e['data'])&0xffffffff
        r+=b'070702'+b''.join(b'%08X'%x for x in f)+e['name']+b'\0'; r+=b'\0'*(-len(r)%4)
        r+=e['data']; r+=b'\0'*(-len(r)%4)
    r+=b'\0'*(-len(r)%512)
    return hashlib.md5(r).hexdigest().encode()+b'  update.swu\n'+r
