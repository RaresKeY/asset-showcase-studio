#!/usr/bin/env bash
set -euo pipefail

# Run an arbitrary rendered command through host Gamescope and the pinned
# hardware-aware Godot container without creating a visible host window.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
RUNNER="${GODOT_PODMAN_RUNNER:-${HOME}/workspace/godot-podman/bin/godot-podman}"
IMAGE="${GODOT_OFFSCREEN_IMAGE:-localhost/godot-podman:4.7}"
PURPOSE="offscreen-capture"
RESOLUTION="1600x900"
LOCK_TIMEOUT="${GODOT_OFFSCREEN_LOCK_TIMEOUT:-3d}"

usage() {
  cat >&2 <<'EOF'
Usage: tools/run_offscreen_capture.sh [--purpose NAME] [--resolution WIDTHxHEIGHT] -- COMMAND [ARGS...]

Runs COMMAND in the pinned Godot Podman image through host Gamescope's headless
backend. COMMAND is executed from /workspace and receives the Gamescope nested
Xwayland display. The outer managed project lock covers Gamescope and the inner
runner uses --no-lock.
EOF
}

die() { echo "run_offscreen_capture.sh: $*" >&2; exit 2; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --purpose)
      [[ $# -ge 2 ]] || die "--purpose requires a value"
      PURPOSE="$2"
      shift 2
      ;;
    --resolution)
      [[ $# -ge 2 ]] || die "--resolution requires a value"
      RESOLUTION="$2"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    *)
      die "expected -- before COMMAND"
      ;;
  esac
done

[[ $# -gt 0 ]] || die "COMMAND is required"
[[ "$RESOLUTION" =~ ^[1-9][0-9]*x[1-9][0-9]*$ ]] || die "resolution must use WIDTHxHEIGHT"
[[ -x "$RUNNER" ]] || die "managed runner is not executable: $RUNNER"
command -v gamescope >/dev/null 2>&1 || die "Gamescope is required on the host"

STATUS_DIR="$ROOT/artifacts/local_journal/offscreen_capture"
mkdir -p "$STATUS_DIR"
STATUS_HOST="$(mktemp "$STATUS_DIR/offscreen-status.XXXXXX")"
STATUS_CONTAINER="/workspace/${STATUS_HOST#"$ROOT/"}"
cleanup_status() {
  unlink "$STATUS_HOST" >/dev/null 2>&1 || true
}
trap cleanup_status EXIT

common_git="$(git -C "$ROOT" rev-parse --git-common-dir 2>/dev/null)" || die "cannot resolve the common Git directory"
if [[ "$common_git" != /* ]]; then
  common_git="$ROOT/$common_git"
fi
common_git="$(cd "$common_git" && pwd -P)"
[[ -d "$common_git" ]] || die "common Git directory is not a directory: $common_git"

IFS=x read -r width height <<<"$RESOLUTION"
inner=(
  "$RUNNER" run
  --project "$ROOT"
  --image "$IMAGE"
  --purpose "$PURPOSE"
  --display host
  --no-lock
  --lock-timeout "$LOCK_TIMEOUT"
  --volume "$common_git:$common_git:ro"
  --env "GODOT_OFFSCREEN_STATUS_PATH=$STATUS_CONTAINER"
  --env "XDG_DATA_HOME=/workspace/artifacts/local_journal/offscreen_user_data"
  --
  bash -c '
    set +e
    status_written=0
    write_status() {
      code=$?
      if [[ "$status_written" -eq 0 ]]; then
        printf "%s\\n" "$code" >"$GODOT_OFFSCREEN_STATUS_PATH"
        status_written=1
      fi
      exit "$code"
    }
    trap write_status EXIT
    "$@"
    exit $?
  ' offscreen-capture-child
  "$@"
)

# The lock command owns the whole compositor lifetime. This keeps concurrent
# profiling/capture runs from sharing the GPU while preserving argument
# boundaries all the way into the container.
set +e
"$RUNNER" lock \
  --project "${GODOT_OFFSCREEN_LOCK_PROJECT:-$ROOT}" \
  --timeout "$LOCK_TIMEOUT" \
  -- \
  gamescope \
    --backend headless \
    -W "$width" -H "$height" \
    -w "$width" -h "$height" \
    --xwayland-count 1 \
    -- \
    "${inner[@]}"
runner_status=$?
set -e

if [[ ! -s "$STATUS_HOST" ]]; then
  echo "run_offscreen_capture.sh: child status file was not written (Gamescope/runner status $runner_status)" >&2
  exit 125
fi
child_status="$(<"$STATUS_HOST")"
if [[ ! "$child_status" =~ ^[0-9]+$ || "$child_status" -gt 255 ]]; then
  echo "run_offscreen_capture.sh: invalid child status: $child_status" >&2
  exit 125
fi
if [[ "$child_status" -eq 0 && "$runner_status" -ne 0 ]]; then
  exit "$runner_status"
fi
exit "$child_status"
