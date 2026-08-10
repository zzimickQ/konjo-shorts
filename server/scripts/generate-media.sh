#!/usr/bin/env bash
#
# Generates sample "short movie" media for the Konjo Shorts demo:
#   - 600x900 poster art per movie (gradient in the brand palette + title)
#   - 1280x720 backdrop per movie
#   - One HLS stream per episode (multi-variant master playlist, 360p + 480p)
#
# The videos are short animated gradients with the episode title burned in so
# the app has real, playable content served over HTTP.
#
# Usage: bash scripts/generate-media.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MEDIA_DIR="$ROOT/media"
FONT="/System/Library/Fonts/SF-Compact-Display-Bold.otf"
FONT_REG="/System/Library/Fonts/SF-Compact-Display-Regular.otf"

mkdir -p "$MEDIA_DIR"

# slug|Title|Tagline|Color A|Color B
MOVIES=(
  "neon-midnight|Neon Midnight|Some crimes never leave the city.|#E335CD|#A825C2"
  "the-last-broadcast|The Last Broadcast|The signal ended. The story did not.|#A825C2|#E94F53"
  "crimson-lullaby|Crimson Lullaby|Sleep is where it finds you.|#E94F53|#A825C2"
  "golden-hour-heist|Golden Hour Heist|Perfect timing. Wrong crew.|#F3B53F|#A825C2"
  "static-dreams|Static Dreams|Every channel is a memory.|#A825C2|#F3B53F"
  "violet-rain|Violet Rain|It always rains after midnight.|#E335CD|#E94F53"
)

# Episode titles per movie (index aligned with MOVIES).
EPISODES=(
  "Ignition|Echoes|Final Cut|Afterglow"
  "First Contact|Static|Transmission|Epilogue"
  "The Visit|The Awakening|The Silence|Dawn"
  "Setup|The Job|The Getaway|Payday"
  "Tuning In|The Feed|Ghost Frequencies|Broadcast"
  "Downpour|Umbrellas|Afterglow|Sunrise"
)

generate_poster() {
  local slug="$1" title="$2" tagline="$3" ca="$4" cb="$5"
  local out="$MEDIA_DIR/$slug"
  mkdir -p "$out"

  ffmpeg -hide_banner -loglevel error -y \
    -f lavfi -i "gradients=s=600x900:c0=#0a0a0c:c1=$ca:c2=$cb:n=3:d=0.5:x0=100:y0=900:x1=600:y1=0:speed=0.0" \
    -vf "drawtext=fontfile=$FONT_REG:fontsize=26:fontcolor=#F3B53F:box=1:boxcolor=black@0.55:boxborderw=12:x=(w-text_w)/2:y=h-160:text='KONJO SHORTS',
         drawtext=fontfile=$FONT:fontsize=56:fontcolor=white:x=(w-text_w)/2:y=h-120:line_spacing=8:text='$title',
         drawtext=fontfile=$FONT_REG:fontsize=20:fontcolor=white@0.7:x=(w-text_w)/2:y=44:text='$tagline'" \
    -frames:v 1 -q:v 3 "$out/poster.jpg"

  ffmpeg -hide_banner -loglevel error -y \
    -f lavfi -i "gradients=s=1280x720:c0=#050507:c1=$ca:c2=$cb:n=3:d=0.5:x0=0:y0=720:x1=1280:y1=0:speed=0.0" \
    -frames:v 1 -q:v 3 "$out/backdrop.jpg"
}

generate_episode_hls() {
  local slug="$1" title="$2" episode="$3" ca="$4" cb="$5" tagline="$6"
  local dir="$MEDIA_DIR/$slug/episodes/episode-$episode"
  local seg_dir="$dir/segments"
  mkdir -p "$seg_dir"

  # Two HLS variants (360p + 480p) with a short animated gradient clip and tone.
  ffmpeg -hide_banner -loglevel error -y \
    -f lavfi -i "gradients=s=640x360:c0=#050507:c1=$ca:c2=$cb:n=3:d=14:rate=24:speed=0.002:type=linear" \
    -f lavfi -i "gradients=s=852x480:c0=#050507:c1=$ca:c2=$cb:n=3:d=14:rate=24:speed=0.002:type=linear" \
    -f lavfi -i "sine=frequency=220:duration=14" \
    -filter_complex "[0:v]drawtext=fontfile=$FONT:fontsize=28:fontcolor=white:x=(w-text_w)/2:y=h-70:text='$title — Ep $episode',drawtext=fontfile=$FONT_REG:fontsize=14:fontcolor=white@0.55:x=(w-text_w)/2:y=h-40:text='$tagline',format=yuv420p[v0];[1:v]drawtext=fontfile=$FONT:fontsize=38:fontcolor=white:x=(w-text_w)/2:y=h-92:text='$title — Ep $episode',format=yuv420p[v1]" \
    -map "[v0]" -map 2:a \
    -map "[v1]" -map 2:a \
    -c:v libx264 -profile:v main -crf 27 -preset veryfast -g 48 -sc_threshold 0 \
    -c:a aac -b:a 64k -ac 2 \
    -var_stream_map "v:0,a:0,name:360p v:1,a:1,name:480p" \
    -f hls -hls_time 4 -hls_playlist_type vod \
    -hls_segment_filename "$seg_dir/%v-%03d.ts" \
    -master_pl_name "master.m3u8" \
    "$dir/variant-%v.m3u8"
}

i=0
for entry in "${MOVIES[@]}"; do
  IFS='|' read -r slug title tagline ca cb <<<"$entry"
  IFS='|' read -r -a eps <<<"${EPISODES[$i]}"
  echo "==> $title ($slug) — ${#eps[@]} episodes"

  generate_poster "$slug" "$title" "$tagline" "$ca" "$cb"

  n=1
  for ep in "${eps[@]}"; do
    generate_episode_hls "$slug" "$title" "$n" "$ca" "$cb" "$tagline"
    n=$((n + 1))
  done
  i=$((i + 1))
done

echo "Done. Media written to $MEDIA_DIR"
