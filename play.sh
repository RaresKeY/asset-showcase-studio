#!/usr/bin/env bash
set -euo pipefail
project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
cd -- "$project_root"
muted=false
check=false
godot_args=()
for arg in "$@"; do
  case "$arg" in
    --mute|--muted) muted=true ;;
    --check) check=true ;;
    --help|-h) printf 'Usage: ./play.sh [--mute] [--check] [GODOT_ARGS...]
'; exit 0 ;;
    *) godot_args+=("$arg") ;;
  esac
done
runner="${GODOT_PODMAN_RUNNER:-$(dirname -- "$project_root")/godot-podman/bin/godot-podman}"
[[ -x "$runner" ]] || { printf 'Missing shared Godot runner: %s
' "$runner" >&2; exit 2; }
image="${GODOT_PODMAN_IMAGE:-localhost/godot-podman:4.7}"
if ! podman image exists "$image"; then
  printf 'Required prepared Godot image is unavailable: %s
No image is downloaded or built automatically. Set GODOT_PODMAN_IMAGE to a compatible prepared image.
' "$image" >&2
  exit 2
fi
"$check" && { printf 'Runner and image available: %s
' "$image"; exit 0; }
data_root="${XDG_DATA_HOME:-$HOME/.local/share}/playpad-games/asset-showcase-studio"
mkdir -p -- "$data_root"
data_root="$(cd -- "$data_root" && pwd -P)"
runner_args=(run --project "$project_root" --image "$image" --purpose play --display host
  --volume "$data_root:/tmp/playpad-game-data:rw" --env XDG_DATA_HOME=/tmp/playpad-game-data)
audio_args=(--audio-driver Dummy)
pulse_socket="${GODOT_PULSE_SOCKET:-${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/pulse/native}"
if ! "$muted" && [[ -S "$pulse_socket" ]]; then
  runner_args+=(--volume "$pulse_socket:/tmp/playpad-game-pulse:ro" --env PULSE_SERVER=unix:/tmp/playpad-game-pulse)
  audio_args=(--audio-driver PulseAudio)
fi
exec "$runner" "${runner_args[@]}" -- sh -eu -c '
  godot --headless --path /workspace --editor --import --quit --audio-driver Dummy
  exec godot --path /workspace "$@"
' play-game "${audio_args[@]}" "${godot_args[@]}"
