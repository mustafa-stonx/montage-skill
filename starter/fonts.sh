#!/bin/bash
# Fonts of the example overlay (SIL Open Font License, from google/fonts)
set -e; cd "$(dirname "$0")"; mkdir -p fonts; G=https://raw.githubusercontent.com/google/fonts/main/ofl
curl -fsSL -o fonts/naskh.ttf $G/scheherazadenew/ScheherazadeNew-Bold.ttf
curl -fgsSL -o fonts/hand.ttf "$G/playpensansarabic/PlaypenSansArabic%5Bwght%5D.ttf"
curl -fsSL -o fonts/Amiri-Bold.ttf $G/amiri/Amiri-Bold.ttf
