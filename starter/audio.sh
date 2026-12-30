#!/bin/bash
# Voice chain: denoise, EQ, gentle compression, quiet room tail, loudness. Writes voice.wav
set -e; cd "$(dirname "$0")"; . ./clip.sh
P="[0:a]atrim=$START:$STOP,asetpts=PTS-STARTPTS,afade=t=in:d=0.03,afade=t=out:st=$(awk "BEGIN{print $SPOKEN-.08}"):d=0.08,aformat=channel_layouts=mono:sample_rates=48000,$VOICE,apad=whole_dur=$DUR,asplit[d][r];[r]highpass=f=350,lowpass=f=5000,aecho=0.8:0.9:37|61|89|127|173:0.30|0.25|0.20|0.14|0.09,volume=${ROOM}dB[w];[d][w]amix=inputs=2:normalize=0"
loud(){ ffmpeg -hide_banner -nostats "$@" 2>&1 | sed -n 's/^ *I: *\(-[0-9.]*\) LUFS/\1/p' | tail -1; }
fin(){ ffmpeg -v error -y -i "$SRC" -filter_complex "$P,volume=${G}dB,aresample=192000,alimiter=limit=0.82:attack=3:release=60:level=0,aresample=48000,afade=t=out:st=$(awk "BEGIN{print $DUR-.35}"):d=0.3[a]" -map '[a]' -t $DUR voice.wav; }
G=$(loud -i "$SRC" -filter_complex "$P,ebur128" -f null -); G=$(awk "BEGIN{print $LUFS-($G)}"); fin
N=$(loud -i voice.wav -af ebur128 -f null -); G=$(awk "BEGIN{print $G+($LUFS)-($N)}"); fin
