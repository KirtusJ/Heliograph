#!/bin/bash
# Optional offline video export. FFmpeg only encodes the port's raw output.
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "Usage: bash desktop/replay.sh OUTPUT.mp4" >&2; exit 2; fi
root=$(cd "$(dirname "$0")/.." && pwd)
{
    for i in {0..15}; do
        "$root/bin/helio" run "$root/shared/replay.txt" "$root/assets/heliograph.pack" "=$i" --allow functions --steps 5000000000
    done
} | ffmpeg -nostdin -hide_banner -loglevel error -n -f rawvideo -pixel_format bgr0 -video_size 640x360 \
    -framerate 40 -i pipe:0 -an -vf 'scale=1280:720:flags=neighbor,format=yuv420p' \
    -c:v libx264 -threads 3 -preset medium -crf 15 -movflags +faststart \
    -metadata title="Heliograph | Two turns of the material lab" "$1"
frames=$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$1")
test "$frames" = 1024

