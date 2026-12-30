#!/bin/bash
# ./stills.sh out.png t1 t2 ...   design check before the full render (seconds on the original clip)
set -e; cd "$(dirname "$0")"; . ./clip.sh; [ -f base.mp4 ] || bash base.sh
B=base.mp4; [ -f base_broll.mp4 ] && B=base_broll.mp4
O=$1; shift; D=$(mktemp -d); node render.js $(IFS=,; echo "$*"); i=0
for t in "$@"; do x=$(awk "BEGIN{x=$t-$START;m=$SPOKEN;print (x>m)?m:((x<0)?0:x)}"); ffmpeg -v error -y -ss $x -i "$B" -i test$i.png -filter_complex "[0][1]overlay=format=auto,scale=480:-2" -frames:v 1 $D/$i.png & i=$((i+1)); done; wait
ffmpeg -v error -y -i $D/%d.png -vf tile=4x$(((i+3)/4)) -frames:v 1 "$O"; rm -r "$D" test*.png
