#!/usr/bin/env bash
set -euo pipefail
project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

check=false
audio_args=()
godot_args=()
while (( $# )); do
  case "$1" in
    --mute|--muted) audio_args=(--audio-driver Dummy) ;;
    --check) check=true ;;
    --help|-h) printf 'Usage: ./play.sh [--mute] [--check] [GODOT_ARGS...]\n'; exit 0 ;;
    --) godot_args+=("$@"); break ;;
    *) godot_args+=("$1") ;;
  esac
  shift
done

godot="${GODOT_BIN:-}"
if [[ -z "$godot" ]]; then
  godot="$(command -v godot4 || command -v godot || true)"
fi
if [[ -z "$godot" ]] || ! command -v -- "$godot" >/dev/null; then
  printf 'Godot was not found. Set GODOT_BIN to an installed Godot executable.\n' >&2
  exit 127
fi
version="$("$godot" --version)"
if [[ ! "$version" =~ ^4\.([0-9]+)([.-]|$) ]] || (( 10#${BASH_REMATCH[1]} < 7 )); then
  printf 'Asset Showcase Studio requires Godot 4.7 or a newer 4.x release. Found %s\n' "$version" >&2
  exit 2
fi
if "$check"; then
  printf 'Godot available: %s\n' "$version"
  exit 0
fi

"$godot" --headless --path "$project_root" --editor --import --quit --audio-driver Dummy
exec "$godot" --path "$project_root" "${audio_args[@]}" "${godot_args[@]}"
