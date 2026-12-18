"""topng.py DIR : turns DIR/*.rgbx into small palette PNGs.

The firmware has room for about 79 KB of splash files in total, so the size the
car uses gets 256 colours and the other two get far fewer.
"""
import collections, glob, re, struct, sys, zlib

COLOURS = {1024: 256, 1280: 256, 800: 24, 768: 24}   # by width; the car uses 1024
BLACK, FADE = 3, 10                                  # up to BLACK becomes pure black, fading in until FADE

def chunk(t, d): return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))

def toe(p):
    m = max(p[:3])
    if m <= BLACK: return (0, 0, 0)
    if m >= FADE: return tuple(p[:3])
    k = (m - BLACK) * FADE / (FADE - BLACK) / m; return tuple(round(v * k) for v in p[:3])

def deflate(d, strategy):
    o = zlib.compressobj(9, 8, 15, 9, strategy); return o.compress(d) + o.flush()

def dist(a, b):  # dark differences are more visible than bright ones
    w = 1 / (24 + a[0] + a[1] + a[2])
    rg = a[0]-a[1] - b[0]+b[1]; bg = a[2]-a[1] - b[2]+b[1]   # keep tints, not just brightness
    return ((a[0]-b[0])**2 * 2 + (a[1]-b[1])**2 * 4 + (a[2]-b[2])**2 + 5 * (rg*rg + bg*bg)) * w

def palette(count, n):
    cols = [(c, k ** 0.5) for c, k in count.items() if c != (0, 0, 0)]
    tone = lambda v: (v / 255) ** 0.5
    boxes = [cols]
    def spread(b):
        r = [max(tone(c[i]) for c, _ in b) - min(tone(c[i]) for c, _ in b) for i in range(3)]
        return max(r), r.index(max(r))
    while len(boxes) < n - 1:
        i = max(range(len(boxes)), key=lambda j: spread(boxes[j])[0] * sum(k for _, k in boxes[j]) ** 0.35 if len(boxes[j]) > 1 else -1)
        if len(boxes[i]) < 2: break
        b = boxes.pop(i); ax = spread(b)[1]; b.sort(key=lambda x: x[0][ax]); half = sum(k for _, k in b) / 2; s = 0
        for m, (_, k) in enumerate(b[:-1], 1):
            s += k
            if s >= half: break
        boxes += [b[:m], b[m:]]
    def mean(b): t = sum(k for _, k in b); return tuple(round(sum(c[i]*k for c, k in b) / t) for i in range(3))
    pal = [mean(b) for b in boxes]
    for _ in range(3):
        g = collections.defaultdict(list)
        for c, k in cols: g[min(range(len(pal)), key=lambda j: dist(c, pal[j]))].append((c, k))
        pal = [mean(b) for b in g.values()]
    return sorted({(0, 0, 0), *pal}, key=lambda c: (sum(c), c))

for f in sorted(glob.glob(sys.argv[1] + '/*.rgbx')):
    w, h = map(int, re.search(r'(\d+)x(\d+)', f.split('/')[-1]).groups()); d = open(f, 'rb').read()
    px = [toe(p) for p in struct.iter_unpack('4B', d)]
    count = collections.Counter(px); pal = palette(count, COLOURS[w])
    index = {c: min(range(len(pal)), key=lambda j: dist(c, pal[j])) for c in count}
    rows = bytes(index[p] for p in px)
    raw = b''.join(b'\0' + rows[y*w:(y+1)*w] for y in range(h))
    err = sum(max(abs(a-b) for a, b in zip(c, pal[index[c]])) * k for c, k in count.items()) / (w*h)
    best = min((deflate(raw, st) for st in range(4)), key=len)
    open(f[:-5] + '.png', 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 3, 0, 0, 0))
        + chunk(b'PLTE', b''.join(map(bytes, pal))) + chunk(b'IDAT', best) + chunk(b'IEND', b''))
    print(f"{w}x{h}: {len(pal)} colours, {len(best)} bytes, mean error {err:.3f}")
