#!/bin/bash
# Downloads Noto Sans variable fonts from Google Fonts GitHub mirror.
set -e
mkdir -p assets/fonts

curl -L "https://github.com/google/fonts/raw/main/ofl/notosanstelugu/NotoSansTelugu%5Bwdth%2Cwght%5D.ttf" \
  -o assets/fonts/NotoSansTelugu-Regular.ttf
echo "Noto Sans Telugu downloaded."

curl -L "https://github.com/google/fonts/raw/main/ofl/notosansdevanagari/NotoSansDevanagari%5Bwdth%2Cwght%5D.ttf" \
  -o assets/fonts/NotoSansDevanagari-Regular.ttf
echo "Noto Sans Devanagari downloaded."
