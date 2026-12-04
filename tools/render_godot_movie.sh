#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-turntable}"
OUTPUT="${2:-recordings/${MODE}_$(date -u +%Y%m%dT%H%M%SZ).mp4}"
FPS="${3:-30}"
RESOLUTION="${4:-1920x1080}"
DURATION="${5:-}"
ASSET_PATH="${6:-}"

case "$MODE" in
  turntable)
    SCENE="res://scenes/showcase_studio.tscn"
    DURATION="${DURATION:-20}"
    ;;
  flythrough)
    SCENE="res://scenes/flythrough_showcase.tscn"
    DURATION="${DURATION:-12}"
    ;;
  *)
    echo "Usage: $0 [turntable|flythrough] [output.mp4] [fps] [WIDTHxHEIGHT] [seconds] [res://asset.glb]" >&2
    exit 2
    ;;
esac

if [[ ! "$FPS" =~ ^[1-9][0-9]*$ ]] || \
   [[ ! "$RESOLUTION" =~ ^[1-9][0-9]*x[1-9][0-9]*$ ]] || \
   [[ ! "$DURATION" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
  echo "FPS must be an integer, resolution like 1920x1080, and duration numeric." >&2
  exit 2
fi

FRAMES="$(awk -v fps="$FPS" -v seconds="$DURATION" 'BEGIN { printf "%d", fps * seconds + 0.5 }')"
if (( FRAMES < 1 )); then
  echo "Duration and FPS must produce at least one frame." >&2
  exit 2
fi

if [[ "$OUTPUT" != /* ]]; then
  OUTPUT="$ROOT/$OUTPUT"
fi
BASE="${OUTPUT%.*}"
AVI="${BASE}.avi"
MP4="${BASE}.mp4"
OUTPUT_DIR="$(dirname "$AVI")"
mkdir -p "$OUTPUT_DIR"
pending="$(mktemp -d "$OUTPUT_DIR/.showcase-movie.XXXXXX")"
resources=(.godot assets icon.png icon.png.import materials scenes scripts shaders)
cleanup() {
  for file in "${resources[@]}" .gdignore project.godot override.cfg capture.avi delivery.mp4; do
    unlink "$pending/$file" 2>/dev/null || true
  done
  rmdir "$pending" 2>/dev/null || true
}
trap cleanup EXIT

# Movie Maker reads project settings at startup. Share the authored resources
# and imports while giving each recording its own viewport settings.
touch "$pending/.gdignore"
cp "$ROOT/project.godot" "$pending/project.godot"
for resource in "${resources[@]}"; do
  ln -s "$ROOT/$resource" "$pending/$resource"
done
cat >"$pending/override.cfg" <<EOF
[display]
window/size/viewport_width=${RESOLUTION%x*}
window/size/viewport_height=${RESOLUTION#*x}
window/stretch/mode="viewport"
EOF

USER_ARGS=(--clean-capture)
if [[ -n "$ASSET_PATH" ]]; then
  USER_ARGS+=("--asset=$ASSET_PATH")
fi

echo "Recording $MODE: ${DURATION}s, ${FPS} fps, $RESOLUTION"
"$ROOT/play.sh" \
  --path "$pending" \
  --write-movie "$pending/capture.avi" \
  --fixed-fps "$FPS" \
  --resolution "$RESOLUTION" \
  --quit-after "$FRAMES" \
  --disable-vsync \
  "$SCENE" \
  -- "${USER_ARGS[@]}"

if [[ ! -s "$pending/capture.avi" ]]; then
  echo "Godot exited without producing $AVI" >&2
  exit 1
fi
if ! command -v ffmpeg >/dev/null; then
  mv -- "$pending/capture.avi" "$AVI"
  echo "FFmpeg was not found. AVI movie saved to $AVI"
  exit 0
fi

ffmpeg -y -i "$pending/capture.avi" \
  -map 0:v:0 -map '0:a?' \
  -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart \
  "$pending/delivery.mp4"
mv -- "$pending/capture.avi" "$AVI"
mv -- "$pending/delivery.mp4" "$MP4"
echo "Delivery video: $MP4"
echo "AVI master: $AVI"
