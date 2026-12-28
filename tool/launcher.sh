#!/usr/bin/env bash
# Na raiz, execute flutter test tool/launcher.dart e depois bash tool/launcher.sh (ImageMagick).
set -eu
source_png=${1:-build/launcher.png}
cream='#fdf6ec'
for icon in ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png; do
  size=$(awk -F'[-x@]' '{print $3*$5}' <<< "${icon##*/}")
  convert "$source_png" -background "$cream" -alpha remove -resize "$size" -strip "PNG24:$icon"
done
for density in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
  dir=android/app/src/main/res/mipmap-${density%:*}
  size=${density#*:}
  # A camada adaptativa mede 108 dp e o desenho ocupa 60 dp centrais.
  side=$((size*9/4))
  convert "$source_png" -resize "$((size*5/4))" -gravity center -background none -extent "${side}x${side}" -strip "$dir/launcher_foreground.png"
  convert -size 2000x2000 xc:none -fill "$cream" -draw 'roundrectangle 0,0 1999,1999 455,455' "$source_png" -composite -resize "$size" -strip "$dir/ic_launcher.png"
done
