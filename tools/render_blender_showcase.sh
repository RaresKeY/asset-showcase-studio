#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
RUNNER="${GODOT_PODMAN_RUNNER:-${HOME}/workspace/godot-podman/bin/godot-podman}"
# Reuse the workstation's bundled, GPU-capable Blender LTS runtime.
IMAGE="${SHOWCASE_BLENDER_IMAGE:-localhost/asset-pipeline:local}"
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Usage: tools/render_blender_showcase.sh [GENERATOR OPTIONS]
Defaults: neutral look, final Cycles quality, automatic GPU, 16-bit PNG output.
Paths resolve inside the project mounted at /workspace. Use relative asset/output
paths, e.g. --asset assets/showcase/model.glb --output artifacts/hero/studio.blend.
Add --render-still or --render-shot turntable|orbit|fly to render.
Override with --quality preview --engine eevee for quick Blender previews.
EOF
  exit 0
fi
exec "$RUNNER" run --project "$ROOT" --purpose showcase-blender --display none \
  --image "$IMAGE" -- blender --background --factory-startup --python-exit-code 1 \
  --python /workspace/tools/blender/build_showcase.py -- \
  --look neutral --quality final --output artifacts/blender/latest/studio.blend "$@"
