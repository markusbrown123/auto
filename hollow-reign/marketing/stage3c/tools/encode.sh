#!/bin/sh
# Encodes a recorded walk to marketing/stage3c/clips/<name>.mp4 at the bitrate that fits 2.9 MB (two-pass x264, no
# audio), with a contact sheet. Usage: encode.sh <avi> <name>
cd "$(dirname "$0")/../../.." || exit 1
IN="$1"; NAME="$2"; OUT=marketing/stage3c/clips
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$IN")
KB=$(python3 -c "print(int(2.9e6 * 8 / float('$DUR') / 1000))")
P=/tmp/hr_stage3c_pass_$NAME
ffmpeg -y -loglevel error -i "$IN" -c:v libx264 -b:v ${KB}k -preset slow -pix_fmt yuv420p -an -pass 1 -passlogfile $P -f mp4 /dev/null
ffmpeg -y -loglevel error -i "$IN" -c:v libx264 -b:v ${KB}k -preset slow -pix_fmt yuv420p -an -pass 2 -passlogfile $P "$OUT/$NAME.mp4"
rm -f $P-0.log $P-0.log.mbtree
ffmpeg -y -loglevel error -i "$OUT/$NAME.mp4" -vf "fps=1/5,scale=320:-1,tile=4x4" -frames:v 1 "$OUT/${NAME}_sheet.jpg"
echo "$NAME: $(stat -c %s $OUT/$NAME.mp4) bytes, ${DUR} s at ${KB} kb/s"
