#!/usr/bin/env python3
"""Checks a firmware image, and the dongle over its Wi-Fi, without the car. Reads only; never flashes.

  tools/desk-check.py                   the image for VERSION in dist/, then the dongle
  tools/desk-check.py IMAGE.img         that image, then the dongle
  tools/desk-check.py --image-only ...  skip the dongle
Needs unsquashfs (brew install squashfs). WIFI_IF=en0 by default. What this cannot check: docs/testing.md
"""
import json, os, re, shutil, struct, subprocess, sys, tempfile
from pathlib import Path
R = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(R / 'tools')); sys.dont_write_bytecode = True
from swutool import parse_img
MAX, WEB, bad = 4366336, 'http://192.168.1.101', 0

def check(ok, what, detail=''):
    global bad
    bad += not ok
    print(('  ok    ' if ok else '  FAIL  ') + what + (f': {detail}' if detail else ''))

def unpack(img, d):
    e = {x['name'].decode(): x['data'] for x in parse_img(img.read_bytes())}   # also checks md5 and checksums
    (d / 'customer').write_bytes(e['customer'])
    # without root only dev/console fails, which is why the exit code is not used (same as build.sh)
    subprocess.run(['unsquashfs', '-q', '-n', '-no-xattrs', '-d', str(d / 'fs'), str(d / 'customer')], capture_output=True)
    if not (d / 'fs/app/lyLink.sh').is_file(): sys.exit(f'Could not unpack {img}')
    return e, {str(p.relative_to(d / 'fs')): p for p in (d / 'fs').rglob('*') if p.is_file()}

def check_image(img, name):
    print(f'Image {img.name}')
    with tempfile.TemporaryDirectory() as t:
        a, b = Path(t, 'base'), Path(t, 'new'); a.mkdir(); b.mkdir()
        e0, f0 = unpack(R / 'original-firmware/update.img', a); e1, f1 = unpack(img, b)
        check(True, 'container checksums')
        check(len(e1['customer']) <= MAX, 'size', f"{len(e1['customer'])} of {MAX} bytes")
        check(e1['kernel'] == e0['kernel'] and e1['sw-description'] == e0['sw-description'], 'kernel and update manifest are unchanged')
        rm = {l.strip() for l in (R / 'src/remove.txt').read_text().splitlines() if l.strip() and not l.startswith('#')} if (R / 'src/remove.txt').is_file() else set()
        missing = f0.keys() - f1.keys()
        check(not missing - rm, 'nothing unexpected is missing from the base', ', '.join(sorted(missing - rm)))
        check(not rm - (f0.keys() - f1.keys()), 'declared removals were actually removed', ', '.join(sorted(rm - (f0.keys() - f1.keys()))))
        changed = sorted(k for k in f0.keys() & f1.keys() if f0[k].read_bytes() != f1[k].read_bytes())
        progs = [k for k in changed if f0[k].read_bytes()[:4] == b'\x7fELF']
        check(not progs, 'stock programs are unchanged', ', '.join(progs))
        check(f1['app/system.json'].read_bytes() == f0['app/system.json'].read_bytes(), 'hardware model is unchanged')
        for k in sorted(k for k in f1 if k.endswith('.sh')):
            r = subprocess.run(['sh', '-n', str(f1[k])], capture_output=True, text=True)
            if r.returncode: check(False, 'script syntax', f'{k} {r.stderr.strip()}')
        ver = f1['ota/www/lan/mzbuild.txt'].read_text().strip() if 'ota/www/lan/mzbuild.txt' in f1 else ''
        page, hook = f1['ota/www/index.html'].read_text('utf-8'), f1['app/lyLink.sh'].read_text()
        check(bool(ver) and f'si("fw_no", "{ver}")' in page and f'# --- mz {ver}:' in hook, 'version is the same everywhere', ver or 'none')
        check(f'MZ_NEW="{name}"' in hook, 'device name', name)
        for s in ('800x480', '1024x480', '768x884'):
            h = f1[f'app/logo/{s}.png'].read_bytes()[:24]
            check(h[:8] == b'\x89PNG\r\n\x1a\n' and '%dx%d' % struct.unpack('>II', h[16:24]) == s, f'splash {s}')
        print('  changed: ' + ', '.join(changed)); print('  added:   ' + ', '.join(sorted(f1.keys() - f0.keys())))
        out = R / 'dist/desk-check-splash.png'; out.parent.mkdir(exist_ok=True)
        shutil.copyfile(f1['app/logo/1024x480.png'], out)
        if shutil.which('sips'):   # the car stretches this one to 1280x480
            subprocess.run(['sips', '-z', '480', '1280', str(out)], capture_output=True)
            print(f'  splash as the car stretches it: {out}')
        else: print(f'  splash, not stretched because sips is missing: {out}')
    return ver

def get(path):
    r = subprocess.run(['curl', '-sf', '-m', '8', '--interface', os.environ.get('WIFI_IF', 'en0'), WEB + path], capture_output=True)
    return r.stdout.decode('utf-8', 'replace') if r.returncode == 0 else None

def check_dongle(ver, name):
    print(f'Dongle at {WEB}')
    host = get('/cgi-bin/index.cgi?id=host')
    if not host or '.2807.' not in host:
        check(False, 'reachable', "join the dongle's Wi-Fi, or use --image-only"); return
    check(True, 'settings page answers')
    try: h = json.loads(host)
    except ValueError: h = {k: v.strip('"') for k, v in re.findall(r'"(\w+)"\s*:\s*("[^"]*"|\w+)', host)}
    check(h.get('name') == name, 'name', str(h.get('name')))
    check(str(h.get('update')) == '0', 'no update waiting', str(h.get('update')))
    on = (get('/lan/mzbuild.txt') or '').strip()
    check(on == ver, 'installed version', f'{on or "none"}, image is {ver}')
    rep = get('/lan/mzreport.txt') or ''
    check(f'{ver} hook ran' in rep, 'startup script ran')
    check(f'ssid=[{name}' in rep or f'ssid={name}' in rep, 'hotspot name')
    check('Nothing was done' in (get('/cgi-bin/fel.sh') or ''), 'rescue page answers (not triggered)')

args = [a for a in sys.argv[1:] if a != '--image-only']
if any(a.startswith('-') for a in args) or len(args) > 1: sys.exit(__doc__)
if not shutil.which('unsquashfs'): sys.exit('unsquashfs is missing: brew install squashfs')
img = Path(args[0]) if args else R / f"dist/mazda-dongle-v{(R / 'VERSION').read_text().strip()}.img"
if not img.is_file(): sys.exit(f'No such image: {img}. Run ./build.sh first, or name one.')
NAME = re.search(r'^NAME=(\S+)', (R / 'config.env').read_text(), re.M)[1]
v = check_image(img, NAME)
if '--image-only' not in sys.argv: check_dongle(v, NAME)
print('All checks passed.' if not bad else f'{bad} check(s) failed.'); sys.exit(bool(bad))
