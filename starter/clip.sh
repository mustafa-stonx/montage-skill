# Everything that belongs to ONE clip lives here. Measure your clip, then change every value.
SRC=${SRC:-original.mp4}
IN=13           # first frame kept (30 fps, counted on the original)
OUT=363         # first frame dropped: cut before any behind-the-scenes moment
END=438         # last frame of the reel on the same clock (END > OUT leaves room for a closing card)
ZOOM=0.055      # slow push-in amount; FX/FY = face centre as a fraction of the frame
FX=0.5; FY=0.33
# Light and colour: per-channel curves. This example lifts a grey, underexposed face, opens the
# shadows around the eyes, and holds a blue garment at its real colour.
GRADE="curves=r='0/0 0.09/0.12 0.2/0.375 0.35/0.58 0.5/0.69 0.8/0.86 1/0.97':g='0/0 0.09/0.12 0.2/0.33 0.35/0.50 0.5/0.61 0.8/0.83 1/0.965':b='0/0 0.09/0.12 0.2/0.295 0.35/0.435 0.5/0.545 0.8/0.78 1/0.95',vibrance=0.18,huesaturation=colors=b+c:saturation=-0.4,huesaturation=colors=r+y:saturation=-0.05"
# Voice: nf = measured noise floor of a pause (dB); gate sits between that floor and the quietest speech
VOICE="highpass=f=85,afftdn=nr=10:nf=-52,agate=threshold=-43dB:ratio=2:range=0.3:attack=8:release=260:knee=6,acompressor=threshold=-24dB:ratio=2:attack=15:release=180,equalizer=f=230:width_type=q:w=0.9:g=2,equalizer=f=3400:width_type=q:w=0.8:g=3,treble=f=8000:g=3"
ROOM=-21        # quiet room tail in dB, suits recitation; use -60 for normal speech
LUFS=-14.5
# derived, do not edit
FRAMES=$((END-IN)); KEEP=$((OUT-IN)); sec(){ awk "BEGIN{printf \"%.4f\",($1)/30}"; }
DUR=$(sec $FRAMES); START=$(sec $IN); STOP=$(sec $OUT); SPOKEN=$(sec $KEEP)
