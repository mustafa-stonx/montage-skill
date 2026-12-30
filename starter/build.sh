#!/bin/bash
# RENDER=1 ./build.sh after editing scene.js or overlay.html; plain ./build.sh only recomposes.
set -e; cd "$(dirname "$0")"; . ./clip.sh; mkdir -p frames
[ -f base.mp4 ] || bash base.sh
bash audio.sh & A=$!
[ -n "$RENDER" ] && START_FRAME=$IN END_FRAME=$END node render.js
wait $A
B=base.mp4; [ -f base_broll.mp4 ] && B=base_broll.mp4
# Fully covered frames are saved without alpha; one pixel format avoids a mid-video filter restart (dropped frames)
ffmpeg -v error -y -framerate 30 -start_number $IN -i frames/%04d.png -frames:v $FRAMES -vf format=bgra -fps_mode passthrough -c:v ffv1 -threads 4 overlay.mkv
ffmpeg -v error -y -i "$B" -i overlay.mkv -i voice.wav -filter_complex "[0:v]settb=1/30,setpts=N,tpad=stop_mode=clone:stop=$END,setpts=N[b];[1:v]settb=1/30,setpts=N[g];[b][g]overlay=format=auto:shortest=1,format=yuv420p[o]" -map '[o]' -map 2:a -frames:v $FRAMES -r 30 -c:v libx264 -crf 17 -preset faster -c:a aac -b:a 192k -movflags +faststart final.mp4
rm overlay.mkv
C=$(ffprobe -v error -count_packets -select_streams v -show_entries stream=nb_read_packets -of csv=p=0 final.mp4 | tr -d ,)
[ "$C" = "$FRAMES" ] && echo "final.mp4: $C frames, OK" || { echo "final.mp4: $C frames, expected $FRAMES"; exit 1; }
