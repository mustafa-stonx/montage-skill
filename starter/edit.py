#!/usr/bin/env python3
"""Cuts, zooms and B-roll, described in edit.json (30 fps, seconds).
  edit.py suggest [src]  find pauses, write edit.json for review
  edit.py cut            build cut.mkv from "segments" (then set SRC=cut.mkv, IN=0 in clip.sh)
  edit.py zoom IN        print the zoom expression used by base.sh
  edit.py broll IN       put "broll" over base.mp4, writes base_broll.mp4
Times in "zooms" and "broll" are on the clip named by SRC in clip.sh."""
import json, os, re, subprocess, sys
FPS = 30
FILE = 'edit.json'

def run(*a):
    return subprocess.run(a, check=True, capture_output=True, text=True)

def ff(*a):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', *a], check=True)

def probe(src, what, stream=None):
    a = ['ffprobe', '-v', 'error'] + (['-select_streams', stream] if stream else [])
    return run(*a, '-show_entries', what, '-of', 'default=nw=1:nk=1', src).stdout.split()

def load():
    return json.load(open(FILE)) if os.path.exists(FILE) else {}

def f(t):
    return round(t * FPS)

def suggest(src, gap=0.35, before=0.08, after=0.14):
    dur = float(probe(src, 'format=duration')[0])
    log = run('ffmpeg', '-hide_banner', '-nostats', '-i', src, '-vn', '-af', 'highpass=f=100,volumedetect', '-f', 'null', '-').stderr
    mean = float(re.search(r'mean_volume: (-?[\d.]+)', log)[1])
    log = run('ffmpeg', '-hide_banner', '-nostats', '-i', src, '-vn', '-af', 'highpass=f=100,aresample=16000,asetnsamples=1600,astats=metadata=1:reset=1,ametadata=print:key=lavfi.astats.Overall.RMS_level:file=-', '-f', 'null', '-').stdout
    rms = sorted(float(x) for x in re.findall(r'RMS_level=(-?[\d.]+)', log)) or [mean - 26]
    floor = rms[len(rms) // 20]                                # quietest 5% = the room
    level = min(mean - 14, max(mean - 28, floor + 12))         # low enough to keep soft word endings
    log = run('ffmpeg', '-hide_banner', '-nostats', '-i', src, '-vn', '-af', f'highpass=f=100,silencedetect=n={level}dB:d={gap}', '-f', 'null', '-').stderr
    starts = [max(0, float(x)) for x in re.findall(r'silence_start: (-?[\d.]+)', log)]
    ends = [float(x) for x in re.findall(r'silence_end: (-?[\d.]+)', log)] + [dur]
    segs, at = [], 0.0
    for s, e in zip(starts, ends):
        if s + after - at > 0.2:
            segs.append([at, min(dur, s + after)])
        at = max(0, e - before)
    if dur - at > 0.2:
        segs.append([at, dur])
    d = load()
    d.update(src=src, segments=[[round(a, 3), round(b, 3)] for a, b in segs])
    d.setdefault('zooms', []); d.setdefault('broll', [])
    json.dump(d, open(FILE, 'w'), ensure_ascii=False, indent=1)
    kept = sum(b - a for a, b in segs)
    print(f'pause level {level:.1f} dB, {len(segs)} segments, {dur:.1f}s -> {kept:.1f}s. Review every cut in {FILE}.')

def cut():
    d = load(); src = d['src']; segs = [(f(a), f(b)) for a, b in d['segments']]
    v = '+'.join(f'between(n,{a},{b-1})' for a, b in segs)
    g = [f"[0:v]fps={FPS},select='{v}',setpts=N/({FPS}*TB)[v]", f'[0:a]asplit={len(segs)}' + ''.join(f'[s{i}]' for i in range(len(segs)))]
    for i, (a, b) in enumerate(segs):   # 20 ms fades remove the click at every join
        n = (b - a) / FPS
        g.append(f'[s{i}]atrim={a/FPS:.5f}:{b/FPS:.5f},asetpts=PTS-STARTPTS,afade=t=in:d=0.02,afade=t=out:st={n-.02:.5f}:d=0.02[a{i}]')
    g.append(''.join(f'[a{i}]' for i in range(len(segs))) + f'concat=n={len(segs)}:v=0:a=1[a]')
    keep = []
    for k, o in (('color_transfer', '-color_trc'), ('color_primaries', '-color_primaries'), ('color_space', '-colorspace')):
        x = probe(src, f'stream={k}', 'v:0')
        if x and x[0] not in ('unknown', 'N/A', 'reserved'):
            keep += [o, x[0]]
    ff('-i', src, '-filter_complex', ';'.join(g), '-map', '[v]', '-map', '[a]', '-c:v', 'libx264', '-crf', '10', '-preset', 'veryfast', *keep, '-c:a', 'pcm_s16le', '-f', 'matroska', 'cut.mkv')
    at = 0
    for a, b in segs:
        print(f'{a/FPS:7.2f}-{b/FPS:7.2f}  ->  {at/FPS:7.2f}')
        at += b - a
    n = int(run('ffprobe', '-v', 'error', '-count_packets', '-select_streams', 'v:0', '-show_entries', 'stream=nb_read_packets', '-of', 'csv=p=0', 'cut.mkv').stdout.strip().strip(','))
    print(f'cut.mkv: {n} frames')
    if abs(n - at) > 2: sys.exit(f'expected {at} frames: check the segment times')

def zoom(first):
    """fast start, soft landing. {"start":4,"end":6.5,"from":1,"to":1.1}; "hold" keeps the end size until that time"""
    out = '0'
    for z in load().get('zooms', []):
        a, b, h = f(z['start']) - first, f(z['end']) - first, f(z.get('hold', z['end'])) - first
        p = f'pow(1-min(1,(on-{a})/{max(1, b-a)}),3)'
        out += f"+between(on,{a},{h-1})*({z['to']-1:.4f}-({z['to']-z['from']:.4f})*{p})"
    print(out if out != '0' else '')

def broll(first):
    items = load().get('broll', [])
    W, H, cw, ch, y = 1080, 1920, 912, 1180, 250      # card stays inside the platform safe area
    r = 48
    ff('-f', 'lavfi', '-i', f'color=white:s={cw}x{ch},format=gray', '-vf', f"geq=lum='255*lte(hypot(max(0,abs(X-{cw/2}+.5)-{cw/2-r}),max(0,abs(Y-{ch/2}+.5)-{ch/2-r})),{r})'", '-frames:v', '1', 'card_mask.png')
    ins, g, last = ['-i', 'base.mp4', '-loop', '1', '-framerate', str(FPS), '-i', 'card_mask.png'], [], '0:v'
    cards = [i for i, b in enumerate(items) if b.get('style', 'card') == 'card']
    if cards:
        g.append(f'[1:v]format=gray,split={len(cards)}' + ''.join(f'[m{i}]' for i in cards))
    for i, b in enumerate(items):
        a, n = f(b['at']) - first, f(b['dur'])
        still = b['file'].lower().endswith(('.png', '.jpg', '.jpeg', '.webp'))
        ins += (['-loop', '1', '-framerate', str(FPS)] if still else ['-ss', str(b.get('from', 0))]) + ['-i', b['file']]
        cover = lambda w, h: f'scale={w}:{h}:force_original_aspect_ratio=increase,crop={w}:{h},setsar=1'
        g.append(f'[{i+2}:v]fps={FPS},tpad=stop_mode=clone:stop=-1,trim=end_frame={n},setpts=PTS-STARTPTS[c{i}]' if not still else f'[{i+2}:v]trim=end_frame={n},setpts=PTS-STARTPTS[c{i}]')
        if i in cards:   # rounded card over a blurred, darkened copy of itself
            g += [f'[c{i}]split[x{i}][y{i}]', f'[x{i}]{cover(270, 480)},gblur=sigma=9,scale={W}:{H},eq=brightness=-0.14:saturation=0.8[g{i}]',
                  f'[y{i}]{cover(cw, ch)},format=gbrp[k{i}]', f'[k{i}][m{i}]alphamerge=shortest=1[q{i}]', f'[g{i}][q{i}]overlay={(W-cw)//2}:{y}:shortest=1,setpts=PTS+{a/FPS:.5f}/TB[o{i}]']
        else:
            g.append(f'[c{i}]{cover(W, H)},setpts=PTS+{a/FPS:.5f}/TB[o{i}]')
        g.append(f"[{last}][o{i}]overlay=eof_action=pass:enable='between(n,{a},{a+n-1})'[v{i}]"); last = f'v{i}'
    ff(*ins, '-filter_complex', ';'.join(g) + f';[{last}]format=yuv420p[out]', '-map', '[out]', '-an', '-c:v', 'libx264', '-crf', '12', '-preset', 'veryfast', 'base_broll.mp4')
    os.remove('card_mask.png')

if __name__ == '__main__':
    c = sys.argv[1] if len(sys.argv) > 1 else ''
    if c == 'suggest': suggest(sys.argv[2] if len(sys.argv) > 2 else 'original.mp4')
    elif c == 'cut': cut()
    elif c == 'zoom': zoom(int(sys.argv[2]))
    elif c == 'broll': broll(int(sys.argv[2]))
    else: print(__doc__)
