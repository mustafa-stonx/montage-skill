#!/bin/bash
# Corrected picture without graphics: light, colour, trim, slow push-in. Run again only when clip.sh changes.
set -e; cd "$(dirname "$0")"; . ./clip.sh
Z="($ZOOM*min(on,$FRAMES)/$FRAMES)"; K="$Z/(1+$Z)"
L="W*$FX*$K"; R="W-W*(1-$FX)*$K"; T="H*$FY*$K"; B="H-H*(1-$FY)*$K"
ffmpeg -v error -y -i "$SRC" -vf "fps=30,trim=start_frame=$IN:end_frame=$OUT,setpts=PTS-STARTPTS,hqdn3d=1.5:1.5:3:3,$GRADE,scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,setsar=1,unsharp=5:5:0.25,tpad=stop_mode=clone:stop_duration=1,perspective=eval=frame:interpolation=cubic:sense=source:x0='$L':y0='$T':x1='$R':y1='$T':x2='$L':y2='$B':x3='$R':y3='$B',format=yuv420p" -frames:v $((KEEP+30)) -an -c:v libx264 -crf 12 -preset veryfast base.mp4
