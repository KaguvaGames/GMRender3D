#!/bin/bash
# Films a show of the villa. Every picture is 1/60 s of the show, so the film is not made in real time.
#     bash tools/mac/r3_film.sh <game.ios> <film.mp4> <show>:<pictures>:<every how many>:<quality 0-3>:<1 = light path>:<first picture> [ffmpeg]
set -u
DATA="$1"; FILM="$2"; WHAT="$3"; FF="${4:-ffmpeg}"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
SAVED="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/gmrender3d_film"
EVERY=$(echo "$WHAT:::" | cut -d: -f3); EVERY="${EVERY:-1}"
[ -f "$DATA" ] || { echo "no game at $DATA"; exit 1; }
rm -rf "$SAVED"; rm -f "$FILM"
open -n -a "$RT/mac/YoYo Runner.app" --env "GMRENDER3D_FILM=$WHAT" --stdout "$FILM.log" --stderr "$FILM.log" --args -game "$DATA"
sleep 2
for _ in $(seq 1500); do sleep 1; pgrep -f "game $DATA" > /dev/null || break; done
[ -d "$SAVED" ] || { echo "NO PICTURES"; tail -20 "$FILM.log"; exit 1; }
cat "$SAVED"/*.raw | "$FF" -y -loglevel error -f rawvideo -pix_fmt rgba -s 1920x1080 -framerate $((60 / EVERY)) -i - -vf format=yuv420p -c:v libx264 -preset slow -crf 16 \
    -movflags +faststart -color_primaries bt709 -color_trc bt709 -colorspace bt709 "$FILM"
rm -rf "$SAVED"
