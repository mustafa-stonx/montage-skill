#!/bin/bash
# Corrected picture without graphics: light, colour, trim, slow push-in. Run again only when clip.sh changes.
set -e; cd "$(dirname "$0")"; . ./clip.sh
Z="($ZOOM*min(on,$FRAMES)/$FRAMES)"   # one slow push-in, unless edit.json lists zooms
E=$([ -f edit.json ] && python3 edit.py zoom $IN || true); [ -n "$E" ] && Z="($E)"
# phone HDR (HLG/PQ) looks washed out unless it is converted to normal video first
TRC=$(ffprobe -v error -select_streams v:0 -show_entries stream=color_transfer -of csv=p=0 "$SRC" | tr -d ,)
HDR=""; case "$TRC" in arib-std-b67|smpte2084) HDR="zscale=t=linear:npl=203,format=gbrpf32le,zscale=p=bt709,tonemap=mobius:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p,"; echo "HDR source ($TRC): converting to BT.709";; esac
K="$Z/(1+$Z)"
L="W*$FX*$K"; R="W-W*(1-$FX)*$K"; T="H*$FY*$K"; B="H-H*(1-$FY)*$K"
ffmpeg -v error -y -i "$SRC" -vf "fps=30,${HDR}trim=start_frame=$IN:end_frame=$OUT,setpts=PTS-STARTPTS,hqdn3d=1.5:1.5:3:3,$GRADE,scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,setsar=1,unsharp=5:5:0.25,tpad=stop_mode=clone:stop_duration=1,perspective=eval=frame:interpolation=cubic:sense=source:x0='$L':y0='$T':x1='$R':y1='$T':x2='$L':y2='$B':x3='$R':y3='$B',format=yuv420p" -frames:v $((KEEP+30)) -an -c:v libx264 -crf 12 -preset veryfast base.mp4
rm -f base_broll.mp4; if [ -f edit.json ] && python3 -c 'import json,sys;sys.exit(not json.load(open("edit.json")).get("broll"))'; then python3 edit.py broll $IN; fi
